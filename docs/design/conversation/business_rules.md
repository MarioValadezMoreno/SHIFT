# conversation — rules

- CONV-R1 — A new conversation offers the tree's level 1 questions, in order.
- CONV-R2 — Choosing a question returns its answer and offers its children next. The other branch is dropped for that visit.
- CONV-R3 — Choosing a question with no children ends the conversation: `options()` is empty and `finished()` is true.
- CONV-R4 — Choosing an index that is not on offer returns "" and changes nothing.
- CONV-R5 — After stamping, the question buttons are disabled.
- CONV-R6 — Each visit starts a new conversation, also when replaying the shift.
- CONV-R7 — What the player chooses does not affect the verdict or RuleValidator.
