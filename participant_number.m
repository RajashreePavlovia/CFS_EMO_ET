function num = participant_number(participant_id)
% PARTICIPANT_NUMBER  A number derived from a text participant ID, for the
% places that need one (Probe-1 order counterbalancing, EyeLink file name).
%
%   num = participant_number('S07')   % -> 7  (last run of digits in the ID)
%
% An ID with no digits gets a repeatable number computed from its characters.
% That does NOT guarantee balanced counterbalancing, so include a running
% number in every ID (e.g. S01, S02, ...). Numeric input is returned as is.

    if isnumeric(participant_id)
        num = participant_id;
        return;
    end
    digits = regexp(participant_id, '\d+', 'match');
    if ~isempty(digits)
        num = str2double(digits{end});
    else
        num = sum(double(upper(participant_id)) .* (1:numel(participant_id)));
        warning('participant_number:noDigits', ...
            'Participant ID "%s" has no number in it; counterbalancing across participants is not guaranteed.', participant_id);
    end
end
