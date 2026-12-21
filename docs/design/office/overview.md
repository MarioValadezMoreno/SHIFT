# office

## Purpose

The gameplay screen. It shows the HUD, the booth with the student, the desk with the papers and the stamps. It runs each visit: it lays out the documents, opens the conversation, collects the player's actions, records the stamp and shows the reaction.

## Scene

```
Office (Control)                 office.gd
├── Hud (ColorRect)
│   ├── ClockLabel               shift clock
│   ├── CounterLabel             STUDENT n/16
│   └── MetricsLabel             reputation, ratings, warnings
├── Booth (ColorRect)
│   ├── Window (ColorRect)
│   │   └── Student              student.tscn (portrait, mood and FSM)
│   ├── NameLabel
│   ├── Speech (PanelContainer)
│   │   └── SpeechLabel          student's speech bubble
│   ├── AskButton / AskButton2   the two questions from the tree
│   ├── DealButton               TAKE DEAL
│   ├── BribePanel (HBoxContainer)
│   │   ├── BribeAccept
│   │   └── BribeReject
│   └── QueueLabel               WAITING: n
├── Desk (Control)               documents are added here from code
│   └── DeskTop (ColorRect)
├── StampPanel (HBoxContainer)
│   ├── ApproveStamp             PASS [1]
│   ├── FailStamp                FAIL [2]
│   └── NextButton               next [Enter]
├── CoordinatorNote (PanelContainer)
│   └── CoordinatorLabel
├── DebugLabel                   F1 overlay
├── DayTimer (Timer)
└── DayManager (Node)            day_manager.gd
```

## Documents

They all extend `Document` (`scenes/documents/document.gd`): you drag them with the mouse, they come to the top when picked up, and they cannot leave the desk. They are built from code.

| Document | Always on the desk | What it shows | Interaction |
|---|---|---|---|
| Rulebook (`RulebookDoc`) | yes | The active rules | Click a rule: point it out to the student |
| Answer key (`AnswerKeyDoc`) | yes | The correct letter for each multiple-choice question | — |
| Calculator (`CalculatorDoc`) | yes | Total with your corrections and final grade with practicals | Updates by itself |
| Student record (`FileDoc`) | per case | Photo, name and student ID | — |
| Tracking sheet (`TrackingDoc`) | per case | Practicals grade, attendance and absences | — |
| Excuse (`ExcuseDoc`) | if the case has one | Reason, dates, signature and stamp | — |
| Exam (`ExamDoc`) | per case | Multiple choice, short answers, written grade, scribbles and coffee | Click a multiple-choice question: regrade it; click a short answer: void it as AI |

## Interactions

- **day**: `DayManager` hands over each case (`case_ready`) and signals the end (`day_over`); `GameState` records the stamp, the bribe and the call to the coordinator.
- **conversation**: one `ConversationTree` per visit labels the question buttons.
- **ai**: the `Student` starts its FSM on entering and picks its reaction with `StudentBrain` on stamping.
- **Events**: the office and the documents emit the player's actions; the FSM listens to them.

## Code

`scenes/office/office.gd`, `office.tscn`, `day_manager.gd`; `scenes/documents/`; `scenes/student/student.gd`, `student.tscn`.
