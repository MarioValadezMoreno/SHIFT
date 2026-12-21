# jornada — reglas

Los números entre paréntesis son los valores actuales de `balance.json` y `day.json`.

## Reloj y orden

- JORN-R1 — La jornada va de `start` a `end` (9:00 a 14:00) en `duration_sec` segundos reales (1200, unos 20 minutos).
- JORN-R2 — Los casos salen en el orden de `day.json > cases`.
- JORN-R3 — En modo demo se empieza en `demo_start_index` (el alumno 7), con el reloj y el tiempo restante proporcionales.

## Sello

- JORN-R4 — Sello correcto: +3 de reputación. Sello incorrecto: +1 aviso; a partir del tercer aviso (`free_warnings` = 2), cada uno resta 8 de reputación.
- JORN-R5 — Aprobar suma 4 en encuestas y suspender resta 3. Haber preguntado suma 1 más.
- JORN-R6 — Después se aplican los efectos narrativos del caso (ver casos).
- JORN-R7 — Cada sello queda en `results` con el sello del jugador, el esperado, si acertó, los motivos y la nota final.

## Soborno y coordinador

- JORN-R8 — Aceptar un soborno resta 10 de reputación y suma 3 en encuestas, y se apunta al alumno como sobornado. Cada alumno soborna como mucho una vez por jornada.
- JORN-R9 — Si el alumno llama al coordinador y el sello era correcto, +2 de reputación. Si no, +1 aviso y −5 de reputación.

## Fin de la jornada

- JORN-R10 — Antes de cada alumno se comprueba el *game over*: reputación o encuestas por debajo de 20 terminan la partida.
- JORN-R11 — A las 14:00, el alumno actual y los que esperan se van sin revisar.
- JORN-R12 — Al cerrar la jornada, cada alumno sin atender resta 5 en encuestas, y cada trato aceptado resta 20 de reputación (auditoría).
- JORN-R13 — Nota de la jornada = 10 × aciertos / alumnos de la jornada, redondeada a décimas. En modo demo solo cuentan los alumnos desde el 7.
- JORN-R14 — El final se elige en este orden: *game over* por reputación, *game over* por encuestas, ambas ≥ 50, reputación ≥ encuestas, y si no, encuestas.
- JORN-R15 — El epílogo añade una línea por cada flag narrativo activo.

## Idioma

- JORN-R16 — El idioma por defecto es el inglés. El botón del menú alterna entre inglés y español, recarga los datos y guarda la elección en `user://language.cfg`.
