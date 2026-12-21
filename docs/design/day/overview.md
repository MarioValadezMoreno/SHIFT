# day

## Purpose

The cycle of a game and its state: menu, shift, metrics, game over, endings and epilogue. It lives in two autoloads (`GameState` and `Events`) and in the title and ending screens. The clock and the case order are handled by `DayManager`, inside the office.

## Flow

```
TitleScreen ──New shift / Demo──▶ Office ──end──▶ Ending
     ▲                              │               │
     └─────────── Esc ──────────────┘   Menu / Retry
```

- **TitleScreen** (`scenes/title/`): new shift, demo mode (starts at student 7, mid-morning), language switch and quit.
- **Office**: the shift itself, see office.
- **Ending** (`scenes/ending/`): shift grade, summary, ending, coordinator's report, epilogue and a student-by-student review.

## Autoloads

| Autoload | Role |
|---|---|
| `Events` | Global signals: `case_started`, `verdict_given`, `metrics_changed`, `clock_changed`, `day_ended` and the player actions the FSM listens to. |
| `ContentDB` | Content (see cases). |
| `GameState` | Reputation, ratings, warnings, deals, bribes, coordinator calls, flags, per-student results and scene changes. |

## Metrics

Reputation (what the department thinks) and ratings (what the students think; `surveys` in code) start at 60 and range from 0 to 100. Warnings count the stamps that do not follow the rules. The values live in `balance.json`.

## Endings

| Ending | Condition |
|---|---|
| Under investigation | Game over: reputation below 20 |
| Course reassigned | Game over: ratings below 20 |
| Sound judgment | Reputation and ratings ≥ 50 |
| Tenure, empty office | Reputation ≥ ratings |
| The easy grader | Ratings > reputation |

## Code

`autoload/game_state.gd`, `autoload/events.gd`, `scenes/office/day_manager.gd`, `scenes/title/`, `scenes/ending/`. Tests: `tests/test_playthrough`.
