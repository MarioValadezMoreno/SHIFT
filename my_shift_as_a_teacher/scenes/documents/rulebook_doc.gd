class_name RulebookDoc
extends Document
## Normativa del departamento: las reglas activas de la jornada, una línea cada una.

const RULE_TEXT := {
	"nota_con_practicas": "NOTA: final = 0,7 x examen + 0,3 x prácticas. APTO si final >= 5 y examen >= 4.",
	"ia_anula": "IA: una respuesta hecha con IA vale 0. Recalcula la nota.",
	"identidad": "IDENTIDAD: nombre y matrícula del examen = ficha. Si no, NO APTO.",
	"asistencia_minima": "ASISTENCIA: menos del 80 % es NO APTO salvo justificante oficial que cubra todas las faltas.",
}


func _init(rules: Array) -> void:
	super("NORMATIVA DEL DEPARTAMENTO", 150, Color("#b9c4c9"))
	for rule: Dictionary in rules:
		add_line("· " + RULE_TEXT.get(rule["id"], rule["id"]), UiKit.INK, &"body", 8, true).custom_minimum_size.x = 140
