# My Shift as a Teacher — visión general

## Purpose

Juego de clase estilo *Papers, Please*: el jugador es un profesor que revisa los exámenes de 24 alumnos en un único turno y decide un veredicto para cada uno (aprobar, suspender por nota, por autoría o por DNI). Al final, un balance compara sus veredictos con la verdad de cada caso. Se presenta en inglés.

"Hecho" para la iteración actual: cada alumno tiene una conversación en árbol (2 niveles, 2 preguntas por paso, elecciones definitivas) que puede revelar u ocultar la prueba que decide su veredicto.

## Components

| Component | Code | Docs |
|---|---|---|
| casos | `my_shift_as_a_teacher/expedientes.gd` | `docs/design/casos/` |
| conversacion | por crear en `my_shift_as_a_teacher/` | `docs/design/conversacion/` |
| mesa | `my_shift_as_a_teacher/mesa.gd`, `mesa.tscn` | `docs/design/mesa/` |

## How they fit

1. La **mesa** baraja los 24 casos del catálogo de **casos** y muestra uno a uno.
2. Para cada caso, la mesa abre una **conversacion** con el árbol del caso; el jugador elige preguntas y la conversacion dice qué respuesta mostrar y qué preguntas quedan.
3. El jugador registra un veredicto en cualquier momento; la conversación se cierra y el alumno reacciona.
4. Tras el último caso, la mesa muestra el balance: aciertos frente a `esperado`, motivo y, en los casos decididos hablando, la pista clave que la conversacion extrae del árbol.

Fallos entre componentes: un caso con árbol mal formado o un `esperado` incoherente con sus datos es un error de contenido que detectan las comprobaciones del catálogo (casos), no la mesa en tiempo de juego.

## Constraints

- Godot 4.7, GDScript, renderer GL Compatibility; pantalla lógica 1440×900. La distribución actual de la pantalla se conserva.
- Sin persistencia: todo vive en memoria durante una partida.
- Todos los textos visibles en inglés.
- Entrega cercana: sin mecánicas de señalar pruebas, sin temario en el juego, sin más alumnos ni días.
- `docs/design/stack.md` no existe y el proyecto no tiene framework de tests: hay que ejecutar `/onboard` antes de `/develop`.
