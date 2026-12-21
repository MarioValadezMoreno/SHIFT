extends Control
## Despacho: aquí se juega la jornada. Coloca los documentos de cada alumno en la mesa,
## gestiona el diálogo, los sellos y pasa al siguiente alumno.


@onready var _clock: Label = %ClockLabel
@onready var _counter: Label = %CounterLabel
@onready var _metrics: Label = %MetricsLabel
@onready var _student: Student = %Student
@onready var _name: Label = %NameLabel
@onready var _speech_panel: PanelContainer = %Speech
@onready var _speech: Label = %SpeechLabel
@onready var _ask: Button = %AskButton
@onready var _ask2: Button = %AskButton2
@onready var _deal: Button = %DealButton
@onready var _bribe_panel: HBoxContainer = %BribePanel
@onready var _coordinator_note: PanelContainer = %CoordinatorNote
@onready var _coordinator_label: Label = %CoordinatorLabel
@onready var _queue: Label = %QueueLabel
@onready var _desk: Control = %Desk
@onready var _approve: Button = %ApproveStamp
@onready var _fail: Button = %FailStamp
@onready var _next: Button = %NextButton
@onready var _debug: Label = %DebugLabel
@onready var _day: DayManager = %DayManager

var _case: Dictionary = {}
var _case_docs: Array[Document] = []
var _exam_doc: ExamDoc
var _calculator: CalculatorDoc
var _conversation: ConversationTree
var _asked: bool = false
var _deal_accepted: bool = false
var _stamped: bool = false
var _bribe_pending: bool = false
var _reaction: Dictionary = {}


func _ready() -> void:
	theme = UiKit.build_theme()
	_style_static_ui()
	_place_permanent_docs()
	_ask.pressed.connect(_on_ask.bind(0))
	_ask2.pressed.connect(_on_ask.bind(1))
	_deal.pressed.connect(_on_deal)
	_approve.pressed.connect(_stamp.bind(RuleValidator.APTO))
	_fail.pressed.connect(_stamp.bind(RuleValidator.NO_APTO))
	_next.pressed.connect(_on_next)
	%BribeAccept.pressed.connect(_answer_bribe.bind(true))
	%BribeReject.pressed.connect(_answer_bribe.bind(false))
	_student.said.connect(_say)
	_day.case_ready.connect(_on_case_ready)
	_day.day_over.connect(GameState.end_day)
	Events.clock_changed.connect(func(m: int) -> void: _clock.text = DayManager.format_clock(m))
	Events.metrics_changed.connect(_on_metrics)
	_on_metrics(GameState.reputation, GameState.surveys, GameState.warnings)
	_day.start()


func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	match key.keycode:
		KEY_1:
			if not _stamped:
				_stamp(RuleValidator.APTO)
		KEY_2:
			if not _stamped:
				_stamp(RuleValidator.NO_APTO)
		KEY_ENTER, KEY_KP_ENTER:
			if _stamped:
				_on_next()
		KEY_F1:
			if OS.is_debug_build():
				_debug.visible = not _debug.visible
		KEY_ESCAPE:
			GameState.go_to_title()


# --- Cada alumno ---

func _on_case_ready(c: Dictionary, index: int, total: int) -> void:
	_case = c
	_conversation = ConversationTree.new(c["dialogue"].get("tree", []))
	_asked = false
	_deal_accepted = false
	_stamped = false
	var student: Dictionary = ContentDB.student(c["student"])
	_counter.text = UiKit.translate("ALUMNO %d/%d") % [index + 1, total]
	_queue.text = UiKit.translate("EN LA PUERTA: %d") % (total - index - 1)
	_name.text = student.get("name", "?")
	_bribe_pending = false
	_reaction = {}
	_bribe_panel.visible = false
	_coordinator_note.visible = false
	_say("\n".join(c["dialogue"].get("enter", [])))
	_show_questions()
	_deal.visible = not String(c.get("offer", "")).is_empty()
	_deal.disabled = false
	_deal.text = UiKit.translate("ACEPTAR TRATO")
	_approve.disabled = false
	_fail.disabled = false
	_next.visible = false
	_place_case_docs(c, student)
	_student.enter(c, RuleValidator.evaluate(c, ContentDB.rules(), ContentDB.exam["key"]))
	_update_debug()


