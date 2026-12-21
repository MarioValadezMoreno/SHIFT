# conversation

## Purpose

The questions the teacher can ask the student on each visit. It is flavour: what you ask gives context and hints, but it does not change the verdict. Asking does have effects: it gives +1 ratings on stamping and can change the student's mood.

## Tree shape

`dialogue.tree` in the case JSON: a list of nodes `{"q": button label, "a": student's answer, "next": [child nodes]}`.

```
tree
├── q1 → a1
│   ├── q1.1 → a1.1
│   └── q1.2 → a1.2
└── q2 → a2
    ├── q2.1 → a2.1
    └── q2.2 → a2.2
```

Every current case has 2 levels and 2 questions per level: the player can ask at most 2 questions per student.

## Interactions

- **office** creates a new `ConversationTree` on each visit, asks for `options()` to label the two buttons and calls `choose(i)` when one is pressed.
- **cases** defines the tree. Labels start with "Sobre…" ("About…" in English) and must fit on one line of the button.

## Code

`systems/conversation_tree.gd` (`class_name ConversationTree`).
