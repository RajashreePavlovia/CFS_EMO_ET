function varargout = display_keepalive(action)
% DISPLAY_KEEPALIVE  Remember when the display was last being refreshed actively.
%
% test_timing_idle.m showed that after a few seconds on a static screen WITHOUT flips
% (response prompt, ITI, pause screen, probes ...) the first ~2 s of the next RSVP
% stream run ~40% slow (frames 2-5 late, gaps of ~1.4 x ifi), while flipping every
% frame in between keeps the stream on time. Loops that wait for a key therefore
% redraw and flip every frame and call display_keepalive('mark'); run_full_trial asks
% display_keepalive('age') and, if the display has been idle for > 0.5 s (pause,
% probe, recalibration, block break ...), flips for cfg.display_warmup_s first.
%
%   display_keepalive('mark')          - record "just flipped actively"
%   age_s = display_keepalive('age')   - seconds since the last mark (Inf if never)

    persistent last_t;
    switch action
        case 'mark'
            last_t = GetSecs;
        case 'age'
            if isempty(last_t)
                varargout{1} = Inf;
            else
                varargout{1} = GetSecs - last_t;
            end
        otherwise
            error('display_keepalive:badAction', 'Unknown action: %s', action);
    end
end
