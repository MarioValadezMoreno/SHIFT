# office — rules

## Each visit

- OFFICE-R1 — When a case arrives, the desk removes the previous student's papers and lays out the student record, the tracking sheet, the excuse (if any) and the exam. The rulebook, answer key and calculator stay.
- OFFICE-R2 — The speech bubble shows the case's entry lines with a typewriter effect.
- OFFICE-R3 — The HUD shows the student number, how many are waiting at the door, the clock and the metrics.
- OFFICE-R4 — TAKE DEAL only shows if the case has an `offer`. Pressing it changes the button to DEAL TAKEN, and it cannot be undone.

## Exam and calculator

- OFFICE-R5 — Clicking a multiple-choice question toggles its score between 1 and 0 and emits `exam_corrected` (favourable if it goes up).
- OFFICE-R6 — Clicking a short answer voids it as AI (worth 0) or restores it, and emits `ai_flagged` saying whether it really was AI.
- OFFICE-R7 — The calculator adds up the exam with the player's corrections and computes the final grade with practicals, using the `nota_con_practicas` parameters.

## Rulebook

- OFFICE-R8 — Clicking a rule emits `rule_cited` with its id. It applies to the student if that rule is among the ones they break.

## Questions

- OFFICE-R9 — The two buttons show, in capitals, the questions the tree offers. When the tree runs out, one disabled button reads NO MORE QUESTIONS.
- OFFICE-R10 — Asking emits `student_asked` and marks the visit as "asked", which gives +1 ratings on stamping.

## Stamp

- OFFICE-R11 — PASS (button or key 1) and FAIL (button or key 2) only work once per visit. Stamping disables the stamps, the questions and the deal.
- OFFICE-R12 — A PASS or FAIL mark appears on the exam with a short animation.
- OFFICE-R13 — The speech bubble shows the case's line (`approved` or `failed`) and, if the behaviour tree decides so, a protest, bribe or coordinator line.
- OFFICE-R14 — If the student tries to bribe, ACCEPT and DECLINE appear. Moving on without answering counts as declining.
- OFFICE-R15 — If the student calls the coordinator, the coordinator's notice appears in green (backs you) or red (a warning goes on your record).
- OFFICE-R16 — After stamping, the next button or Enter sends the student out and calls the next case.

## Keyboard and debugging

- OFFICE-R17 — Esc goes back to the menu.
- OFFICE-R18 — F1 shows or hides the debug overlay (case, expected verdict, types, reasons, personality, mood, PCG grade and the behaviour tree path). It only works in debug builds.
