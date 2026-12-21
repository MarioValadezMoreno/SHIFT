# normativa — reglas

Términos: **nota escrita** = `total_written`, lo que puso el corrector; **nota real** = la que sale de corregir el examen contra el solucionario; **nota final** = la combinada con prácticas.

## Nota real del examen

- NORM-R1 — Cada pregunta del test vale 1 punto si la letra marcada coincide con el solucionario y 0 si no, sin importar lo que puntuó el corrector. Esto destapa los casos SUM y COR.
- NORM-R2 — Cada respuesta corta vale su `deserved`. Con `ia_anula` activa, una respuesta con `ai_generated: true` vale 0.
- NORM-R3 — La nota real se redondea a centésimas.

## Nota con prácticas

- NORM-R4 — Nota final = examen × `w_exam` + prácticas × `w_practice`, redondeada a centésimas.
- NORM-R5 — Si la nota real del examen es menor que `min_exam`, el alumno suspende aunque la nota final llegue a 5.
- NORM-R6 — Si el examen llega a `min_exam` pero la nota final es menor que `min`, suspende.

## Identidad

- NORM-R7 — Si la matrícula del examen no coincide con la de la ficha, suspende.

## Asistencia

- NORM-R8 — Con asistencia menor que `min`, suspende salvo que tenga un justificante válido.
- NORM-R9 — Un justificante es válido si está sellado, no lo firma el propio alumno y cubre todas las fechas de falta del seguimiento (de `from` a `to`, ambas incluidas).

## Veredicto

- NORM-R10 — APTO si no se incumple ninguna regla; NO APTO en cualquier otro caso.
- NORM-R11 — El resultado incluye un motivo legible por cada regla incumplida, y los ids de esas reglas en `failed_rules`.
- NORM-R12 — Una regla con id desconocido se ignora con un aviso.
