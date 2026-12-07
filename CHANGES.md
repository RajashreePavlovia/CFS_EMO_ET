# CFS_emo - changes

## Slow stream start fixed: keep the display flipping between trials
- test_timing_idle.m showed the first ~2 s of every stream ran ~40% slow after a few seconds on a static screen WITHOUT flips; flipping every frame in between gives on-time streams.
- The response prompt (collect_target_count_response), the face questions (ask_face_pas, ask_face_side) and the ITI loop now redraw and flip every frame while waiting (display_keepalive.m).
- run_full_trial flips the fusion frames for cfg.display_warmup_s (1.0 s) before the trial if the display was idle > 0.5 s (after pause, probe, recalibration, block break, first trial). EDF messages WARMUP_ON / WARMUP_OFF.
- test_timing_20_trials.m: trials 6, 11, 16 follow 6 s of static idle to check the warm-up; graded PASS/CHECK.

## Timing, logging, eye dominance screen, practice contrast
- EyeLink queue: no per-mask message; one MASK_SEQ message after the stream. TRIALID / TRIAL_VAR / IAREA messages paced 2 ms apart (et_trial_begin.m).
- Timing: Screen('Flip') captures Missed; n_missed and n_late_frames per trial in the trials CSV (last columns). Priority raised for the stream only.
  open_experiment_window(cfg, true) stops unless the display is 240 +/- 2 Hz (used for 'main' and 'full'); ifi is in SESSION_INFO and the saved config file.
  New test_timing_20_trials.m: run it on the 240 Hz monitor before the first participant.
- trial_start_vbl / face_onset are now the true first stream frame (= EDF STIM_ONSET).
- config_eyetracking.m: refusion_drift_deg 0.15, refusion_recal_deg 0.5.
- 'full' sessions take the dominant eye typed in (hole-in-card test) and skip the RT-based test; method logged as card_manual.
- Eye dominance test: result screen shows mean RT (ms) per mask eye; experimenter enters the final dominant eye (L/R, Return to confirm); saved with the test's suggestion and method.
- Practice learning faces use the main-task contrast (unaware_contrast_fraction x QUEST threshold).
- Probe CSV: block condition, option orders shown, raw keys, pre-probe window, paused flag, ON/RESPONSE/OFF timestamps per question; same data as EDF messages.
  New probe_question_io.m; collect_keypress_response.m and the probe functions return extra outputs.
- Not run in MATLAB or on hardware.

## QUEST face question is now 2AFC
- "Did not see" option removed: LEFT / RIGHT only, participants guess if unsure.
- cfg.quest_gamma 0.05 -> 0.5; cfg.keys.quest_none_key removed.
- cfg.quest_min_trials 20 -> 40; early stop also needs cfg.quest_min_failures (6) errors.
- Face side balanced in blocks of 8; emotions balanced within each side.
- Warnings for non-convergence and left/right accuracy gap; settings, sides, emotions and reports saved in the QUEST .mat file.
- Modified: ask_face_side.m, run_practice_session.m, config_experiment.m. Not run in MATLAB.

## Response screen: rating order and letter L
- A / H = rating 4 (easy to see), S / J = 3, D / K = 2, F / L = 1 (hard to see).
- The letter L is drawn from solid bars. Not run in MATLAB.

## Graphic face response screen
- New draw_face_pas_screen.m (replaces the text screen and face_pas_key_lines.m).
- Keys changed: A S D F = LEFT rated 1 2 3 4; H J K L = RIGHT rated 1 2 3 4.
- Modified: config_experiment.m, ask_face_pas.m, run_practice_session.m, show_main_instructions.m. Not run in MATLAB.

## QUEST fix
- Prior limited to thresholds <= 100% contrast; first trial fixed at 100%.
- Warning and quest_hist.above_ceiling if performance points to a threshold above 100%.
- cfg.quest_max_trials 50 -> 80.
- Modified: run_practice_session.m, config_experiment.m. Not run in MATLAB.

