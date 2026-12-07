extends "res://Tests/Definitiva/qa_partida.gd"
## Reproducción física preparada del trayecto alrededor de la fuente costera.
func _ejecutar() -> void:
	Progreso.nueva_partida()
	await cargar(RUTAS[0])
	await esperar(.2)
	for obj in nivel.get("objetivos"):
		if String(obj.get("codigo"))!="BX05":obj.call("restaurar",obj.call("secuencia").size())
	nivel.set("fase",2);nivel.call("_aplicar_fase");nivel.call("_actualizar_todo")
	actor.position=Vector3(-5.13,.86,-28.77)
	await esperar(.2)
	mapa.region=Rect2i(-13,-35,27,40);mapa.cell_size=Vector2.ONE;mapa.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES;mapa.update()
	destino=nivel.get("por_id")["BX05"]
	_construir_mapa();camino=_ruta(destino)
	print("CAMINO ",camino," destino=",destino.position)
	for i in range(300):
		await get_tree().physics_frame
		_soltar()
		while not camino.is_empty() and Vector2(actor.position.x,actor.position.z).distance_to(camino[0])<.55:camino.remove_at(0)
		if not camino.is_empty():_mover(Vector3(camino[0].x,actor.position.y,camino[0].y)-actor.position)
		if i%30==0:
			var choques: Array=[]
			for j in actor.get_slide_collision_count():choques.append(str(actor.get_slide_collision(j).get_collider().get_path()))
			print("FISICA ",i," p=",actor.position," siguiente=",camino[0] if not camino.is_empty() else Vector2.ZERO," choques=",choques)
	_soltar()
	var cam: Camera3D=actor.get("camara")
	var cursor: Vector2=cam.unproject_position(destino.call("punto_de_mira"))
	print("BLANCO linea=",_linea(destino)," cursor=",cursor," libre=",_cursor_libre(cursor))
	var pantalla: Vector2=get_viewport().get_final_transform()*cursor
	for presionado in [true,false]:
		var clic:=InputEventMouseButton.new();clic.button_index=MOUSE_BUTTON_LEFT;clic.position=pantalla;clic.global_position=pantalla;clic.pressed=presionado
		Input.parse_input_event(clic);await get_tree().process_frame
	await esperar(1.8)
	verificar(bool(destino.call("completo")),"BX05 accesible caminando y disparando sin mover el cursor del sistema")
	await descargar()
	get_tree().quit(0 if fallos==0 else 1)
