class_name Student
extends Control
## Alumno en la ventanilla: retrato, ánimo (StudentStateMachine) y reacción tras el veredicto
## (StudentBrain, árbol de comportamiento). Las animaciones de cada ánimo están en el
## AnimationPlayer y se crean al arrancar.

signal said(text: String)

const PORTRAITS: Texture2D = preload("res://assets/alumnos.jpg")
const CROMA: Shader = preload("res://assets/croma.gdshader")
const ATLAS_COLS: int = 6
const CELL := Vector2(2752.0 / 6.0, 384.0)
const ENTER_TIME: float = 0.35

var case_data: Dictionary = {}
var student_id: String = ""
var personality: String = "tranquilo"
var failed_rules: PackedStringArray = []

@onready var _body: Control = $Body
@onready var _portrait: TextureRect = %Portrait
@onready var _mood_tag: PanelContainer = %MoodTag
@onready var _mood_label: Label = %MoodLabel
@onready var animation_player: AnimationPlayer = %AnimationPlayer
@onready var state_machine: StudentStateMachine = %StateMachine

var _croma := ShaderMaterial.new()


func _ready() -> void:
	_croma.shader = CROMA
	_portrait.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_mood_label.add_theme_font_override(&"font", UiKit.font(&"head"))
	_mood_label.add_theme_font_size_override(&"font_size", 8)
	_build_animations()
	state_machine.setup(self)
	state_machine.state_changed.connect(_on_state_changed)


## Entra un alumno nuevo: retrato, datos del caso, ánimo inicial y animación de entrada.
func enter(c: Dictionary, result: Dictionary) -> void:
	case_data = c
	student_id = c["student"]
	personality = personality_of(student_id)
	failed_rules = result.get("failed_rules", PackedStringArray())
	set_portrait(int(ContentDB.student(student_id).get("portrait", 0)))
	state_machine.start(initial_mood(c))
	_body.modulate.a = 0.0
	_body.position.x = -40.0
	var tw := create_tween().set_parallel()
	tw.tween_property(_body, "modulate:a", 1.0, ENTER_TIME)
	tw.tween_property(_body, "position:x", 0.0, ENTER_TIME).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func leave() -> Tween:
	state_machine.stop()
	var tw := create_tween()
	tw.tween_property(_body, "modulate:a", 0.0, ENTER_TIME)
	return tw


func mood() -> StringName:
	return state_machine.state_name()


## Decide qué hace tras el veredicto con el árbol de comportamiento.
func react(approved: bool, correct: bool, deal_accepted: bool) -> Dictionary:
	return StudentBrain.decide({
		"approved": approved,
		"correct": correct,
		"personality": personality,
		"mood": mood(),
		"deal_accepted": deal_accepted,
		"already_bribed": GameState.bribed.has(student_id),
	})


## Frase de la reacción (protestar, sobornar...) según la personalidad.
func behavior_line(action: String) -> String:
	var by_personality: Dictionary = ContentDB.moods.get("behavior_lines", {}).get(action, {})
	var lines: Array = by_personality.get(personality, by_personality.get("tranquilo", []))
	return "" if lines.is_empty() else lines.pick_random()


static func personality_of(id: String) -> String:
	return ContentDB.day.get("personalities", {}).get(id, "tranquilo")


static func initial_mood(c: Dictionary) -> StringName:
	var nervous: Array = ContentDB.day.get("nervous_casuisticas", [])
	for cas: String in c.get("casuisticas", []):
		if cas in nervous:
			return MoodState.NERVIOSO
	return MoodState.CALMADO


## La llama cada estado al entrar: animación y etiqueta.
func show_mood(state: MoodState) -> void:
	animation_player.play(state.animation)
	_mood_label.text = state.label
	_mood_tag.add_theme_stylebox_override(&"panel", UiKit.box(Color(state.color, 0.85), state.color.darkened(0.4), 1, 2))
	_mood_label.add_theme_color_override(&"font_color", UiKit.INK)


func set_portrait(index: int) -> void:
	_portrait.texture = portrait_texture(index)
	# La mitad superior del atlas tiene fondo verde: se recorta con el shader de croma.
	_portrait.material = _croma if index < 12 else null


static func portrait_texture(index: int) -> AtlasTexture:
	var t := AtlasTexture.new()
	t.atlas = PORTRAITS
	t.region = Rect2(Vector2(index % ATLAS_COLS, floori(index / float(ATLAS_COLS))) * CELL, CELL)
	t.filter_clip = true
	return t


func _on_state_changed(_from: StringName, to: StringName, cause: StringName) -> void:
	# El veredicto y el soborno ya traen su propia frase (del caso o del árbol).
	if cause in [&"verdict", &"bribe", &"deal"]:
		return
	var by_personality: Dictionary = ContentDB.moods.get("mood_lines", {}).get(String(to), {})
	var lines: Array = by_personality.get(personality, by_personality.get("tranquilo", []))
	if not lines.is_empty():
		said.emit(lines.pick_random())


# --- Animaciones de cada ánimo (pista de posición y de color del retrato) ---

func _build_animations() -> void:
	var lib := AnimationLibrary.new()
	lib.add_animation(&"calmado", _anim(2.0, [[0.0, Vector2.ZERO], [1.0, Vector2(0, -1)], [2.0, Vector2.ZERO]], Color.WHITE))
	lib.add_animation(&"nervioso", _anim(0.4, [[0.0, Vector2.ZERO], [0.1, Vector2(-1, 0)], [0.2, Vector2(1, 0)],
			[0.3, Vector2(-1, 0)], [0.4, Vector2.ZERO]], Color(0.9, 0.95, 1.0)))
	lib.add_animation(&"indignado", _anim(1.2, [[0.0, Vector2.ZERO], [0.05, Vector2(-2, 0)], [0.1, Vector2(2, 0)],
			[0.15, Vector2(-2, 0)], [0.2, Vector2(2, 0)], [0.25, Vector2.ZERO], [1.2, Vector2.ZERO]], Color(1.0, 0.72, 0.66)))
	lib.add_animation(&"euforico", _anim(0.5, [[0.0, Vector2.ZERO], [0.25, Vector2(0, -4)], [0.5, Vector2.ZERO]], Color(1.1, 1.05, 0.85)))
	animation_player.add_animation_library(&"", lib)


func _anim(length: float, keys: Array, tint: Color) -> Animation:
	var a := Animation.new()
	a.length = length
	a.loop_mode = Animation.LOOP_LINEAR
	var pos: int = a.add_track(Animation.TYPE_VALUE)
	a.track_set_path(pos, NodePath("Body/Portrait:position"))
	a.value_track_set_update_mode(pos, Animation.UPDATE_DISCRETE)  # pixel art: saltos de píxel, sin interpolar
	for k: Array in keys:
		a.track_insert_key(pos, k[0], k[1])
	var col: int = a.add_track(Animation.TYPE_VALUE)
	a.track_set_path(col, NodePath("Body/Portrait:self_modulate"))
	a.track_insert_key(col, 0.0, tint)
	return a
