function [key, rt_s, ev] = probe_question_io(win, cfg, winRect, frameTex, frameDestRects, ppd, lines, valid_keys, name)
% PROBE_QUESTION_IO  Show one probe question, wait for its answer, clear the
% screen -- and time-stamp all three moments (also sent to the EDF).
%
%   [key, rt_s, ev] = probe_question_io(win, cfg, winRect, frameTex, frameDestRects, ppd, ...
%                                       lines, valid_keys, name)
%
%   lines      - text lines for draw_probe_screen
%   valid_keys - accepted key names (see collect_keypress_response)
%   name       - short question name used in the logs ('probe1','probe2','meta',
%                'vivid','emotion','temporal','concerns')
%
% OUTPUT
%   key, rt_s  - as collect_keypress_response
%   ev         - struct: .name, .on_vbl (VBL of the flip that put the question on
%                screen), .resp_abs_s (time of the keypress), .off_vbl (VBL of the
%                flip that cleared it: fusion frames only), .key (matched key),
%                .raw_key (name KbName reported), .order (option order shown, ''
%                unless the caller fills it in)
%
% EDF messages: PROBE_ON / PROBE_RESPONSE / PROBE_OFF, each with q=<name>.
% The clearing flip shows the fusion frames only and lasts until the next
% screen is drawn, so it is normally a single refresh.

    draw_probe_screen(win, cfg, frameTex, winRect, frameDestRects, ppd, lines);
    on_vbl = Screen('Flip', win);
    et_msg('PROBE_ON q=%s vbl=%.6f', name, on_vbl);

    [key, rt_s, resp_abs_s, raw_key] = collect_keypress_response(valid_keys, win);
    et_msg('PROBE_RESPONSE q=%s key=%s raw=%s t=%.6f rt=%.3f', name, key, raw_key, resp_abs_s, rt_s);

    Screen('FillRect', win, cfg.background_rgb);
    Screen('DrawTexture', win, frameTex, [], frameDestRects.left, 0, 0);
    Screen('DrawTexture', win, frameTex, [], frameDestRects.right, 0, 0);
    off_vbl = Screen('Flip', win);
    et_msg('PROBE_OFF q=%s vbl=%.6f', name, off_vbl);

    ev = struct('name', name, 'on_vbl', on_vbl, 'resp_abs_s', resp_abs_s, ...
        'off_vbl', off_vbl, 'key', key, 'raw_key', raw_key, 'order', '');
end
