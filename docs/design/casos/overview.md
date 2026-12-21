# casos

## Purpose

El catálogo de los 24 alumnos del turno: lo que el jugador ve en los papeles, el árbol de conversación de cada uno, su veredicto correcto (`esperado`) y el motivo. Garantiza que cada veredicto se deduce sin ambigüedad de las reglas del juego, aplicadas a los papeles y al árbol.

Hecho cuando los 24 casos tienen árbol completo, marcadores de prueba coherentes y un `esperado` que coincide con el que se deduce de sus datos, y las comprobaciones del catálogo lo verifican.

## Scope

- Dentro: datos y textos de los casos (en inglés), forma del árbol, marcas de respuesta clave y de rastro de IA, coherencia de `esperado`, nombres de los veredictos.
- Fuera: navegación de la conversación (conversacion), pantalla, reglas mostradas y balance (mesa).

## Responsibilities and interactions

- La **mesa** lee el catálogo completo al empezar y al repetir el turno, y los nombres de los veredictos para el balance.
- La **conversacion** recibe el árbol de un caso.
- Las comprobaciones del catálogo (tests) recorren todos los casos; un caso incoherente es un error de contenido que hay que corregir antes de entregar, no un error que se trate en tiempo de juego.

## Decisions and assumptions

- Cada caso tiene como mucho un motivo de suspenso (discovery).
- La verdad es fija: `esperado` no depende de lo que haga el jugador (discovery).
- Dónde está la prueba depende del tipo de veredicto: DNI y nota baja, en los papeles; autoría, en el rastro de IA en papel o en la conversación; revisión oral, mínimos en papel y aclaración en la conversación (discovery).
- El veredicto de autoría sustituye a "AI use" y se llama "authorship" (diseño).
- Se mantienen las pruebas de IA en papel de Vera, Sam, Bruno y Yuki: 2 defienden bien su examen y 2 además fallan al hablar (diseño).
- 3 de los 10 aprobados actuales con nota ≥ 5 pasan a suspender por autoría descubierta solo hablando (diseño). Quiénes son se decide al escribir el contenido.
- Revisión oral: quien sabe aclarar su error lo hace solo en algunas ramas (diseño).
- El jugador sabe Godot: lo que es técnicamente incorrecto no se explica en el juego (discovery).
- Se conservan las 2 reacciones fijas por alumno (discovery).
- 7 alumnos son Erasmus, según su retrato: llevan nombre de su país y hablan con palabras de su idioma, con humor pensado para una clase con muchos Erasmus alemanes (petición del usuario).
- ASSUMPTION: las respuestas escritas de los alumnos con nota ≥ 5 sin rastro de IA se reescriben para ser correctas pero escuetas, de modo que los casos de autoría no se distingan en el papel. Impacto: hay que reescribir `respuesta` en esos casos.
- El contenido nuevo (árboles, respuestas reescritas, motivos) lo redacta la fase de implementación siguiendo estas reglas; el grupo lo revisa y retoca antes de entregar (diseño).
- Los botones de pregunta conservan su tamaño y el prefijo "About ", y cada texto de botón se limita a lo que cabe en una línea, unos 17 caracteres (diseño).
- La media de prácticas es la media exacta de las 3 notas, sin redondear; los mínimos son inclusivos (media ≥ 8, asistencia ≥ 80 %), como en las reglas actuales.

## Code

`my_shift_as_a_teacher/expedientes.gd`