## Elige la pregunta `index` del árbol (0 o 1). Sin argumento, la primera.
func _on_ask(index: int = 0) -> void:
	if _stamped:
		return
	var answer: String = _conversation.choose(index)
	if answer.is_empty():
		return
	_say(answer)
	_asked = true
	_show_questions()
	Events.student_asked.emit()


## Pone en los botones las preguntas disponibles. Cuando el árbol se acaba, deja uno
## desactivado que lo dice y oculta el otro.
func _show_questions() -> void:
	var options: PackedStringArray = _conversation.options()
	var buttons: Array[Button] = [_ask, _ask2]
	for i: int in buttons.size():
		buttons[i].visible = i < options.size() or (i == 0 and options.is_empty())
		buttons[i].disabled = i >= options.size()
		buttons[i].text = options[i].to_upper() if i < options.size() else UiKit.translate("SIN MÁS PREGUNTAS")


func _on_deal() -> void:
	_deal_accepted = true
	_deal.disabled = true
	_deal.text = UiKit.translate("TRATO ACEPTADO")
	_say(UiKit.translate("Trato hecho, profe. Usted no ha visto nada."))
	Events.deal_accepted.emit(_case["id"])


func _stamp(verdict: String) -> void:
	if _stamped or _case.is_empty():
		return
	_stamped = true
	_approve.disabled = true
	_fail.disabled = true
	_ask.disabled = true
	_ask2.disabled = true
	_deal.disabled = true
	# El veredicto llega a la máquina de estados por Events.verdict_given: el ánimo cambia
	# antes de que el árbol de comportamiento decida la reacción.
	var result: Dictionary = GameState.register_verdict(_case, verdict, _asked, _deal_accepted)
	var approved: bool = verdict == RuleValidator.APTO
	var lines: Array = _case["dialogue"].get("approved" if approved else "failed", []).duplicate()
	_stamp_mark(approved)
	_reaction = _student.react(approved, result["correct"], _deal_accepted)
	match _reaction["action"]:
		StudentBrain.PROTESTAR:
			lines.append(_student.behavior_line("protestar"))
		StudentBrain.SOBORNAR:
			lines.append(_student.behavior_line("sobornar"))
			_bribe_pending = true
			_deal.visible = false
			_bribe_panel.visible = true
		StudentBrain.COORDINADOR:
			lines.append(_student.behavior_line("coordinador"))
			_show_coordinator(GameState.coordinator_review(_case, result["correct"]))
	_say("\n".join(lines))
	_update_debug()
	_next.visible = true


func _answer_bribe(accepted: bool) -> void:
	if not _bribe_pending:
		return
	_bribe_pending = false
	_bribe_panel.visible = false
	GameState.answer_bribe(_case, accepted)
	_say(_student.behavior_line("soborno_aceptado" if accepted else "soborno_rechazado"))


func _show_coordinator(backed: bool) -> void:
	_coordinator_label.text = UiKit.translate("AVISO DEL COORDINADOR\n") + (
		UiKit.translate("Revisado. El dictamen se ajusta a la normativa. Gracias por su rigor.") if backed
		else UiKit.translate("Revisado. El dictamen NO se ajusta a la normativa. Consta un aviso en su expediente."))
	_coordinator_label.add_theme_color_override(&"font_color", UiKit.GREEN_DARK if backed else UiKit.RED_DARK)
	_coordinator_note.visible = true


func _on_next() -> void:
	if not _stamped:
		return
	if _bribe_pending:
		_answer_bribe(false)  # irse sin contestar es rechazarlo
	_next.visible = false
	_coordinator_note.visible = false
	await _student.leave().finished
	_day.next_case()


# --- Mesa y documentos ---

func _place_permanent_docs() -> void:
	_add_doc(RulebookDoc.new(ContentDB.rules()), Vector2(4, 4))
	_add_doc(AnswerKeyDoc.new(ContentDB.exam), Vector2(4, 178))
	_calculator = CalculatorDoc.new()
	_add_doc(_calculator, Vector2(166, 252))


func _place_case_docs(c: Dictionary, student: Dictionary) -> void:
	for doc: Document in _case_docs:
		doc.queue_free()
	_case_docs.clear()
	var docs: Dictionary = c["documents"]
	var photo := Student.portrait_texture(int(student.get("portrait", 0)))
	_case_docs.append(_add_doc(FileDoc.new(docs["file"], photo), Vector2(166, 4)))
	_case_docs.append(_add_doc(TrackingDoc.new(docs["tracking"]), Vector2(166, 86)))
	if docs.has("excuse"):
		_case_docs.append(_add_doc(ExcuseDoc.new(docs["excuse"]), Vector2(170, 150)))
	_exam_doc = ExamDoc.new(docs["exam"])
	_case_docs.append(_add_doc(_exam_doc, Vector2(272, 4)))
	_calculator.bind_case(_exam_doc, docs["tracking"]["practice_grade"], _grade_params())


