extends RefCounted

var camino: Array[String] = []
var respuesta := ""

var _ofrecidas: Array = []
var _cerrada := false


func _init(arbol: Array) -> void:
	_ofrecidas = arbol


func ofrecidas() -> Array[String]:
	var textos: Array[String] = []
	if _cerrada:
		return textos
	for nodo in _ofrecidas:
		textos.append(nodo.pregunta)
	return textos


func elegir(indice: int) -> bool:
	if _cerrada or indice < 0 or indice >= _ofrecidas.size():
		return false
	var nodo: Dictionary = _ofrecidas[indice]
	camino.append(nodo.pregunta)
	respuesta = nodo.respuesta
	_ofrecidas = nodo.get("hijas", [])
	return true


func terminada() -> bool:
	return _cerrada or _ofrecidas.is_empty()


func cerrar() -> void:
	_cerrada = true


static func pista(arbol: Array) -> Dictionary:
	for nodo in arbol:
		if nodo.get("clave", false):
			return {"preguntas": [nodo.pregunta], "respuesta": nodo.respuesta}
		for hija in nodo.get("hijas", []):
			if hija.get("clave", false):
				return {"preguntas": [nodo.pregunta, hija.pregunta], "respuesta": hija.respuesta}
	return {}
