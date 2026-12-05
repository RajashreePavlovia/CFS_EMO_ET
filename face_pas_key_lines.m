function lines = face_pas_key_lines(cfg)
% FACE_PAS_KEY_LINES  Text lines showing the 8-key side + visibility mapping,
% shared by the response screen and the instruction screens.
    lines = { ...
        ['LEFT:  ' key_row(cfg.keys.pas_left, cfg.keys.pas_left_ratings)], ...
        ['RIGHT:  ' key_row(cfg.keys.pas_right, cfg.keys.pas_right_ratings)], ...
        ''};
    for r = 1:4
        if ~isempty(cfg.pas_labels{r})
            lines{end+1} = sprintf('%d = %s', r, cfg.pas_labels{r}); %#ok<AGROW>
        end
    end
end


function s = key_row(keys, ratings)
    parts = cell(1, numel(keys));
    for i = 1:numel(keys)
        parts{i} = sprintf('%s=%d', upper(keys{i}), ratings(i));
    end
    s = strjoin(parts, '  ');
end
