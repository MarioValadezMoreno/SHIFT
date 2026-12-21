# ai — rules

## Mood FSM

- AI-R1 — A student starts Nervous if their case has any type listed in `day.json > nervous_casuisticas` (SUP, TRA, PER); otherwise they start Calm.
- AI-R2 — Each student's personality comes from `day.json > personalities`: `tranquilo` (calm-natured), `desesperado` (desperate) or `agresivo` (aggressive). The default is `tranquilo`.
- AI-R3 — Calm: a regrade against them makes them Nervous; voiding an answer that is not AI makes them Outraged; voiding one that is AI, or pointing at a rule they break, makes them Nervous (Outraged if aggressive); a deal makes them Thrilled.
- AI-R4 — Nervous: a regrade in their favour calms them and one against them makes them Outraged; any AI void makes them Outraged; a rule that applies to them makes them Outraged and one that does not calms them; a deal or an accepted bribe makes them Thrilled; a declined bribe makes them Outraged.
- AI-R5 — Outraged: only a regrade in their favour or a deal calms them; a pass or an accepted bribe makes them Thrilled.
- AI-R6 — Thrilled: a regrade against them, a real AI void or a rule that applies to them makes them Nervous; an unfair void makes them Outraged.
- AI-R7 — After the stamp, from Calm, Nervous or Thrilled: a pass leads to Thrilled; a fail leads to Outraged if aggressive, Nervous if desperate and Calm if calm-natured.
- AI-R8 — Every state change plays its animation and changes the label. Unless the change came from a verdict, a deal or a bribe, the student also says a line from `mood_lines`.

## Behaviour tree

- AI-R9 — A pass is always accepted.
- AI-R10 — A fail that does not follow the rules leads to the coordinator, unless the student is calm-natured.
- AI-R11 — A desperate student with no deal, who has not bribed today and is nervous or outraged, tries to bribe.
- AI-R12 — An aggressive, outraged student calls the coordinator.
- AI-R13 — A nervous or outraged student who matches none of the above protests. Anyone else accepts.

## Exam PCG

- AI-R14 — The generator does not touch the verdict, the AI short answers, the wrongly graded questions (COR), the student record or the tracking sheet.
- AI-R15 — Target grade profile: PASS with PRA, N(4.5; 0.3) in [4; 4.9]; PASS without PRA, N(5.5; 0.8) in [5; 9]; fail on grade with PRA, N(3.5; 0.3) in [2.5; 3.9]; fail on grade without PRA, N(4; 0.6) in [2; 4.9]; fail on another rule, N(6; 1) in [5; 9].
- AI-R16 — A generated exam is only accepted if it keeps the verdict, the same broken rules and the same trap between the written grade and the real grade.
- AI-R17 — In a SUM case, the grader's adding mistake is kept with the same difference as in the original.
- AI-R18 — A case with `"pcg": false` keeps its exam as is; it only gets the visual noise.
- AI-R19 — The same case with the same `pcg_salt` always generates the same exam.
- AI-R20 — The noise never lands on the header, the name, the student ID, the question number, the marked letter or the points.

## Decision tree

- AI-R21 — The report uses correct verdicts, students in the shift, bribes taken, times the coordinator overruled the player and students left unseen, following the tree in `ai/overview.md`.
