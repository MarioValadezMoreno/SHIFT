# rules — business rules

Terms: **written grade** = `total_written`, what the grader wrote; **real grade** = the result of grading the exam against the answer key; **final grade** = the grade combined with practicals.

## Real exam grade

- RULES-R1 — Each multiple-choice question is worth 1 point if the marked letter matches the answer key and 0 otherwise, whatever the grader awarded. This exposes SUM and COR cases.
- RULES-R2 — Each short answer is worth its `deserved` value. With `ia_anula` active, an answer with `ai_generated: true` is worth 0.
- RULES-R3 — The real grade is rounded to hundredths.

## Grade with practicals

- RULES-R4 — Final grade = exam × `w_exam` + practicals × `w_practice`, rounded to hundredths.
- RULES-R5 — If the real exam grade is below `min_exam`, the student fails even if the final grade reaches 5.
- RULES-R6 — If the exam reaches `min_exam` but the final grade is below `min`, the student fails.

## Identity

- RULES-R7 — If the student ID on the exam does not match the one on the record, the student fails.

## Attendance

- RULES-R8 — With attendance below `min`, the student fails unless they have a valid excuse.
- RULES-R9 — An excuse is valid if it is stamped, is not signed by the student themselves, and covers every absence date in the tracking sheet (from `from` to `to`, both inclusive).

## Verdict

- RULES-R10 — PASS if no rule is broken; FAIL otherwise.
- RULES-R11 — The result includes a readable reason for each broken rule, and the ids of those rules in `failed_rules`.
- RULES-R12 — A rule with an unknown id is ignored with a warning.
