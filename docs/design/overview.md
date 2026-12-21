# SHIFT · My Shift as a Teacher — overview

## Purpose

A class project in the style of *Papers, Please*. The player is a teacher working an exam review shift from 9:00 to 14:00. Sixteen students come in one at a time. For each one, the player checks their papers against the department rules and stamps **PASS** or **FAIL**. At the end, the player sees the shift grade (correct verdicts out of 10), one of several endings and an epilogue.

The game lives in `my_shift_as_a_teacher/` (Godot 4.7, statically typed GDScript). The `shift/` folder at the root is the original skeleton and is not part of the game.

## Components

| Component | Code | Docs |
|---|---|---|
| cases | `data/`, `autoload/content_db.gd` | `docs/design/cases/` |
| rules | `systems/rule_validator.gd` | `docs/design/rules/` |
| office | `scenes/office/`, `scenes/documents/`, `scenes/student/student.gd` | `docs/design/office/` |
| conversation | `systems/conversation_tree.gd` | `docs/design/conversation/` |
| ai | `scenes/student/` (FSM), `systems/behavior_tree/`, `systems/student_brain.gd`, `systems/exam_generator.gd`, `systems/day_evaluation.gd` | `docs/design/ai/` |
| day | `autoload/game_state.gd`, `autoload/events.gd`, `scenes/title/`, `scenes/ending/` | `docs/design/day/` |

Code paths are relative to `my_shift_as_a_teacher/`. Each folder has an `overview.md` (what the component does and what it talks to) and a `business_rules.md` (specific rules, each with an id you can cite).

## How they fit together

1. On startup, **ContentDB** (autoload) loads the JSON files in `data/`, validates them and runs each case through the **ExamGenerator** (PCG), which sets the exam grade and the visual noise on the paper.
2. From the menu, **GameState** resets the metrics and opens the **office**. Its **DayManager** goes through the cases in the order set in `day.json` and runs the clock.
3. For each case, the office lays the papers on the desk, brings the student in (which starts their **mood FSM**) and opens their **conversation tree**.
4. The player inspects the papers, regrades questions, voids AI answers, points at rules, asks questions and, if there is an offer, takes a deal. Each action goes through **Events** and changes the student's mood.
5. On stamping, **GameState** compares the stamp with the **RuleValidator** verdict and applies the balance values. The student's **behaviour tree** picks a reaction: accept, protest, bribe or call the coordinator.
6. The shift ends when all 16 cases are done, at 14:00, or on game over (reputation or ratings below 20). The ending screen shows the grade, the ending, the coordinator's report (**decision tree**) and the epilogue.

ContentDB catches malformed cases (a missing key, an unknown student, or a case listed in `day.json` that does not exist) at load time, and the menu shows the error in red. `tests/test_rules` checks that each case's `expected` matches the rules.

## Constraints

- Godot 4.7, statically typed GDScript, GL Compatibility renderer.
- Renders at 640×360 and scales to fill the window or screen (fractional scaling, aspect ratio kept). The window opens at 1280×720 and F11 toggles full screen. Uses OFL pixel fonts.
- All content lives in `data/`: changing a case needs no code changes.
- No save games. The only thing that persists is the language (`user://language.cfg`).
- The data is written in Spanish, and the English translation lives in `autoload/english.po`. English is the default language and can be switched from the menu.
- Tests use no external framework: they are scenes in `tests/` that exit with code 0 when everything passes.
