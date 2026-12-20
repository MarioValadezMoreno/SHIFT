extends MoodState
## Nervioso: se juega algo (súplica, trato, situación personal) o le han pillado.


func on_event(event: StringName, data: Dictionary) -> StringName:
	match event:
		&"corrected":
			return CALMADO if data["favorable"] else INDIGNADO
		&"ai_flagged":
			return INDIGNADO  # segunda presión: explota
		&"rule_cited":
			return INDIGNADO if data["applies"] else CALMADO  # "ah, eso no va conmigo"
		&"deal":
			return EUFORICO
		&"verdict":
			return after_verdict(data["approved"])
		&"bribe":
			return EUFORICO if data["accepted"] else INDIGNADO
	return &""
