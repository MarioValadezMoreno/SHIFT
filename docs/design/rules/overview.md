# rules

## Purpose

The single source of truth for the verdict. `RuleValidator.evaluate(case, rules, key)` computes the real exam grade, the final grade and whether the student gets PASS or FAIL, along with the reasons and the rules broken. It is used by the game when stamping, by the debug overlay (F1), by the ExamGenerator to validate each generated exam, and by the tests.

## Active rules

All come from `day.json > rules` and are active from the first student.

| Id | What it checks | Parameters |
|---|---|---|
| `nota_con_practicas` | Final grade = 0.7 × exam + 0.3 × practicals, only if the exam reaches the minimum | `min` 5, `min_exam` 4, `w_exam` 0.7, `w_practice` 0.3 |
| `ia_anula` | Short answers written with AI score 0. It does not fail anyone by itself: it lowers the real grade | — |
| `identidad` | The student ID on the exam matches the one on the student record | — |
| `asistencia_minima` | Minimum attendance, unless a valid excuse covers every absence | `min` 80 |

## Interactions

- **cases** provides the documents and the rules.
- **day** (`GameState.register_verdict`) compares the player's stamp with the verdict.
- **ai** (ExamGenerator) calls the validator to accept or reject each generated exam.
- **office**: the rulebook on the desk shows the same rules, and the calculator uses the same grading parameters.

## Code

`systems/rule_validator.gd` (`class_name RuleValidator`, static methods).
