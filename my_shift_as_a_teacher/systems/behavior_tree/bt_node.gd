class_name BTNode
extends RefCounted
## Nodo base del árbol de comportamiento. tick() recibe la pizarra (blackboard), un Dictionary
## que comparten todos los nodos, y devuelve SUCCESS o FAILURE. No hace falta RUNNING: el árbol
## se evalúa entero en un solo tick, justo después del sello.

enum Status { SUCCESS, FAILURE }

var label: String = ""


func _init(node_label: String = "") -> void:
	label = node_label


func tick(_bb: Dictionary) -> Status:
	return Status.FAILURE


## Apunta en la pizarra el recorrido, para depurar y para los tests.
func _trace(bb: Dictionary, status: Status) -> Status:
	if not label.is_empty():
		(bb.get_or_add("trace", []) as Array).append("%s:%s" % [label, "OK" if status == Status.SUCCESS else "NO"])
	return status
