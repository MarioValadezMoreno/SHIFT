# casos

## Propósito

El contenido de la jornada: los 16 casos, los 15 alumnos, el examen con su solucionario, las reglas activas y el balance. Todo en JSON dentro de `my_shift_as_a_teacher/data/`. Cada caso declara su veredicto correcto en `expected`, y ese veredicto tiene que poder deducirse de los papeles con la normativa.

## Archivos

| Archivo | Contenido |
|---|---|
| `exam.json` | Título, 6 preguntas tipo test (1 punto cada una), 2 preguntas cortas (2 puntos cada una) y el solucionario `key`. Un único examen para todos. |
| `day.json` | Horario (`start`, `end`, `duration_sec`), orden de los casos, reglas activas con sus parámetros, personalidad de cada alumno, casuísticas que empiezan en Nervioso, `demo_start_index` y `pcg_salt`. |
| `balance.json` | Puntos de reputación y encuestas por cada acción, umbral de *game over* y del buen final. |
| `students.json` | Por alumno: nombre, índice de retrato en `assets/alumnos.jpg` y si tiene historia (`story`). |
| `moods.json` | Frases por ánimo (`mood_lines`) y por reacción (`behavior_lines`), cada una por personalidad. |
| `cases/NN_*.json` | Un caso por archivo. Se cargan en orden alfabético, pero el orden de juego lo marca `day.json`. |

## Esquema de un caso

```
id, student, casuisticas, expected ("APTO" | "NO_APTO")
pcg            opcional, por defecto true. false: el ExamGenerator no toca el examen
offer          texto del trato; vacío si no hay trato
documents
  file         ficha: name, student_id
  exam         name, student_id, test[{q, marked, awarded}], short[{q, answer, awarded, deserved, ai_generated}], total_written
  tracking     practice_grade, attendance, absences[fechas ISO]
  excuse       opcional: reason, from, to, issuer, signed_by, stamped
dialogue
  enter        frases al entrar
  tree         árbol de preguntas (ver conversacion)
  approved     frases si le aprueban
  failed       frases si le suspenden
effects        opcional: approved / failed / deal → {surveys, reputation, flags, if}
```

`{nota_escrita}` en las frases se sustituye por el total que escribió el corrector, ya generado.

## Casuísticas

Papeles (lo que hay que descubrir): **SUM** (suma mal hecha), **COR** (pregunta del test mal corregida), **IA** (respuesta corta hecha con IA), **ID** (examen de otra matrícula), **PRA** (aprueba o no según la nota con prácticas), **ASI** (asistencia por debajo del mínimo, con o sin justificante válido).

Presión (lo que empuja a equivocarse): **SUP** (súplica), **TRA** (ofrece un trato), **PER** (situación personal). Estos casos empiezan en Nervioso.

## Los 16 casos

| # | Caso | Alumno | Casuísticas | Veredicto |
|---|---|---|---|---|
| 1 | 01_noa_suma | Noa | SUM | APTO |
| 2 | 02_alex | Álex | SUP | NO APTO |
| 3 | 03_elias_test | Elías | COR | APTO |
| 4 | 04_vera_ia | Vera | IA | NO APTO |
| 5 | 05_leo_id | Leo | ID | NO APTO |
| 6 | 06_mara_limpio | Mara | — | APTO |
| 7 | 07_bruno_trato | Bruno | IA, TRA | NO APTO |
| 8 | 08_ines_practicas | Inés | PRA | APTO |
| 9 | 09_dario_asistencia | Darío | ASI | NO APTO |
| 10 | 10_hugo_delegado | Hugo | PRA, SUP | NO APTO |
| 11 | 11_jan_test | Jan | COR, PRA | APTO |
| 12 | 12_sam_noche | Sam | IA, PRA, PER | NO APTO |
| 13 | 13_teo_justificante | Teo | ASI, PER | NO APTO |
| 14 | 14_bruno_vuelve | Bruno | ASI, TRA, PRA | NO APTO |
| 15 | 15_gael_doble | Gael | SUM, COR, PRA | APTO |
| 16 | 16_dalia_gemela | Dalia | ID, SUP | NO APTO |

La curva de dificultad la marca el orden: los primeros casos tienen una sola casuística y los últimos combinan hasta tres.

## Código

`autoload/content_db.gd` carga, traduce y valida el contenido. Ofrece `day_cases()` (casos en el orden de la jornada), `rules()` y `student(id)`. Guarda cada caso dos veces: `raw_cases` tal como está en el JSON y `cases` con el examen ya generado.
