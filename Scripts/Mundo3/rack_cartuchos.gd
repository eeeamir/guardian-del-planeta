class_name RackCartuchos
extends MaquinaAire
## Rack de cartuchos (N28): entrega un cartucho de filtro para reparar un
## purificador de calle. El Guardián lleva uno a la vez.


func _construir() -> void:
	modelo = U.modelo_o_existente(self, "Funcionales/N28_Rack_de_cartuchos.fbx", tamano)
	poner_letrero("CARTUCHOS", Color(1.0, 0.9, 0.5), tamano * 0.8 + 0.7)


func _puede_usar(j: Node) -> bool:
	var h: HerramientasM3 = herramientas_de(j)
	return h != null and not h.cartucho


func _texto_uso(_j: Node) -> String:
	return "E: tomar un cartucho de filtro"


func _usar(j: Node) -> void:
	var h: HerramientasM3 = herramientas_de(j)
	if h == null:
		return
	h.set_cartucho(true)
	Sonidos.reproducir("recoger")
	j.emit_signal("mensaje", "Cartucho tomado: instálalo en un purificador apagado (E).")
	usada.emit(self)
