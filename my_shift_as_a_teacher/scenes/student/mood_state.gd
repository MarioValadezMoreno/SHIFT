class_name MoodState
extends Node
## Estado de ánimo del alumno. Cada estado es un nodo hijo de StudentStateMachine:
## al entrar pone su animación y su etiqueta, y on_event() decide la transición.

const CALMADO := &"Calmado"
const NERVIOSO := &"Nervioso"
const INDIGNADO := &"Indignado"
const EUFORICO := &"Euforico"

## Animación del AnimationPlayer del alumno que se reproduce en este estado.
@export var animation: StringName
## Texto de la etiqueta de ánimo sobre el retrato.
@export var label: String
@export var color: Color = Color.WHITE

var machine: StudentStateMachine
var student: Student


func enter(_previous: StringName) -> void:
	student.show_mood(self)


func exit() -> void:
	pass


## Recibe un evento de la ventanilla y devuelve el estado al que pasar, o &"" para quedarse.
## Eventos: asked, corrected {favorable}, ai_flagged {is_ai}, rule_cited {applies},
## deal, verdict {approved}, bribe {accepted}.
func on_event(_event: StringName, _data: Dictionary) -> StringName:
	return &""


## Ánimo tras el sello. Común a todos los estados: aprobar alegra a cualquiera; el suspenso
## depende de la personalidad.
func after_verdict(approved: bool) -> StringName:
	if approved:
		return EUFORICO
	match student.personality:
		"agresivo":
			return INDIGNADO
		"desesperado":
			return NERVIOSO
		_:
			return CALMADO


## Una acusación (IA o regla) asusta a los demás, pero enfada al agresivo.
func accused() -> StringName:
	return INDIGNADO if student.personality == "agresivo" else NERVIOSO
