# SHIFT · My Shift as a Teacher

Juego de revisión de exámenes en Godot 4.7 (GDScript tipado). Eres un profesor en su jornada de revisión, de 9:00 a 14:00. Recibes a 16 alumnos, cruzas sus papeles con la normativa y sellas APTO o NO APTO.

## Cómo se juega

- Arrastra los papeles por la mesa.
- Haz clic en una pregunta del test para recorregirla, o en una respuesta corta para anularla por IA. La calculadora recoge esas correcciones.
- **PREGUNTAR** saca más diálogo del alumno. **ACEPTAR TRATO** solo aparece si el alumno ofrece uno.
- Sella con **APTO [1]** o **NO APTO [2]** y pasa al siguiente con **Enter**. F1 muestra el veredicto esperado (solo en builds de depuración) y Esc vuelve al menú.

## Estructura

```
autoload/   Events, ContentDB, GameState
systems/    RuleValidator (la normativa) y UiKit (paleta, fuentes y tema)
scenes/     title/, office/ (despacho y DayManager), documents/, ending/
data/       exam.json, day.json, balance.json, students.json y cases/ (16 casos)
tests/      test_rules (16 veredictos) y test_playthrough (partida completa)
```

Todo el contenido está en `data/`. Para cambiar un caso no hace falta tocar código. Cada caso declara su veredicto en `expected`, y el test comprueba que coincide con el que calcula `RuleValidator`.

## Tests

Desde esta carpeta:

```bash
godot --headless --path . res://tests/test_rules.tscn
godot --headless --path . res://tests/test_playthrough.tscn
```

Los dos devuelven el código de salida 0 si todo va bien. Si quitas `--headless` y añades `-- --capture=/ruta`, `test_playthrough` guarda capturas de la partida.
