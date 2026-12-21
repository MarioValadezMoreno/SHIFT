# ia

## Propósito

Las cuatro técnicas de IA que pide la asignatura, aplicadas al juego:

| Técnica | Dónde | Para qué |
|---|---|---|
| Máquina de estados (FSM) | `scenes/student/` | Ánimo del alumno durante la visita |
| Árbol de comportamiento | `systems/behavior_tree/`, `systems/student_brain.gd` | Reacción del alumno tras el sello |
| PCG (gaussiana + ruido visual) | `systems/exam_generator.gd`, `scenes/documents/exam_noise.gd` | Nota de cada examen, tachones y café |
| Árbol de decisión | `systems/day_evaluation.gd` | Informe del coordinador al final del día |

## FSM de ánimo

```
Student (Control)
├── Body
│   └── Portrait (TextureRect)
├── MoodTag (PanelContainer)
│   └── MoodLabel
├── AnimationPlayer             una animación por estado, creadas por código
└── StateMachine                StudentStateMachine
    ├── Calmado                 calm_state.gd
    ├── Nervioso                nervous_state.gd
    ├── Indignado               outraged_state.gd
    └── Euforico                euphoric_state.gd
```

Cada estado es un nodo `MoodState`. La máquina escucha las señales de `Events`, las traduce a eventos (`asked`, `corrected`, `ai_flagged`, `rule_cited`, `deal`, `verdict`, `bribe`) y deja que el estado actual decida la transición. Al entrar, cada estado pone su animación y su etiqueta, y el alumno dice una frase de `moods.json` según su personalidad.

## Árbol de comportamiento

Nodos propios (`BTNode`, `BTSelector`, `BTSequence`, `BTCondition`, `BTAction`) sobre una pizarra (`Dictionary`). `StudentBrain` monta el árbol una vez:

```
Selector "reacción"
├── Sequence "acepta el aprobado":  aprobado → aceptar
├── Sequence "reclamación justa":   suspenso injusto, no es tranquilo → coordinador
├── Sequence "soborno":             desesperado, sin trato, no sobornó hoy, nervioso o indignado → sobornar
├── Sequence "escala":              agresivo, indignado → coordinador
├── Sequence "protesta":            nervioso o indignado → protestar
└── aceptar
```

La pizarra lleva el sello, si era correcto, la personalidad, el ánimo actual, si hubo trato y si ya sobornó hoy. El resultado incluye la traza de nodos, que se ve en el overlay F1.

## PCG del examen

El `ExamGenerator` corre una vez por caso al cargar los datos. Saca una nota objetivo con `randfn(μ, σ)` según el perfil del caso, reparte aciertos en las preguntas del test que no deciden nada y retoca unas décimas las respuestas cortas sin IA. Después valida el examen con RuleValidator y lo descarta si cambia algo que define el caso (muestreo por rechazo, hasta 60 intentos). Si no encuentra uno válido, se queda el original.

La semilla sale del id del caso más `pcg_salt` de `day.json`, así que el mismo caso genera siempre el mismo examen. El ruido visual (una mancha de café y uno o dos tachones) se genera con la misma semilla y se dibuja solo en zonas que no tapan datos.

## Árbol de decisión del día

```
¿Aceptó algún soborno?
├── sí: ¿acertó al menos 12? → "Buen ojo, mala ética" | "Expediente disciplinario"
└── no: ¿acertó al menos 14?
    ├── sí: ¿el coordinador le quitó la razón alguna vez? → "Rigor con algún desliz" | "Revisión ejemplar"
    └── no: ¿acertó al menos 9?
        ├── sí: ¿dejó alumnos sin atender? → "Lento pero justo" | "Cumple, sin más"
        └── no: "Necesita formación en la normativa"
```

## Código

`scenes/student/state_machine.gd`, `mood_state.gd`, `states/`; `systems/behavior_tree/`, `student_brain.gd`; `systems/exam_generator.gd`, `scenes/documents/exam_noise.gd`; `systems/day_evaluation.gd`. Tests: `tests/test_ai`.
