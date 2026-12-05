function draw_face_pas_screen(win, cfg, frameTex, frameDestRects)
% DRAW_FACE_PAS_SCREEN  Graphic side + visibility response screen, laid out
% like the 8-segment screen of Matthews et al. (2018): two panels (L, R),
% each split into 4 wedges; top wedge = rating 4, bottom wedge = rating 1.
% Each wedge shows the KEY to press. Does NOT call Screen('Flip').
% If cfg.text_only_side is set, the panels appear only in that frame.

    Screen('FillRect', win, cfg.background_rgb);
    Screen('DrawTexture', win, frameTex, [], frameDestRects.left, 0, 0);
    Screen('DrawTexture', win, frameTex, [], frameDestRects.right, 0, 0);
    Screen('TextBackgroundColor', win, []);

    eyes = {'left', 'right'};
    if isfield(cfg, 'text_only_side')
        eyes = {lower(cfg.text_only_side)};
    end
    oldSize = Screen('TextSize', win);
    for e = 1:numel(eyes)
        draw_one(win, cfg, frameDestRects.(eyes{e}));
    end
    Screen('TextSize', win, oldSize);
end


function draw_one(win, cfg, frameRect)
    black = [0 0 0];  white = [255 255 255];  grey = [150 150 150];
    W = frameRect(3) - frameRect(1);
    cx = (frameRect(1) + frameRect(3)) / 2;
    cy = (frameRect(2) + frameRect(4)) / 2;
    u = cfg.pas_screen_width_frac * W;   % width of the black box; all sizes scale with it

    Screen('FillRect', win, black, [cx - 0.5*u, cy - 0.41*u, cx + 0.5*u, cy + 0.41*u]);

    gap    = 0.036 * u;     % half of the black gap between the panels
    pw     = 0.29 * u;      % panel width
    ph     = 0.29 * u;      % panel half-height
    boxh   = 0.040 * u;     % half-size of the L / R box
    lw     = max(1, round(0.004 * u));
    keys    = {cfg.keys.pas_left, cfg.keys.pas_right};
    ratings = {cfg.keys.pas_left_ratings, cfg.keys.pas_right_ratings};

    for s = 1:2
        d = 2*s - 3;                  % -1 = left panel, +1 = right panel
        xin  = cx + d * gap;          % inner edge (next to the middle)
        xout = cx + d * (gap + pw);   % outer edge
        Screen('FillRect', win, white, [min(xin,xout), cy - ph, max(xin,xout), cy + ph]);
        Screen('DrawLine', win, grey, xin, cy, xout, cy - ph, lw);
        Screen('DrawLine', win, grey, xin, cy, xout, cy,      lw);
        Screen('DrawLine', win, grey, xin, cy, xout, cy + ph, lw);

        % key letters; positions (from the inner edge) per rating 1..4
        dx = [0.085 0.21 0.21 0.085] * u;
        dy = [0.20 0.070 -0.070 -0.20] * u;
        Screen('TextSize', win, max(9, round(0.075 * u)));
        for i = 1:numel(keys{s})
            r = ratings{s}(i);
            centred(win, upper(keys{s}{i}), xin + d*dx(r), cy + dy(r), black, round(0.075 * u));
        end

        % L / R box on the inner edge
        bx = xin + d * boxh;
        Screen('FillRect', win, black, [bx - boxh, cy - boxh, bx + boxh, cy + boxh]);
        Screen('TextSize', win, max(9, round(0.065 * u)));
        centred(win, cfg.pas_side_labels{s}, bx, cy, white, round(0.065 * u));
    end

    Screen('TextSize', win, max(9, round(0.07 * u)));
    centred(win, cfg.pas_top_label,    cx, cy - 0.35*u, white);
    centred(win, cfg.pas_bottom_label, cx, cy + 0.35*u, white);
end


function centred(win, str, x, y, color, sz)
% Draw str centred on (x, y). A single 'L' (given with its size sz) is built
% from two solid bars instead of font text, because it was read as a 'C'.
    if nargin > 5 && strcmp(str, 'L')
        h = 0.75 * sz;                  % capital height
        w = 0.60 * h;
        t = max(2, round(0.18 * h));    % stroke thickness
        x0 = x - w/2;  y0 = y - h/2;
        Screen('FillRect', win, color, [x0, y0, x0 + t, y0 + h]);       % upright
        Screen('FillRect', win, color, [x0, y0 + h - t, x0 + w, y0 + h]);   % foot
        return;
    end
    b = Screen('TextBounds', win, str);
    Screen('DrawText', win, str, x - (b(3)-b(1))/2, y - (b(4)-b(2))/2, color);
end
