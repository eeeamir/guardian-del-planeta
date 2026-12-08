class_name DispensadorFiltros
extends MaquinaAire
## Dispensador de filtros (O13): canjea oxígeno por un filtro completo.
## Sin oxígeno no hay saldo negativo: indica la estación de filtrado gratuita.


func _construir() -> void:
	modelo = U.modelo_o_existente(self, "Funcionales/O13_Dispensador_de_filtros.fbx", tamano)
	poner_letrero("FILTROS: %d OXÍGENO" % D.OXIGENO_POR_FILTRO, Color(0.6, 0.95, 1.0), tamano + 0.7)


func _puede_usar(j: Node) -> bool:
	var h: HerramientasM3 = herramientas_de(j)
	return h != null and h.filtro < D.FILTRO_MAXIMO


func _texto_uso(_j: Node) -> String:
	return "E: filtro nuevo (%d de oxígeno)" % D.OXIGENO_POR_FILTRO


func _usar(j: Node) -> void:
	var h: HerramientasM3 = herramientas_de(j)
	if h == null:
		return
	if not Progreso.gastar_monedas("oxigeno", D.OXIGENO_POR_FILTRO):
		Sonidos.reproducir("sin_carga")
		j.emit_signal("mensaje", "Faltan cubos de oxígeno. La estación de filtrado recarga gratis.")
		return
	h.recargar_filtro(D.FILTRO_MAXIMO)
	Sonidos.reproducir("moneda", 0.0, 0.8)
	j.emit_signal("mensaje", "Filtro nuevo: máscara al 100 %.")
	usada.emit(self)
