function [win, winRect, ppd, ifi] = open_experiment_window(cfg, enforce_refresh)
% OPEN_EXPERIMENT_WINDOW  Open the PTB window (fullscreen or windowed,
% per cfg.debug_windowed_mode) and compute ppd correctly regardless of
% which mode is used.
%
%   [win, winRect, ppd, ifi] = open_experiment_window(cfg)
%   [win, winRect, ppd, ifi] = open_experiment_window(cfg, enforce_refresh)
%
% enforce_refresh (optional, default false): true for the main session. The window is
% closed and an error is thrown unless the measured refresh rate is within
% cfg.required_refresh_tol_hz of cfg.required_refresh_hz (240 +/- 2 Hz), because all
% RSVP / mask durations are scheduled in frame counts that assume that rate.
%
% IMPORTANT: pixels-per-degree depends on the monitor's physical pixel
% density, which does NOT change just because you open a smaller window
% on it. This function always computes ppd from the screen's NATIVE
% resolution (Screen('Resolution', ...)), never from winRect -- using
% winRect's width here would silently shrink every stimulus size whenever
% debug_windowed_mode is on, which would be a nasty, easy-to-miss bug.
%
% OUTPUT
%   win, winRect - as normal
%   ppd          - pixels-per-degree, correct regardless of window size
%   ifi          - measured inter-frame interval, Screen('GetFlipInterval', win)

    if nargin < 2 || isempty(enforce_refresh)
        enforce_refresh = false;
    end

    screens = Screen('Screens');
    screenNumber = max(screens);

    res = Screen('Resolution', screenNumber);
    native_width_px = res.width;
    
    Screen('Preference', 'DefaultFontName', 'Arial');
    if cfg.debug_windowed_mode
        [win, winRect] = Screen('OpenWindow', screenNumber, cfg.background_rgb, cfg.debug_window_rect);
    else
        [win, winRect] = Screen('OpenWindow', screenNumber, cfg.background_rgb);
    end

    ifi = Screen('GetFlipInterval', win);
    if enforce_refresh
        req_hz = 240;  tol_hz = 2;
        if isfield(cfg, 'required_refresh_hz'),      req_hz = cfg.required_refresh_hz;      end
        if isfield(cfg, 'required_refresh_tol_hz'),  tol_hz = cfg.required_refresh_tol_hz;  end
        if abs(1/ifi - req_hz) > tol_hz
            measured_hz = 1/ifi;
            Screen('CloseAll');
            error('open_experiment_window:badRefreshRate', ...
                ['Display runs at %.2f Hz (ifi = %.5f s), but this session needs %g +/- %g Hz. ' ...
                 'Set the monitor to %g Hz (display settings AND graphics driver) and restart.'], ...
                measured_hz, ifi, req_hz, tol_hz, req_hz);
        end
    end
    ppd = compute_ppd(native_width_px, cfg.screen_width_cm, cfg.viewing_distance_cm);

    fprintf('Window opened (%s). Native screen width: %dpx. ppd=%.2f. ifi=%.5fs (%.2fHz)\n', ...
        ternary(cfg.debug_windowed_mode, 'WINDOWED - debug only', 'FULLSCREEN'), ...
        native_width_px, ppd, ifi, 1/ifi);
end


function out = ternary(cond, a, b)
    if cond, out = a; else, out = b; end
end
