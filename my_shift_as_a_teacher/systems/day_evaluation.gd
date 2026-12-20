class_name DayEvaluation
extends RefCounted
## Informe del coordinador al final de la jornada: árbol de decisión sobre las estadísticas.
## Cada nodo interno hace una pregunta (Callable sobre stats) y baja por "sí" o por "no";
## cada hoja es una valoración.
##
## ¿Aceptó algún soborno?
## ├── sí: ¿acertó al menos 12? -> "Buen ojo, mala ética" | "Expediente disciplinario"
## └── no: ¿acertó al menos 14?
##     ├── sí: ¿el coordinador le quitó la razón alguna vez? -> "Rigor con algún desliz" | "Revisión ejemplar"
##     └── no: ¿acertó al menos 9?
##         ├── sí: ¿dejó alumnos sin atender? -> "Lento pero justo" | "Cumple, sin más"
##         └── no: -> "Necesita formación en la normativa"


class Decision:
	var question: Callable
	var yes: Variant  # Decision o String (hoja)
	var no: Variant

	func _init(q: Callable, if_yes: Variant, if_no: Variant) -> void:
		question = q
		yes = if_yes
		no = if_no

	func evaluate(stats: Dictionary) -> String:
		var branch: Variant = yes if question.call(stats) else no
		return branch.evaluate(stats) if branch is Decision else String(branch)


static func stats_from_game() -> Dictionary:
	return {
		"hits": GameState.hits(),
		"total": ContentDB.day_cases().size() - GameState.start_index,
		"bribes": GameState.bribed.size(),
		"overruled": GameState.coordinator_overruled,
		"unattended": GameState.unattended,
	}


static func evaluate(stats: Dictionary) -> String:
	var tree := Decision.new(func(s: Dictionary) -> bool: return s["bribes"] > 0,
		Decision.new(func(s: Dictionary) -> bool: return s["hits"] >= 12,
			"Buen ojo, mala ética: los sobornos acabarán en la auditoría.",
			"Expediente disciplinario: errores y sobornos en la misma jornada."),
		Decision.new(func(s: Dictionary) -> bool: return s["hits"] >= 14,
			Decision.new(func(s: Dictionary) -> bool: return s["overruled"] > 0,
				"Rigor con algún desliz: revise los casos que tuve que corregir.",
				"Revisión ejemplar. Nada que objetar."),
			Decision.new(func(s: Dictionary) -> bool: return s["hits"] >= 9,
				Decision.new(func(s: Dictionary) -> bool: return s["unattended"] > 0,
					"Lento pero justo: hay alumnos que se fueron sin revisión.",
					"Cumple, sin más. La normativa admite poca interpretación."),
				"Necesita formación en la normativa del departamento.")))
	return tree.evaluate(stats)
