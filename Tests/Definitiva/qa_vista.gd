extends "res://Tests/Integracion/qa_mundos45.gd"
func _ejecutar() -> void:
	Progreso.nueva_partida()
	for id in OS.get_cmdline_user_args():
		await _vista(id)
	get_tree().quit(0 if fallos==0 else 1)

func _vista(id: String) -> void:
	await cargar(RUTAS[(int(id[0])-4)*3+int(id[2])-1])
	await esperar(4.2)
	verificar(not bool(actor.get("muerto")),"entrada jugable "+id)
	print("OBJETIVOS ",nivel.get("por_id").keys())
	await captura(id+"_jugador")
	var pausa: bool = get_tree().paused
	get_tree().paused=true
	for etiqueta in nivel.find_children("*","Label3D",true,false): etiqueta.hide()
	for n in ["flecha","faro","marcador"]:
		var obj: Node3D = nivel.get(n)
		if obj!=null: obj.hide()
	var v:=SubViewport.new()
	v.size=Vector2i(1280,960)
	v.world_3d=nivel.get_world_3d()
	v.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	add_child(v)
	var cam:=Camera3D.new();v.add_child(cam)
	cam.position=Vector3(0,37,25)
	cam.look_at(Vector3(0,0,-15.5))
	cam.fov=43.0
	cam.current=true
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	v.get_texture().get_image().save_png(EVIDENCIAS+id+"_general.png")
	v.queue_free()
	get_tree().paused=pausa
	await descargar()
