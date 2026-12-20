extends Control

const Expedientes = preload("res://expedientes.gd")
const Conversacion = preload("res://conversacion.gd")
const ALUMNOS = preload("res://assets/alumnos.jpg")
const PROFESOR = preload("res://assets/profesor.jpg")
const CROMA = preload("res://assets/croma.gdshader")

const FONDO := Color("#12191f")
const PANEL := Color("#202b33")
const BORDE := Color("#3d4c55")
const TEXTO := Color("#f0eee3")
const TENUE := Color("#aebdc1")
const DORADO := Color("#e7bd77")
const PAPEL := Color("#efe3ca")
const TINTA := Color("#282a2b")
const TINTA_SUAVE := Color("#55504a")
const VERDE := Color("#87c8ab")
const ROJO := Color("#eb9d8b")

var mono := SystemFont.new()
var serif := SystemFont.new()
var croma := ShaderMaterial.new()
var pagina: Control
var turno: Array = []
var indice := 0
var resultados: Array[int] = []
var dictamen := -1
var dialogo := ""
var conversacion: Conversacion
var etiqueta_dialogo: Label
var etiqueta_intervencion: Label
var botones_preguntas: Array[Button] = []
var botones_dictamen: Array[Button] = []
var boton_siguiente: Button
var reglas: Control


func _ready() -> void:
	mono.font_names = PackedStringArray(["Consolas", "DejaVu Sans Mono", "monospace"])
	serif.font_names = PackedStringArray(["Georgia", "Liberation Serif", "DejaVu Serif"])
	croma.shader = CROMA
	_reiniciar()


func _draw() -> void:
	draw_rect(Rect2(0, 0, 1440, 900), FONDO)
	for x in range(0, 1440, 32):
		draw_line(Vector2(x, 0), Vector2(x, 900), Color("#172027"))
	for y in range(0, 900, 32):
		draw_line(Vector2(0, y), Vector2(1440, y), Color("#172027"))


func _mostrar_caso() -> void:
	dictamen = -1
	var caso: Dictionary = turno[indice]
	dialogo = caso.entrada
	conversacion = Conversacion.new(caso.arbol)
	_nueva_pagina()
	_cabecera("FILE %02d / %02d" % [indice + 1, turno.size()])
	_panel(pagina, Rect2(32, 121, 1376, 50), Color("#263239"), BORDE, 6)
	_texto(pagina, Rect2(50, 121, 137, 50), "DESK OPEN", 15, DORADO, mono)
	_texto(pagina, Rect2(196, 121, 870, 50), "Review the exam, check the ID against the gradebook and talk to the student before deciding.", 18, TEXTO)
	_boton(pagina, Rect2(1214, 129, 178, 34), "Shift criteria", _abrir_reglas, DORADO, 15)
	_estudiante(caso)
	_examen(caso)
	_documentos(caso)
	_dictamenes()


func _nueva_pagina() -> void:
	if is_instance_valid(pagina):
		remove_child(pagina)
		pagina.queue_free()
	pagina = Control.new()
	pagina.size = Vector2(1440, 900)
	add_child(pagina)
	reglas = null
	botones_preguntas.clear()
	botones_dictamen.clear()
	boton_siguiente = null


func _cabecera(estado: String) -> void:
	_texto(pagina, Rect2(32, 22, 750, 22), "SHIFT 01  /  EXAM REVIEW", 14, DORADO, mono)
	_texto(pagina, Rect2(29, 48, 950, 57), "My Shift as a Teacher", 51, TEXTO, serif)
	_marco_progreso(estado)


func _marco_progreso(estado: String) -> void:
	_panel(pagina, Rect2(1096, 28, 312, 72), PANEL, BORDE, 6)
	_panel(pagina, Rect2(1106, 37, 52, 54), Color("#384752"), BORDE, 4)
	_retrato(pagina, Rect2(1108, 39, 48, 50), PROFESOR, Rect2(405, 146, 565, 590))
	_texto(pagina, Rect2(1175, 39, 221, 23), estado, 16, TEXTO, mono)
	_panel(pagina, Rect2(1176, 74, 211, 5), BORDE)
	var avance := 211.0 * resultados.size() / turno.size()
	if resultados.size() < turno.size():
		_panel(pagina, Rect2(1176 + avance, 74, 211.0 / turno.size(), 5), DORADO)
	if avance > 0.0:
		_panel(pagina, Rect2(1176, 74, avance, 5), VERDE)


