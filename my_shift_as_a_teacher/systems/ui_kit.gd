class_name UiKit
extends RefCounted
## Paleta, fuentes y piezas de interfaz compartidas por todas las pantallas.
## Estética de pixel art apagado: la escena se dibuja a 640×360 y se escala ×2 o ×3.

# --- Paleta ---
const BG := Color("#1b1816")
const WALL := Color("#3a3431")
const WALL_DARK := Color("#2a2523")
const DESK := Color("#4e3f35")
const DESK_DARK := Color("#3b2f28")
const DESK_EDGE := Color("#5f4d40")
const BOOTH := Color("#454b4d")
const BOOTH_DARK := Color("#30353a")
const PAPER := Color("#d8cdb0")
const PAPER_DARK := Color("#b9ad8f")
const PAPER_LINE := Color("#a99c7c")
const INK := Color("#2b2522")
const INK_SOFT := Color("#5d534a")
const RED := Color("#a8402f")
const RED_DARK := Color("#7a2c20")
const GREEN := Color("#5a7f3c")
const GREEN_DARK := Color("#3e5a29")
const AMBER := Color("#d5a24a")
const TEXT := Color("#e3dccb")
const TEXT_DIM := Color("#a1988a")
const BLUE_INK := Color("#2f4a7a")

# --- Fuentes (todas OFL, ver CREDITS.md) ---
const _TITLE_PATH := "res://assets/fonts/Silkscreen-Bold.ttf"
const _HEAD_PATH := "res://assets/fonts/Silkscreen-Regular.ttf"
const _BODY_PATH := "res://assets/fonts/Tiny5.ttf"
const _TYPE_PATH := "res://assets/fonts/VT323-Regular.ttf"

static var _cache: Dictionary = {}


static func font(kind: StringName) -> FontFile:
	if _cache.has(kind):
		return _cache[kind]
	var path: String = {
		&"title": _TITLE_PATH,
		&"head": _HEAD_PATH,
		&"body": _BODY_PATH,
		&"type": _TYPE_PATH,
	}[kind]
	var f: FontFile = load(path)
	# Pixel nítido: sin suavizado ni posicionado subpíxel.
	f.antialiasing = TextServer.FONT_ANTIALIASING_NONE
	f.hinting = TextServer.HINTING_NONE
	f.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
	f.generate_mipmaps = false
	# Sin ligaduras: a tamaño pixel, "fi" y similares se leen mal.
	var ts: TextServer = TextServerManager.get_primary_interface()
	f.opentype_feature_overrides = {ts.name_to_tag("liga"): 0, ts.name_to_tag("clig"): 0}
	_cache[kind] = f
	return f


## Tema base: fuente de cuerpo, botones con aspecto de pieza metálica.
static func build_theme() -> Theme:
	var t := Theme.new()
	t.default_font = font(&"body")
	t.default_font_size = 8
	t.set_stylebox(&"normal", &"Button", box(BOOTH, BOOTH_DARK, 1))
	t.set_stylebox(&"hover", &"Button", box(Color("#555c5e"), AMBER, 1))
	t.set_stylebox(&"pressed", &"Button", box(BOOTH_DARK, AMBER, 1))
	t.set_stylebox(&"disabled", &"Button", box(Color("#33373a"), Color("#2a2d30"), 1))
	t.set_stylebox(&"focus", &"Button", StyleBoxEmpty.new())
	t.set_font(&"font", &"Button", font(&"head"))
	t.set_font_size(&"font_size", &"Button", 8)
	t.set_color(&"font_color", &"Button", TEXT)
	t.set_color(&"font_hover_color", &"Button", AMBER)
	t.set_color(&"font_pressed_color", &"Button", AMBER)
	t.set_color(&"font_disabled_color", &"Button", Color("#6d6a64"))
	t.set_color(&"font_color", &"Label", TEXT)
	t.set_constant(&"line_spacing", &"Label", 0)
	return t


static func box(bg: Color, border: Color = Color.TRANSPARENT, border_px: int = 0, pad: int = 3) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(border_px)
	s.set_content_margin_all(pad)
	s.anti_aliasing = false
	return s


static func label(text: String, kind: StringName = &"body", size: int = 8, color: Color = TEXT, wrap: bool = false) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override(&"font", font(kind))
	l.add_theme_font_size_override(&"font_size", size)
	l.add_theme_color_override(&"font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


static func rect(color: Color, pos: Vector2, size: Vector2) -> ColorRect:
	var r := ColorRect.new()
	r.color = color
	r.position = pos
	r.size = size
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r


static func button(text: String, on_pressed: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(on_pressed)
	return b



static func num(value: float, decimals: int = 1) -> String:
	return (("%." + str(decimals) + "f") % value).replace(".", "," if TranslationServer.get_locale() == "es" else ".")


static func translate(source: String) -> String:
	return String(TranslationServer.translate(source))
