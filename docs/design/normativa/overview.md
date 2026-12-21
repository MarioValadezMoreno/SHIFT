# normativa

## Propósito

La única fuente de verdad del veredicto. `RuleValidator.evaluate(caso, reglas, solucionario)` calcula la nota real del examen, la nota final y si el alumno es APTO o NO APTO, con los motivos y las reglas incumplidas. La usan el juego al sellar, el overlay de depuración (F1), el ExamGenerator para validar cada examen generado y los tests.

## Reglas activas

Todas vienen de `day.json > rules` y están activas desde el primer alumno.

| Id | Qué comprueba | Parámetros |
|---|---|---|
| `nota_con_practicas` | Nota final = 0,7 × examen + 0,3 × prácticas, solo si el examen llega al mínimo | `min` 5, `min_exam` 4, `w_exam` 0,7, `w_practice` 0,3 |
| `ia_anula` | Las respuestas cortas hechas con IA valen 0. No suspende por sí sola: baja la nota real | — |
| `identidad` | La matrícula del examen coincide con la de la ficha | — |
| `asistencia_minima` | Asistencia mínima, salvo justificante válido que cubra todas las faltas | `min` 80 |

## Interacciones

- **casos** aporta los documentos y las reglas.
- **jornada** (`GameState.register_verdict`) compara el sello del jugador con el veredicto.
- **ia** (ExamGenerator) llama al validador para aceptar o descartar cada examen generado.
- **despacho**: la normativa en la mesa muestra las mismas reglas, y la calculadora usa los mismos parámetros de nota.

## Código

`systems/rule_validator.gd` (`class_name RuleValidator`, métodos estáticos).
