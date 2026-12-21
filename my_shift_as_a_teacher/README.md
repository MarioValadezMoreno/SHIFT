# SHIFT · My Shift as a Teacher

Juego de revisión de exámenes en Godot 4.7 (GDScript tipado). Eres un profesor en su jornada de revisión, de 9:00 a 14:00. Recibes a 16 alumnos, cruzas sus papeles con la normativa y sellas APTO o NO APTO.

## Cómo se juega

- Arrastra los papeles por la mesa.
- Haz clic en una pregunta del test para recorregirla, o en una respuesta corta para anularla por IA. La calculadora recoge esas correcciones.
- Los dos botones de pregunta ("Sobre…") recorren el árbol de conversación del alumno: tras la primera respuesta aparecen dos preguntas nuevas; con la segunda, el árbol se acaba (dos preguntas por alumno). Es ambientación: no cambia el veredicto. **ACEPTAR TRATO** solo aparece si el alumno ofrece uno.
- Haz clic en una regla de la normativa para señalársela al alumno.
- Sella con **APTO [1]** o **NO APTO [2]** y pasa al siguiente con **Enter**. F1 muestra el veredicto esperado (solo en builds de depuración) y Esc vuelve al menú.

## Estructura

```
autoload/   Events, ContentDB, GameState
systems/    RuleValidator (la normativa), ExamGenerator (PCG), StudentBrain y behavior_tree/,
            ConversationTree (árbol de preguntas),
            DayEvaluation (árbol de decisión) y UiKit (paleta, fuentes y tema)
scenes/     title/, office/ (despacho y DayManager), student/ (alumno y su FSM), documents/, ending/
data/       exam.json, day.json, balance.json, students.json, moods.json y cases/ (16 casos)
tests/      test_rules (16 veredictos), test_playthrough (partida completa) y test_ai (IA y PCG)
```

Todo el contenido está en `data/`. Para cambiar un caso no hace falta tocar código. Cada caso declara su veredicto en `expected`, y el test comprueba que coincide con el que calcula `RuleValidator`. Las preguntas van en `dialogue.tree`: dos nodos `{"q": etiqueta, "a": respuesta, "next": [dos nodos]}`. El texto está en español y su traducción, en `autoload/english.po`.

## IA del juego

- **FSM de ánimo** (`scenes/student/`): `StateMachine` con un nodo por estado (Calmado, Nervioso, Indignado, Euforico). Cada estado tiene su animación y sus frases (`data/moods.json`). Las transiciones llegan por señales de `Events`: preguntar, recorregir, anular por IA, señalar una regla, trato, veredicto y soborno. Los casos SUP, TRA y PER empiezan en Nervioso.
- **Árbol de comportamiento** (`systems/behavior_tree/`, `StudentBrain`): tras el sello decide entre aceptar, protestar, sobornar o llamar al coordinador según el veredicto, el ánimo y la personalidad (`personalities` en `day.json`).
- **PCG** (`ExamGenerator`): genera la nota de cada examen con `randfn()` según el veredicto correcto, con semilla por id de caso (`pcg_salt` en `day.json` cambia todos), y dibuja tachones y café fuera de los datos que deciden el caso. Descarta cualquier examen que cambie el veredicto o las reglas incumplidas. Los casos con `"pcg": false` no se generan.
- **Evaluación del día** (`DayEvaluation`): árbol de decisión sobre las estadísticas finales.

## Tests

Desde esta carpeta:

```bash
godot --headless --path . res://tests/test_rules.tscn
godot --headless --path . res://tests/test_playthrough.tscn
godot --headless --path . res://tests/test_ai.tscn
```

Los tres devuelven el código de salida 0 si todo va bien. Si quitas `--headless` y añades `-- --capture=/ruta`, `test_playthrough` guarda capturas de la partida.
