extends Control
## Despacho: aquí se juega la jornada. Coloca los documentos de cada alumno en la mesa,
## gestiona el diálogo, los sellos y pasa al siguiente alumno.

const PORTRAITS: Texture2D = preload("res://assets/alumnos.jpg")
const CROMA: Shader = preload("res://assets/croma.gdshader")
const ATLAS_COLS: int = 6
const CELL := Vector2(2752.0 / 6.0, 384.0)
const ENTER_TIME: float = 0.35

@onready var _clock: Label = %ClockLabel
@onready var _counter: Label = %CounterLabel
@onready var _metrics: Label = %MetricsLabel
@onready var _portrait: TextureRect = %Portrait
@onready var _name: Label = %NameLabel
@onready var _speech_panel: PanelContainer = %Speech
@onready var _speech: Label = %SpeechLabel
@onready var _ask: Button = %AskButton
@onready var _deal: Button = %DealButton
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
var _ask_index: int = 0
var _asked: bool = false
var _deal_accepted: bool = false
var _stamped: bool = false
var _croma := ShaderMaterial.new()


func _ready() -> void:
	theme = UiKit.build_theme()
	_croma.shader = CROMA
	_style_static_ui()
	_place_permanent_docs()
	_ask.pressed.connect(_on_ask)
	_deal.pressed.connect(_on_deal)
	_approve.pressed.connect(_stamp.bind(RuleValidator.APTO))
	_fail.pressed.connect(_stamp.bind(RuleValidator.NO_APTO))
	_next.pressed.connect(_on_next)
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
	_ask_index = 0
	_asked = false
	_deal_accepted = false
	_stamped = false
	var student: Dictionary = ContentDB.student(c["student"])
	_counter.text = "ALUMNO %d/%d" % [index + 1, total]
	_queue.text = "EN LA PUERTA: %d" % (total - index - 1)
	_name.text = student.get("name", "?")
	_set_portrait(int(student.get("portrait", 0)))
	_say("\n".join(c["dialogue"].get("enter", [])))
	_ask.disabled = (c["dialogue"].get("ask", []) as Array).is_empty()
	_deal.visible = not String(c.get("offer", "")).is_empty()
	_deal.disabled = false
	_deal.text = "ACEPTAR TRATO"
	_approve.disabled = false
	_fail.disabled = false
	_next.visible = false
	_place_case_docs(c, student)
	_update_debug()
	# El alumno entra en la ventanilla.
	_portrait.modulate.a = 0.0
	_portrait.position.x = -40.0
	var tw := create_tween().set_parallel()
	tw.tween_property(_portrait, "modulate:a", 1.0, ENTER_TIME)
	tw.tween_property(_portrait, "position:x", 2.0, ENTER_TIME).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _on_ask() -> void:
	var lines: Array = _case["dialogue"].get("ask", [])
	if _ask_index >= lines.size():
		return
	_say(lines[_ask_index])
	_ask_index += 1
	_asked = true
	_ask.disabled = _ask_index >= lines.size()


func _on_deal() -> void:
	_deal_accepted = true
	_deal.disabled = true
	_deal.text = "TRATO ACEPTADO"
	_say("Trato hecho, profe. Usted no ha visto nada.")


func _stamp(verdict: String) -> void:
	if _stamped or _case.is_empty():
		return
	_stamped = true
	_approve.disabled = true
	_fail.disabled = true
	_ask.disabled = true
	_deal.disabled = true
	GameState.register_verdict(_case, verdict, _asked, _deal_accepted)
	var approved: bool = verdict == RuleValidator.APTO
	var lines: Array = _case["dialogue"].get("approved" if approved else "failed", [])
	_say("\n".join(lines))
	_stamp_mark(approved)
	_next.visible = true


func _on_next() -> void:
	if not _stamped:
		return
	_next.visible = false
	var tw := create_tween()
	tw.tween_property(_portrait, "modulate:a", 0.0, ENTER_TIME)
	await tw.finished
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
	var photo := _portrait_texture(int(student.get("portrait", 0)))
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
	mark.add_child(UiKit.label("APTO" if approved else "NO APTO", &"title", 16, UiKit.GREEN if approved else UiKit.RED))
	mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mark.rotation_degrees = -8.0
	_exam_doc.overlay.add_child(mark)
	mark.position = Vector2(96, 40)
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


func _set_portrait(index: int) -> void:
	_portrait.texture = _portrait_texture(index)
	# La mitad superior del atlas tiene fondo verde: se recorta con el shader de croma.
	_portrait.material = _croma if index < 12 else null


func _portrait_texture(index: int) -> AtlasTexture:
	var t := AtlasTexture.new()
	t.atlas = PORTRAITS
	t.region = Rect2(Vector2(index % ATLAS_COLS, floori(index / float(ATLAS_COLS))) * CELL, CELL)
	t.filter_clip = true
	return t


func _on_metrics(reputation: int, surveys: int, warnings: int) -> void:
	_metrics.text = "REPUTACIÓN %d   ENCUESTAS %d   AVISOS %d" % [reputation, surveys, warnings]


func _update_debug() -> void:
	var r: Dictionary = RuleValidator.evaluate(_case, ContentDB.rules(), ContentDB.exam["key"])
	_debug.text = "[F1] %s · esperado %s · %s · %s" % [
		_case["id"], r["verdict"], ", ".join(_case["casuisticas"]), " · ".join(r["reasons"])]


func _style_static_ui() -> void:
	_portrait.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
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
