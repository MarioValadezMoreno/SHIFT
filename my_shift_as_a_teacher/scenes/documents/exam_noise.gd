class_name ExamNoise
extends Control
## Ruido visual del examen (tachones y café) que genera ExamGenerator. Se dibuja encima del
## papel, solo sobre el texto de las preguntas del test, y no captura el ratón.

const COFFEE := Color(0.42, 0.26, 0.12)
const SCRIBBLE := Color(0.184, 0.29, 0.478, 0.85)  # UiKit.BLUE_INK con algo de transparencia

var _noise: Array = []
var _rows: Array[Control] = []
var _body: Control


func setup(noise: Array, rows: Array[Control], body: Control) -> void:
	_noise = noise
	_rows = rows
	_body = body
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.resized.connect(queue_redraw)
	(body as Container).sort_children.connect(queue_redraw)


func _draw() -> void:
	if _body == null:
		return
	var width: float = _body.size.x
	for n: Dictionary in _noise:
		var row_index: int = n["row"]
		if row_index < 0 or row_index >= _rows.size():
			continue
		var row: Control = _rows[row_index]
		var top_left: Vector2 = _body.position + row.position - position
		var y: float = top_left.y + row.size.y * 0.5
		match n["kind"]:
			"coffee":
				_draw_coffee(Vector2(top_left.x + width * float(n["x"]), y), n["r"])
			"scribble":
				_draw_scribble(top_left.x + width * float(n["x"]), width * float(n["w"]), y, row.size.y, n["seed"])


func _draw_coffee(center: Vector2, r: float) -> void:
	# Cerco de taza: relleno muy tenue y un anillo más oscuro, sin tapar el texto.
	draw_circle(center, r, Color(COFFEE, 0.12))
	draw_arc(center, r, 0.0, TAU, 32, Color(COFFEE, 0.35), 1.5)
	draw_arc(center, r - 1.5, 0.3, TAU - 0.9, 24, Color(COFFEE, 0.2), 1.0)


func _draw_scribble(x: float, w: float, y: float, h: float, noise_seed: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = noise_seed
	var points := PackedVector2Array()
	var steps: int = maxi(4, int(w / 3.0))
	for i: int in steps + 1:
		var px: float = x + w * i / steps
		var py: float = y + (h * 0.35 if i % 2 == 0 else -h * 0.35) + rng.randf_range(-1.0, 1.0)
		points.append(Vector2(px, py).round())
	draw_polyline(points, SCRIBBLE, 1.0)
