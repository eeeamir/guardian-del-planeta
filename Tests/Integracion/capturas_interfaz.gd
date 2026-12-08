extends "res://Tests/Integracion/qa_mundos45.gd"
const NIVELES = preload("res://Tests/Definitiva/qa_consolidacion.gd").RUTAS
func _ejecutar() -> void:
	EVIDENCIAS = OS.get_environment("QA_EVIDENCE_DIR").trim_suffix("/") + "/"
	Progreso.nueva_partida()
	for i in range(15):
		if FileAccess.file_exists(EVIDENCIAS + "L%02d.png" % (i+1)): continue
		await cargar(NIVELES[i])
		nivel.get("hud").call("cerrar_mision")
		actor.set_physics_process(false)
		await esperar(2.0)
		get_tree().paused = true
		await captura("L%02d_HUD" % (i+1))
		nivel.get("hud").get_node("Raiz").hide()
		for name in ["flecha","marcador","faro"]:
			var n: Node3D = nivel.get(name)
			if n != null:n.hide()
		await captura("L%02d" % (i+1))
		await descargar()
	get_tree().quit()
