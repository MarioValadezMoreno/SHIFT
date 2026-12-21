class_name TrackingDoc
extends Document
## Hoja de seguimiento: nota de prácticas, asistencia y fechas de las faltas.


func _init(tracking: Dictionary) -> void:
	super(UiKit.translate("SEGUIMIENTO"), 112, Color("#d6d0bd"))
	add_line(UiKit.translate("Prácticas: %s / 10") % UiKit.num(tracking["practice_grade"]))
	var pct: float = tracking["attendance"]
	add_line(UiKit.translate("Asistencia: %d %%") % roundi(pct), UiKit.RED if pct < 80.0 else UiKit.INK)
	var absences: Array = tracking.get("absences", [])
	if absences.is_empty():
		add_line(UiKit.translate("Sin faltas"), UiKit.INK_SOFT)
	else:
		add_line(UiKit.translate("Faltas:"), UiKit.INK_SOFT)
		var dates: PackedStringArray = []
		for d: String in absences:
			dates.append(_short_date(d))
		add_line(", ".join(dates), UiKit.INK, &"body", 8, true).custom_minimum_size.x = 102


static func _short_date(iso: String) -> String:
	var parts: PackedStringArray = iso.split("-")
	return "%s/%s" % [parts[2], parts[1]] if parts.size() == 3 else iso
