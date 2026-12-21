# SHIFT · My Shift as a Teacher

An exam review game in Godot 4.7 (statically typed GDScript). You are a teacher working an exam review shift from 9:00 to 14:00. Sixteen students come in, you check their papers against the rules, and you stamp PASS or FAIL.

## How to play

- Drag the papers around the desk.
- Click a multiple-choice question to regrade it, or a short answer to void it as AI. The calculator picks up those corrections.
- The two question buttons ("About…") walk through the student's conversation tree: after the first answer, two new questions appear; after the second, the tree ends (two questions per student). It is flavour: it does not change the verdict. **TAKE DEAL** only appears if the student offers one.
- Click a rule in the rulebook to point it out to the student.
- Stamp with **PASS [1]** or **FAIL [2]** and move to the next student with **Enter**. F1 shows the expected verdict (debug builds only), F11 toggles full screen and Esc goes back to the menu.

## Structure

```
autoload/   Events, ContentDB, GameState
systems/    RuleValidator (the rules), ExamGenerator (PCG), StudentBrain and behavior_tree/,
            ConversationTree (question tree),
            DayEvaluation (decision tree) and UiKit (palette, fonts and theme)
scenes/     title/, office/ (office and DayManager), student/ (student and their FSM), documents/, ending/
data/       exam.json, day.json, balance.json, students.json, moods.json and cases/ (16 cases)
tests/      test_rules (16 verdicts), test_playthrough (full game) and test_ai (AI and PCG)
```

All content lives in `data/`. Changing a case needs no code changes. Each case declares its verdict in `expected`, and the test checks that it matches the one `RuleValidator` computes. Questions go in `dialogue.tree`: two nodes `{"q": label, "a": answer, "next": [two nodes]}`. The text is written in Spanish, and its English translation is in `autoload/english.po`.

The full design is in [`docs/design/`](../docs/design/overview.md).

## The game's AI

- **Mood FSM** (`scenes/student/`): a `StateMachine` with one node per state (Calmado, Nervioso, Indignado, Euforico; in game: Calm, Nervous, Outraged, Thrilled). Each state has its animation and lines (`data/moods.json`). Transitions arrive as `Events` signals: asking, regrading, voiding as AI, pointing at a rule, taking a deal, the verdict and the bribe. SUP, TRA and PER cases start Nervous.
- **Behaviour tree** (`systems/behavior_tree/`, `StudentBrain`): after the stamp it chooses between accepting, protesting, bribing or calling the coordinator, based on the verdict, the mood and the personality (`personalities` in `day.json`).
- **PCG** (`ExamGenerator`): generates each exam's grade with `randfn()` based on the correct verdict, seeded by the case id (`pcg_salt` in `day.json` changes them all), and draws scribbles and coffee away from the data that decides the case. It throws away any exam that changes the verdict or the broken rules. Cases with `"pcg": false` are not generated.
- **Day evaluation** (`DayEvaluation`): a decision tree over the end-of-day stats.

## Tests

From this folder:

```bash
godot --headless --path . res://tests/test_rules.tscn
godot --headless --path . res://tests/test_playthrough.tscn
godot --headless --path . res://tests/test_ai.tscn
```

All three exit with code 0 when everything passes. If you drop `--headless` and add `-- --capture=/path`, `test_playthrough` saves screenshots of the game.
