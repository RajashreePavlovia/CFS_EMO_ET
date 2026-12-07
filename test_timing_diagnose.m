function test_timing_diagnose()
% TEST_TIMING_DIAGNOSE  Find WHAT is stretching the RSVP stream on the 240 Hz display.
%
% test_timing_20_trials showed streams that are ~0.4 s longer than 768 frames at 240 Hz
% and hundreds of missed flips. This script separates the possible causes:
%
%   Part A  bare flips with nothing drawn (no stimulus code at all)
%             A1  Screen('Flip', win)                          - raw display cadence
%             A2  Screen('Flip', win, previous + 0.5*ifi)      - how the stream schedules flips
%   Part B  the real stream, adding one thing at a time (3 unaware trials per stage)
%             1 fusion frames only | 2 + face | 3 + mask | 4 + arrows | 5 + KbCheck (= everything)
%             6 = everything, but without raising the process priority
%
% HOW TO READ THE RESULT (gap = time between consecutive flips, in units of one ifi):
%   - If A1/A2 are already NOT ~1.000 (many gaps in 1.1-1.5, or missed flips), the problem is
%     the display / driver / Windows set-up, not the experiment code (G-SYNC / variable refresh
%     rate, GPU power management, desktop compositor, background programs).
%   - If A is clean and stage 1 is clean, the first stage where it goes wrong is the culprit.
%   - 'first 128' vs 'last 256' shows whether the slowness is a warm-up at the start of each
%     stream (e.g. the GPU clocking up) or constant throughout.
%
% Run:  test_timing_diagnose   (same-folder as the experiment files). You press 0-5 on each trial.
% If it gets stuck: Ctrl+C, then type "sca" and Enter.

    try
        dominant_eye = lower(strtrim(input('Dominant eye for this test (left/right): ', 's')));
        if ~ismember(dominant_eye, {'left','right'})
            error('test_timing_diagnose:badInput', 'Must type left or right.');
        end

        PsychDefaultSetup(2);
        Screen('Preference', 'SkipSyncTests', 0);

        cfg = config_experiment();
        [win, winRect, ppd, ifi] = open_experiment_window(cfg, true);
        fprintf('\nifi = %.6f s (%.2f Hz)\n', ifi, 1/ifi);

        %% ---- Part A: bare flips ----
        n_flips = 1200;
        Priority(MaxPriority(win));
        Screen('FillRect', win, cfg.background_rgb);
        vbl = Screen('Flip', win);
        v = zeros(1, n_flips);
        for k = 1:n_flips
            Screen('FillRect', win, cfg.background_rgb);
            v(k) = Screen('Flip', win);
        end
        report_gaps('A1 bare flips, no deadline', v, ifi, []);

        vbl = Screen('Flip', win);
        v = zeros(1, n_flips);  m = zeros(1, n_flips);
        for k = 1:n_flips
            Screen('FillRect', win, cfg.background_rgb);
            [v(k), ~, ~, m(k)] = Screen('Flip', win, vbl + 0.5 * ifi);
            vbl = v(k);
        end
        report_gaps('A2 bare flips, deadline = prev + 0.5 ifi', v, ifi, m);
        Priority(0);

        %% ---- Part B: the real stream, one ingredient at a time ----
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

        stage_names = {'B1 fusion frames only', 'B2 + face', 'B3 + mask', 'B4 + arrows', 'B5 + KbCheck (= full stream)', 'B6 full stream, Priority NOT raised'};
        reps = 3;   % NOTE: the very first trial of the whole run is often cleaner than the rest (see the per-trial gaps)
        t_i = 0;
        for stage = 1:6
            cfg_s = cfg;
            cfg_s.diag_stream_stage = min(stage, 5);
            if stage == 6
                cfg_s.stream_priority = false;   % B6 = B5 without Priority(MaxPriority)
            end
            trial_gap = [];
            v_all = [];  first_g = [];  last_g = [];
            n_miss = 0;  stream_s = [];
            for r = 1:reps
                t_i = t_i + 1;
                trial = block.trials(t_i);
                result = run_full_trial(win, cfg_s, ifi, ppd, trial, block.awareness, centers, ...
                    sides.dominant_screen_half, sides.nondominant_screen_half, ...
                    faceTextures, maskTextures, frameTex, frameDestRects);
                g = diff(result.stream_vbl_all) / ifi;
                v_all = [v_all, g]; %#ok<AGROW>
                trial_gap(end+1) = mean(g); %#ok<AGROW>
                first_g(end+1) = mean(g(1:128)); %#ok<AGROW>
                last_g(end+1) = mean(g(end-255:end)); %#ok<AGROW>
                n_miss = n_miss + result.n_missed;
                stream_s(end+1) = result.trial_rsvp_end_vbl - result.trial_start_vbl; %#ok<AGROW>
            end
            report_gaps(stage_names{stage}, [], ifi, [], v_all);
            fprintf('      missed flips per trial %.0f | stream %.3f s (nominal %.3f s) | mean gap first 128 frames %.3f, last 256 frames %.3f\n      mean gap of each trial in this stage: %s\n', ...
                n_miss / reps, mean(stream_s), 767 * ifi, mean(first_g), mean(last_g), mat2str(round(trial_gap, 3)));
        end

        Screen('CloseAll');
        sca;
        fprintf('\nDone. Copy this whole output back so the cause can be read from it.\n');

    catch ME
        Priority(0);
        sca;
        rethrow(ME);
    end
end


function report_gaps(label, v, ifi, missed, gaps)
% One summary line: distribution of flip-to-flip gaps in units of ifi.
    if nargin < 5 || isempty(gaps)
        gaps = diff(v) / ifi;
    end
    edges = [0 0.9 1.1 1.5 2.5 Inf];
    c = histcounts(gaps, edges) / numel(gaps) * 100;
    fprintf('%-34s mean gap %.3f ifi | <0.9: %4.1f%%  0.9-1.1: %5.1f%%  1.1-1.5: %4.1f%%  1.5-2.5: %4.1f%%  >2.5: %4.1f%%', ...
        label, mean(gaps), c(1), c(2), c(3), c(4), c(5));
    if ~isempty(missed)
        fprintf(' | missed %d (%.1f%%)', sum(missed > 0), 100 * mean(missed > 0));
    end
    fprintf('\n');
end
