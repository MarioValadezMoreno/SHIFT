# despacho — reglas

## Cada visita

- DESP-R1 — Al llegar un caso, la mesa quita los papeles del alumno anterior y coloca ficha, seguimiento, justificante (si lo hay) y examen. Normativa, solucionario y calculadora se quedan.
- DESP-R2 — El bocadillo muestra las frases de entrada del caso con efecto de máquina de escribir.
- DESP-R3 — El HUD muestra el número de alumno, cuántos esperan en la puerta, el reloj y las métricas.
- DESP-R4 — ACEPTAR TRATO solo se ve si el caso tiene `offer`. Al pulsarlo se marca TRATO ACEPTADO y no se puede deshacer.

## Examen y calculadora

- DESP-R5 — Clic en una pregunta del test: alterna su puntuación entre 1 y 0 y emite `exam_corrected` (favorable si sube).
- DESP-R6 — Clic en una respuesta corta: la anula por IA (vale 0) o la restaura, y emite `ai_flagged` indicando si de verdad era de IA.
- DESP-R7 — La calculadora suma el examen con las correcciones del jugador y calcula la nota final con las prácticas y los parámetros de `nota_con_practicas`.

## Normativa

- DESP-R8 — Clic en una regla emite `rule_cited` con su id. Al alumno le afecta si esa regla está entre las que incumple.

## Preguntas

- DESP-R9 — Los dos botones muestran, en mayúsculas, las preguntas que ofrece el árbol. Al terminar el árbol queda un botón desactivado con SIN MÁS PREGUNTAS.
- DESP-R10 — Preguntar emite `student_asked` y marca la visita como "preguntada", lo que da +1 en encuestas al sellar.

## Sello

- DESP-R11 — APTO (botón o tecla 1) y NO APTO (botón o tecla 2) solo funcionan una vez por visita. Al sellar se desactivan sellos, preguntas y trato.
- DESP-R12 — Sobre el examen aparece la marca APTO o NO APTO con una pequeña animación.
- DESP-R13 — El bocadillo muestra la frase del caso (`approved` o `failed`) y, si el árbol de comportamiento lo decide, una frase de protesta, soborno o llamada al coordinador.
- DESP-R14 — Si el alumno intenta sobornar, aparecen ACEPTAR y RECHAZAR. Pasar al siguiente sin contestar cuenta como rechazo.
- DESP-R15 — Si el alumno llama al coordinador, aparece su aviso en verde (te respalda) o en rojo (consta un aviso).
- DESP-R16 — Tras sellar, el botón siguiente o Enter hacen salir al alumno y llaman al siguiente caso.

## Teclado y depuración

- DESP-R17 — Esc vuelve al menú.
- DESP-R18 — F1 muestra u oculta el overlay de depuración (caso, veredicto esperado, casuísticas, motivos, personalidad, ánimo, nota PCG y recorrido del árbol de comportamiento). Solo funciona en builds de depuración.
