# mesa — business rules

## Conversación en pantalla

- MESA-R1 — Al mostrar un caso, la caja de diálogo muestra su frase de entrada y la etiqueta sobre la caja dice "HANDING OVER THE PAPERS".
- MESA-R2 — Bajo la caja hay 2 botones de pregunta rotulados con las 2 preguntas que ofrece la conversación, en su orden. No existen los botones "Ask to explain" ni "Ask for context".
- MESA-R3 — Pulsar un botón de pregunta elige esa pregunta: la caja muestra su respuesta, la etiqueta muestra el texto de la pregunta en mayúsculas y los 2 botones pasan a rotular las nuevas preguntas ofrecidas.
- MESA-R4 — Cuando la conversación ha terminado, los 2 botones de pregunta desaparecen y en su lugar, ocupando su mismo espacio, se muestra un recuadro apagado con el texto "No more questions".
- MESA-R5 — Con la ventana de criterios abierta, pulsar un botón de pregunta no tiene efecto.

## Veredicto

- MESA-R6 — Mientras no haya veredicto y la ventana de criterios esté cerrada, los 4 botones de veredicto y las teclas 1–4 registran el veredicto en cualquier punto de la conversación, también sin haber preguntado nada.
- MESA-R7 — Registrar un veredicto cierra la conversación, desactiva los botones de pregunta, cambia la etiqueta a "REACTION TO THE VERDICT" y muestra la primera reacción si es aprobado o la segunda si es cualquier suspenso.
- MESA-R8 — Los botones de veredicto dicen, en orden: "1   Pass", "2   Fail: grade", "3   Fail: authorship", "4   Fail: ID mismatch".
- MESA-R9 — Tras el veredicto, el botón de siguiente o Enter pasan al siguiente alumno, o al balance tras el último.
- MESA-R10 — Esc cierra la ventana de criterios.

## Criterios del turno

- MESA-R11 — La sección de autoría de la ventana de criterios se titula "Authorship" y dice que se suspende por autoría si el examen muestra rastro de uso de IA, o si un alumno con nota 5 o más dice algo técnicamente incorrecto al defender su examen. Las secciones "Identity" y "Grade and oral review" no cambian.

## Balance

- MESA-R12 — El balance cuenta los veredictos que coinciden con `esperado` y, por caso, muestra nombre, tu veredicto, el esperado y el motivo.
- MESA-R13 — En un caso con pista clave, su fila muestra además la pista: los textos de sus preguntas separados por " › " y, a continuación, la respuesta clave entre comillas. Un caso sin pista clave no muestra esa línea.
- MESA-R14 — "Replay shift" vuelve a barajar los 24 casos y cada caso empieza con una conversación nueva.

## Distribución

- MESA-R15 — Con cualquiera de los 24 casos, todo texto cabe en su caja a 1440×900 sin cortarse ni salirse: cada texto de pregunta en una línea dentro de su botón, cada pregunta en mayúsculas en la etiqueta sobre la caja, cada respuesta, entrada y reacción en la caja de diálogo, los textos de la ventana de criterios y cada fila del balance con su pista.
- MESA-R16 — Posición y tamaño de los paneles de la mesa (cabecera, alumno, examen, DNI, libreta, barra de veredicto), de la caja de diálogo y de los 2 botones de pregunta no cambian.
