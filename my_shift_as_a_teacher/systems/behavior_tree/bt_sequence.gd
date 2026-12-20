class_name BTSequence
extends BTNode
## Secuencia (AND): ejecuta los hijos en orden y falla en cuanto uno falla.

var children: Array[BTNode] = []


func _init(node_label: String, nodes: Array[BTNode]) -> void:
	super(node_label)
	children = nodes


func tick(bb: Dictionary) -> Status:
	for child: BTNode in children:
		if child.tick(bb) == Status.FAILURE:
			return _trace(bb, Status.FAILURE)
	return _trace(bb, Status.SUCCESS)
