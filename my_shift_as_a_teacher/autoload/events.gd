extends Node
## Autoload "Events": señales globales para que HUD, sonido y otras pantallas
## no dependan directamente del despacho.

@warning_ignore_start("unused_signal")
signal case_started(case_data: Dictionary)
signal verdict_given(case_id: String, verdict: String, correct: bool)
signal metrics_changed(reputation: int, surveys: int, warnings: int)
signal clock_changed(minutes_since_midnight: int)
signal day_ended(reason: String)
@warning_ignore_restore("unused_signal")
