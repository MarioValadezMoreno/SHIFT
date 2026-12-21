class_name RulebookDoc
extends Document
## Normativa del departamento: las reglas activas de la jornada, una línea cada una.
## Clic en una regla: se la señalas al alumno (Events.rule_cited) y su ánimo reacciona.

const RULE_TEXT := {
	"nota_con_practicas": "NOTA: final = 0,7 x examen + 0,3 x prácticas. APTO si final >= 5 y examen >= 4.",
	"ia_anula": "IA: una respuesta hecha con IA vale 0. Recalcula la nota.",
	"identidad": "IDENTIDAD: nombre y matrícula del examen = ficha. Si no, NO APTO.",
	"asistencia_minima": "ASISTENCIA: menos del 80 % es NO APTO salvo justificante oficial que cubra todas las faltas.",
}


func _init(rules: Array) -> void:
	super(UiKit.translate("NORMATIVA DEL DEPARTAMENTO"), 150, Color("#b9c4c9"))
	for rule: Dictionary in rules:
		var line: Label = add_line("· " + tr(RULE_TEXT.get(rule["id"], rule["id"])), UiKit.INK, &"body", 8, true)
		line.custom_minimum_size.x = 140
		line.mouse_filter = Control.MOUSE_FILTER_STOP
		line.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		line.tooltip_text = UiKit.translate("Clic: señalarle esta regla al alumno")
		line.gui_input.connect(_on_rule_click.bind(String(rule["id"]), line))
	add_line(UiKit.translate("Clic en una regla: señalársela al alumno"), UiKit.INK_SOFT, &"body", 8)


func _on_rule_click(event: InputEvent, rule_id: String, line: Label) -> void:
	var b := event as InputEventMouseButton
	if b == null or b.button_index != MOUSE_BUTTON_LEFT or not b.pressed:
		return
	accept_event()
	Events.rule_cited.emit(rule_id)
	line.add_theme_color_override(&"font_color", UiKit.RED_DARK)
	create_tween().tween_callback(line.add_theme_color_override.bind(&"font_color", UiKit.INK)).set_delay(0.6)
