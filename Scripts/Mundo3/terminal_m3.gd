class_name TerminalM3
extends Node3D
## Punto de interacción con E que reenvía a su dueño (emisor, generador...).
## El dueño implementa terminal_puede(j), terminal_texto(j) y terminal_usar(j).

var dueno: Node
var radio_interaccion: float = 0.6


func _ready() -> void:
	add_to_group("interactuable")


func puede_interactuar(j: Node) -> bool:
	return dueno != null and bool(dueno.call("terminal_puede", j))


func texto_interaccion(j: Node) -> String:
	return String(dueno.call("terminal_texto", j))


func resaltar(activo: bool) -> void:
	Resaltado.aplicar(get_node_or_null("Modelo"), activo)


func interactuar(j: Node) -> void:
	dueno.call("terminal_usar", j)
