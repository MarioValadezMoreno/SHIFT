extends Control
## Menú principal: nueva jornada, modo demo (empieza en el alumno 7) y salir.

const PROFESSOR: Texture2D = preload("res://assets/profesor.jpg")


func _ready() -> void:
	theme = UiKit.build_theme()
	%Professor.texture = _professor_crop()
	%Title.add_theme_font_override(&"font", UiKit.font(&"title"))
	%Title.add_theme_font_size_override(&"font_size", 32)
	%Title.add_theme_color_override(&"font_color", UiKit.AMBER)
	%Subtitle.add_theme_font_override(&"font", UiKit.font(&"head"))
	%Subtitle.add_theme_font_size_override(&"font_size", 8)
	%Subtitle.add_theme_color_override(&"font_color", UiKit.TEXT_DIM)
	%Help.add_theme_color_override(&"font_color", UiKit.TEXT_DIM)
	%NewButton.pressed.connect(GameState.new_game.bind(false))
	%DemoButton.pressed.connect(GameState.new_game.bind(true))
	%QuitButton.pressed.connect(get_tree().quit)
	if not ContentDB.errors.is_empty():
		%Help.text = "ERROR DE DATOS: " + ContentDB.errors[0]
		%Help.add_theme_color_override(&"font_color", UiKit.RED)


func _professor_crop() -> AtlasTexture:
	var t := AtlasTexture.new()
	t.atlas = PROFESSOR
	t.region = Rect2(1376, 0, 1376, 1536)
	return t