## Face report: side + perceptual awareness scale in one key (RSVP practice and main task)
- After Matthews et al. (2018). A S D F = LEFT, rated 4 3 2 1; J K L ; = RIGHT, rated 1 2 3 4.
- QUEST is unchanged: ask_face_side.m (LEFT / RIGHT / did not see), success = correct side.
- New: ask_face_pas.m
- Modified: config_experiment.m, run_full_trial.m, run_experiment_session.m, run_practice_session.m, show_main_instructions.m
- face_report_side is the forced choice on every asked trial; face_reported = (PAS >= cfg.pas_seen_min).
- face_report_rt_s is the RT of the single key press.
- New last columns: trials CSV face_pas, face_location_correct; practice trials CSV face_pas.
- Events CSV: new face_pas row. EyeLink message: PAS_RESPONSE.
- NOT run in MATLAB or on hardware.

Copy ALL .m files in this zip into your project folder (overwrite the 13 modified ones, add the 7 new ones).
Nothing else in the project needs to change.

## NEW files (7)
- key_flag.m            shared "C / P was pressed" latch used by every polling loop
- make_calib_ctx.m      builds the calibration context (current frame geometry carried through the session)
- set_ctx_geometry.m    stores a calibration result in ctx and recomputes centres / frame rects
- recalibrate_now.m     runs the fusion calibration screen, updates ctx, logs the calibration to the events CSV
- wait_key_or_calib.m   "press any key" wait where C opens calibration and the same screen is then redrawn
- flip_probe_screen.m   draw_probe_screen + Flip (redraw callback)
- choose_probe_trials.m picks the probe trial numbers for one block (1 or more probes, non-overlapping windows)

## MODIFIED files (13)
- config_experiment.m           cfg.probes_per_block (=2), probe_first_min (=12), probe_min_gap (=12), cfg.keys.calib_key ('c')
- generate_block_schedule.m     block.probe_trials (vector); block.probe_trial kept = first probe
- run_schedule_selftest.m       asserts the new probe fields
- run_experiment_session.m      ctx everywhere, C key on every screen, multiple probes, calibration logging, pause screen fix
- run_practice_session.m        repeat ONLY the unlearned load level; C key on every screen/trial
- run_full_trial.m              clears pause latch at start, latches C in ITI, returns calib_requested
- run_trial_stimulus_stream.m   latches C and P during the RSVP stream
- collect_target_count_response.m latches C and P during the count response
- ask_face_side.m               latches C and P during the face report
- collect_keypress_response.m   latches C during thought probes
- show_instructions.m           takes/returns ctx; C works on every page; text mentions C
- show_main_instructions.m      same
- build_arrow_instruction_lines.m new mode 'recalibrated'

## CSV changes (new columns are always LAST, so existing column positions are unchanged)
- trials CSV:  + recalib_count   (C-key recalibrations done before this trial)
- probes CSV:  + probe_index     (1st, 2nd ... probe in the block)
- events CSV:  + rows calibration_scheduled / calibration_manual
               (event_seq_num = manual recalibration count, value = "sep=..;left_dy=..;right_dy=..", time = when accepted)

## Switches
- cfg.probes_per_block = 1  -> back to the original single probe (trial range cfg.probe_trial_range)
- cfg.trials_per_block      -> block length (24 works; also lower cfg.n_catch_trials_per_block if you shorten blocks)

## Behaviour notes
- C during a trial: trial, responses, face report, ITI and any probe finish and are logged; then calibration; then a
  "same block continues" screen; then the next trial.
- C in the LAST trial of a block (not the last block): covered by the next block's scheduled calibration.
- C on any text screen (instructions, block start, reminders, break, pause, thank-you): calibration opens at once,
  then the same screen is shown again on the new frame positions.
- P (pause) now also works during the RSVP stream / response / face report (before, only during the ITI).
- The trial row logs the geometry the trial was actually run with, even if C is pressed afterwards.
- Practice Phase 1: after a failed attempt, R repeats only the load level(s) not yet passed (aware + unaware block of
  that level); a passed level keeps its accuracy.
- NOT tested on hardware / in MATLAB (no MATLAB available here). Run it yourself first with a short schedule.
