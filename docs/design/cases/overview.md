# cases

## Purpose

The content of the shift: the 16 cases, the 15 students, the exam with its answer key, the active rules and the balance values. Everything is JSON inside `my_shift_as_a_teacher/data/`. Each case declares its correct verdict in `expected`, and that verdict must follow from the papers and the rules.

## Files

| File | Contents |
|---|---|
| `exam.json` | Title, 6 multiple-choice questions (1 point each), 2 short-answer questions (2 points each) and the answer key `key`. One exam for everyone. |
| `day.json` | Schedule (`start`, `end`, `duration_sec`), case order, active rules and their parameters, each student's personality, the case types that start Nervous, `demo_start_index` and `pcg_salt`. |
| `balance.json` | Reputation and ratings points for each action, the game over threshold and the good ending threshold. |
| `students.json` | Per student: name, portrait index in `assets/alumnos.jpg` and whether they have a story (`story`). |
| `moods.json` | Lines for each mood (`mood_lines`) and each reaction (`behavior_lines`), by personality. |
| `cases/NN_*.json` | One case per file. They load in alphabetical order, but `day.json` sets the play order. |

## Case schema

```
id, student, casuisticas, expected ("APTO" | "NO_APTO")
pcg            optional, defaults to true. false: the ExamGenerator leaves the exam alone
offer          deal text; empty if there is no deal
documents
  file         student record: name, student_id
  exam         name, student_id, test[{q, marked, awarded}], short[{q, answer, awarded, deserved, ai_generated}], total_written
  tracking     practice_grade, attendance, absences[ISO dates]
  excuse       optional: reason, from, to, issuer, signed_by, stamped
dialogue
  enter        lines on entering
  tree         question tree (see conversation)
  approved     lines if they pass
  failed       lines if they fail
effects        optional: approved / failed / deal → {surveys, reputation, flags, if}
```

`APTO` and `NO_APTO` are the internal ids for PASS and FAIL. In dialogue lines, `{nota_escrita}` is replaced with the total the grader wrote, after generation.

## Case types (`casuisticas`)

Paper checks (what the player has to find): **SUM** (wrong total), **COR** (a multiple-choice question graded wrong), **IA** (a short answer written with AI), **ID** (the exam has another student's ID), **PRA** (passes or fails depending on the grade with practicals), **ASI** (attendance below the minimum, with or without a valid excuse).

Pressure (what pushes the player to get it wrong): **SUP** (begging), **TRA** (offers a deal), **PER** (personal situation). These cases start Nervous.

## The 16 cases

| # | Case | Student | Types | Verdict |
|---|---|---|---|---|
| 1 | 01_noa_suma | Noa | SUM | PASS |
| 2 | 02_alex | Álex | SUP | FAIL |
| 3 | 03_elias_test | Elías | COR | PASS |
| 4 | 04_vera_ia | Vera | IA | FAIL |
| 5 | 05_leo_id | Leo | ID | FAIL |
| 6 | 06_mara_limpio | Mara | — | PASS |
| 7 | 07_bruno_trato | Bruno | IA, TRA | FAIL |
| 8 | 08_ines_practicas | Inés | PRA | PASS |
| 9 | 09_dario_asistencia | Darío | ASI | FAIL |
| 10 | 10_hugo_delegado | Hugo | PRA, SUP | FAIL |
| 11 | 11_jan_test | Jan | COR, PRA | PASS |
| 12 | 12_sam_noche | Sam | IA, PRA, PER | FAIL |
| 13 | 13_teo_justificante | Teo | ASI, PER | FAIL |
| 14 | 14_bruno_vuelve | Bruno | ASI, TRA, PRA | FAIL |
| 15 | 15_gael_doble | Gael | SUM, COR, PRA | PASS |
| 16 | 16_dalia_gemela | Dalia | ID, SUP | FAIL |

The order sets the difficulty curve: the first cases have a single type and the last ones combine up to three.

## Code

`autoload/content_db.gd` loads, translates and validates the content. It provides `day_cases()` (cases in shift order), `rules()` and `student(id)`. It keeps each case twice: `raw_cases` exactly as in the JSON, and `cases` with the exam already generated.