func _estudiante(caso: Dictionary) -> void:
	_panel(pagina, Rect2(32, 194, 332, 542), PANEL, BORDE, 7)
	_texto(pagina, Rect2(48, 205, 295, 30), "STUDENT AT THE DESK", 14, DORADO, mono)
	_panel(pagina, Rect2(48, 242, 300, 222), Color("#33474e"), BORDE, 4)
	for x in [57, 134, 211, 288]:
		_panel(pagina, Rect2(x, 253, 52, 190), Color("#344951"), Color("#40565e"), 2)
		_panel(pagina, Rect2(x, 307, 52, 2), Color("#435762"))
	_panel(pagina, Rect2(49, 444, 298, 19), Color("#25363e"))
	_retrato(pagina, Rect2(54, 242, 288, 221), ALUMNOS, _region_alumno(caso.retrato), caso.retrato < 12)
	_texto(pagina, Rect2(49, 470, 298, 39), caso.nombre, 31, TEXTO, serif)
	_panel(pagina, Rect2(48, 515, 300, 145), Color("#172129"), BORDE, 5)
	etiqueta_intervencion = _texto(pagina, Rect2(62, 523, 270, 20), "HANDING OVER THE PAPERS", 12, DORADO, mono)
	etiqueta_dialogo = _texto(pagina, Rect2(62, 550, 272, 103), dialogo, 16, TEXTO, null, true)
	var preguntas := conversacion.ofrecidas()
	botones_preguntas.append(_boton(pagina, Rect2(48, 674, 146, 42), preguntas[0], _preguntar.bind(0), TEXTO, 15))
	botones_preguntas.append(_boton(pagina, Rect2(202, 674, 146, 42), preguntas[1], _preguntar.bind(1), TEXTO, 15))
	for boton in botones_preguntas:
		boton.toggle_mode = true


func _examen(caso: Dictionary) -> void:
	_panel(pagina, Rect2(389, 199, 648, 540), Color("#0d1217"), Color.TRANSPARENT, 7)
	_panel(pagina, Rect2(384, 194, 652, 542), PAPEL, Color("#c8b698"), 7)
	_panel(pagina, Rect2(414, 223, 4, 68), Color("#b16c52"))
	_texto(pagina, Rect2(430, 222, 440, 23), "COMPUTER SCIENCE DEPARTMENT", 14, TINTA_SUAVE, mono)
	_texto(pagina, Rect2(428, 247, 450, 53), "Video Games Exam", 39, TINTA, serif)
	_panel(pagina, Rect2(887, 216, 119, 90), Color("#e5d6b8"), Color("#bfa984"), 5)
	_texto(pagina, Rect2(899, 222, 94, 21), "GRADE / 10", 13, TINTA_SUAVE, mono)
	_texto(pagina, Rect2(898, 244, 98, 53), _decimal(caso.nota), 41, Color("#924731"), serif)
	_linea(pagina, 414, 327, 592, Color("#c5b393"))
	_texto(pagina, Rect2(414, 343, 592, 23), "EXAM QUESTION", 14, TINTA_SUAVE, mono)
	_texto(pagina, Rect2(414, 369, 592, 66), caso.pregunta, 26, TINTA, serif, true)
	_linea(pagina, 414, 437, 592, Color("#c5b393"))
	_texto(pagina, Rect2(414, 451, 592, 24), "SUBMITTED ANSWER", 14, TINTA_SUAVE, mono)
	_texto(pagina, Rect2(414, 485, 592, 122), caso.respuesta, 24, TINTA, serif, true)
	_panel(pagina, Rect2(414, 624, 592, 88), Color("#e3d4b8"), Color("#c5b393"), 4)
	_texto(pagina, Rect2(429, 632, 559, 20), "SUBMISSION LOG", 13, TINTA_SUAVE, mono)
	_texto(pagina, Rect2(429, 655, 559, 52), caso.entrega, 16, TINTA, null, true)


