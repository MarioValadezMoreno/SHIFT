class_name BTCondition
extends BTNode
## Hoja que comprueba algo de la pizarra. predicate: func(bb: Dictionary) -> bool.

var predicate: Callable


func _init(node_label: String, check: Callable) -> void:
	super(node_label)
	predicate = check


func tick(bb: Dictionary) -> Status:
	return Status.SUCCESS if predicate.call(bb) else Status.FAILURE
