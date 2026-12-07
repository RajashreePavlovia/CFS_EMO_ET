function [answer, rt_s, ev] = run_probe_temporality(win, cfg, winRect, frameTex, frameDestRects, ppd)
% RUN_PROBE_TEMPORALITY  "Was the thought about (a) the present, (b) the
% past, (c) the future or (d) atemporal?" Number keys 1-4.
%
%   [answer, rt_s] = run_probe_temporality(win, cfg, winRect, frameTex, frameDestRects)
%
% OUTPUT
%   answer - 'present', 'past', 'future', or 'atemporal'
%   rt_s   - response time in seconds

    options = {'present','past','future','atemporal'};
    lines = {'Was the thought about:', '', ...
              '1 - The present', '2 - The past', '3 - The future', '4 - Atemporal (no specific time)'};

    [key, rt_s, ev] = probe_question_io(win, cfg, winRect, frameTex, frameDestRects, ppd, lines, {'1','2','3','4'}, 'temporal');
    idx = str2double(key);
    answer = options{idx};
end
