extends "res://Tests/Integracion/qa_mundos45.gd"
const SALIDA: String = "res://Docs/Remodelacion/Mundos4y5/Evidencias/"
func captura(nombre: String) -> void:
	await foto(nombre)
func foto(nombre: String) -> void:
	if not visual: return
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(SALIDA + nombre + ".png")
func _ejecutar() -> void:
	Progreso.nueva_partida()
	var id: String = OS.get_cmdline_user_args()[0]
	var indice: int = (int(id[0])-4)*3+int(id[2])-1
	await cargar(RUTAS[indice])
	await esperar(4.2)
	verificar(actor.global_position.y > 0.7 and actor.global_position.y < 1.2, "entrada sobre suelo a altura cero")
	await foto(id+"_jugador")
	var cam := Camera3D.new()
	nivel.add_child(cam)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 49.0
	cam.position = Vector3(32,65,36)
	cam.look_at(Vector3(0,0,-22))
	cam.current = true
	nivel.get("hud").get_node("Raiz").hide()
	await esperar(0.5)
	await foto(id+"_general")
	cam.position = Vector3(0,85,-21.99)
	cam.look_at(Vector3(0,0,-22))
	cam.size = 106.0
	await foto(id+"_planta")
	cam.queue_free()
	(actor.get("camara") as Camera3D).current = true
	nivel.get("hud").get_node("Raiz").show()
	verificar(not CinematicasReservadas.HABILITADAS,"videos narrativos generales desactivados")
	for nombre in ["CompuertaCosta","CompuertaEscudos","BarreraAcceso","BarreraFinal"]:
		var puerta: Node3D = nivel.get_node_or_null("07_Juego/"+nombre)
		if puerta==null: continue
		for x in [-11.0,0.0,11.0]:
			var z: float = puerta.global_position.z
			var q := PhysicsRayQueryParameters3D.create(Vector3(x,1,z+1),Vector3(x,1,z-1),1)
			verificar(not actor.get_world_3d().direct_space_state.intersect_ray(q).is_empty(),"compuerta cerrada sin hueco "+nombre+" x="+str(x))
	nivel.set("ataque_reservado_hasta",0.0)
	verificar(bool(nivel.call("reservar_ataque",1.5)),"primer aviso reserva el turno")
	verificar(not bool(nivel.call("reservar_ataque",1.5)),"segundo aviso espera el turno")
	await probar_municion(id)
	await accion("pausa")
	verificar(get_tree().paused,"pausa con entrada")
	var turno: float = nivel.get("ataque_reservado_hasta")
	await esperar(0.2)
	verificar(is_equal_approx(turno,float(nivel.get("ataque_reservado_hasta"))),"pausa conserva el turno de ataque")
	await accion("pausa")
	verificar(not get_tree().paused,"reanuda con entrada")
	verificar(await caminar_hacia(Vector3(0,0.94,-2)),"recorrido físico inicial libre")
	# Raycasts test actual collision footprint, including both boundary ends.
	for x in [-13.0,13.0]:
		var q := PhysicsRayQueryParameters3D.create(Vector3(x-1,1,2),Vector3(x+1,1,2),1)
		verificar(not actor.get_world_3d().direct_space_state.intersect_ray(q).is_empty(),"límite físico visible x="+str(x))
	for o in nivel.get("ecodatos"):
		verificar(absf(o.global_position.x)<12.5 and o.global_position.z > -49.5,"EcoDato dentro del perímetro")
	await probar_disparo(id)
	await probar_estaciones(id)
	await probar_botas(id)
	await probar_transporte(id)
	await probar_presentacion(id)
	await probar_nucleo_original(id)
	# Measure a bounded sample, no sustained FPS certification.
	await esperar(3)
	var datos: Dictionary = {"nivel":id,"pruebas":pruebas,"fallos":fallos,"registros":registros,"fps_muestra":Engine.get_frames_per_second(),"draw_calls":Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),"triangulos":Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME),"nota":"Muestra breve, no sustituye 20 minutos ni prueba humana"}
	var f := FileAccess.open(SALIDA+id+"_qa.json",FileAccess.WRITE)
	f.store_string(JSON.stringify(datos,"\t"))
	await descargar()
	print("RESULTADO MAPA "+id+": "+str(pruebas-fallos)+"/"+str(pruebas))
	get_tree().quit(0 if fallos==0 else 1)
