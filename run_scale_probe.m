function [rating, rt_s, ev] = run_scale_probe(win, cfg, winRect, frameTex, frameDestRects, ppd, question_text, name)
% RUN_SCALE_PROBE  Generic 1-7 rating scale probe (used for both the
% vividness index and the current-concerns index -- same response format,
% different question text).
%
%   [rating, rt_s] = run_scale_probe(win, cfg, winRect, frameTex, frameDestRects, question_text)
%
% INPUT
%   question_text - the question to display (a single string; pass
%                    multiple lines pre-joined with \n if needed)
%
% OUTPUT
%   rating - integer 1-7
%   rt_s   - response time in seconds

    if nargin < 8 || isempty(name)
        name = 'scale';   % question name used in the logs ('vivid' / 'concerns' from run_probe_sequence)
    end

    lines = {question_text, '', '1 = low/not at all ... 7 = high/very much'};

    [key, rt_s, ev] = probe_question_io(win, cfg, winRect, frameTex, frameDestRects, ppd, lines, cfg.keys.scale_keys, name);
    rating = str2double(key);
end
