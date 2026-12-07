extends "res://Tests/Integracion/qa_mundos45.gd"
func _ejecutar() -> void:
	Progreso.nueva_partida()
	var id: String = OS.get_cmdline_user_args()[0]
	var indice: int = (int(id[0])-4)*3+int(id[2])-1
	await cargar(RUTAS[indice])
	await esperar(4.2)
	if id in ["4-1","4-2"]:
		var codigo: String = "F01" if id=="4-1" else "S01"
		var obj: Node3D = nivel.get("por_id")[codigo]
		var p: Vector3 = obj.get("punto_base")
		var q := PhysicsRayQueryParameters3D.create(p+Vector3.UP*5,p+Vector3.DOWN*3,1)
		q.exclude=[actor.get_rid(),(obj.get("forma").get_parent() as CollisionObject3D).get_rid()]
		verificar(actor.get_world_3d().direct_space_state.intersect_ray(q).is_empty(),id+" objetivo marino situado en agua, fuera del muelle")
	await probar_todos_los_blancos(id)
	print("RESULTADO BLANCOS "+id+": "+str(pruebas-fallos)+"/"+str(pruebas))
	await descargar()
	get_tree().quit(0 if fallos==0 else 1)
