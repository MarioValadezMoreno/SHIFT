class_name ExcuseDoc
extends Document
## Justificante: motivo, fechas que cubre, quién lo emite, firma y sello.


func _init(excuse: Dictionary) -> void:
	super(UiKit.translate("JUSTIFICANTE"), 120, Color("#e2dccb"))
	add_line(excuse["reason"], UiKit.INK, &"body", 8, true).custom_minimum_size.x = 110
	add_line(UiKit.translate("Del %s al %s") % [TrackingDoc._short_date(excuse["from"]), TrackingDoc._short_date(excuse["to"])])
	add_line(excuse["issuer"], UiKit.INK_SOFT, &"body", 8, true).custom_minimum_size.x = 110
	add_line(UiKit.translate("Firma: %s") % excuse["signed_by"], UiKit.BLUE_INK, &"body", 8, true).custom_minimum_size.x = 110
	if excuse.get("stamped", false):
		add_line(UiKit.translate("[ SELLO OFICIAL ]"), UiKit.RED, &"head", 8)
