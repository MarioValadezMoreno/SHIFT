# cases — rules

## Loading and validation (ContentDB)

- CASES-R1 — A case must have the keys `id`, `student`, `casuisticas`, `documents`, `dialogue` and `expected`, and `documents` must have `file`, `exam` and `tracking`. If any is missing, the case is not loaded and an error is logged.
- CASES-R2 — `student` must exist in `students.json`.
- CASES-R3 — Every id in `day.json > cases` must match a loaded case.
- CASES-R4 — If there are data errors, the main menu shows the first one in red.
- CASES-R5 — Text is translated on load, before the ExamGenerator fills in grades. Keys and the value of `expected` are not translated.
- CASES-R6 — Switching language reloads all the data.

## Consistency of each case

- CASES-R7 — `expected` matches the verdict RuleValidator computes for the case as written in the JSON, and also after it goes through the ExamGenerator. `tests/test_rules` checks this.
- CASES-R8 — A case has at most 3 types.
- CASES-R9 — In a SUM case, `total_written` does not match the sum of the `awarded` values.
- CASES-R10 — In a COR case, some multiple-choice question has an `awarded` value that differs from what the answer key gives.
- CASES-R11 — In an IA case, some short answer has `ai_generated: true` and its text shows obvious signs of AI.
- CASES-R12 — In an ID case, the exam's `student_id` differs from the one on the student record.
- CASES-R13 — A case with a non-empty `offer` shows the TAKE DEAL button.
- CASES-R14 — A case whose dialogue quotes exact exam numbers (hundredths, tenths) sets `"pcg": false` so the generator does not change them. Today these are `02_alex` and `15_gael_doble`.

## Story effects

- CASES-R15 — `effects.approved` or `effects.failed` applies depending on the stamp; `effects.deal` applies if the deal was taken.
- CASES-R16 — An effect adds `surveys` and `reputation` and sets its `flags`. With `"if": "majority_failed"` it only applies if the player has failed more than half of the students seen so far.
- CASES-R17 — The flags `alex_regalado`, `alex_suspendido`, `bruno_trato`, `hugo_queja`, `teo_aprobado` and `teo_suspendido` add lines to the epilogue.
