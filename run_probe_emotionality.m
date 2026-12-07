function [answer, rt_s, ev] = run_probe_emotionality(win, cfg, winRect, frameTex, frameDestRects, ppd)
% RUN_PROBE_EMOTIONALITY  "Was the thought: (1) positive, (2) negative,
% or (3) neutral?" Number keys 1-3. Asked after vividness, before temporality.
%
%   [answer, rt_s] = run_probe_emotionality(win, cfg, winRect, frameTex, frameDestRects, ppd)
%
% OUTPUT
%   answer - 'positive', 'negative', or 'neutral'
%   rt_s   - response time in seconds

    options = {'positive','negative','neutral'};
    options = options(randperm(numel(options)));   % new random order every time

    display_text = struct('positive','Positive', 'negative','Negative', 'neutral','Neutral');

    lines = {'How emotional was the thought?', ''};
    for i = 1:numel(options)
        lines{end+1} = sprintf('%d - %s', i, display_text.(options{i})); %#ok<AGROW>
    end

    [key, rt_s, ev] = probe_question_io(win, cfg, winRect, frameTex, frameDestRects, ppd, lines, {'1','2','3'}, 'emotion');
    idx = str2double(key);
    answer = options{idx};
    ev.order = strjoin(options, '|');   % randomised every time, so log what was shown
end
