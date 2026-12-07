function test_timing_idle()
% TEST_TIMING_IDLE  Does the slow start of each stream come from the idle gap between trials?
%
% What test_timing_diagnose showed: bare flips are perfect, and the stream is slow only in
% its first ~2 s (first 128 frames ~1.4 x ifi, then back to 1.00) -- for every stimulus
% content, with or without raised priority -- in every trial EXCEPT the first one after
% setup. Between trials the display sits on a static screen with NO flips for ~2.5 s
% (response prompt + ITI), which trial 1 does not have.
%
% This script runs 12 short trials (frames-only streams, so stimulus drawing is not a factor).
% Immediately before each trial it spends 3 s doing ONE of these things:
%   C0  static screen, no flips, polling keys           (like the real ITI)
%   C1  static screen, no flips, CPU busy-spinning       (CPU kept busy)
%   C2  flipping every frame, light drawing               (display pipeline kept active)
%   C3  flipping every frame, heavy drawing               (GPU also kept busy)
% The 4 variants are interleaved 3 times. Compare the 'first 128 frames' gap (1.00 = on time).
%   - C0 slow, C1 clean   -> CPU power state       (fix: keep the CPU busy / processor power settings)
%   - C0, C1 slow, C2 clean -> idle display pipeline (fix: keep flipping during response and ITI)
%   - only C3 clean        -> GPU clock / load      (fix: keep the GPU busy)
%   - all slow             -> something else; send me the output anyway.
%
% You press 1-5 on each trial (the answer does not matter). Ctrl+C then "sca" if stuck.

    try
        dominant_eye = lower(strtrim(input('Dominant eye for this test (left/right): ', 's')));
        if ~ismember(dominant_eye, {'left','right'})
            error('test_timing_idle:badInput', 'Must type left or right.');
        end

        PsychDefaultSetup(2);
        Screen('Preference', 'SkipSyncTests', 0);

        cfg = config_experiment();
        [win, winRect, ppd, ifi] = open_experiment_window(cfg, true);

        sides = get_eye_side_mapping(cfg, dominant_eye);
        frameImg = build_fusion_frame_texture(cfg, ppd);
        frameTex = Screen('MakeTexture', win, frameImg);
        frameSizePx = size(frameImg, 1);

        separation_px = run_fusion_calibration(win, cfg, ppd, 1, '1');
        centers = compute_frame_centers(winRect, separation_px);
        frameDestRects = struct();
        frameDestRects.left  = CenterRectOnPoint([0 0 frameSizePx frameSizePx], centers.left(1),  centers.left(2));
        frameDestRects.right = CenterRectOnPoint([0 0 frameSizePx frameSizePx], centers.right(1), centers.right(2));

        faceTextures = preload_face_textures(win, cfg);
        maskTextures = preload_mask_textures(win, cfg);

        sched = generate_block_schedule(cfg, 1, 42);
        b = find(strcmpi({sched.blocks.awareness}, 'unaware'), 1);
        block = sched.blocks(b);

        variants = {'C0 static screen, no flips (like the ITI)', 'C1 static screen, CPU busy-spin', ...
                    'C2 flips every frame, light', 'C3 flips every frame, heavy drawing'};
        n_var = numel(variants);
        reps = 3;
        first_g = nan(n_var, reps);
        mean_g  = nan(n_var, reps);
        miss    = nan(n_var, reps);

        cfg_s = cfg;
        cfg_s.diag_stream_stage = 1;   % frames-only stream: no face / mask / arrows to draw
        fprintf('Running %d trials -- nothing is printed until they are done.\n', n_var * reps);
        t_i = 0;
        for r = 1:reps
            for v = 1:n_var
                busy_period(win, winRect, frameTex, frameDestRects, v, 3.0);
                t_i = t_i + 1;
                trial = block.trials(t_i);
                result = run_full_trial(win, cfg_s, ifi, ppd, trial, block.awareness, centers, ...
                    sides.dominant_screen_half, sides.nondominant_screen_half, ...
                    faceTextures, maskTextures, frameTex, frameDestRects);
                g = diff(result.stream_vbl_all) / ifi;
                first_g(v, r) = mean(g(1:128));
                mean_g(v, r)  = mean(g);
                miss(v, r)    = result.n_missed;
            end
        end

        Screen('CloseAll');
        sca;

        fprintf('\n--- first 128 frames: mean gap in units of ifi (1.00 = on time), 3 repeats ---\n');
        for v = 1:n_var
            fprintf('%-44s %s   mean %.3f | whole stream mean gap %.3f | missed per trial %s\n', ...
                variants{v}, mat2str(round(first_g(v, :), 3)), mean(first_g(v, :)), mean(mean_g(v, :)), mat2str(miss(v, :)));
        end
        fprintf('\nDone. Copy this whole output back.\n');

    catch ME
        Priority(0);
        sca;
        rethrow(ME);
    end
end


function busy_period(win, winRect, frameTex, frameDestRects, mode, dur)
% Spend 'dur' seconds in one of four ways, then leave the plain fusion frames on screen.
    draw_frames(win, frameTex, frameDestRects);
    Screen('Flip', win);
    t_end = GetSecs + dur;
    W = RectWidth(winRect);  H = RectHeight(winRect);
    switch mode
        case 1   % static screen, key polling exactly like the real ITI loop
            while GetSecs < t_end
                KbCheck;
                WaitSecs(0.001);
            end
        case 2   % static screen, CPU spinning
            while GetSecs < t_end
            end
        case 3   % flip every frame, light drawing
            while GetSecs < t_end
                draw_frames(win, frameTex, frameDestRects);
                Screen('Flip', win);
            end
        case 4   % flip every frame, heavy drawing
            while GetSecs < t_end
                draw_frames(win, frameTex, frameDestRects);
                x = rand(1, 40) * (W - 300);  y = rand(1, 40) * (H - 300);
                Screen('FillRect', win, 255 * rand(3, 40), [x; y; x + 300; y + 300]);
                for k = 1:12
                    Screen('DrawTexture', win, frameTex, [], [0 0 W H]);
                end
                Screen('Flip', win);
            end
    end
    draw_frames(win, frameTex, frameDestRects);
    Screen('Flip', win);
end


function draw_frames(win, frameTex, frameDestRects)
    Screen('DrawTexture', win, frameTex, [], frameDestRects.left, 0, 0);
    Screen('DrawTexture', win, frameTex, [], frameDestRects.right, 0, 0);
end
