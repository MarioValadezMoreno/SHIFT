class_name AnswerKeyDoc
extends Document
## Solucionario del examen: está siempre en la mesa del profesor.


func _init(exam: Dictionary) -> void:
	super(UiKit.translate("SOLUCIONARIO"), 132, Color("#d9c9a8"))
	var key: Dictionary = exam["key"]
	var letters: PackedStringArray = []
	for i: int in range(1, 7):
		letters.append("%d-%s" % [i, key[str(i)]])
	add_line(UiKit.translate("Test (1 pt): ") + "  ".join(letters.slice(0, 3)))
	add_line("             " + "  ".join(letters.slice(3, 6)))
	add_rule()
	for q: Dictionary in exam["short"]:
		add_line("%d (%s pt): %s" % [int(q["q"]), UiKit.num(q["points"], 0), q["key_points"]], UiKit.INK, &"body", 8, true).custom_minimum_size.x = 122
