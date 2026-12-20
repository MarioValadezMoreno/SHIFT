extends MoodState
## Eufórico: ha aprobado o ha cerrado un trato. Se le pasa en cuanto algo se tuerce.


func on_event(event: StringName, data: Dictionary) -> StringName:
	match event:
		&"corrected":
			return &"" if data["favorable"] else NERVIOSO
		&"ai_flagged":
			return NERVIOSO if data["is_ai"] else INDIGNADO
		&"rule_cited":
			return NERVIOSO if data["applies"] else &""
		&"verdict":
			return &"" if data["approved"] else after_verdict(false)
	return &""
