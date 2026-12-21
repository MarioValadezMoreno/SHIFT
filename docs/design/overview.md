# SHIFT · My Shift as a Teacher — visión general

## Propósito

Juego de clase estilo *Papers, Please*. El jugador es un profesor en su jornada de revisión de exámenes, de 9:00 a 14:00. Recibe a 16 alumnos, uno a uno, cruza sus papeles con la normativa del departamento y sella **APTO** o **NO APTO**. Al final ve la nota de la jornada (aciertos sobre 10), uno de varios finales y un epílogo.

El proyecto está en `my_shift_as_a_teacher/` (Godot 4.7, GDScript tipado). La carpeta `shift/` de la raíz es el esqueleto inicial y no forma parte del juego.

## Componentes

| Componente | Código | Docs |
|---|---|---|
| casos | `data/`, `autoload/content_db.gd` | `docs/design/casos/` |
| normativa | `systems/rule_validator.gd` | `docs/design/normativa/` |
| despacho | `scenes/office/`, `scenes/documents/`, `scenes/student/student.gd` | `docs/design/despacho/` |
| conversacion | `systems/conversation_tree.gd` | `docs/design/conversacion/` |
| ia | `scenes/student/` (FSM), `systems/behavior_tree/`, `systems/student_brain.gd`, `systems/exam_generator.gd`, `systems/day_evaluation.gd` | `docs/design/ia/` |
| jornada | `autoload/game_state.gd`, `autoload/events.gd`, `scenes/title/`, `scenes/ending/` | `docs/design/jornada/` |

Las rutas de código son relativas a `my_shift_as_a_teacher/`. Cada carpeta tiene un `overview.md` (qué hace y con quién habla) y un `business_rules.md` (reglas concretas, con id para citarlas).

## Cómo encajan

1. Al arrancar, **ContentDB** (autoload) carga los JSON de `data/`, los valida y pasa cada caso por el **ExamGenerator** (PCG), que fija la nota y el ruido del examen.
2. Desde el menú, **GameState** reinicia las métricas y abre el **despacho**. Su **DayManager** recorre los casos en el orden de `day.json` y lleva el reloj.
3. Por cada caso, el despacho coloca los papeles en la mesa, hace entrar al alumno (que arranca su **FSM de ánimo**) y abre su **árbol de conversación**.
4. El jugador inspecciona, recorrige, anula respuestas por IA, señala reglas, pregunta y, si hay oferta, acepta un trato. Cada acción viaja por **Events** y cambia el ánimo del alumno.
5. Al sellar, **GameState** compara el sello con el veredicto de **RuleValidator** y aplica el balance. El **árbol de comportamiento** del alumno decide su reacción: aceptar, protestar, sobornar o llamar al coordinador.
6. La jornada acaba al terminar los 16 casos, a las 14:00 o por *game over* (reputación o encuestas por debajo de 20). La pantalla final muestra la nota, el final, el informe del coordinador (**árbol de decisión**) y el epílogo.

Un caso mal formado (falta una clave, alumno desconocido, `day.json` cita un caso que no existe) lo detecta ContentDB al cargar y aparece en rojo en el menú. Que el `expected` de cada caso coincide con la normativa lo comprueba `tests/test_rules`.

## Restricciones

- Godot 4.7, GDScript con tipado estático, renderer GL Compatibility.
- Render a 640×360 con escalado entero (ventana de 1280×720) y fuentes pixel OFL.
- Todo el contenido vive en `data/`: cambiar un caso no requiere tocar código.
- Sin guardado de partida. Lo único que persiste es el idioma (`user://language.cfg`).
- Textos en español en los datos; la traducción al inglés está en `autoload/english.po`. El idioma por defecto es el inglés y se cambia desde el menú.
- Tests sin framework externo: escenas en `tests/` que salen con código 0 si todo pasa.
