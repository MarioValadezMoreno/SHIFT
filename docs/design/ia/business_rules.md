# ia — reglas

## FSM de ánimo

- IA-R1 — Un alumno empieza en Nervioso si su caso tiene alguna casuística de `day.json > nervous_casuisticas` (SUP, TRA, PER); si no, en Calmado.
- IA-R2 — La personalidad de cada alumno sale de `day.json > personalities`: tranquilo, desesperado o agresivo. Por defecto, tranquilo.
- IA-R3 — Calmado: una recorrección en contra lo pone Nervioso; anularle una respuesta que no es de IA lo indigna; anular una que sí lo es, o señalarle una regla que incumple, lo pone Nervioso (Indignado si es agresivo); un trato lo pone Eufórico.
- IA-R4 — Nervioso: una recorrección a favor lo calma y una en contra lo indigna; cualquier anulación por IA lo indigna; una regla que le afecta lo indigna y una que no, lo calma; un trato o un soborno aceptado lo ponen Eufórico; un soborno rechazado lo indigna.
- IA-R5 — Indignado: solo lo calman una recorrección a favor o un trato; un aprobado o un soborno aceptado lo ponen Eufórico.
- IA-R6 — Eufórico: una recorrección en contra, una anulación por IA real o una regla que le afecta lo ponen Nervioso; una anulación injusta lo indigna.
- IA-R7 — Tras el sello, desde Calmado, Nervioso o Eufórico: aprobado lleva a Eufórico; suspenso, a Indignado si es agresivo, a Nervioso si es desesperado y a Calmado si es tranquilo.
- IA-R8 — Cada cambio de estado reproduce su animación, cambia la etiqueta y, salvo los causados por veredicto, trato o soborno, el alumno dice una frase de `mood_lines`.

## Árbol de comportamiento

- IA-R9 — Un aprobado siempre se acepta.
- IA-R10 — Un suspenso que no se ajusta a la normativa lleva al coordinador, salvo que el alumno sea tranquilo.
- IA-R11 — Un alumno desesperado, sin trato, que no ha sobornado hoy y que está nervioso o indignado intenta sobornar.
- IA-R12 — Un alumno agresivo e indignado llama al coordinador.
- IA-R13 — Un alumno nervioso o indignado que no cumple lo anterior protesta. En cualquier otro caso, acepta.

## PCG del examen

- IA-R14 — No se tocan el veredicto, las respuestas cortas con IA, las preguntas mal corregidas (COR), la ficha ni el seguimiento.
- IA-R15 — Perfil de la nota objetivo: APTO con PRA, N(4,5; 0,3) en [4; 4,9]; APTO sin PRA, N(5,5; 0,8) en [5; 9]; suspenso por nota con PRA, N(3,5; 0,3) en [2,5; 3,9]; suspenso por nota sin PRA, N(4; 0,6) en [2; 4,9]; suspenso por otra regla, N(6; 1) en [5; 9].
- IA-R16 — Un examen generado solo se acepta si mantiene el veredicto, las mismas reglas incumplidas y la misma trampa entre nota escrita y nota real.
- IA-R17 — En un caso SUM, el error de suma del corrector se mantiene con la misma diferencia que en el original.
- IA-R18 — Un caso con `"pcg": false` conserva su examen tal cual; solo recibe el ruido visual.
- IA-R19 — El mismo caso con la misma `pcg_salt` genera siempre el mismo examen.
- IA-R20 — El ruido nunca cae en la cabecera, el nombre, la matrícula, el número de pregunta, la letra marcada ni los puntos.

## Árbol de decisión

- IA-R21 — El informe se calcula con aciertos, alumnos de la jornada, sobornos aceptados, veces que el coordinador quitó la razón y alumnos sin atender, según el árbol de `ia/overview.md`.
