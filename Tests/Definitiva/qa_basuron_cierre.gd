extends "res://Tests/Integracion/qa_mundos45.gd"
## Combate preparado: prueba eventos de las tres fases y cierre completo.
## No sustituye el recorrido humano del nivel ni las entradas del jugador.
func _ejecutar() -> void:
	Progreso.nueva_partida()
	await cargar("res://Scenes/Mundo1/nivel_3_rey_basuron.tscn")
	nivel.get("hud").call("cerrar_mision")
	actor.set("invulnerable", 10000.0)
	nivel.set("presentado", true)
	var jefe: Node3D = nivel.get("jefe")
	jefe.call("empezar", 1)
	for placa in jefe.get_node("Placas").get_children():
		for golpe in range(int(placa.get("golpes_necesarios"))):
			placa.call("recibir_limpieza", 1.0, placa.global_position)
	verificar(jefe.get("fase") == 2, "Basurón: limpiar placas activa escudo y refuerzos")
	for refuerzo in jefe.get("refuerzos"):
		refuerzo.call("restaurar_neutralizado", [])
	for i in range(int(jefe.get("clasificaciones_escudo"))):
		jefe.call("registrar_clasificacion", "RB_MG_QA%d" % i)
	verificar(jefe.call("compactadora_lista"), "Basurón: refuerzos y seis clasificaciones habilitan compactadora")
	jefe.call("romper_escudo")
	verificar(jefe.get("fase") == 3, "Basurón: compactadora expone núcleos")
	for ciclo in range(3):
		var nucleo: Node3D = jefe.call("nucleo_actual")
		for golpe in range(int(nucleo.get("golpes_necesarios"))):
			nucleo.call("recibir_limpieza", 1.0, nucleo.global_position)
		for i in range(int(jefe.get("clasificaciones_por_ciclo"))):
			jefe.call("registrar_clasificacion", "RB_c%d_QA%d" % [ciclo, i])
	verificar(jefe.get("fase") == 4, "Basurón: tres ciclos completan combate")
	await esperar(5.0)
	await captura("1-3_caida")
	await esperar(16.0)
	await captura("1-3_restauracion")
	verificar(jefe.has_node("FloresDeRestauracion"), "Basurón: cierre compartido conserva flores")
	verificar(not bool(nivel.get("_en_cinematica")) and actor.get("camara").current, "Basurón: cierre devuelve cámara")
	verificar(bool(nivel.get("terminado")), "Basurón: cierre registra nivel terminado")
	await descargar()
	get_tree().quit(0 if fallos == 0 else 1)