func _documentos(caso: Dictionary) -> void:
	_panel(pagina, Rect2(1056, 194, 352, 201), PANEL, BORDE, 7)
	_texto(pagina, Rect2(1072, 205, 320, 30), "ID PRESENTED", 14, DORADO, mono)
	_panel(pagina, Rect2(1072, 243, 320, 136), Color("#b4ceca"), Color("#d0e0d9"), 6)
	_panel(pagina, Rect2(1084, 257, 73, 100), Color("#738f92"), Color("#607d80"), 4)
	var region := _region_alumno(caso.retrato)
	region.position += Vector2(110, 0)
	region.size = Vector2(230, 245)
	_retrato(pagina, Rect2(1086, 259, 69, 96), ALUMNOS, region, caso.retrato < 12)
	_texto(pagina, Rect2(1172, 254, 209, 23), "IDENTITY", 13, Color("#3b5254"), mono)
	_texto(pagina, Rect2(1172, 281, 209, 30), caso.nombre, 23, Color("#1b3032"), serif)
	_texto(pagina, Rect2(1172, 317, 209, 30), caso.get("dni_presentado", caso.dni), 21, Color("#1b3032"), mono)

	_panel(pagina, Rect2(1056, 411, 352, 325), Color("#d9ccb0"), Color("#bfb093"), 7)
	_texto(pagina, Rect2(1073, 425, 317, 38), "Teacher's gradebook", 28, TINTA, serif)
	_linea(pagina, 1073, 470, 318, Color("#ab9b7d"))
	_texto(pagina, Rect2(1073, 479, 317, 24), "ID ON ENROLLMENT RECORD", 13, TINTA_SUAVE, mono)
	_texto(pagina, Rect2(1073, 504, 317, 25), caso.dni, 20, TINTA, mono)
	_linea(pagina, 1073, 542, 318, Color("#b7a688"))
	_texto(pagina, Rect2(1073, 550, 170, 21), "LABS / 10", 13, TINTA_SUAVE, mono)
	_texto(pagina, Rect2(1268, 550, 125, 21), "ATTENDANCE", 13, TINTA_SUAVE, mono)
	var notas: Array = caso.practicas
	var promedio: float = (notas[0] + notas[1] + notas[2]) / 3.0
	var lista := "%s · %s · %s" % [_decimal(notas[0]), _decimal(notas[1]), _decimal(notas[2])]
	_texto(pagina, Rect2(1073, 575, 182, 26), lista, 17, TINTA, mono)
	_texto(pagina, Rect2(1268, 573, 125, 30), "%d%%" % caso.asistencia, 24, TINTA, mono)
	_texto(pagina, Rect2(1073, 604, 175, 21), "Average  %s" % _decimal(promedio), 14, TINTA_SUAVE, mono)
	_linea(pagina, 1073, 634, 318, Color("#b7a688"))
	_texto(pagina, Rect2(1073, 644, 317, 82), caso.observacion, 16, TINTA, null, true)


func _dictamenes() -> void:
	var barra := _panel(pagina, Rect2(32, 756, 1376, 112), PANEL, BORDE, 7)
	_texto(barra, Rect2(18, 12, 1290, 25), "RECORD VERDICT", 14, DORADO, mono)
	var nombres := ["1   Pass", "2   Fail: grade", "3   Fail: authorship", "4   Fail: ID mismatch"]
	for opcion in range(nombres.size()):
		var color := VERDE if opcion == 0 else ROJO
		var boton := _boton(barra, Rect2(18 + opcion * 338, 48, 326, 46), nombres[opcion], _registrar.bind(opcion), color)
		botones_dictamen.append(boton)


func _preguntar(elegida: int) -> void:
	if dictamen >= 0 or is_instance_valid(reglas) or not conversacion.elegir(elegida):
		return
	etiqueta_intervencion.text = conversacion.camino[-1].to_upper()
	etiqueta_dialogo.text = conversacion.respuesta
	var siguientes := conversacion.ofrecidas()
	if siguientes.is_empty():
		for boton in botones_preguntas:
			boton.disabled = true
			boton.hide()
		_panel(pagina, Rect2(48, 674, 300, 42), Color("#172129"), BORDE, 5)
		var aviso := _texto(pagina, Rect2(48, 674, 300, 42), "No more questions", 15, TENUE)
		aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		return
	for i in range(botones_preguntas.size()):
		botones_preguntas[i].text = siguientes[i]
		botones_preguntas[i].set_pressed_no_signal(false)


func _registrar(opcion: int) -> void:
	if dictamen >= 0 or is_instance_valid(reglas):
		return
	dictamen = opcion
	resultados.append(opcion)
	conversacion.cerrar()
	for boton in botones_preguntas:
		boton.disabled = true
	for boton in botones_dictamen:
		boton.hide()
	var caso: Dictionary = turno[indice]
	var reacciones: Array = caso.reacciones
	etiqueta_intervencion.text = "REACTION TO THE VERDICT"
	etiqueta_dialogo.text = reacciones[0] if opcion == Expedientes.Decision.APROBAR else reacciones[1]
	var color := VERDE if opcion == Expedientes.Decision.APROBAR else ROJO
	_texto(pagina, Rect2(50, 801, 920, 48), Expedientes.DICTAMENES[opcion], 34, color, serif)
	var texto_siguiente := "See summary  →" if resultados.size() == turno.size() else "Next student  →"
	boton_siguiente = _boton(pagina, Rect2(1072, 804, 318, 46), texto_siguiente, _siguiente, DORADO)


