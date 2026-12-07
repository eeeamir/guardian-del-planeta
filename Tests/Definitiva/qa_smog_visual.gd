extends "res://Tests/Integracion/qa_mundos45.gd"
## Evidencia visual de secuencias internas en un escenario preparado.
func _ejecutar() -> void:
	if not visual:
		get_tree().quit(2)
		return
	Progreso.nueva_partida()
	await cargar("res://Scenes/Mundo3/nivel_3_3_senor_smog.tscn")
	nivel.get("hud").call("cerrar_mision")
	await esperar(4.2)
	nivel.call("_presentar_jefe")
	await esperar(1.9)
	await captura("3-3_presentacion")
	await esperar(1.9)
	verificar(actor.get("camara").current and not bool(actor.get("bloqueado")),"presentación devuelve cámara y controles")
	# Solo se prepara el disparador de derrota; las fases se prueban en qa_consolidacion.
	nivel.get("jefe").call("_derrotar")
	await esperar(1.2)
	await captura("3-3_desintegracion")
	await esperar(3.1)
	await captura("3-3_cielo_restaurado")
	verificar(actor.get("camara").current and not bool(nivel.get("en_cinematica")),"derrota devuelve cámara")
	await descargar()
	get_tree().quit(0 if fallos==0 else 1)
