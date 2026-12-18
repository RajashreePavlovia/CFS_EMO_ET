% TEST_TIMING_ET  (copy of test_timing_20_trials with the EYE TRACKER and 36 trials, no forced idle)
% Purpose: the stream is on time with eye tracking off (test_timing_diagnose) but 39% of main trials
% start slowly in real sessions. Run this ONCE per mode and send both outputs:
%     eye tracking = off     (control)
%     eye tracking = live    (EyeLink connected, gate + calibration as in the real task)
% Compare 'trials with >10 missed flips'. If off is clean and live is not, the EyeLink calls are the cause.
%
% (original header follows)
% TEST_TIMING_20_TRIALS  Run 20 real trials on the experiment display and report
% how many frames were missed. Run this on the 240 Hz monitor BEFORE the first
% participant. PASS = n_missed is 0 (or very close) in every trial.
%
% HOW TO RUN:
%   1. Same folder as all the other .m files; real face and mask files in place.
%   2. Type:  test_timing_20_trials
%   3. Type the dominant eye, then do the fusion calibration as usual.
%   4. Answer each count with 0-5 (the answer does not matter for this test).
%
% Uses an UNAWARE block (face + flickering mask: the heaviest drawing load).
% Sync tests are switched ON here on purpose -- if they fail, fix that first.
% Eye tracking stays off; the timing of the stream does not depend on it.
%
% If it gets stuck: Ctrl+C, then type "sca" and Enter.

