class_name ExamGenerator
extends RefCounted
## PCG del examen: genera la nota de cada caso y el ruido visual del papel (tachones y café).
##
## Lo que decide el caso está fijo en su JSON: el veredicto, las respuestas cortas, la IA, las
## preguntas mal corregidas (COR), la ficha y el seguimiento. El generador solo cambia las preguntas
## del test "libres" (las que el corrector puntuó bien) y retoca unas décimas las respuestas
## cortas sin IA para acercar la nota a un objetivo sacado con randfn(). Después comprueba el resultado con RuleValidator y lo descarta si cambia algo
## de lo que define el caso (muestreo por rechazo). Si no encuentra uno válido, deja el original.
##
## La semilla sale del id del caso (y de una sal opcional), así que el mismo caso genera
## siempre el mismo examen: el validador sigue siendo determinista.

const LETTERS: PackedStringArray = ["a", "b", "c", "d"]
const MAX_TRIES: int = 60
## El ruido solo se dibuja en el texto de la pregunta: nunca a la derecha de esta fracción del
## ancho (ahí están la letra marcada y los puntos) ni sobre la cabecera, el nombre o la matrícula.
const SAFE_RIGHT: float = 0.6
const SAFE_LEFT: float = 0.1  # el número de la pregunta también se lee
const COFFEE_ROWS: Vector2i = Vector2i(1, 4)  # filas del test donde puede caer la mancha
## Las respuestas cortas sin IA se puntúan con criterio: su nota puede moverse un poco
## (±SHORT_JITTER) sin que deje de cuadrar con lo que pone el alumno.
const SHORT_JITTER: float = 0.3
const SHORT_MAX: float = 2.0


## Devuelve una copia del caso con el examen generado, el diálogo resuelto y exam["noise"].
## También añade c["pcg"] con el objetivo, los intentos y si se usó el original.
static func generate(c: Dictionary, rules: Array, key: Dictionary, salt: int = 0) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("%s#%d" % [c["id"], salt])
	var out: Dictionary = c.duplicate(true)
	out["pcg"] = {"generated": false, "attempts": 0, "target": -1.0}
	if c.get("pcg", true) is bool and c.get("pcg", true):
		var original: Dictionary = RuleValidator.evaluate(c, rules, key)
		var want_trap: bool = trap_active(c, original, rules)
		var profile: Dictionary = profile_of(c, original)
		var free: Array[int] = free_test_questions(c["documents"]["exam"], key)
		var offset: float = c["documents"]["exam"]["total_written"] - RuleValidator.awarded_sum(c["documents"]["exam"])
		for attempt: int in MAX_TRIES:
			var target: float = clampf(rng.randfn(profile["mu"], profile["sigma"]), profile["lo"], profile["hi"])
			var candidate: Dictionary = c.duplicate(true)
			_fill_test(candidate["documents"]["exam"], key, free, target, offset, rules, rng)
			var r: Dictionary = RuleValidator.evaluate(candidate, rules, key)
			if r["verdict"] == c["expected"] \
					and Array(r["failed_rules"]) == Array(original["failed_rules"]) \
					and trap_active(candidate, r, rules) == want_trap:
				out = candidate
				out["pcg"] = {"generated": true, "attempts": attempt + 1, "target": snappedf(target, 0.01)}
				break
	var exam: Dictionary = out["documents"]["exam"]
	out["dialogue"] = _resolve_dialogue(out["dialogue"], exam)
	exam["noise"] = make_noise(rng)
	return out


## Media, desviación y cotas de la nota del examen según el veredicto correcto del caso.
static func profile_of(c: Dictionary, result: Dictionary) -> Dictionary:
	var pra: bool = "PRA" in c["casuisticas"]
	var fails_grade: bool = "nota_con_practicas" in result["failed_rules"]
	if c["expected"] == RuleValidator.APTO:
		if pra:  # aprueba por las prácticas: examen en el límite, 4,x
			return {"mu": 4.5, "sigma": 0.3, "lo": 4.0, "hi": 4.9}
		return {"mu": 5.5, "sigma": 0.8, "lo": 5.0, "hi": 9.0}
	if fails_grade:
		if pra:  # ni con prácticas: examen por debajo de 4
			return {"mu": 3.5, "sigma": 0.3, "lo": 2.5, "hi": 3.9}
		return {"mu": 4.0, "sigma": 0.6, "lo": 2.0, "hi": 4.9}
	# Suspende por otra regla (identidad, asistencia): la nota no es el problema.
	return {"mu": 6.0, "sigma": 1.0, "lo": 5.0, "hi": 9.0}


## Preguntas del test que el corrector puntuó bien: se pueden regenerar sin tocar el caso.
static func free_test_questions(exam: Dictionary, key: Dictionary) -> Array[int]:
	var out: Array[int] = []
	for i: int in exam["test"].size():
		var q: Dictionary = exam["test"][i]
		var right: bool = q["marked"] == key[str(int(q["q"]))]
		if is_equal_approx(q["awarded"], 1.0 if right else 0.0):
			out.append(i)
	return out


