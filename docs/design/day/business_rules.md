# day — rules

Numbers in brackets are the current values in `balance.json` and `day.json`.

## Clock and order

- DAY-R1 — The shift runs from `start` to `end` (9:00 to 14:00) in `duration_sec` real seconds (1200, about 20 minutes).
- DAY-R2 — Cases come in the order of `day.json > cases`.
- DAY-R3 — Demo mode starts at `demo_start_index` (student 7), with the clock and the remaining time scaled to match.

## Stamp

- DAY-R4 — Correct stamp: +3 reputation. Wrong stamp: +1 warning; from the third warning on (`free_warnings` = 2), each one costs 8 reputation.
- DAY-R5 — Passing adds 4 ratings and failing takes away 3. Having asked a question adds 1 more.
- DAY-R6 — The case's story effects apply next (see cases).
- DAY-R7 — Each stamp is stored in `results` with the player's stamp, the expected one, whether it was right, the reasons and the final grade.

## Bribe and coordinator

- DAY-R8 — Taking a bribe costs 10 reputation and adds 3 ratings, and the student is marked as having bribed. Each student bribes at most once per shift.
- DAY-R9 — If the student calls the coordinator and the stamp was right, +2 reputation. If not, +1 warning and −5 reputation.

## End of the shift

- DAY-R10 — Game over is checked before each student: reputation or ratings below 20 end the game.
- DAY-R11 — At 14:00, the current student and everyone waiting leave without a review.
- DAY-R12 — When the shift closes, each student left unseen costs 5 ratings, and each deal taken costs 20 reputation (audit).
- DAY-R13 — Shift grade = 10 × correct verdicts / students in the shift, rounded to tenths. In demo mode, only students from number 7 on count.
- DAY-R14 — The ending is picked in this order: game over on reputation, game over on ratings, both ≥ 50, reputation ≥ ratings, and otherwise ratings.
- DAY-R15 — The epilogue adds one line for each active story flag.

## Window

- DAY-R17 — F11 toggles full screen from any screen. The 640×360 image scales to fill the window while keeping its aspect ratio.

## Language

- DAY-R16 — English is the default language. The menu button switches between English and Spanish, reloads the data and saves the choice in `user://language.cfg`.
