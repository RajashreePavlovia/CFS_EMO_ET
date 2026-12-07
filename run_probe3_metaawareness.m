function [answer, rt_s, ev] = run_probe3_metaawareness(win, cfg, winRect, frameTex, frameDestRects, ppd)
% RUN_PROBE3_METAAWARENESS  "Were you aware of having the thought before
% the thought probe appeared?" Left arrow = yes, Right arrow = no
% (as specified).
%
%   [answer, rt_s] = run_probe3_metaawareness(win, cfg, winRect, frameTex, frameDestRects)
%
% OUTPUT
%   answer - 'yes' or 'no'
%   rt_s   - response time in seconds

    lines = {'Were you aware of having the thought', ...
              'before the thought probe appeared?', '', ...
              sprintf('%s = Yes        %s = No', cfg.keys.yesno_keys.yes, cfg.keys.yesno_keys.no)};

    [key, rt_s, ev] = probe_question_io(win, cfg, winRect, frameTex, frameDestRects, ppd, lines, {cfg.keys.yesno_keys.yes, cfg.keys.yesno_keys.no}, 'meta');
    if strcmp(key, cfg.keys.yesno_keys.yes)
        answer = 'yes';
    else
        answer = 'no';
    end
end