## true si la nota que ve el jugador (total escrito) y la real dan resultados distintos en la
## regla de la nota: es la trampa de los casos SUM, COR e IA y hay que conservarla.
static func trap_active(c: Dictionary, result: Dictionary, rules: Array) -> bool:
	for rule: Dictionary in rules:
		if rule["id"] != "nota_con_practicas":
			continue
		var p: Dictionary = rule.get("params", {})
		var written: float = c["documents"]["exam"]["total_written"]
		var practice: float = c["documents"]["tracking"]["practice_grade"]
		var naive_pass: bool = written >= p.get("min_exam", 4.0) \
				and RuleValidator.final_grade_of(written, practice, p) >= p.get("min", 5.0)
		var real_pass: bool = not ("nota_con_practicas" in result["failed_rules"])
		return naive_pass != real_pass
	return false


## Tachones y una mancha de café, en coordenadas relativas a las filas del test.
static func make_noise(rng: RandomNumberGenerator) -> Array:
	var noise: Array = []
	if rng.randf() < 0.75:
		var r: float = rng.randf_range(8.0, 12.0)
		noise.append({
			"kind": "coffee",
			"row": rng.randi_range(COFFEE_ROWS.x, COFFEE_ROWS.y),
			"x": rng.randf_range(0.22, 0.4),
			"r": r,
		})
	var rows: Array[int] = [0, 1, 2, 3, 4, 5]
	_shuffle(rows, rng)
	for i: int in rng.randi_range(1, 2):
		var x: float = rng.randf_range(0.14, 0.3)
		noise.append({
			"kind": "scribble",
			"row": rows[i],
			"x": x,
			"w": minf(rng.randf_range(0.1, 0.22), SAFE_RIGHT - 0.05 - x),
			"seed": rng.randi(),
		})
	return noise


static func _fill_test(exam: Dictionary, key: Dictionary, free: Array[int], target: float, offset: float,
		rules: Array, rng: RandomNumberGenerator) -> void:
	var void_ai: bool = rules.any(func(r: Dictionary) -> bool: return r["id"] == "ia_anula")
	for q: Dictionary in exam["short"]:
		if q.get("ai_generated", false) or not is_equal_approx(q["awarded"], q["deserved"]):
			continue
		var delta: float = clampf(snappedf(rng.randfn(0.0, 0.15), 0.1), -SHORT_JITTER, SHORT_JITTER)
		var value: float = clampf(snappedf(q["deserved"] + delta, 0.1), 0.0, SHORT_MAX)
		q["deserved"] = value
		q["awarded"] = value
	for i: int in free:  # base: todas las libres mal
		_set_answer(exam["test"][i], key, false, rng)
	var base: float = RuleValidator.real_grade(exam, key, void_ai)
	var right: int = clampi(roundi(target - base), 0, free.size())
	var order: Array[int] = free.duplicate()
	_shuffle(order, rng)
	for j: int in right:
		_set_answer(exam["test"][order[j]], key, true, rng)
	# SUM: el corrector se equivoca al sumar por la misma cantidad que en el caso original.
	exam["total_written"] = maxf(0.0, snappedf(RuleValidator.awarded_sum(exam) + offset, 0.1))


static func _set_answer(q: Dictionary, key: Dictionary, right: bool, rng: RandomNumberGenerator) -> void:
	var good: String = key[str(int(q["q"]))]
	if right:
		q["marked"] = good
	else:
		var wrong: PackedStringArray = LETTERS.duplicate()
		wrong.remove_at(wrong.find(good))
		q["marked"] = wrong[rng.randi_range(0, wrong.size() - 1)]
	q["awarded"] = 1.0 if right else 0.0


## Sustituye {nota_escrita} en las líneas de diálogo por el total que puso el corrector.
static func _resolve_dialogue(dialogue: Dictionary, exam: Dictionary) -> Dictionary:
	var written: String = UiKit.num(exam["total_written"])
	var out: Dictionary = {}
	for k: String in dialogue:
		if k == "tree":
			out[k] = (dialogue[k] as Array).duplicate(true)  # el árbol no lleva {nota_escrita}
			continue
		var lines: Array = []
		for line: String in dialogue[k]:
			lines.append(line.replace("{nota_escrita}", written))
		out[k] = lines
	return out


## Fisher-Yates con el RNG del caso (Array.shuffle() usa el global y no respeta la semilla).
static func _shuffle(arr: Array, rng: RandomNumberGenerator) -> void:
	for i: int in range(arr.size() - 1, 0, -1):
		var j: int = rng.randi_range(0, i)
		var tmp: Variant = arr[i]
		arr[i] = arr[j]
		arr[j] = tmp
