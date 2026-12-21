extends Node
## Autoload "GameState": métricas de la jornada, flags narrativos, resultados por alumno,
## game over, finales y cambio de pantalla.

const TITLE_SCENE := "res://scenes/title/title_screen.tscn"
const OFFICE_SCENE := "res://scenes/office/office.tscn"
const ENDING_SCENE := "res://scenes/ending/ending.tscn"

var reputation: int = 60
var surveys: int = 60
var warnings: int = 0
var deals: int = 0
var bribed: Dictionary = {}  # id del alumno -> true si se le aceptó un soborno
var coordinator_calls: int = 0
var coordinator_overruled: int = 0
var flags: Dictionary = {}  # flag -> true
var results: Array[Dictionary] = []
var unattended: int = 0
var demo_mode: bool = false
var start_index: int = 0
var end_reason: String = ""


func new_game(demo: bool = false) -> void:
	var b: Dictionary = ContentDB.balance
	reputation = int(b.get("start_reputation", 60))
	surveys = int(b.get("start_surveys", 60))
	warnings = 0
	deals = 0
	bribed.clear()
	coordinator_calls = 0
	coordinator_overruled = 0
	flags.clear()
	results.clear()
	unattended = 0
	end_reason = ""
	demo_mode = demo
	start_index = int(ContentDB.day.get("demo_start_index", 0)) if demo else 0
	get_tree().change_scene_to_file(OFFICE_SCENE)


func go_to_title() -> void:
	get_tree().change_scene_to_file(TITLE_SCENE)


## F11 alterna entre ventana y pantalla completa en cualquier pantalla.
func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key and key.pressed and not key.echo and key.keycode == KEY_F11:
		toggle_fullscreen()
		get_viewport().set_input_as_handled()


func toggle_fullscreen() -> void:
	var fullscreen: bool = DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if fullscreen else DisplayServer.WINDOW_MODE_FULLSCREEN)


## Registra el sello del jugador, aplica el balance y los efectos narrativos.
## Devuelve el resultado del validador con "correct" añadido.
func register_verdict(c: Dictionary, player_verdict: String, asked: bool, deal_accepted: bool) -> Dictionary:
	var b: Dictionary = ContentDB.balance
	var result: Dictionary = RuleValidator.evaluate(c, ContentDB.rules(), ContentDB.exam["key"])
	var correct: bool = player_verdict == result["verdict"]
	if correct:
		_add_reputation(int(b.get("correct_reputation", 3)))
	else:
		warnings += 1
		if warnings > int(b.get("free_warnings", 2)):
			_add_reputation(int(b.get("warning_reputation", -8)))
	if player_verdict == RuleValidator.APTO:
		_add_surveys(int(b.get("approve_surveys", 4)))
	else:
		_add_surveys(int(b.get("fail_surveys", -3)))
	if asked:
		_add_surveys(int(b.get("ask_surveys", 1)))

	var effects: Dictionary = c.get("effects", {})
	_apply_effect(effects.get("approved" if player_verdict == RuleValidator.APTO else "failed", {}))
	if deal_accepted:
		deals += 1
		_apply_effect(effects.get("deal", {}))

	results.append({
		"case_id": c["id"],
		"student": c["student"],
		"player": player_verdict,
		"expected": result["verdict"],
		"correct": correct,
		"reasons": result["reasons"],
		"final_grade": result["final_grade"],
	})
	Events.verdict_given.emit(c["id"], player_verdict, correct)
	_emit_metrics()
	return result.merged({"correct": correct})


## El alumno intenta sobornar tras el veredicto (árbol de comportamiento). Aceptar resta
## reputación al momento aunque suba las encuestas.
func answer_bribe(c: Dictionary, accepted: bool) -> void:
	if accepted:
		var b: Dictionary = ContentDB.balance
		bribed[c["student"]] = true
		_add_reputation(int(b.get("bribe_reputation", -10)))
		_add_surveys(int(b.get("bribe_surveys", 3)))
		flags["soborno_" + String(c["student"])] = true
		_emit_metrics()
	Events.bribe_answered.emit(c["id"], accepted)


## El alumno llama al coordinador. Si el sello se ajusta a la normativa, te respalda;
## si no, consta un aviso más. Devuelve true si te da la razón.
func coordinator_review(c: Dictionary, player_correct: bool) -> bool:
	var b: Dictionary = ContentDB.balance
	coordinator_calls += 1
	if player_correct:
		_add_reputation(int(b.get("coordinator_backed_reputation", 2)))
	else:
		coordinator_overruled += 1
		warnings += 1
		_add_reputation(int(b.get("coordinator_overruled_reputation", -5)))
	Events.coordinator_called.emit(c["id"], player_correct)
	_emit_metrics()
	return player_correct


