class_name DayManager
extends Node
## Recorre los casos en el orden de day.json y lleva el reloj de 9:00 a 14:00.
## No es autoload: solo existe mientras estás en el despacho.

signal case_ready(case_data: Dictionary, index: int, total: int)
signal day_over(reason: String, students_left: int)

@export var day_timer: Timer

var _cases: Array[Dictionary] = []
var _index: int = -1
var _start_min: int = 540
var _end_min: int = 840
var _last_minute: int = -1


func _ready() -> void:
	_cases = ContentDB.day_cases()
	_start_min = _to_minutes(ContentDB.day.get("start", "09:00"))
	_end_min = _to_minutes(ContentDB.day.get("end", "14:00"))
	_index = GameState.start_index - 1
	day_timer.one_shot = true
	day_timer.wait_time = float(ContentDB.day.get("duration_sec", 1200))
	if GameState.demo_mode:
		# El modo demo arranca a media mañana con el tiempo proporcional que queda.
		day_timer.wait_time *= 1.0 - float(GameState.start_index) / maxf(1.0, _cases.size())
		_start_min += int((_end_min - _start_min) * float(GameState.start_index) / maxf(1.0, _cases.size()))
	day_timer.timeout.connect(_on_time_up)


func start() -> void:
	day_timer.start()
	next_case()


func _process(_delta: float) -> void:
	if day_timer.is_stopped():
		return
	var minute: int = current_minute()
	if minute != _last_minute:
		_last_minute = minute
		Events.clock_changed.emit(minute)


func current_minute() -> int:
	var t: float = 1.0 - day_timer.time_left / day_timer.wait_time
	return _start_min + int((_end_min - _start_min) * t)


func next_case() -> void:
	var reason: String = GameState.game_over_reason()
	if not reason.is_empty():
		_finish(reason, _cases.size() - _index - 1)
		return
	_index += 1
	if _index >= _cases.size():
		_finish("completada", 0)
		return
	var c: Dictionary = _cases[_index]
	Events.case_started.emit(c)
	case_ready.emit(c, _index, _cases.size())


func _on_time_up() -> void:
	# A las 14:00 el alumno actual y los que esperan se van sin revisar.
	_finish("hora", _cases.size() - _index)


func _finish(reason: String, students_left: int) -> void:
	day_timer.stop()
	set_process(false)
	day_over.emit(reason, maxi(students_left, 0))


static func _to_minutes(hhmm: String) -> int:
	var parts: PackedStringArray = hhmm.split(":")
	return int(parts[0]) * 60 + int(parts[1])


static func format_clock(minutes: int) -> String:
	return "%02d:%02d" % [floori(minutes / 60.0), minutes % 60]
