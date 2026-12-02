# CFS_emo - changes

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
