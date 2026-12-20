extends Node
## Tests de la IA del alumno y del PCG:
## - ExamGenerator: determinista por semilla, conserva veredicto y reglas incumplidas con 200 sales,
##   la nota cambia entre sales y el ruido no toca la zona de datos.
## - StudentStateMachine: transiciones del ánimo con las señales de Events.
## - StudentBrain: acción elegida por el árbol de comportamiento.
## - DayEvaluation: hoja del árbol de decisión de fin de jornada.
## Ejecutar: godot --headless --path . res://tests/test_ai.tscn

const STUDENT_SCENE: PackedScene = preload("res://scenes/student/student.tscn")

var _failures: int = 0
var _checks: int = 0


func _ready() -> void:
	_test_generator()
	await _test_fsm()
	_test_brain()
	_test_day_evaluation()
	print("\n%d/%d comprobaciones correctas" % [_checks - _failures, _checks])
	get_tree().quit(1 if _failures > 0 else 0)


func _test_generator() -> void:
	var rules: Array = ContentDB.rules()
	var key: Dictionary = ContentDB.exam["key"]
	var generated: int = 0
	var varied: int = 0
	for id: String in ContentDB.raw_cases:
		var raw: Dictionary = ContentDB.raw_cases[id]
		var original: Dictionary = RuleValidator.evaluate(raw, rules, key)
		var a: Dictionary = ExamGenerator.generate(raw, rules, key, 0)
		var b: Dictionary = ExamGenerator.generate(raw, rules, key, 0)
		_check(a == b, "%s: misma semilla, mismo examen" % id)
		var grades: Dictionary = {}
		var broken: int = 0
		for salt: int in 200:
			var g: Dictionary = ExamGenerator.generate(raw, rules, key, salt)
			var r: Dictionary = RuleValidator.evaluate(g, rules, key)
			if r["verdict"] != raw["expected"] or Array(r["failed_rules"]) != Array(original["failed_rules"]) \
					or ExamGenerator.trap_active(g, r, rules) != ExamGenerator.trap_active(raw, original, rules):
				broken += 1
			grades[r["exam_grade"]] = true
			for n: Dictionary in g["documents"]["exam"]["noise"]:
				var right: float = float(n["x"]) + (float(n.get("w", 0.0)) if n["kind"] == "scribble" else float(n["r"]) / 200.0)
				if right > ExamGenerator.SAFE_RIGHT or float(n["x"]) < ExamGenerator.SAFE_LEFT:
					broken += 1
		_check(broken == 0, "%s: 200 sales conservan el caso y el ruido respeta los datos (%d fallos)" % [id, broken])
		if a["pcg"]["generated"]:
			generated += 1
		if grades.size() > 1:
			varied += 1
		print("     %-22s notas distintas con 200 sales: %d · %s" % [id, grades.size(), a["pcg"]])
	_check(generated >= 12, "al menos 12 casos generados con la semilla por defecto (%d)" % generated)
	_check(varied >= 12, "al menos 12 casos cambian de nota con la sal (%d)" % varied)