func _add_doc(doc: Document, pos: Vector2) -> Document:
	_desk.add_child(doc)
	doc.position = pos
	return doc


func _stamp_mark(approved: bool) -> void:
	var mark := PanelContainer.new()
	mark.add_theme_stylebox_override(&"panel", UiKit.box(Color(0, 0, 0, 0), UiKit.GREEN if approved else UiKit.RED, 2, 3))
	mark.add_child(UiKit.label(UiKit.translate("APTO") if approved else UiKit.translate("NO APTO"), &"title", 16, UiKit.GREEN if approved else UiKit.RED))
	mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mark.rotation_degrees = -8.0
	_exam_doc.overlay.add_child(mark)
	mark.position = Vector2(64, 48)
	mark.scale = Vector2(1.6, 1.6)
	create_tween().tween_property(mark, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_BACK)


func _grade_params() -> Dictionary:
	for rule: Dictionary in ContentDB.rules():
		if rule["id"] == "nota_con_practicas":
			return rule.get("params", {})
	return {}


# --- Presentación ---

func _say(text: String) -> void:
	_speech.text = text
	_speech.visible_ratio = 0.0
	create_tween().tween_property(_speech, "visible_ratio", 1.0, 0.02 * text.length())


func _on_metrics(reputation: int, surveys: int, warnings: int) -> void:
	_metrics.text = UiKit.translate("REPUTACIÓN %d   ENCUESTAS %d   AVISOS %d") % [reputation, surveys, warnings]


func _update_debug() -> void:
	var r: Dictionary = RuleValidator.evaluate(_case, ContentDB.rules(), ContentDB.exam["key"])
	_debug.text = UiKit.translate("[F1] %s · esperado %s · %s · %s\nIA: %s · ánimo %s · nota PCG %s%s") % [
		_case["id"], r["verdict"], ", ".join(_case["casuisticas"]), " · ".join(r["reasons"]),
		_student.personality, _student.mood(), UiKit.num(r["exam_grade"], 2),
		"" if _reaction.is_empty() else UiKit.translate(" · árbol: ") + " > ".join(_reaction["trace"])]


func _style_static_ui() -> void:
	_coordinator_note.add_theme_stylebox_override(&"panel", UiKit.box(UiKit.PAPER, UiKit.AMBER, 2, 4))
	_clock.add_theme_font_override(&"font", UiKit.font(&"type"))
	_clock.add_theme_font_size_override(&"font_size", 16)
	_clock.add_theme_color_override(&"font_color", UiKit.AMBER)
	for l: Label in [_counter, _metrics, _queue]:
		l.add_theme_font_override(&"font", UiKit.font(&"head"))
		l.add_theme_font_size_override(&"font_size", 8)
		l.add_theme_color_override(&"font_color", UiKit.TEXT_DIM)
	_name.add_theme_font_override(&"font", UiKit.font(&"head"))
	_name.add_theme_font_size_override(&"font_size", 8)
	_name.add_theme_color_override(&"font_color", UiKit.AMBER)
	_speech_panel.add_theme_stylebox_override(&"panel", UiKit.box(UiKit.PAPER, UiKit.PAPER_DARK, 1, 4))
	_speech.add_theme_color_override(&"font_color", UiKit.INK)
	_debug.add_theme_color_override(&"font_color", Color("#ffde59"))
	_debug.add_theme_color_override(&"font_shadow_color", Color.BLACK)
	_approve.add_theme_stylebox_override(&"normal", UiKit.box(UiKit.GREEN, UiKit.GREEN_DARK, 1))
	_approve.add_theme_stylebox_override(&"hover", UiKit.box(Color("#6a9448"), UiKit.AMBER, 1))
	_fail.add_theme_stylebox_override(&"normal", UiKit.box(UiKit.RED, UiKit.RED_DARK, 1))
	_fail.add_theme_stylebox_override(&"hover", UiKit.box(Color("#bf4d38"), UiKit.AMBER, 1))
	var wood := UiKit.box(UiKit.DESK, UiKit.DESK_EDGE, 1, 0)
	(%DeskTop as ColorRect).color = wood.bg_color
