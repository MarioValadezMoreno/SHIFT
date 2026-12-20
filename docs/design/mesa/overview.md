# mesa

## Purpose

La pantalla de juego: muestra cada caso (alumno, examen, DNI, libreta), deja conversar con el alumno a través de la conversación del caso, registra el veredicto, enseña los criterios del turno y, al final, el balance. Esta iteración cambia solo la conversación, el nombre del veredicto de autoría, el texto de los criterios y el balance. El resto se conserva.

Hecho cuando la conversación en árbol se juega con los 2 botones de pregunta, el balance muestra la pista clave y todo texto cabe en su caja a 1440×900.

## Scope

- Dentro: pintar y conectar la conversación, botones de veredicto, ventana de criterios, balance, teclado.
- Fuera: lógica de navegación del árbol (conversacion), datos y coherencia de los casos (casos).

## Responsibilities and interactions

- Lee el catálogo (casos) y lo baraja al empezar y al repetir el turno.
- Por cada caso abre una conversación nueva (conversacion) y la usa para rotular los botones de pregunta, mostrar respuestas y saber cuándo terminó.
- **Flujo principal:** entrada → hasta 2 preguntas → veredicto (botón o tecla 1–4) → reacción → siguiente (botón o Enter) → … → balance → repetir.
- **Alternativas:**
  - Veredicto sin preguntar o a mitad de conversación: se cierra la conversación y se reacciona igual.
  - Ventana de criterios abierta: bloquea preguntas y veredictos hasta cerrarla (botón o Esc).
- **Balance:** por cada caso pide su pista clave a conversacion.

## Decisions and assumptions

- La caja de diálogo muestra solo la última respuesta; la etiqueta encima dice la pregunta hecha (diseño).
- El veredicto se puede dar en cualquier momento (diseño; ya era así).
- La pista clave se muestra en todos los casos que la tienen, la haya visto o no el jugador (diseño).
- Nombre del veredicto 3: "Fail: authorship" (diseño).
- Los 2 botones de pregunta conservan posición y tamaño (146 px de ancho cada uno); los textos se limitan para caber (CASOS-R6) (diseño).
- Se conserva la distribución de la pantalla: solo cambian el contenido de los 2 botones de pregunta, la altura de las filas del balance y, si hace falta para que quepa, el reparto interior de la ventana de criterios.
- ASSUMPTION: los botones de pregunta no tienen atajo de teclado. Impacto: si se quieren, habría que elegir teclas que no choquen con 1–4 y Enter.

## Code

`my_shift_as_a_teacher/mesa.gd`, `my_shift_as_a_teacher/mesa.tscn`
