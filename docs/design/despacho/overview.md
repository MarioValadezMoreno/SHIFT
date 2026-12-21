# despacho

## Propósito

La pantalla de juego. Muestra el HUD, la ventanilla con el alumno, la mesa con los papeles y los sellos. Coordina cada visita: coloca los documentos, abre la conversación, recoge las acciones del jugador, registra el sello y muestra la reacción.

## Escena

```
Office (Control)                 office.gd
├── Hud (ColorRect)
│   ├── ClockLabel               reloj de la jornada
│   ├── CounterLabel             ALUMNO n/16
│   └── MetricsLabel             reputación, encuestas, avisos
├── Booth (ColorRect)
│   ├── Window (ColorRect)
│   │   └── Student              student.tscn (retrato, ánimo y FSM)
│   ├── NameLabel
│   ├── Speech (PanelContainer)
│   │   └── SpeechLabel          bocadillo del alumno
│   ├── AskButton / AskButton2   las dos preguntas del árbol
│   ├── DealButton               ACEPTAR TRATO
│   ├── BribePanel (HBoxContainer)
│   │   ├── BribeAccept
│   │   └── BribeReject
│   └── QueueLabel               EN LA PUERTA: n
├── Desk (Control)               los documentos se añaden aquí por código
│   └── DeskTop (ColorRect)
├── StampPanel (HBoxContainer)
│   ├── ApproveStamp             APTO [1]
│   ├── FailStamp                NO APTO [2]
│   └── NextButton               siguiente [Enter]
├── CoordinatorNote (PanelContainer)
│   └── CoordinatorLabel
├── DebugLabel                   overlay F1
├── DayTimer (Timer)
└── DayManager (Node)            day_manager.gd
```

## Documentos

Todos heredan de `Document` (`scenes/documents/document.gd`): se arrastran con el ratón, suben encima al cogerlos y no salen de la mesa. Se construyen por código.

| Documento | Siempre en la mesa | Qué muestra | Interacción |
|---|---|---|---|
| Normativa (`RulebookDoc`) | sí | Las reglas activas | Clic en una regla: se la señalas al alumno |
| Solucionario (`AnswerKeyDoc`) | sí | Letra correcta de cada pregunta del test | — |
| Calculadora (`CalculatorDoc`) | sí | Suma con tus correcciones y nota final con prácticas | Se actualiza sola |
| Ficha (`FileDoc`) | por caso | Foto, nombre y matrícula | — |
| Seguimiento (`TrackingDoc`) | por caso | Nota de prácticas, asistencia y faltas | — |
| Justificante (`ExcuseDoc`) | si el caso lo trae | Motivo, fechas, firma y sello | — |
| Examen (`ExamDoc`) | por caso | Test, respuestas cortas, nota escrita, tachones y café | Clic en el test: recorregir; clic en una corta: anular por IA |

## Interacciones

- **jornada**: `DayManager` entrega cada caso (`case_ready`) y avisa del fin (`day_over`); `GameState` registra el sello, el soborno y la llamada al coordinador.
- **conversacion**: un `ConversationTree` por visita rotula los botones de pregunta.
- **ia**: el `Student` arranca su FSM al entrar y decide su reacción con `StudentBrain` al sellar.
- **Events**: el despacho y los documentos emiten las acciones del jugador; la FSM las escucha.

## Código

`scenes/office/office.gd`, `office.tscn`, `day_manager.gd`; `scenes/documents/`; `scenes/student/student.gd`, `student.tscn`.
