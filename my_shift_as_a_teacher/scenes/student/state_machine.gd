class_name StudentStateMachine
extends Node
## Máquina de estados del ánimo del alumno. Cada hijo es un MoodState (Calmado, Nervioso,
## Indignado, Euforico). Escucha las señales del autoload Events, las traduce a eventos y
## deja que el estado actual decida la transición.

signal state_changed(from: StringName, to: StringName, cause: StringName)

@export var initial_state: MoodState

var current: MoodState
var _states: Dictionary = {}  # StringName -> MoodState
var _student: Student
var _running: bool = false


func setup(student: Student) -> void:
	_student = student
	for child: Node in get_children():
		var state := child as MoodState
		if state:
			state.machine = self
			state.student = student
			_states[state.name] = state
	Events.student_asked.connect(func() -> void: handle(&"asked"))
	Events.exam_corrected.connect(func(_q: int, favorable: bool) -> void:
		handle(&"corrected", {"favorable": favorable}))
	Events.ai_flagged.connect(func(_q: int, is_ai: bool) -> void: handle(&"ai_flagged", {"is_ai": is_ai}))
	Events.rule_cited.connect(func(rule_id: String) -> void:
		handle(&"rule_cited", {"applies": rule_id in _student.failed_rules}))
	Events.deal_accepted.connect(func(_id: String) -> void: handle(&"deal"))
	Events.verdict_given.connect(func(_id: String, verdict: String, _ok: bool) -> void:
		handle(&"verdict", {"approved": verdict == RuleValidator.APTO}))
	Events.bribe_answered.connect(func(_id: String, accepted: bool) -> void:
		handle(&"bribe", {"accepted": accepted}))


## Arranca en el estado indicado (o en initial_state) sin decir ninguna frase.
func start(state_name: StringName = &"") -> void:
	_running = true
	if current:
		current.exit()
	current = _states.get(state_name, initial_state)
	current.enter(&"")
	Events.mood_changed.emit(_student.student_id, current.name)


func stop() -> void:
	_running = false


func handle(event: StringName, data: Dictionary = {}) -> void:
	if not _running or current == null:
		return
	var next: StringName = current.on_event(event, data)
	if next != &"" and next != current.name:
		transition_to(next, event)


func transition_to(state_name: StringName, cause: StringName = &"") -> void:
	if not _states.has(state_name):
		push_error(UiKit.translate("Estado de ánimo desconocido: %s") % state_name)
		return
	var previous: StringName = current.name
	current.exit()
	current = _states[state_name]
	current.enter(previous)
	state_changed.emit(previous, current.name, cause)
	Events.mood_changed.emit(_student.student_id, current.name)


func state_name() -> StringName:
	return current.name if current else &""
