# casos — reglas

## Carga y validación (ContentDB)

- CASOS-R1 — Un caso debe tener las claves `id`, `student`, `casuisticas`, `documents`, `dialogue` y `expected`, y `documents` debe tener `file`, `exam` y `tracking`. Si falta alguna, el caso no se carga y se registra un error.
- CASOS-R2 — `student` debe existir en `students.json`.
- CASOS-R3 — Cada id de `day.json > cases` debe corresponder a un caso cargado.
- CASOS-R4 — Si hay errores de datos, el menú principal muestra el primero en rojo.
- CASOS-R5 — Los textos se traducen al cargar, antes de que el ExamGenerator sustituya notas. No se traducen las claves ni el valor de `expected`.
- CASOS-R6 — Al cambiar de idioma se recargan todos los datos.

## Coherencia de cada caso

- CASOS-R7 — `expected` coincide con el veredicto que calcula RuleValidator para el caso tal como está en el JSON y también tras pasar por el ExamGenerator. Lo comprueba `tests/test_rules`.
- CASOS-R8 — Un caso tiene como mucho 3 casuísticas.
- CASOS-R9 — En un caso SUM, `total_written` no coincide con la suma de los `awarded`.
- CASOS-R10 — En un caso COR, alguna pregunta del test tiene `awarded` distinto de lo que da el solucionario.
- CASOS-R11 — En un caso IA, alguna respuesta corta tiene `ai_generated: true` y el texto muestra pistas de IA a simple vista.
- CASOS-R12 — En un caso ID, el `student_id` del examen es distinto del de la ficha.
- CASOS-R13 — Un caso con `offer` no vacío muestra el botón ACEPTAR TRATO.
- CASOS-R14 — Un caso cuyo diálogo cita números concretos del examen (centésimas, décimas) lleva `"pcg": false` para que el generador no los cambie. Hoy son `02_alex` y `15_gael_doble`.

## Efectos narrativos

- CASOS-R15 — `effects.approved` o `effects.failed` se aplica según el sello; `effects.deal`, si se aceptó el trato.
- CASOS-R16 — Un efecto suma `surveys` y `reputation` y activa sus `flags`. Con `"if": "majority_failed"` solo se aplica si el jugador ha suspendido a más de la mitad de los alumnos atendidos hasta ese momento.
- CASOS-R17 — Los flags `alex_regalado`, `alex_suspendido`, `bruno_trato`, `hugo_queja`, `teo_aprobado` y `teo_suspendido` añaden líneas al epílogo.
