# casos — business rules

Términos: **media** = media exacta de las 3 notas de prácticas; **DNI distinto** = el caso presenta un DNI diferente del de matrícula; **respuesta clave** = la respuesta del árbol marcada como clave; **rastro de IA** = marca de que el examen en papel (respuesta o registro de entrega) muestra uso de IA.

## Catálogo

- CASOS-R1 — El catálogo tiene exactamente 24 casos.
- CASOS-R2 — Retrato, DNI de matrícula, DNI presentado, nota, notas de prácticas y asistencia de cada alumno no cambian respecto a la versión anterior. Los nombres tampoco, salvo los 7 alumnos Erasmus, que se llaman: Amélie Laurent (Francia, retrato 3), Thiago Oliveira (Brasil, 20), Chad Miller (Estados Unidos, 6), Lukas Becker (Alemania, 4), Jonas Schmidt (Alemania, 2), Sigrid Haugen (Noruega, 10) y Yuki Tanaka (Japón, 17).
- CASOS-R27 — Cada alumno Erasmus intercala en su entrada, en alguna respuesta del árbol y en sus reacciones palabras o expresiones en su idioma, como acento con humor; el resto de la frase sigue en inglés. La reacción al suspenso de Lukas Becker es "Digga, du Hurensohn!".
- CASOS-R3 — Cada caso tiene: frase de entrada, árbol de conversación, exactamente 2 reacciones (la primera para el aprobado, la segunda para cualquier suspenso), `esperado`, motivo y marca de rastro de IA (sí/no). Ya no existen las respuestas "explain" y "context".
- CASOS-R4 — Los 4 veredictos, en orden, se llaman: "Passed", "Failed · grade", "Failed · authorship", "Failed · ID mismatch".

## Forma del árbol

- CASOS-R5 — El árbol tiene exactamente 2 preguntas de nivel 1 y cada una tiene exactamente 2 preguntas de nivel 2: 6 preguntas en total.
- CASOS-R6 — Cada una de las 6 preguntas tiene un texto de botón no vacío que empieza por "About " y una respuesta no vacía. El texto de botón cabe en una línea en el botón de pregunta (MESA-R15): unos 17 caracteres en total contando "About ", por ejemplo "About the history" sí cabe y "About your answer" no.
- CASOS-R7 — Las 2 preguntas que se ofrecen a la vez (las 2 de nivel 1, y las 2 hijas de cada pregunta de nivel 1) tienen textos distintos.
- CASOS-R8 — Cada caso tiene como mucho una respuesta clave.

## Veredicto esperado

Se evalúan en este orden; la primera regla que aplica decide.

- CASOS-R9 — Con DNI distinto, `esperado` es suspenso por DNI.
- CASOS-R10 — Con nota < 4,5, `esperado` es suspenso por nota.
- CASOS-R11 — Con 4,5 ≤ nota < 5 y (media < 8 o asistencia < 80), `esperado` es suspenso por nota.
- CASOS-R12 — Con 4,5 ≤ nota < 5, media ≥ 8 y asistencia ≥ 80, `esperado` es aprobado si el caso tiene respuesta clave y suspenso por nota si no la tiene.
- CASOS-R13 — Con nota ≥ 5, `esperado` es suspenso por autoría si el caso tiene rastro de IA o respuesta clave, y aprobado si no tiene ninguno de los dos.

## Un solo motivo

- CASOS-R14 — Un caso con DNI distinto tiene nota ≥ 5, sin rastro de IA y sin respuesta clave.
- CASOS-R15 — Un caso de los que deciden CASOS-R10 o CASOS-R11 no tiene rastro de IA ni respuesta clave.
- CASOS-R16 — Un caso con 4,5 ≤ nota < 5 no tiene rastro de IA.

## Reparto de casos

- CASOS-R17 — Tienen rastro de IA exactamente Vera Soler, Sam Cruz, Bruno Rey y Yuki Tanaka; exactamente 2 de ellos tienen además respuesta clave.
- CASOS-R18 — Exactamente 3 casos con nota ≥ 5, sin DNI distinto y sin rastro de IA tienen respuesta clave; los 3 están entre Nico, Mara, Elías, Kenji, Iris, Violeta, Darío, Noa, Clara y Nerea.
- CASOS-R19 — Amélie Laurent, Mateo Gil y Thiago Oliveira tienen respuesta clave; Lukas Becker, Teo Blanco, Chad Miller y Jan Torres no.

## Contenido (se verifica en revisión)

- CASOS-R20 — En un caso con nota ≥ 5, la respuesta clave contiene una afirmación técnicamente incorrecta sobre el tema de su pregunta de examen, y ninguna otra respuesta del árbol contiene una afirmación incorrecta.
- CASOS-R21 — En un caso de revisión oral (CASOS-R12), la respuesta clave aclara correctamente el error de su examen, y ninguna otra respuesta lo aclara ni contiene una afirmación incorrecta.
- CASOS-R22 — En un caso sin respuesta clave, ninguna respuesta del árbol contiene una afirmación técnicamente incorrecta.
- CASOS-R23 — La marca de rastro de IA es "sí" exactamente cuando la respuesta o el registro de entrega muestran a simple vista uso de IA.
- CASOS-R24 — Las respuestas de examen de los casos con nota ≥ 5 sin rastro de IA son correctas y de estilo y longitud comparables, de modo que los casos de CASOS-R18 no se distinguen por el papel.
- CASOS-R25 — El motivo de un caso con respuesta clave nombra lo que reveló la conversación; el de un caso con rastro de IA nombra la prueba en papel.
- CASOS-R26 — Todos los textos están en inglés, salvo los nombres propios y las expresiones de los alumnos Erasmus (CASOS-R27).
