extends MoodState
## Indignado: cree que le tratan injustamente. Solo le calma una corrección a su favor.


func on_event(event: StringName, data: Dictionary) -> StringName:
	match event:
		&"corrected":
			return CALMADO if data["favorable"] else &""
		&"deal":
			return CALMADO
		&"verdict":
			return EUFORICO if data["approved"] else &""
		&"bribe":
			return EUFORICO if data["accepted"] else &""
	return &""
