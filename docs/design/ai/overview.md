# ai

## Purpose

The four AI techniques the course asks for, applied to the game:

| Technique | Where | What for |
|---|---|---|
| Finite state machine (FSM) | `scenes/student/` | The student's mood during the visit |
| Behaviour tree | `systems/behavior_tree/`, `systems/student_brain.gd` | The student's reaction after the stamp |
| PCG (Gaussian + visual noise) | `systems/exam_generator.gd`, `scenes/documents/exam_noise.gd` | Each exam's grade, scribbles and coffee stain |
| Decision tree | `systems/day_evaluation.gd` | The coordinator's report at the end of the day |

## Mood FSM

```
Student (Control)
├── Body
│   └── Portrait (TextureRect)
├── MoodTag (PanelContainer)
│   └── MoodLabel
├── AnimationPlayer             one animation per state, built from code
└── StateMachine                StudentStateMachine
    ├── Calmado                 calm_state.gd
    ├── Nervioso                nervous_state.gd
    ├── Indignado               outraged_state.gd
    └── Euforico                euphoric_state.gd
```

The state nodes keep their Spanish names in code; in game they read CALM, NERVOUS, OUTRAGED and THRILLED. Each state is a `MoodState` node. The machine listens to the `Events` signals, turns them into events (`asked`, `corrected`, `ai_flagged`, `rule_cited`, `deal`, `verdict`, `bribe`) and lets the current state decide the transition. On entering, each state plays its animation and sets its label, and the student says a line from `moods.json` that fits their personality.

## Behaviour tree

Custom nodes (`BTNode`, `BTSelector`, `BTSequence`, `BTCondition`, `BTAction`) working on a blackboard (`Dictionary`). `StudentBrain` builds the tree once:

```
Selector "reaction"
├── Sequence "accepts the pass":    passed → accept
├── Sequence "fair complaint":      unfair fail, not calm-natured → coordinator
├── Sequence "bribe":               desperate, no deal, has not bribed today, nervous or outraged → bribe
├── Sequence "escalates":           aggressive, outraged → coordinator
├── Sequence "protest":             nervous or outraged → protest
└── accept
```

The blackboard holds the stamp, whether it was correct, the personality, the current mood, whether there was a deal and whether the student already bribed today. The result includes the path of nodes, which shows in the F1 overlay.

## Exam PCG

The `ExamGenerator` runs once per case when the data loads. It draws a target grade with `randfn(μ, σ)` from the case's profile, spreads correct answers across the multiple-choice questions that do not decide anything, and nudges the short answers without AI by a few tenths. It then validates the exam with RuleValidator and throws it away if anything that defines the case changed (rejection sampling, up to 60 tries). If it finds no valid exam, it keeps the original.

The seed comes from the case id plus `pcg_salt` in `day.json`, so the same case always generates the same exam. The visual noise (a coffee stain and one or two scribbles) uses the same seed and is only drawn where it does not hide any data.

## Day decision tree

```
Did they take any bribe?
├── yes: at least 12 correct? → "Sharp eye, questionable ethics" | "Disciplinary review"
└── no: at least 14 correct?
    ├── yes: did the coordinator ever overrule them? → "Mostly thorough" | "Exemplary work"
    └── no: at least 9 correct?
        ├── yes: did students leave without a review? → "Slow but fair" | "Adequate"
        └── no: "You need training on department rules"
```

## Code

`scenes/student/state_machine.gd`, `mood_state.gd`, `states/`; `systems/behavior_tree/`, `student_brain.gd`; `systems/exam_generator.gd`, `scenes/documents/exam_noise.gd`; `systems/day_evaluation.gd`. Tests: `tests/test_ai`.
