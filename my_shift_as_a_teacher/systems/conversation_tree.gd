class_name ConversationTree
extends RefCounted
## Recorre el árbol de preguntas de un caso (dialogue.tree). Cada nodo es
## {"q": etiqueta del botón, "a": respuesta del alumno, "next": [hasta 2 nodos hijos]}.
## Es solo ambientación: lo que se elige no cambia el veredicto.

var _offered: Array = []


func _init(tree: Array) -> void:
	_offered = tree


## Etiquetas de las preguntas disponibles ahora. Vacío si el árbol se ha terminado.
func options() -> PackedStringArray:
	var out: PackedStringArray = []
	for node: Dictionary in _offered:
		out.append(node.get("q", ""))
	return out


## Elige una de las preguntas disponibles y devuelve la respuesta del alumno
## ("" si el índice no es válido). Las preguntas siguientes pasan a ser sus hijas.
func choose(index: int) -> String:
	if index < 0 or index >= _offered.size():
		return ""
	var node: Dictionary = _offered[index]
	_offered = node.get("next", [])
	return node.get("a", "")


func finished() -> bool:
	return _offered.is_empty()
