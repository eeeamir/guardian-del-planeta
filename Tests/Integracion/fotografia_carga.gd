extends "res://Tests/Integracion/qa_mundos45.gd"
const NIVELES = preload("res://Tests/Definitiva/qa_consolidacion.gd").RUTAS
func _ejecutar() -> void:
	EVIDENCIAS = OS.get_environment("QA_EVIDENCE_DIR").trim_suffix("/")+"/"
	Progreso.nueva_partida()
	for i in range(15):
		await cargar(NIVELES[i])
		nivel.get("hud").call("cerrar_mision")
		actor.set_physics_process(false)
		await esperar(.3)
		get_tree().paused = true
		nivel.get("hud").get_node("Raiz").hide()
		for etiqueta in nivel.find_children("*","Label3D",true,false): etiqueta.hide()
		for nombre in ["flecha","marcador","faro"]:
			var n: Node3D=nivel.get(nombre)
			if n!=null:n.hide()
		var centro: Vector3 = actor.global_position
		if i%3 == 2:
			var jefe: Node3D = nivel.get("jefe")
			centro = jefe.get("modelo").global_position if i==5 else jefe.global_position
		elif i<3: centro = nivel.get("focos")[0].global_position
		elif i<6: centro = nivel.get("objetivos_bosque")[0].global_position
		elif i<9: centro = nivel.get("emisores")[0].global_position
		else: centro = Vector3(0,0,-18)
		var cam := Camera3D.new()
		nivel.add_child(cam)
		cam.fov = 48
		cam.far = 2000
		cam.global_position = centro + Vector3(.6,1.0,1.1).normalized()*(48.0 if i>=9 else 34.0)
		cam.look_at(centro+Vector3.UP)
		cam.current = true
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		await captura("L%02d"%(i+1))
		print("FOTO CARGA L%02d"%(i+1))
		get_tree().paused = false
		await descargar()
	get_tree().quit()
