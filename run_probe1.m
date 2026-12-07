function [label, rt_s, ev] = run_probe1(win, cfg, winRect, frameTex, frameDestRects, ppd, probe1_order)
% RUN_PROBE1  "What were you just thinking about, right before this
% question appeared?" -- 5 options (on-task/SDT/TRI/SIT/blank-mind),
% displayed in THIS PARTICIPANT'S counterbalanced order (probe1_order,
% from build_probe1_order / schedule.probe1_order), keys 1-5 selecting
% by DISPLAY POSITION (not a fixed key-to-meaning mapping).
%
%   [label, rt_s] = run_probe1(win, cfg, winRect, frameTex, frameDestRects, probe1_order)
%
% OUTPUT
%   label - the internal code of the option chosen ('on-task','SDT',
%           'TRI','SIT', or 'blank-mind'), regardless of which key/
%           position it was displayed at for this participant
%   rt_s  - response time in seconds
%   ev    - timestamps / raw key / option order (see probe_question_io)

    lines = {'What were you just thinking about,', ...
              'right before this question appeared?', ''};
    for i = 1:numel(probe1_order)
        lines{end+1} = sprintf('%d - %s', i, cfg.probe1_display_text(probe1_order{i})); %#ok<AGROW>
    end

    [key, rt_s, ev] = probe_question_io(win, cfg, winRect, frameTex, frameDestRects, ppd, lines, cfg.keys.probe1_keys, 'probe1');
    idx = str2double(key);
    label = probe1_order{idx};
    ev.order = strjoin(probe1_order, '|');   % option order shown, top to bottom (key 1 = first)
end
