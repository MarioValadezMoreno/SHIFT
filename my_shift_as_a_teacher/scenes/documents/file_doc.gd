class_name FileDoc
extends Document
## Ficha del alumno: la referencia de identidad (foto, nombre y matrícula).


func _init(file: Dictionary, portrait: Texture2D) -> void:
	super(UiKit.translate("FICHA DEL ALUMNO"), 112, Color("#c9d2c4"))
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override(&"separation", 4)
	var photo := TextureRect.new()
	photo.texture = portrait
	photo.custom_minimum_size = Vector2(30, 38)
	photo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	photo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	photo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	photo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(photo)
	var data := VBoxContainer.new()
	data.mouse_filter = Control.MOUSE_FILTER_IGNORE
	data.add_theme_constant_override(&"separation", 0)
	data.add_child(UiKit.label(UiKit.translate("NOMBRE"), &"head", 8, UiKit.INK_SOFT))
	data.add_child(UiKit.label(file["name"], &"body", 8, UiKit.INK, true))
	data.add_child(UiKit.label(UiKit.translate("MATRÍCULA"), &"head", 8, UiKit.INK_SOFT))
	data.add_child(UiKit.label(file["student_id"], &"body", 8, UiKit.INK))
	data.custom_minimum_size.x = 74
	row.add_child(data)
	body.add_child(row)
