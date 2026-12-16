extends Node
## Autoload "ContentDB": carga una sola vez el contenido de res://data/ y comprueba
## que tiene las claves que el código necesita.

const DATA_DIR: String = "res://data"
const CASE_KEYS: PackedStringArray = ["id", "student", "casuisticas", "documents", "dialogue", "expected"]
const DOC_KEYS: PackedStringArray = ["file", "exam", "tracking"]

var exam: Dictionary = {}
var day: Dictionary = {}
var balance: Dictionary = {}
var students: Dictionary = {}
var cases: Dictionary = {}  # id del caso -> Dictionary
var errors: PackedStringArray = []


func _ready() -> void:
	reload()


func reload() -> void:
	errors.clear()
	cases.clear()
	exam = _load_json(DATA_DIR.path_join("exam.json"))
	day = _load_json(DATA_DIR.path_join("day.json"))
	balance = _load_json(DATA_DIR.path_join("balance.json"))
	students = _load_json(DATA_DIR.path_join("students.json"))
	for path: String in _json_files(DATA_DIR.path_join("cases")):
		var c: Dictionary = _load_json(path)
		if _validate_case(c, path):
			cases[c["id"]] = c
	for id: String in day.get("cases", []):
		if not cases.has(id):
			_fail("day.json cita un caso que no existe: %s" % id)


## Casos en el orden de la jornada.
func day_cases() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for id: String in day.get("cases", []):
		if cases.has(id):
			out.append(cases[id])
	return out


func rules() -> Array:
	return day.get("rules", [])


func student(id: String) -> Dictionary:
	return students.get(id, {})


func _validate_case(c: Dictionary, path: String) -> bool:
	for key: String in CASE_KEYS:
		if not c.has(key):
			_fail("%s: falta la clave '%s'" % [path, key])
			return false
	for key: String in DOC_KEYS:
		if not (c["documents"] as Dictionary).has(key):
			_fail("%s: falta el documento '%s'" % [path, key])
			return false
	if not students.has(c["student"]):
		_fail("%s: alumno desconocido '%s'" % [path, c["student"]])
		return false
	return true


func _load_json(path: String) -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if parsed is Dictionary:
		return parsed
	_fail("JSON inválido o vacío: %s" % path)
	return {}


func _json_files(dir_path: String) -> PackedStringArray:
	var out: PackedStringArray = []
	for file_name: String in DirAccess.get_files_at(dir_path):
		if file_name.ends_with(".json"):
			out.append(dir_path.path_join(file_name))
	out.sort()
	return out


func _fail(message: String) -> void:
	errors.append(message)
	push_error(message)