## Comprueba los dos game over. Devuelve el motivo o "" si se sigue jugando.
func game_over_reason() -> String:
	var limit: int = int(ContentDB.balance.get("game_over_below", 20))
	if reputation < limit:
		return "expediente"
	if surveys < limit:
		return "encuestas"
	return ""


## Cierra la jornada: alumnos sin atender, auditoría de las 14:00 y pantalla final.
func end_day(reason: String, students_left: int) -> void:
	var b: Dictionary = ContentDB.balance
	unattended = students_left
	_add_surveys(int(b.get("unattended_surveys", -5)) * students_left)
	if deals > 0:
		_add_reputation(int(b.get("deal_audit_reputation", -20)) * deals)
	end_reason = reason
	Events.day_ended.emit(reason)
	get_tree().change_scene_to_file(ENDING_SCENE)


## Nota de la jornada sobre 10: aciertos frente a alumnos de la jornada.
func day_grade() -> float:
	var total: int = ContentDB.day_cases().size() - start_index
	if total <= 0:
		return 0.0
	var hits: int = results.filter(func(r: Dictionary) -> bool: return r["correct"]).size()
	return snappedf(10.0 * hits / total, 0.1)


func hits() -> int:
	return results.filter(func(r: Dictionary) -> bool: return r["correct"]).size()


func ending() -> Dictionary:
	var limit: int = int(ContentDB.balance.get("good_ending_min", 50))
	if end_reason == "expediente":
		return {"title": UiKit.translate("Expediente abierto"), "text": UiKit.translate("El departamento revisa tus revisiones. La reputación ha caído por debajo de 20 y te apartan de la asignatura.")}
	if end_reason == "encuestas":
		return {"title": UiKit.translate("Asignatura retirada"), "text": UiKit.translate("Las encuestas docentes se hunden por debajo de 20. El decanato reasigna tu grupo a otra persona.")}
	if reputation >= limit and surveys >= limit:
		return {"title": UiKit.translate("Revisión con criterio"), "text": UiKit.translate("Te renuevan el contrato y los alumnos siguen pidiendo tutoría. Lo más difícil: cumplir la norma sin perder a nadie.")}
	if reputation >= surveys:
		return {"title": UiKit.translate("Plaza fija, despacho vacío"), "text": UiKit.translate("El departamento te renueva. Ningún alumno vuelve a pedirte tutoría.")}
	return {"title": UiKit.translate("El profe de los aprobados"), "text": UiKit.translate("Los alumnos te adoran. El departamento te asigna el grupo de las 8:00 en el campus más lejano.")}


## Líneas de epílogo según los flags de los alumnos con historia.
func epilogue() -> PackedStringArray:
	var lines: PackedStringArray = []
	if flags.has("alex_regalado"):
		lines.append(UiKit.translate("Álex aprobó por siete centésimas y se lo contó a toda la promoción."))
	elif flags.has("alex_suspendido"):
		lines.append(UiKit.translate("Álex aprobó en la extraordinaria con un 6,2. Dice que fue gracias a usted."))
	if flags.has("bruno_trato"):
		lines.append(UiKit.translate("La web del grupo de investigación salió con modo oscuro. La auditoría también."))
	if flags.has("hugo_queja"):
		lines.append(UiKit.translate("La queja colectiva de Hugo llegó al decanato con 40 firmas."))
	if flags.has("teo_aprobado"):
		lines.append(UiKit.translate("Teo aprobó. Su madre ya está en casa."))
	elif flags.has("teo_suspendido"):
		lines.append(UiKit.translate("Teo aprobó en la extraordinaria. Su madre ya está en casa."))
	return lines


func _apply_effect(effect: Dictionary) -> void:
	if effect.is_empty():
		return
	if effect.get("if", "") == "majority_failed" and not _majority_failed():
		return
	_add_surveys(int(effect.get("surveys", 0)))
	_add_reputation(int(effect.get("reputation", 0)))
	for flag: String in effect.get("flags", []):
		flags[flag] = true


func _majority_failed() -> bool:
	var failed: int = results.filter(func(r: Dictionary) -> bool: return r["player"] == RuleValidator.NO_APTO).size()
	return failed * 2 > results.size()


func _add_reputation(delta: int) -> void:
	reputation = clampi(reputation + delta, 0, 100)


func _add_surveys(delta: int) -> void:
	surveys = clampi(surveys + delta, 0, 100)


func _emit_metrics() -> void:
	Events.metrics_changed.emit(reputation, surveys, warnings)
