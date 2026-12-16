extends Node
## Partida completa automática: menú -> despacho (16 alumnos) -> pantalla final.
## Sella cada caso con el veredicto correcto y comprueba que la jornada acaba con un 10.
## Ejecutar: godot --headless --path . res://tests/test_playthrough.tscn
## Con "-- --capture=DIR" (sin --headless) guarda capturas de pantalla en DIR.

var _capture_dir: String = ""
var _shot: int = 0


func _ready() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--capture="):
			_capture_dir = arg.trim_prefix("--capture=")
			DirAccess.make_dir_recursive_absolute(_capture_dir)
	_run.call_deferred()


func _run() -> void:
	# Este nodo es la escena actual: al cambiar de escena se liberaría. Se cuelga de la raíz
	# y se deja como escena actual un nodo vacío para poder seguir controlando la partida.
	var placeholder := Node.new()
	get_tree().root.add_child(placeholder)
	get_tree().current_scene = placeholder
	reparent(get_tree().root)
	get_tree().change_scene_to_file(GameState.TITLE_SCENE)
	await _frames(10)
	await _capture("menu")
	GameState.new_game(false)
	await _frames(10)
	var cases: Array[Dictionary] = ContentDB.day_cases()
	# Seguro contra cuelgues: si la partida no acaba en 120 s, el test falla.
	get_tree().create_timer(120.0).timeout.connect(_fail.bind("tiempo agotado"))
	for i: int in cases.size():
		var office: Node = get_tree().current_scene
		if office == null or office.name != "Office":
			_fail("no estoy en el despacho en el alumno %d" % (i + 1))
			return
		var c: Dictionary = cases[i]
		await _frames(30)
		if i in [0, 3, 6, 12]:
			office._on_ask()
			await _frames(40)
			await _capture("alumno_%02d" % (i + 1))
		var expected: String = RuleValidator.evaluate(c, ContentDB.rules(), ContentDB.exam["key"])["verdict"]
		office._stamp(expected)
		await _frames(20)
		if i in [0, 3, 6, 12]:
			await _capture("alumno_%02d_sello" % (i + 1))
		office._on_next()
		var office_ref: WeakRef = weakref(office)
		await _wait_until(func() -> bool:
			var o: Node = office_ref.get_ref()
			return o == null or get_tree().current_scene != o or o._case["id"] != c["id"])
	await _frames(10)
	var ending: Node = get_tree().current_scene
	if ending == null or ending.name != "Ending":
		_fail("la partida no llegó a la pantalla final")
		return
	await _capture("final")
	var grade: float = GameState.day_grade()
	print("Nota de la jornada: %s · aciertos %d/16 · reputación %d · encuestas %d · avisos %d · final: %s" % [
		UiKit.num(grade), GameState.hits(), GameState.reputation, GameState.surveys, GameState.warnings, GameState.ending()["title"]])
	if is_equal_approx(grade, 10.0) and GameState.hits() == 16:
		print("OK partida completa")
		get_tree().quit(0)
	else:
		_fail("se esperaba un 10 con 16 aciertos")


## Espera (en tiempo real, los tweens no van por fotogramas) hasta que se cumpla la condición.
func _wait_until(condition: Callable) -> void:
	while not condition.call():
		await get_tree().create_timer(0.05).timeout


func _frames(n: int) -> void:
	for _i: int in n:
		await get_tree().process_frame


func _capture(label: String) -> void:
	if _capture_dir.is_empty():
		return
	await RenderingServer.frame_post_draw
	_shot += 1
	var path: String = _capture_dir.path_join("%02d_%s.png" % [_shot, label])
	get_viewport().get_texture().get_image().save_png(path)


func _fail(message: String) -> void:
	print("FAIL " + message)
	get_tree().quit(1)
