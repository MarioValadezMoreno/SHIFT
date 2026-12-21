extends Control
## Pantalla final: nota de la jornada, métricas, final, epílogo y repaso de cada alumno.


func _ready() -> void:
	theme = UiKit.build_theme()
	var ending: Dictionary = GameState.ending()
	%EndingTitle.text = ending["title"].to_upper()
	%EndingTitle.add_theme_font_override(&"font", UiKit.font(&"title"))
	%EndingTitle.add_theme_font_size_override(&"font_size", 16)
	%EndingTitle.add_theme_color_override(&"font_color", UiKit.AMBER)
	%EndingText.text = ending["text"]
	var grade: float = GameState.day_grade()
	%Grade.text = UiKit.num(grade)
	%Grade.add_theme_font_override(&"font", UiKit.font(&"type"))
	%Grade.add_theme_font_size_override(&"font_size", 32)
	%Grade.add_theme_color_override(&"font_color", UiKit.GREEN if grade >= 5.0 else UiKit.RED)
	var total: int = ContentDB.day_cases().size() - GameState.start_index
	%Summary.text = UiKit.translate("%d/%d dictámenes según la normativa · %s\nReputación %d · Encuestas %d · Avisos %d%s") % [
		GameState.hits(), total, _reason_text(),
		GameState.reputation, GameState.surveys, GameState.warnings,
		UiKit.translate("\nAlumnos sin atender: %d") % GameState.unattended if GameState.unattended > 0 else ""]
	var report: String = UiKit.translate("Informe del coordinador: ") + tr(DayEvaluation.evaluate(DayEvaluation.stats_from_game()))
	%Epilogue.text = "\n".join([report] + Array(GameState.epilogue()))
	%Epilogue.add_theme_color_override(&"font_color", UiKit.TEXT_DIM)
	%EndingText.add_theme_color_override(&"font_color", UiKit.TEXT)
	_fill_results()
	%MenuButton.pressed.connect(GameState.go_to_title)
	%RetryButton.pressed.connect(GameState.new_game.bind(GameState.demo_mode))


func _reason_text() -> String:
	match GameState.end_reason:
		"hora":
			return UiKit.translate("se acabó la jornada a las 14:00")
		"expediente", "encuestas":
			return UiKit.translate("partida terminada antes de tiempo")
		_:
			return UiKit.translate("jornada completada")


func _fill_results() -> void:
	var list: VBoxContainer = %Results
	for r: Dictionary in GameState.results:
		var student: Dictionary = ContentDB.student(r["student"])
		var ok: bool = r["correct"]
		var row := HBoxContainer.new()
		row.add_theme_constant_override(&"separation", 6)
		var name_label := UiKit.label(student.get("name", "?"), &"body", 8, UiKit.TEXT)
		name_label.custom_minimum_size.x = 70
		row.add_child(name_label)
		var stamp := UiKit.label(_verdict_text(r["player"]), &"head", 8, UiKit.GREEN if ok else UiKit.RED)
		stamp.custom_minimum_size.x = 52
		row.add_child(stamp)
		var why: String = UiKit.translate("Correcto") if ok else UiKit.translate("Norma: %s") % _verdict_text(r["expected"])
		var reasons: PackedStringArray = r["reasons"]
		if not reasons.is_empty():
			why += " · " + reasons[0]
		var reason_label := UiKit.label(why, &"body", 8, UiKit.TEXT_DIM, true)
		reason_label.custom_minimum_size.x = 250
		row.add_child(reason_label)
		list.add_child(row)


static func _verdict_text(v: String) -> String:
	return UiKit.translate("APTO") if v == RuleValidator.APTO else UiKit.translate("NO APTO")
