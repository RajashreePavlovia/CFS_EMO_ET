function T = check_practice_faces()
% CHECK_PRACTICE_FACES  Find practice faces that will be drawn at the wrong
% apparent size. Run:  check_practice_faces
%
% Every face is stretched into the SAME on-screen rectangle
% (cfg.face_width_deg x cfg.face_height_deg), so a face looks bigger when it
% fills more of its own image canvas. This lists, for every file the practice
% loader would pick up (all subfolders): canvas size, whether it has
% transparency, and the percentage of the canvas the visible face covers.
% It also reports files that load into the same identity + emotion slot
% (the one listed LAST is the one actually shown). Changes nothing on disk.

    cfg = config_experiment();
    root = cfg.practice_face_folder_root;
    fprintf('Checking %s\n', root);
    files = dir(fullfile(root, '**', '*.*'));
    files = files(~[files.isdir]);

    path = {}; slot = {}; width = []; height = []; has_alpha = []; wpct = []; hpct = [];
    for i = 1:numel(files)
        [~, base, ext] = fileparts(files(i).name);
        tok = regexp(base, '^A([FMfm])(\d+)([A-Za-z]{3})', 'tokens', 'once');
        if ~ismember(lower(ext), {'.jpg','.jpeg','.png'}) || isempty(tok) ...
                || ~ismember(upper(tok{3}), {'ANS','HAS','NES'})
            continue;
        end
        f = fullfile(files(i).folder, files(i).name);
        [img, ~, alpha] = imread(f);
        h = size(img,1);  w = size(img,2);
        if isempty(alpha)
            vis = true(h, w);
        else
            vis = alpha > intmax(class(alpha)) / 2;
        end
        cols = find(any(vis,1));  rows = find(any(vis,2));
        path{end+1,1} = f; %#ok<AGROW>
        slot{end+1,1} = upper([tok{1} tok{2} tok{3}]); %#ok<AGROW>
        width(end+1,1) = w;  height(end+1,1) = h;  has_alpha(end+1,1) = ~isempty(alpha); %#ok<AGROW>
        wpct(end+1,1) = round(100 * numel(cols) / w); %#ok<AGROW>
        hpct(end+1,1) = round(100 * numel(rows) / h); %#ok<AGROW>
    end
    if isempty(path)
        error('check_practice_faces:none', 'No matching face files found.');
    end

    odd = abs(wpct - median(wpct)) > 5 | abs(hpct - median(hpct)) > 5 | ...
        abs(width ./ height - median(width ./ height)) > 0.03 | has_alpha ~= median(has_alpha);
    T = table(slot, width, height, has_alpha, wpct, hpct, odd, path);
    disp(T);

    fprintf('\nTypical face covers %g%% of canvas width, %g%% of height.\n', median(wpct), median(hpct));
    fprintf('\nFiles that differ from the rest:\n');
    if any(odd), fprintf('  %s\n', path{odd}); else, fprintf('  none\n'); end
    fprintf('\nDuplicate identity + emotion (last one listed is shown):\n');
    u = unique(slot);  n_dup = 0;
    for i = 1:numel(u)
        k = find(strcmp(slot, u{i}));
        if numel(k) > 1
            n_dup = n_dup + 1;
            fprintf('  %s\n', u{i});
            fprintf('      %s\n', path{k});
        end
    end
    if n_dup == 0, fprintf('  none\n'); end
end
