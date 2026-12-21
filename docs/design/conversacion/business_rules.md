# conversacion — business rules

Términos: **preguntas ofrecidas** = las que el jugador puede elegir ahora; **camino** = las preguntas elegidas, en orden; **respuesta actual** = la respuesta de la última pregunta elegida.

## Inicio

- CONV-R1 — Una conversación nueva ofrece exactamente las 2 preguntas de nivel 1 del árbol, en el orden del árbol, con el camino vacío y sin respuesta actual.

## Elegir preguntas

- CONV-R2 — Elegir una pregunta ofrecida de nivel 1 hace que su respuesta sea la respuesta actual, la añade al camino y pasa a ofrecer exactamente sus 2 preguntas de nivel 2, en el orden del árbol.
- CONV-R3 — Tras elegir una pregunta de nivel 1, la otra pregunta de nivel 1 y sus 2 preguntas de nivel 2 no se vuelven a ofrecer en esa conversación.
- CONV-R4 — Elegir una pregunta ofrecida de nivel 2 hace que su respuesta sea la respuesta actual, la añade al camino y termina la conversación: no se ofrece ninguna pregunta más.
- CONV-R5 — Elegir una pregunta que no está ofrecida en ese momento no cambia las preguntas ofrecidas, el camino ni la respuesta actual.
- CONV-R6 — El camino tiene como mucho 2 preguntas: ninguna, solo una de nivel 1, o una de nivel 1 seguida de una de sus preguntas de nivel 2.

## Cierre

- CONV-R7 — Cerrar la conversación (al registrar el veredicto) hace que deje de ofrecer preguntas y la da por terminada; el camino y la respuesta actual se conservan.
- CONV-R8 — Con la conversación cerrada, elegir cualquier pregunta no tiene efecto (CONV-R5).

## Pista clave

- CONV-R9 — La pista clave de un caso cuya respuesta clave está en nivel 1 está formada por el texto de esa pregunta de nivel 1 y su respuesta.
- CONV-R10 — La pista clave de un caso cuya respuesta clave está en nivel 2 está formada por los textos de la pregunta de nivel 1 que la contiene y de la pregunta de nivel 2, en ese orden, y su respuesta.
- CONV-R11 — Un caso sin respuesta clave no tiene pista clave.
- CONV-R12 — La pista clave de un caso es la misma sea cual sea el camino que siguió el jugador, y obtenerla no modifica ninguna conversación.
