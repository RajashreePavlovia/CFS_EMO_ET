function n = et_next_epoch(reason)
% ET_NEXT_EPOCH  Start a new "calibration epoch": call it every time the EyeLink
% calibration or a drift correction has just been done. An epoch is the stretch of
% trials that share one calibration/drift-correction, i.e. one gaze offset.
% The number goes into the EDF (CAL_EPOCH message + TRIAL_VAR cal_epoch on every
% trial) and into the trial CSV (cal_epoch), so gaze can be corrected per epoch.
%
%   n = et_next_epoch('calibration' | 'drift_correct' | ...)
    S = et_state('get');
    n = 1;
    if isfield(S, 'cal_epoch') && ~isempty(S.cal_epoch)
        n = S.cal_epoch + 1;
    end
    et_state('set', struct('cal_epoch', n));
    et_msg('CAL_EPOCH %d reason=%s', n, reason);
end