func _siguiente() -> void:
	if dictamen < 0 or is_instance_valid(reglas):
		return
	indice += 1
	if indice == turno.size():
		_mostrar_balance()
		return
	_mostrar_caso()


func _mostrar_balance() -> void:
	_nueva_pagina()
	_cabecera("SHIFT COMPLETE")
	_panel(pagina, Rect2(32, 122, 1376, 730), PANEL, BORDE, 7)
	var aciertos := 0
	for i in range(resultados.size()):
		if resultados[i] == turno[i].esperado:
			aciertos += 1
	_texto(pagina, Rect2(57, 142, 850, 57), "Shift summary", 42, TEXTO, serif)
	_texto(pagina, Rect2(59, 206, 830, 26), "%d of %d verdicts match the shift criteria." % [aciertos, resultados.size()], 19, TENUE)
	_boton(pagina, Rect2(1127, 159, 251, 48), "Replay shift  ↻", _reiniciar, DORADO)
	var historial := ScrollContainer.new()
	historial.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_colocar(pagina, historial, Rect2(58, 251, 1320, 575))
	historial.mouse_filter = Control.MOUSE_FILTER_STOP
	var filas := VBoxContainer.new()
	filas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	filas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	filas.add_theme_constant_override("separation", 10)
	historial.add_child(filas)
	for i in range(resultados.size()):
		var caso: Dictionary = turno[i]
		var correcto: bool = resultados[i] == caso.esperado
		var color := VERDE if correcto else ROJO
		var pista := Conversacion.pista(caso.arbol)
		var fila := Panel.new()
		fila.custom_minimum_size.y = 71 if pista.is_empty() else 117
		fila.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fila.add_theme_stylebox_override("panel", _estilo(Color("#19232a"), BORDE, 5))
		filas.add_child(fila)
		_panel(fila, Rect2(1, 9, 3, fila.custom_minimum_size.y - 18), color)
		_texto(fila, Rect2(19, 5, 168, 60), caso.nombre, 22, TEXTO, serif)
		_texto(fila, Rect2(201, 12, 334, 22), "Your verdict · %s" % Expedientes.DICTAMENES[resultados[i]], 16, color)
		_texto(fila, Rect2(201, 38, 334, 22), "Expected · %s" % Expedientes.DICTAMENES[caso.esperado], 16, TENUE)
		_texto(fila, Rect2(542, 12, 730, 53), caso.motivo, 17, TEXTO, null, true)
		if not pista.is_empty():
			var camino := " › ".join(PackedStringArray(pista.preguntas))
			_texto(fila, Rect2(542, 66, 730, 44), "%s  —  \"%s\"" % [camino, pista.respuesta], 15, DORADO, null, true)


func _reiniciar() -> void:
	resultados.clear()
	indice = 0
	turno = Expedientes.CASOS.duplicate()
	turno.shuffle()
	_mostrar_caso()


func _abrir_reglas() -> void:
	if is_instance_valid(reglas):
		return
	reglas = _panel(pagina, Rect2(0, 0, 1440, 900), Color("#0b1014e8"))
	reglas.mouse_filter = Control.MOUSE_FILTER_STOP
	var ventana := _panel(reglas, Rect2(380, 185, 680, 530), PANEL, BORDE, 8)
	_texto(ventana, Rect2(31, 25, 610, 56), "Shift criteria", 42, TEXTO, serif)
	_linea(ventana, 32, 99, 616, BORDE)
	_texto(ventana, Rect2(32, 117, 616, 28), "Identity", 19, DORADO)
	_texto(ventana, Rect2(32, 154, 616, 62), "The ID must match the enrollment record in the gradebook. If there is any mismatch, record a fail for ID.", 19, TEXTO, null, true)
	_texto(ventana, Rect2(32, 222, 616, 28), "Authorship", 19, DORADO)
	_texto(ventana, Rect2(32, 259, 616, 62), "Fail for authorship if the exam shows AI use, or if a student graded 5+ says something technically wrong when questioned.", 19, TEXTO, null, true)
	_texto(ventana, Rect2(32, 327, 616, 28), "Grade and oral review", 19, DORADO)
	_texto(ventana, Rect2(32, 364, 616, 92), "The pass mark is 5. With 4.5–4.9 you may pass the student if their lab average is at least 8, attendance reaches 80% and their explanation clears up the mistake.", 19, TEXTO, null, true)
	var cerrar := _boton(ventana, Rect2(415, 454, 233, 48), "Back to the desk", _cerrar_reglas, DORADO)
	cerrar.grab_focus()


