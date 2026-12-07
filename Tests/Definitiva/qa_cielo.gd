extends "res://Tests/Integracion/qa_mundos45.gd"
## Prueba física preparada de vuelo/poses/aterrizaje y derrota por vacío.
func _ejecutar() -> void:
	Progreso.nueva_partida()
	var ids: PackedStringArray=OS.get_cmdline_user_args()
	for id in ids:
		await cargar(RUTAS[3+int(String(id)[2])-1])
		await esperar(1)
		var cruce: Node3D=nivel.get("por_id")["V01"]
		for codigo in cruce.get("dependencias"):
			var previo: Node3D=nivel.get("por_id")[codigo]
			previo.set("estado",previo.call("secuencia").size())
			previo.call("refrescar")
		nivel.call("_actualizar_todo")
		await esperar(.2) # Aplicar la apertura diferida de la compuerta tras preparar requisitos.
		var q:=PhysicsRayQueryParameters3D.create(Vector3(0,2,-8),Vector3(0,-4,-8),1)
		q.exclude=[actor.get_rid()]
		verificar(actor.get_world_3d().direct_space_state.intersect_ray(q).is_empty(),id+" vacío real sin puente invisible")
		actor.position=cruce.position+Vector3(0,.9,1)
		await esperar(.2)
		await accion("interactuar")
		await esperar(.55)
		verificar(bool(actor.get("volando")),id+" E inicia vuelo físico")
		verificar(float(actor.get("energia"))<=70.1,id+" vuelo consume 30 energía")
		var pose: Node3D=actor.get("pose_aerea")
		verificar(pose!=null and String(pose.get("estado_visual"))!="suelo" and pose.get("huesos").size()>=10,id+" pose aérea articulada sobre esqueleto original")
		verificar(absf((actor.get("pivote_visual") as Node3D).rotation.x)>.08,id+" vuelo inclina el cuerpo")
		await captura(String(id)+"_pose_vuelo")
		await esperar(3)
		verificar(not bool(actor.get("volando")) and actor.position.y>.7 and actor.position.z<-11,id+" aterrizaje seguro sin caída")
		actor.position=Vector3(0,.9,-8)
		actor.call("cancelar_vuelo")
		actor.set("invulnerable",0.0)
		await esperar(1.6)
		verificar(bool(actor.get("muerto")) and int(actor.get("vida"))==0,id+" caer al vacío termina el intento")
		verificar(bool(nivel.get("derrota_por_vacio")) and Progreso.checkpoint_de(id).is_empty(),id+" vacío obliga a reiniciar el nivel")
		await captura(String(id)+"_derrota_vacio")
		await descargar()
	var f:=FileAccess.open(EVIDENCIAS+"cielo_"+"_".join(ids)+".json",FileAccess.WRITE)
	f.store_string(JSON.stringify({"pruebas":pruebas,"fallos":fallos,"registros":registros,"alcance":"Escenarios físicos preparados; no partida completa."},"\t"))
	get_tree().quit(0 if fallos==0 else 1)
