class_name BTAction
extends BTNode
## Hoja que decide la acción del alumno: la escribe en bb["action"] y tiene éxito.
## El despacho la ejecuta después (diálogo, botones de soborno, aviso del coordinador).

var action: String


func _init(action_name: String) -> void:
	super("accion " + action_name)
	action = action_name


func tick(bb: Dictionary) -> Status:
	bb["action"] = action
	return _trace(bb, Status.SUCCESS)
