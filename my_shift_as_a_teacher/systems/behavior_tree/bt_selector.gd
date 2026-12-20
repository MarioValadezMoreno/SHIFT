class_name BTSelector
extends BTNode
## Selector (OR): prueba los hijos en orden y se queda con el primero que tiene éxito.

var children: Array[BTNode] = []


func _init(node_label: String, nodes: Array[BTNode]) -> void:
	super(node_label)
	children = nodes


func tick(bb: Dictionary) -> Status:
	for child: BTNode in children:
		if child.tick(bb) == Status.SUCCESS:
			return _trace(bb, Status.SUCCESS)
	return _trace(bb, Status.FAILURE)
