class_name EstacionFiltrado
extends MaquinaAire
## Estación de filtrado (N27). Recarga GRATIS el filtro de la máscara hasta
## un nivel medio: es la alternativa para no quedarse nunca sin aire limpio.


func _construir() -> void:
	modelo = U.modelo_o_existente(self, "Funcionales/N27_Estacion_de_filtrado.fbx", tamano)
	poner_letrero("FILTRO GRATIS", Color(0.6, 0.95, 1.0), tamano + 0.7)


func _puede_usar(j: Node) -> bool:
	var h: HerramientasM3 = herramientas_de(j)
	return h != null and h.filtro < D.FILTRO_ESTACION_GRATIS


func _texto_uso(_j: Node) -> String:
	return "E: recargar filtro hasta %d %%" % int(D.FILTRO_ESTACION_GRATIS)


func _usar(j: Node) -> void:
	var h: HerramientasM3 = herramientas_de(j)
	if h != null and h.recargar_filtro(D.FILTRO_ESTACION_GRATIS):
		Sonidos.reproducir("reparacion", -4.0)
		j.emit_signal("mensaje", "Filtro recargado. Con oxígeno, el dispensador lo llena al máximo.")
		usada.emit(self)
