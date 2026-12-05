extends Node3D
var radio_interaccion: float = 1.0
func _ready() -> void:
	add_to_group("interactuable")
func puede_interactuar(_j: Node) -> bool:
	return true
func texto_interaccion(_j: Node) -> String:
	return "Canjear 2 calor por criogenia o 2 oxígeno por filtro"
func resaltar(_a: bool) -> void:
	pass
func interactuar(j: Node) -> void:
	if float(j.get("criogenia")) < 100.0 and Progreso.gastar_monedas("calor",2):
		j.set("criogenia",100.0)
		Progreso.guardar()
		j.emit_signal("mensaje","Suministros criogénicos recuperados.")
	elif float(j.get("filtro")) < 100.0 and Progreso.gastar_monedas("oxigeno",2):
		j.set("filtro",100.0)
		Progreso.guardar()
		j.emit_signal("mensaje","Filtro limpio instalado.")
	else:
		j.emit_signal("mensaje","Recursos completos o fichas insuficientes. Busca un dispensador o una baliza sin activar.")