func _test_fsm() -> void:
	var student: Student = STUDENT_SCENE.instantiate()
	add_child(student)
	await get_tree().process_frame
	var cases: Dictionary = ContentDB.cases
	# Vera (agresiva, IA): empieza calmada; anularle la IA la indigna; aprobarla la pone eufórica.
	var vera: Dictionary = cases["04_vera_ia"]
	student.enter(vera, RuleValidator.evaluate(vera, ContentDB.rules(), ContentDB.exam["key"]))
	_check(student.mood() == MoodState.CALMADO, "Vera empieza Calmado")
	Events.ai_flagged.emit(7, true)
	_check(student.mood() == MoodState.INDIGNADO, "Vera agresiva + IA anulada -> Indignado")
	Events.exam_corrected.emit(4, true)
	_check(student.mood() == MoodState.CALMADO, "corrección a favor -> Calmado")
	Events.verdict_given.emit(vera["id"], RuleValidator.APTO, false)
	_check(student.mood() == MoodState.EUFORICO, "APTO -> Euforico")
	# Alex (desesperado, SUP): empieza nervioso; señalar una regla que no le afecta le calma.
	var alex: Dictionary = cases["02_alex"]
	student.enter(alex, RuleValidator.evaluate(alex, ContentDB.rules(), ContentDB.exam["key"]))
	_check(student.mood() == MoodState.NERVIOSO, "Alex (SUP) empieza Nervioso")
	Events.rule_cited.emit("identidad")
	_check(student.mood() == MoodState.CALMADO, "regla que no aplica -> Calmado")
	Events.rule_cited.emit("nota_con_practicas")
	_check(student.mood() == MoodState.NERVIOSO, "regla que sí aplica -> Nervioso")
	Events.verdict_given.emit(alex["id"], RuleValidator.NO_APTO, true)
	_check(student.mood() == MoodState.NERVIOSO, "desesperado + NO APTO -> Nervioso")
	_check(student.animation_player.current_animation == &"nervioso", "la animación sigue al estado")
	Events.bribe_answered.emit(alex["id"], false)
	_check(student.mood() == MoodState.INDIGNADO, "soborno rechazado -> Indignado")
	# Fuera de la ventanilla no reacciona.
	student.leave()
	Events.exam_corrected.emit(1, true)
	_check(student.mood() == MoodState.INDIGNADO, "tras leave() ignora las señales")
	student.queue_free()


func _test_brain() -> void:
	var base := {"approved": false, "correct": true, "personality": "tranquilo", "mood": MoodState.CALMADO,
		"deal_accepted": false, "already_bribed": false}
	_check(_act(base, {"approved": true}) == StudentBrain.ACEPTAR, "aprobado -> aceptar")
	_check(_act(base, {}) == StudentBrain.ACEPTAR, "tranquilo calmado suspendido -> aceptar")
	_check(_act(base, {"mood": MoodState.NERVIOSO}) == StudentBrain.PROTESTAR, "tranquilo nervioso -> protestar")
	_check(_act(base, {"personality": "desesperado", "mood": MoodState.NERVIOSO}) == StudentBrain.SOBORNAR, "desesperado nervioso -> sobornar")
	_check(_act(base, {"personality": "desesperado", "mood": MoodState.NERVIOSO, "already_bribed": true}) == StudentBrain.PROTESTAR, "ya sobornó -> protestar")
	_check(_act(base, {"personality": "desesperado", "mood": MoodState.NERVIOSO, "deal_accepted": true}) == StudentBrain.PROTESTAR, "con trato -> protestar")
	_check(_act(base, {"personality": "agresivo", "mood": MoodState.INDIGNADO}) == StudentBrain.COORDINADOR, "agresivo indignado -> coordinador")
	_check(_act(base, {"personality": "desesperado", "correct": false}) == StudentBrain.COORDINADOR, "suspenso injusto -> coordinador")
	_check(_act(base, {"correct": false}) == StudentBrain.ACEPTAR, "tranquilo no reclama")


func _test_day_evaluation() -> void:
	var base := {"hits": 16, "total": 16, "bribes": 0, "overruled": 0, "unattended": 0}
	_check(DayEvaluation.evaluate(base).begins_with("Revisión ejemplar"), "evaluación: 16/16 limpio")
	_check(DayEvaluation.evaluate(base.merged({"bribes": 1}, true)).begins_with("Buen ojo"), "evaluación: soborno con aciertos")
	_check(DayEvaluation.evaluate(base.merged({"hits": 10, "unattended": 3}, true)).begins_with("Lento"), "evaluación: sin atender")
	_check(DayEvaluation.evaluate(base.merged({"hits": 5}, true)).begins_with("Necesita"), "evaluación: pocos aciertos")


func _act(base: Dictionary, over: Dictionary) -> String:
	var bb: Dictionary = StudentBrain.decide(base.merged(over, true))
	return bb["action"]


func _check(ok: bool, what: String) -> void:
	_checks += 1
	if not ok:
		_failures += 1
	print("%s %s" % ["OK  " if ok else "FAIL", what])
