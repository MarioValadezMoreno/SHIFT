class_name RuleValidator
extends RefCounted
## Calcula el veredicto correcto de un caso a partir de sus documentos y de las reglas activas.
## Es la única fuente de verdad de la normativa: el juego, el overlay F1 y los tests la usan.

const APTO := "APTO"
const NO_APTO := "NO_APTO"


## Devuelve {"verdict": "APTO"|"NO_APTO", "reasons": PackedStringArray, "failed_rules": PackedStringArray,
## "exam_grade": float, "final_grade": float}. failed_rules lleva el id de cada regla incumplida.
static func evaluate(c: Dictionary, rules: Array, key: Dictionary) -> Dictionary:
	var docs: Dictionary = c["documents"]
	var void_ai: bool = rules.any(func(r: Dictionary) -> bool: return r["id"] == "ia_anula")
	var exam_grade: float = real_grade(docs["exam"], key, void_ai)
	var practice: float = docs["tracking"]["practice_grade"]
	var reasons: PackedStringArray = []
	var failed: PackedStringArray = []
	var final_grade: float = exam_grade
	for rule: Dictionary in rules:
		var p: Dictionary = rule.get("params", {})
		match rule["id"]:
			"nota_con_practicas":
				final_grade = final_grade_of(exam_grade, practice, p)
				var min_exam: float = p.get("min_exam", 4.0)
				if exam_grade < min_exam:
					reasons.append(UiKit.translate("Examen %s: por debajo de %s no compensa con prácticas") % [UiKit.num(exam_grade, 2), UiKit.num(min_exam)])
					failed.append(rule["id"])
				elif final_grade < p.get("min", 5.0):
					reasons.append(UiKit.translate("Nota final %s: no llega a 5") % UiKit.num(final_grade, 2))
					failed.append(rule["id"])
			"ia_anula":
				pass  # no suspende por sí sola: se aplica dentro de real_grade()
			"identidad":
				if docs["exam"]["student_id"] != docs["file"]["student_id"]:
					reasons.append(UiKit.translate("El examen no es de este alumno (matrícula distinta)"))
					failed.append(rule["id"])
			"asistencia_minima":
				var pct: float = docs["tracking"]["attendance"]
				if pct < p.get("min", 80.0) and not excuse_valid(docs):
					reasons.append(UiKit.translate("Asistencia del %d %% sin justificante válido") % roundi(pct))
					failed.append(rule["id"])
			_:
				push_warning(UiKit.translate("Regla desconocida: %s") % rule["id"])
	return {
		"verdict": APTO if reasons.is_empty() else NO_APTO,
		"reasons": reasons,
		"failed_rules": failed,
		"exam_grade": exam_grade,
		"final_grade": final_grade,
	}


static func final_grade_of(exam_grade: float, practice: float, params: Dictionary) -> float:
	var g: float = exam_grade * params.get("w_exam", 0.7) + practice * params.get("w_practice", 0.3)
	return snappedf(g, 0.01)


## Nota real del examen: el test se corrige contra el solucionario (cubre SUM y COR)
## y, si la regla está activa, las respuestas hechas con IA valen 0 (IA).
static func real_grade(exam: Dictionary, key: Dictionary, void_ai: bool) -> float:
	var total: float = 0.0
	for q: Dictionary in exam["test"]:
		if q["marked"] == key[str(int(q["q"]))]:
			total += 1.0
	for q: Dictionary in exam["short"]:
		if void_ai and q.get("ai_generated", false):
			continue
		total += q["deserved"]
	return snappedf(total, 0.01)


## Suma de lo que puso el corrector (lo que el jugador ve en el examen).
static func awarded_sum(exam: Dictionary) -> float:
	var total: float = 0.0
	for q: Dictionary in exam["test"]:
		total += q["awarded"]
	for q: Dictionary in exam["short"]:
		total += q["awarded"]
	return snappedf(total, 0.01)


static func excuse_valid(docs: Dictionary) -> bool:
	var excuse: Dictionary = docs.get("excuse", {})
	if excuse.is_empty() or not excuse.get("stamped", false):
		return false
	if excuse.get("signed_by", "") == docs["file"]["name"]:
		return false  # firmado por el propio alumno
	# Las fechas ISO ("2026-11-03") se comparan bien como strings.
	for absence: String in docs["tracking"].get("absences", []):
		if absence < excuse["from"] or absence > excuse["to"]:
			return false
	return true