try
    dominant_eye = lower(strtrim(input('Dominant eye for this test (left/right): ', 's')));
    if ~ismember(dominant_eye, {'left','right'})
        error('test_timing_20_trials:badInput', 'Must type left or right.');
    end

    et_mode = lower(strtrim(input('Eye tracking (off/live): ', 's')));
    if ~ismember(et_mode, {'off','live'}), error('Type off or live.'); end
    PsychDefaultSetup(2);
    Screen('Preference', 'SkipSyncTests', 0);   % real timing: do not skip

    cfg = config_experiment();
    cfg.eyetracking = config_eyetracking();
    cfg.eyetracking.mode = et_mode;
    [win, winRect, ppd, ifi] = open_experiment_window(cfg, true);   % errors unless 240 +/- 2 Hz

    et_init(win, winRect, cfg, ppd, 'T01', 'main', pwd);
    sides = get_eye_side_mapping(cfg, dominant_eye);
    frameImg = build_fusion_frame_texture(cfg, ppd);
    frameTex = Screen('MakeTexture', win, frameImg);
    frameSizePx = size(frameImg, 1);

    ctx = make_calib_ctx(winRect, frameSizePx, 'T01');
    ctx.block_num = 1;
    ctx = recalibrate_now(win, cfg, ppd, winRect, ctx, false);   % fusion calibration
    et_ensure_calibrated(win, cfg, ppd, winRect, ctx, 1);          % EyeLink calibration (live only)
    centers = ctx.centers;
    frameDestRects = ctx.frameDestRects;

    faceTextures = preload_face_textures(win, cfg);
    maskTextures = preload_mask_textures(win, cfg);

    sched = generate_block_schedule(cfg, 1, 42);
    b = find(strcmpi({sched.blocks.awareness}, 'unaware'), 1);
    block = sched.blocks(b);
    n_test = min(36, numel(block.trials));

    gaps_all = [];          % every stream frame-to-frame gap, in units of ifi
    late_idx = cell(1, n_test);
    seg_mean = nan(n_test, 6);   % mean gap (x ifi) in each sixth of the stream
    n_missed = nan(1, n_test);
    n_late = nan(1, n_test);
    n_frames = nan(1, n_test);
    stream_s = nan(1, n_test);
    idle_s = nan(1, n_test);     % time from the end of the previous stream to the start of this one (response + ITI + fixation)
    prev_end = NaN;
    fprintf('Running %d trials -- nothing is printed until they are all done.\n', n_test);
    idle_trials = [];   % before these trials the display sits 6 s on a static screen WITHOUT flips
                               % (like a pause screen or a probe) -- the warm-up must absorb this
    for t = 1:n_test
        trial = block.trials(t);
        if ismember(t, idle_trials)
            Screen('DrawTexture', win, frameTex, [], frameDestRects.left, 0, 0);
            Screen('DrawTexture', win, frameTex, [], frameDestRects.right, 0, 0);
            Screen('Flip', win);
            WaitSecs(6);
        end
        et_set_context('main', 1, t, block.attention, block.awareness, block.emotion);
        result = run_full_trial(win, cfg, ifi, ppd, trial, block.awareness, centers, ...
            sides.dominant_screen_half, sides.nondominant_screen_half, ...
            faceTextures, maskTextures, frameTex, frameDestRects);
        n_missed(t) = result.n_missed;
        n_late(t) = result.n_late_frames;
        n_frames(t) = result.n_stream_frames;
        stream_s(t) = result.trial_rsvp_end_vbl - result.trial_start_vbl;
        g = diff(result.stream_vbl_all) / ifi;
        gaps_all = [gaps_all, g]; %#ok<AGROW>
        seg = ceil((1:numel(g)) / 128);
        for k = 1:6, seg_mean(t, k) = mean(g(seg == k)); end
        late_idx{t} = find(g > 1.5) + 1;   % frame numbers (within the stream) that arrived > 1.5 ifi after the previous one
        idle_s(t) = result.trial_start_vbl - prev_end;
        prev_end = result.trial_rsvp_end_vbl;
        % (no fprintf here: text printed in the MATLAB window while the experiment runs could itself disturb the display)
    end

    et_shutdown();
    Screen('CloseAll');
    sca;

    for t = 1:n_test
        tag = '';
        if ismember(t, idle_trials), tag = '  <- after 6 s static idle'; end
        fprintf('Trial %2d/%d: frames=%d  n_missed=%3d  n_late_frames=%d  stream=%.4fs  idle before=%5.1fs  mean gap=%.3f ifi%s\n', ...
            t, n_test, n_frames(t), n_missed(t), n_late(t), stream_s(t), idle_s(t), mean(seg_mean(t, :)), tag);
    end
    ok = ~isnan(idle_s);
    if sum(ok) > 3
        cc = corrcoef(idle_s(ok), n_missed(ok));
        fprintf('Correlation between idle time before a trial and its missed flips: %.2f (trial 1 excluded)\n', cc(1, 2));
    end

    fprintf('\n--- TIMING SUMMARY (%d trials, ifi = %.6f s = %.2f Hz) ---\n', n_test, ifi, 1/ifi);
    nf = round([cfg.rsvp_item_duration_s, cfg.rsvp_isi_s, cfg.mask_frame_duration_s] / ifi);
    fprintf('Scheduled as whole frames: item %d (%.1f ms), blank %d (%.1f ms), mask %d (%.1f ms)\n', ...
        nf(1), 1000*nf(1)*ifi, nf(2), 1000*nf(2)*ifi, nf(3), 1000*nf(3)*ifi);
    exp_s = (n_frames(1) - 1) * ifi;
    fprintf('Stream length: expected %.3f s, measured %.3f s on average (+%.0f ms, about %.0f frames lost per trial)\n', ...
        exp_s, mean(stream_s), 1000*(mean(stream_s) - exp_s), (mean(stream_s) - exp_s)/ifi);
    fprintf('Average frame period: %.3f x ifi (%.1f Hz effective)\n', mean(gaps_all), 1/(mean(gaps_all)*ifi));
    edges = [0 0.9 1.1 1.5 2.5 Inf];
    names = {'<0.9','0.9-1.1 (on time)','1.1-1.5','1.5-2.5','>2.5'};
    cnt = histcounts(gaps_all, edges);
    fprintf('Frame gaps in units of ifi: ');
    for k = 1:numel(cnt), fprintf('%s: %.1f%%   ', names{k}, 100*cnt(k)/numel(gaps_all)); end
    fprintf('\n');
    fprintf('Mean gap (x ifi) by sixth of the stream, all trials:  %s\n', mat2str(round(mean(seg_mean, 1), 3)));
    fprintf('Mean gap (x ifi) by sixth of the stream, trial 1 only:   %s\n', mat2str(round(seg_mean(1, :), 3)));
    for t = 1:min(3, n_test)
        fprintf('Trial %d: frames > 1.5 ifi late at stream frame(s): %s\n', t, mat2str(late_idx{t}));
    end
    fprintf('Eye tracking = %s | trials with >10 missed flips: %d of %d\n', et_mode, sum(n_missed > 10), n_test);
    fprintf('Missed flips: total %d, worst trial %d, trials with any miss %d\n', ...
        sum(n_missed), max(n_missed), sum(n_missed > 0));
    fprintf('Late frames (VBL gap > 1.5 ifi): total %d, worst trial %d\n', sum(n_late), max(n_late));
    first_sixth = mean(seg_mean(:, 1));
    if max(n_missed) == 0 && max(n_late) == 0
        fprintf('PASS: no missed frames.\n');
    elseif max(n_missed) <= 3 && max(n_late) == 0 && first_sixth < 1.05
        fprintf('PASS: at most %d isolated missed flips per trial, stream start on time (first-sixth gap %.3f).\n', max(n_missed), first_sixth);
    else
        fprintf('CHECK: misses found (worst trial %d, first-sixth gap %.3f). Send this whole output back.\n', max(n_missed), first_sixth);
    end

catch ME
    sca;
    rethrow(ME);
end
