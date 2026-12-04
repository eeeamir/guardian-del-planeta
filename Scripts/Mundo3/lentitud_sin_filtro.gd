extends Node3D
## El Guardián ya camina más lento dentro de una "mancha" (grupo "mancha").
## Este nodo se comporta como una mancha que cubre al jugador solo cuando
## respira smog con el filtro agotado.

var herramientas: Node


func _ready() -> void:
	add_to_group("mancha")


func contiene(_punto: Vector3) -> bool:
	return herramientas != null and bool(herramientas.get("dentro_smog")) and bool(herramientas.call("sin_filtro"))


## Una mancha normal se limpia con agua; esta no.
func esta_limpio() -> bool:
	return true
