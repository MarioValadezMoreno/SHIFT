# conversacion — reglas

- CONV-R1 — Una conversación nueva ofrece las preguntas de nivel 1 del árbol, en su orden.
- CONV-R2 — Elegir una pregunta devuelve su respuesta y pasa a ofrecer sus hijas. La otra rama queda descartada para esa visita.
- CONV-R3 — Elegir una pregunta sin hijas termina la conversación: `options()` queda vacío y `finished()` es true.
- CONV-R4 — Elegir un índice que no se ofrece devuelve "" y no cambia nada.
- CONV-R5 — Tras sellar, los botones de pregunta se desactivan.
- CONV-R6 — Cada visita empieza con una conversación nueva, también al repetir la jornada.
- CONV-R7 — Lo que se elige no afecta al veredicto ni a RuleValidator.
