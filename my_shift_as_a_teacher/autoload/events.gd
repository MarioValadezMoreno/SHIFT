extends Node
## Autoload "Events": señales globales para que HUD, sonido y otras pantallas
## no dependan directamente del despacho.

@warning_ignore_start("unused_signal")
signal case_started(case_data: Dictionary)
signal verdict_given(case_id: String, verdict: String, correct: bool)
signal metrics_changed(reputation: int, surveys: int, warnings: int)
signal clock_changed(minutes_since_midnight: int)
signal day_ended(reason: String)

# --- Interacciones con el alumno: las escucha la máquina de estados de ánimo (StudentStateMachine) ---
## El profesor pulsa PREGUNTAR.
signal student_asked()
## El profesor recorrige una pregunta del test. favorable: el alumno gana puntos.
signal exam_corrected(question: int, favorable: bool)
## El profesor anula una respuesta corta por IA. is_ai: si de verdad estaba hecha con IA.
signal ai_flagged(question: int, is_ai: bool)
## El profesor le señala una regla de la normativa al alumno (clic en la normativa).
signal rule_cited(rule_id: String)
## El profesor acepta el trato que ofrece el alumno (casos TRA).
signal deal_accepted(case_id: String)
## Respuesta al soborno que intenta el alumno tras el veredicto.
signal bribe_answered(case_id: String, accepted: bool)
## El alumno llama al coordinador. backed_player: el coordinador da la razón al profesor.
signal coordinator_called(case_id: String, backed_player: bool)
## Cambio de estado de ánimo del alumno en la ventanilla.
signal mood_changed(student_id: String, mood: StringName)
@warning_ignore_restore("unused_signal")
