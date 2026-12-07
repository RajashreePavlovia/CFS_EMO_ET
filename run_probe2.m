function [label, rt_s, ev] = run_probe2(win, cfg, winRect, frameTex, frameDestRects, ppd)
% RUN_PROBE2  "Which stimulus from the task was your thought related to?"
% Only shown if Probe 1's answer was SDT. Fixed display order (not
% counterbalanced -- only probe1's order was specified as needing that).
%
%   [label, rt_s] = run_probe2(win, cfg, winRect, frameTex, frameDestRects)
%
% OUTPUT
%   label - 'arrows', 'masks', 'faces', or 'other'
%   rt_s  - response time in seconds

    opts = cfg.probe2_options(randperm(numel(cfg.probe2_options)));   % new random order every time

    lines = {'Which stimulus from the task was your thought related to?', ''};
    for i = 1:numel(opts)
        lines{end+1} = sprintf('%d - %s', i, cfg.probe2_display_text(opts{i})); %#ok<AGROW>
    end

    [key, rt_s, ev] = probe_question_io(win, cfg, winRect, frameTex, frameDestRects, ppd, lines, cfg.keys.probe2_keys, 'probe2');
    idx = str2double(key);
    label = opts{idx};
    ev.order = strjoin(opts, '|');   % randomised every time, so log what was shown
end
