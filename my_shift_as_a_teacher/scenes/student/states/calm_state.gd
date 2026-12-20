extends MoodState
## Calmado: espera la revisión sin tensión.


func on_event(event: StringName, data: Dictionary) -> StringName:
	match event:
		&"corrected":
			return &"" if data["favorable"] else NERVIOSO
		&"ai_flagged":
			return accused() if data["is_ai"] else INDIGNADO  # acusarle sin motivo le indigna
		&"rule_cited":
			return accused() if data["applies"] else &""
		&"deal":
			return EUFORICO
		&"verdict":
			return after_verdict(data["approved"])
	return &""
