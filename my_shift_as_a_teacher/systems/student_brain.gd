class_name StudentBrain
extends RefCounted
## Árbol de comportamiento del alumno tras el veredicto. Decide entre aceptar, protestar,
## intentar sobornar o llamar al coordinador según el sello, el ánimo (StudentStateMachine)
## y la personalidad (day.json).
##
## Selector "reacción"
## ├── Sequence "acepta el aprobado":   aprobado -> aceptar
## ├── Sequence "reclamación justa":    suspenso injusto, no tranquilo -> coordinador
## ├── Sequence "soborno":              desesperado, sin trato, no sobornó hoy, nervioso o indignado -> sobornar
## ├── Sequence "escala":               agresivo, indignado -> coordinador
## ├── Sequence "protesta":             nervioso o indignado -> protestar
## └── aceptar

const ACEPTAR := "aceptar"
const PROTESTAR := "protestar"
const SOBORNAR := "sobornar"
const COORDINADOR := "coordinador"

static var _root: BTNode


static func tree() -> BTNode:
	if _root == null:
		_root = _build()
	return _root


## bb: approved, correct, personality, mood, deal_accepted, already_bribed.
## Devuelve la pizarra con "action" y "trace".
static func decide(bb: Dictionary) -> Dictionary:
	var board: Dictionary = bb.duplicate()
	board["trace"] = []
	if tree().tick(board) == BTNode.Status.FAILURE:
		board["action"] = ACEPTAR
	return board


static func _build() -> BTNode:
	var approved := BTCondition.new("aprobado", func(bb: Dictionary) -> bool: return bb["approved"])
	var unfair := BTCondition.new("suspenso injusto", func(bb: Dictionary) -> bool:
		return not bb["approved"] and not bb["correct"])
	var not_calm_type := BTCondition.new("no es tranquilo", func(bb: Dictionary) -> bool:
		return bb["personality"] != "tranquilo")
	var desperate := _is_personality("desesperado")
	var aggressive := _is_personality("agresivo")
	var no_deal := BTCondition.new("sin trato", func(bb: Dictionary) -> bool: return not bb["deal_accepted"])
	var first_bribe := BTCondition.new("no sobornó hoy", func(bb: Dictionary) -> bool: return not bb["already_bribed"])
	var tense := BTCondition.new("nervioso o indignado", func(bb: Dictionary) -> bool:
		return bb["mood"] in [MoodState.NERVIOSO, MoodState.INDIGNADO])
	var outraged := BTCondition.new("indignado", func(bb: Dictionary) -> bool: return bb["mood"] == MoodState.INDIGNADO)
	return BTSelector.new("reaccion", [
		BTSequence.new("acepta el aprobado", [approved, BTAction.new(ACEPTAR)]),
		BTSequence.new("reclamacion justa", [unfair, not_calm_type, BTAction.new(COORDINADOR)]),
		BTSequence.new("soborno", [desperate, no_deal, first_bribe, tense, BTAction.new(SOBORNAR)]),
		BTSequence.new("escala", [aggressive, outraged, BTAction.new(COORDINADOR)]),
		BTSequence.new("protesta", [tense, BTAction.new(PROTESTAR)]),
		BTAction.new(ACEPTAR),
	] as Array[BTNode])


static func _is_personality(p: String) -> BTCondition:
	return BTCondition.new(p, func(bb: Dictionary) -> bool: return bb["personality"] == p)
