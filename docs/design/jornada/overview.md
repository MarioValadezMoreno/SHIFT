# jornada

## Propósito

El ciclo de una partida y su estado: menú, jornada, métricas, *game over*, finales y epílogo. Vive en dos autoloads (`GameState` y `Events`) y en las pantallas de título y final. El reloj y el orden de los casos los lleva `DayManager`, dentro del despacho.

## Flujo

```
TitleScreen ──Nueva jornada / Demo──▶ Office ──fin──▶ Ending
     ▲                                  │               │
     └───────────── Esc ────────────────┘   Menú / Repetir
```

- **TitleScreen** (`scenes/title/`): nueva jornada, modo demo (empieza en el alumno 7, a media mañana), cambio de idioma y salir.
- **Office**: la jornada, ver despacho.
- **Ending** (`scenes/ending/`): nota de la jornada, resumen, final, informe del coordinador, epílogo y repaso alumno por alumno.

## Autoloads

| Autoload | Papel |
|---|---|
| `Events` | Señales globales: `case_started`, `verdict_given`, `metrics_changed`, `clock_changed`, `day_ended` y las acciones del jugador que escucha la FSM. |
| `ContentDB` | Contenido (ver casos). |
| `GameState` | Reputación, encuestas, avisos, tratos, sobornos, llamadas al coordinador, flags, resultados por alumno y cambio de escena. |

## Métricas

Reputación (lo que piensa el departamento) y encuestas (lo que piensan los alumnos) empiezan en 60 y van de 0 a 100. Los avisos cuentan los sellos que no se ajustan a la normativa. Los valores están en `balance.json`.

## Finales

| Final | Condición |
|---|---|
| Expediente abierto | *Game over*: reputación por debajo de 20 |
| Asignatura retirada | *Game over*: encuestas por debajo de 20 |
| Revisión con criterio | Reputación y encuestas ≥ 50 |
| Plaza fija, despacho vacío | Reputación ≥ encuestas |
| El profe de los aprobados | Encuestas > reputación |

## Código

`autoload/game_state.gd`, `autoload/events.gd`, `scenes/office/day_manager.gd`, `scenes/title/`, `scenes/ending/`. Tests: `tests/test_playthrough`.
