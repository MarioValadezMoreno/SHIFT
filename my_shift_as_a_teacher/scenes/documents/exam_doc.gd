class_name ExamDoc
extends Document
## Examen corregido. Clic en una pregunta del test: el profesor la recorrige (1 <-> 0).
## Clic en una respuesta corta: la anula por IA (vale 0). La calculadora usa estas correcciones.

signal changed

var _exam: Dictionary
var _overrides: Dictionary = {}  # q -> puntos que pone el profesor
var _struck: Dictionary = {}  # q -> true si se anula por IA
var _value_labels: Dictionary = {}  # q -> Label con la corrección del profesor
var _answer_labels: Dictionary = {}  # q -> Label de la respuesta corta
var _test_rows: Array[Control] = []


func _init(exam: Dictionary) -> void:
	super(UiKit.translate("EXAMEN · DESARROLLO DE VIDEOJUEGOS"), 200)
	_exam = exam
	add_line("%s   %s" % [exam["name"], exam["student_id"]], UiKit.BLUE_INK)
	add_rule()
	for q: Dictionary in exam["test"]:
		_add_test_row(q)
	add_rule()
	for q: Dictionary in exam["short"]:
		_add_short_row(q)
	add_rule()
	var total := HBoxContainer.new()
	total.mouse_filter = Control.MOUSE_FILTER_IGNORE
	total.add_child(UiKit.label("TOTAL", &"head", 8, UiKit.INK_SOFT))
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	total.add_child(spacer)
	total.add_child(UiKit.label(UiKit.num(exam["total_written"]), &"type", 16, UiKit.RED))
	body.add_child(total)
	add_line(UiKit.translate("Clic en una pregunta: recorregir o anular por IA"), UiKit.INK_SOFT, &"body", 8)
	var noise := ExamNoise.new()
	noise.name = "Noise"
	overlay.add_child(noise)
	noise.set_anchors_preset(Control.PRESET_FULL_RECT)
	noise.setup(exam.get("noise", []), _test_rows, body)


## Puntos del examen con las correcciones del profesor.
func player_sum() -> float:
	var total: float = 0.0
	for q: Dictionary in _exam["test"]:
		total += _overrides.get(int(q["q"]), q["awarded"])
	for q: Dictionary in _exam["short"]:
		if not _struck.has(int(q["q"])):
			total += q["awarded"]
	return snappedf(total, 0.01)


func struck_count() -> int:
	return _struck.size()


func _add_test_row(q: Dictionary) -> void:
	var n: int = int(q["q"])
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_STOP
	row.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var text: String = ContentDB.exam["test"][n - 1]["text"]
	row.add_child(UiKit.label("%d. %s" % [n, text.left(34)], &"body", 8, UiKit.INK))
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(spacer)
	row.add_child(UiKit.label("[%s]" % q["marked"], &"body", 8, UiKit.BLUE_INK))
	row.add_child(UiKit.label(" %d" % int(q["awarded"]), &"body", 8, UiKit.RED))
	var mine := UiKit.label("", &"body", 8, UiKit.GREEN_DARK)
	row.add_child(mine)
	_value_labels[n] = mine
	row.gui_input.connect(_on_test_click.bind(n, q))
	body.add_child(row)
	_test_rows.append(row)


func _add_short_row(q: Dictionary) -> void:
	var n: int = int(q["q"])
	var head := HBoxContainer.new()
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var text: String = ContentDB.exam["short"][n - 7]["text"]
	head.add_child(UiKit.label("%d. %s" % [n, text.left(40)], &"body", 8, UiKit.INK))
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head.add_child(spacer)
	head.add_child(UiKit.label(UiKit.num(q["awarded"]), &"body", 8, UiKit.RED))
	body.add_child(head)
	var answer := UiKit.label(q["answer"], &"body", 8, UiKit.BLUE_INK, true)
	answer.custom_minimum_size.x = 190
	answer.mouse_filter = Control.MOUSE_FILTER_STOP
	answer.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	answer.gui_input.connect(_on_short_click.bind(n))
	_answer_labels[n] = answer
	body.add_child(answer)


func _on_test_click(event: InputEvent, n: int, q: Dictionary) -> void:
	if not _is_click(event):
		return
	if _overrides.has(n):
		_overrides.erase(n)
		(_value_labels[n] as Label).text = ""
		Events.exam_corrected.emit(n, float(q["awarded"]) > 0.0)
	else:
		var fixed: float = 1.0 - float(q["awarded"])
		_overrides[n] = fixed
		(_value_labels[n] as Label).text = " >%d" % int(fixed)
		Events.exam_corrected.emit(n, fixed > float(q["awarded"]))
	accept_event()
	changed.emit()


func _on_short_click(event: InputEvent, n: int) -> void:
	if not _is_click(event):
		return
	var answer: Label = _answer_labels[n]
	if _struck.has(n):
		_struck.erase(n)
		answer.add_theme_color_override(&"font_color", UiKit.BLUE_INK)
		answer.text = answer.text.trim_prefix(UiKit.translate("[ANULADA IA] "))
	else:
		_struck[n] = true
		answer.add_theme_color_override(&"font_color", UiKit.PAPER_LINE)
		answer.text = UiKit.translate("[ANULADA IA] ") + answer.text
		Events.ai_flagged.emit(n, _is_ai(n))
	accept_event()
	changed.emit()


func _is_ai(n: int) -> bool:
	for q: Dictionary in _exam["short"]:
		if int(q["q"]) == n:
			return q.get("ai_generated", false)
	return false


func _is_click(event: InputEvent) -> bool:
	var b := event as InputEventMouseButton
	return b != null and b.button_index == MOUSE_BUTTON_LEFT and b.pressed