func _cerrar_reglas() -> void:
	reglas.queue_free()
	reglas = null


func _input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if is_instance_valid(reglas):
		if event.keycode == KEY_ESCAPE:
			_cerrar_reglas()
			get_viewport().set_input_as_handled()
		return
	if indice >= turno.size():
		return
	if dictamen < 0 and event.keycode >= KEY_1 and event.keycode <= KEY_4:
		_registrar(event.keycode - KEY_1)
		get_viewport().set_input_as_handled()
	elif dictamen >= 0 and event.keycode == KEY_ENTER:
		_siguiente()
		get_viewport().set_input_as_handled()


func _region_alumno(retrato: int) -> Rect2:
	var fila := floori(retrato / 6.0)
	var columna := retrato % 6
	return Rect2(roundi(columna * 2752.0 / 6.0), fila * 384, 457, 384)


func _retrato(padre: Control, caja: Rect2, atlas: Texture2D, region: Rect2, quitar_verde := false) -> TextureRect:
	var recorte := AtlasTexture.new()
	recorte.atlas = atlas
	recorte.region = region
	recorte.filter_clip = true
	var imagen := TextureRect.new()
	imagen.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	imagen.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	imagen.texture = recorte
	imagen.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if quitar_verde:
		imagen.material = croma
	_colocar(padre, imagen, caja)
	return imagen


func _panel(padre: Control, caja: Rect2, fondo: Color, borde := Color.TRANSPARENT, radio := 0) -> Panel:
	var panel := Panel.new()
	panel.add_theme_stylebox_override("panel", _estilo(fondo, borde, radio))
	_colocar(padre, panel, caja)
	return panel


func _linea(padre: Control, x: float, y: float, ancho: float, color: Color) -> void:
	_panel(padre, Rect2(x, y, ancho, 1), color)


func _texto(padre: Control, caja: Rect2, contenido: String, tam: int, color: Color, fuente: Font = null, envolver := false) -> Label:
	var etiqueta := Label.new()
	etiqueta.text = contenido
	etiqueta.vertical_alignment = VERTICAL_ALIGNMENT_TOP if envolver else VERTICAL_ALIGNMENT_CENTER
	etiqueta.add_theme_font_size_override("font_size", tam)
	etiqueta.add_theme_color_override("font_color", color)
	if fuente != null:
		etiqueta.add_theme_font_override("font", fuente)
	if envolver:
		etiqueta.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		etiqueta.add_theme_constant_override("line_spacing", 0)
		etiqueta.clip_text = true
	_colocar(padre, etiqueta, caja)
	return etiqueta


func _boton(padre: Control, caja: Rect2, titulo: String, accion: Callable, color: Color, tam := 18) -> Button:
	var boton := Button.new()
	boton.text = titulo
	boton.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	boton.add_theme_font_size_override("font_size", tam)
	boton.add_theme_color_override("font_color", color)
	boton.add_theme_color_override("font_hover_color", TEXTO)
	boton.add_theme_color_override("font_pressed_color", TEXTO)
	boton.add_theme_color_override("font_disabled_color", TENUE)
	boton.add_theme_stylebox_override("normal", _estilo(Color("#1b252d"), color.darkened(0.42), 5))
	boton.add_theme_stylebox_override("hover", _estilo(Color("#34434b"), color, 5))
	boton.add_theme_stylebox_override("pressed", _estilo(Color("#3a4b53"), color, 5))
	boton.add_theme_stylebox_override("disabled", _estilo(Color("#1a252c"), BORDE, 5))
	boton.add_theme_stylebox_override("focus", _estilo(Color.TRANSPARENT, DORADO, 5))
	boton.pressed.connect(accion)
	_colocar(padre, boton, caja)
	boton.mouse_filter = Control.MOUSE_FILTER_STOP
	return boton


func _colocar(padre: Control, control: Control, caja: Rect2) -> void:
	control.mouse_filter = Control.MOUSE_FILTER_IGNORE
	padre.add_child(control)
	control.position = caja.position
	control.size = caja.size


func _estilo(fondo: Color, borde: Color, radio: int) -> StyleBoxFlat:
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = fondo
	if borde.a > 0.0:
		estilo.border_color = borde
		estilo.set_border_width_all(1)
	estilo.set_corner_radius_all(radio)
	return estilo


func _decimal(valor: float) -> String:
	return "%.1f" % valor
