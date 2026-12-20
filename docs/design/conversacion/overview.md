# conversacion

## Purpose

Lleva el estado de la conversación con el alumno de un caso: qué preguntas se ofrecen, qué respuesta corresponde a la pregunta elegida, qué camino se ha seguido y cuándo termina. Hace que elegir una rama sea definitivo. Además extrae del árbol de un caso su pista clave para el balance.

Hecho cuando la mesa puede recorrer cualquier árbol válido del catálogo solo a través de este componente, y obtener la pista clave de cualquier caso.

## Scope

- Dentro: navegación por el árbol de un caso, camino seguido, fin de la conversación, extracción de la pista clave.
- Fuera: pintar botones y textos (mesa), validar la forma del árbol y su coherencia con el veredicto (casos), veredictos y puntuación (mesa).

## Responsibilities and interactions

- **Entrada:** el árbol de conversación de un caso tal como lo define el catálogo (casos): 2 preguntas de nivel 1, cada una con su respuesta y 2 preguntas de nivel 2 con su respuesta; cada pregunta tiene un texto de botón; como mucho una respuesta está marcada como clave.
- **La mesa la usa así:**
  1. Abre una conversación nueva al mostrar cada caso.
  2. Pide las preguntas ofrecidas para rotular los 2 botones.
  3. Al pulsar un botón, elige esa pregunta y recibe la respuesta a mostrar.
  4. Pregunta si la conversación ha terminado para desactivar los botones.
  5. Al registrar el veredicto, la cierra.
- **Pista clave:** en el balance, la mesa pide para cada caso la pista clave: los textos de las preguntas que llevan a la respuesta clave y esa respuesta.
- **Fallos:** elegir una pregunta que no se ofrece en ese momento (descartada, ya elegida, o con la conversación terminada o cerrada) no tiene efecto. El árbol se da por válido; si no lo es, es un error de contenido que detecta casos.

## Decisions and assumptions

- Elección definitiva: elegir una pregunta de nivel 1 descarta la otra rama entera (decidido en discovery).
- Árbol binario de 2 niveles exactamente (presupuesto de unas 6 respuestas por alumno).
- La pista clave se extrae del árbol, no se escribe aparte (decisión de diseño).
- La pista clave no depende de lo que haya elegido el jugador: es la misma la haya visto o no.
- Sin persistencia: cada caso empieza con una conversación nueva, también al repetir el turno.

## Code

Por crear dentro de `my_shift_as_a_teacher/` (la ubicación exacta la decide la fase de contratos).
