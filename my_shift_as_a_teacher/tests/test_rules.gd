extends Node
## Recorre los 16 casos de la jornada y comprueba que el veredicto que calcula
## RuleValidator coincide con el de la tabla de casos (campo "expected").
## Ejecutar: godot --headless --path . res://tests/test_rules.tscn


func _ready() -> void:
	var failures: int = 0
	var cases: Array[Dictionary] = ContentDB.day_cases()
	for c: Dictionary in cases:
		var result: Dictionary = RuleValidator.evaluate(c, ContentDB.rules(), ContentDB.exam["key"])
		var ok: bool = result["verdict"] == c["expected"]
		if not ok:
			failures += 1
		print("%s  %-22s  esperado %-7s  validador %-7s  examen %5.2f  final %5.2f  %s" % [
			"OK  " if ok else "FAIL", c["id"], c["expected"], result["verdict"],
			result["exam_grade"], result["final_grade"], " · ".join(result["reasons"])])
	if cases.size() != 16:
		failures += 1
		print("FAIL  la jornada tiene %d casos, se esperaban 16" % cases.size())
	if not ContentDB.errors.is_empty():
		failures += ContentDB.errors.size()
		print("FAIL  errores de carga: %s" % ", ".join(ContentDB.errors))
	print("\n%d/%d casos correctos" % [cases.size() - mini(failures, cases.size()), cases.size()])
	get_tree().quit(1 if failures > 0 else 0)
