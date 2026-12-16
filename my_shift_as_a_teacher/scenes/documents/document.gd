class_name Document
extends PanelContainer
## Papel de la mesa: se arrastra con el ratón, sube encima de los demás al cogerlo
## y no sale de la mesa (su padre).

signal picked(doc: Document)
signal dropped(doc: Document)

var paper_color: Color = UiKit.PAPER
var _dragging: bool = false
var _grab_offset: Vector2 = Vector2.ZERO
var body: VBoxContainer
## Capa libre encima del papel (sellos, marcas): no la recoloca ningún Container.
var overlay: Control


func _init(title: String, width: int, color: Color = UiKit.PAPER) -> void:
	paper_color = color
	custom_minimum_size.x = width
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_MOVE
	var style := UiKit.box(color, UiKit.PAPER_DARK, 1, 4)
	style.shadow_color = Color(0, 0, 0, 0.35)
	style.shadow_offset = Vector2(2, 2)
	style.shadow_size = 1
	add_theme_stylebox_override(&"panel", style)
	body = VBoxContainer.new()
	body.add_theme_constant_override(&"separation", 1)
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(body)
	overlay = Control.new()
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(overlay)
	if not title.is_empty():
		body.add_child(UiKit.label(title, &"head", 8, UiKit.INK_SOFT))
		body.add_child(_rule())


func add_line(text: String, color: Color = UiKit.INK, kind: StringName = &"body", size: int = 8, wrap: bool = false) -> Label:
	var l := UiKit.label(text, kind, size, color, wrap)
	body.add_child(l)
	return l


func add_rule() -> void:
	body.add_child(_rule())


func _rule() -> ColorRect:
	var r := ColorRect.new()
	r.color = UiKit.PAPER_LINE
	r.custom_minimum_size.y = 1
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r


func _gui_input(event: InputEvent) -> void:
	var button := event as InputEventMouseButton
	if button and button.button_index == MOUSE_BUTTON_LEFT:
		_dragging = button.pressed
		if _dragging:
			_grab_offset = get_global_mouse_position() - global_position
			move_to_front()  # el papel cogido queda encima del resto
			picked.emit(self)
		else:
			dropped.emit(self)
		accept_event()
	elif event is InputEventMouseMotion and _dragging:
		global_position = _clamped(get_global_mouse_position() - _grab_offset)
		accept_event()


## Mantiene el documento dentro de la mesa (el padre).
func _clamped(pos: Vector2) -> Vector2:
	var desk: Rect2 = (get_parent() as Control).get_global_rect()
	return pos.clamp(desk.position, desk.end - size).round()
