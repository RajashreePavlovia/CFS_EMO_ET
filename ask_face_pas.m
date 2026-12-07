function [side, pas, secs, rt_s] = ask_face_pas(win, cfg, frameTex, frameDestRects, ppd)
% ASK_FACE_PAS  Face side AND visibility (1-4 perceptual awareness scale) in
% ONE key press, after Matthews et al. (2018). Their 8-segment mouse
% response screen is drawn graphically and mapped onto 8 keys (cfg.keys.pas_left / pas_right).
% Used in the RSVP practice blocks and the main task. QUEST uses ask_face_side.
%
%   [side, pas, secs, rt_s] = ask_face_pas(win, cfg, frameTex, frameDestRects, ppd)
%
% OUTPUTS
%   side - 'left' | 'right' (forced choice)
%   pas  - rating 1..4
%   secs - GetSecs timestamp of the key press
%   rt_s - reaction time from the onset (Flip) of the response screen
%
% No time limit. Escape aborts; pause / recalibrate keys are latched.

    KbName('UnifyKeyNames');
    escKey   = KbName('ESCAPE');
    pauseKey = KbName(cfg.keys.pause_key);
    calibKey = KbName(cfg.keys.calib_key);

    keys    = [cfg.keys.pas_left, cfg.keys.pas_right];
    sides   = [repmat({'left'}, 1, 4), repmat({'right'}, 1, 4)];
    ratings = [cfg.keys.pas_left_ratings, cfg.keys.pas_right_ratings];

    draw_face_pas_screen(win, cfg, frameTex, frameDestRects);
    onset = Screen('Flip', win);
    et_msg('FACE_QUESTION_ON vbl=%.6f', onset);

    while KbCheck; end   % wait until any held key is released
    idx = [];
    while isempty(idx)
        [keyIsDown, secs, keyCode] = KbCheck;
        if keyIsDown
            if keyCode(escKey)
                error('ask_face_pas:userAbort', 'User pressed Escape -- aborting.');
            end
            if keyCode(pauseKey)
                key_flag('pause', 'set');
            end
            if keyCode(calibKey)
                key_flag('calib', 'set');
            end
            names = KbName(find(keyCode));
            if ~iscell(names)
                names = {names};
            end
            % exact key, or key plus its shifted symbol (';:'), so that e.g.
            % 'd' does not also match 'delete'
            hit = false(1, numel(keys));
            for j = 1:numel(keys)
                hit(j) = any(cellfun(@(n) strcmpi(n, keys{j}) || ...
                    (numel(n) == 2 && strcmpi(n(1), keys{j})), names));
            end
            if sum(hit) == 1   % ignore two response keys held together
                idx = find(hit);
            end
        end
        if isempty(idx)
            % keep refreshing the same screen every frame while waiting (see display_keepalive.m)
            draw_face_pas_screen(win, cfg, frameTex, frameDestRects);
            Screen('Flip', win);
            display_keepalive('mark');
        end
    end
    side = sides{idx};
    pas  = ratings(idx);
    rt_s = secs - onset;
    et_msg('FACE_RESPONSE %s key_time=%.6f', side, secs);
    et_msg('PAS_RESPONSE %d key_time=%.6f', pas, secs);
    while KbCheck; end
end
