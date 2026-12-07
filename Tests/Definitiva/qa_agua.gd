extends "res://Tests/Integracion/qa_mundos45.gd"
## Escenarios físicos preparados: el agua no usa la regla de vacío del cielo.
func _ejecutar() -> void:
	Progreso.nueva_partida()
	for ruta in RUTAS.slice(0,3):
		await cargar(ruta)
		await esperar(.5)
		var id: String=nivel.call("id_nivel")
		var q:=PhysicsRayQueryParameters3D.create(Vector3(0,2,-7),Vector3(0,-2,-7),1)
		q.exclude=[actor.get_rid()]
		verificar(actor.get_world_3d().direct_space_state.intersect_ray(q).is_empty(),id+" agua sin suelo invisible")
		actor.set("criogenia",0.0)
		actor.global_position=Vector3(0,.86,-7)
		actor.velocity=Vector3.ZERO
		var vida_antes: int=actor.get("vida")
		await esperar(1.5)
		verificar(int(actor.get("vida"))==vida_antes-1,id+" caer al agua consume un corazón")
		verificar(not bool(actor.get("muerto")) and not bool(nivel.get("derrota_por_vacio")),id+" agua no produce derrota por vacío")
		verificar(actor.global_position.distance_to(nivel.call("punto_reaparicion"))<1.0,id+" rescate devuelve a costa segura")
		actor.set("criogenia",9.0)
		actor.global_position=Vector3(0,.86,-7)
		actor.velocity=Vector3.ZERO
		await esperar(.5)
		verificar(actor.global_position.y>.5 and float(actor.get("criogenia"))<9.0,id+" botas crean apoyo real y consumen criogenia")
		if id != "4-1":
			for codigo in ["ACCESO","AX01","AX02"]:
				var obj: Node = nivel.get("por_id").get(codigo)
				if obj != null: obj.call("restaurar",obj.call("secuencia").size())
			nivel.call("_actualizar_todo")
			await cruzar_ruta(id+" H01/H01R",nivel.get("por_id")["H01"].global_position+Vector3.UP*.86,nivel.get("por_id")["H01R"].global_position+Vector3.UP*.86)
			if id == "4-3":
				for obj in nivel.get("objetivos"):
					if int(obj.get("fase")) < 3: obj.call("restaurar",obj.call("secuencia").size())
				nivel.set("fase",3)
				nivel.call("_aplicar_fase")
			await cruzar_ruta(id+" H02/H02R",nivel.get("por_id")["H02"].global_position+Vector3.UP*.86,nivel.get("por_id")["H02R"].global_position+Vector3.UP*.86)
		await descargar()
	var f:=FileAccess.open(EVIDENCIAS+"agua.json",FileAccess.WRITE)
	f.store_string(JSON.stringify({"pruebas":pruebas,"fallos":fallos,"registros":registros,"alcance":"Escenarios físicos preparados; no partida completa."},"\t"))
	get_tree().quit(0 if fallos==0 else 1)

func cruzar_ruta(etiqueta: String,desde: Vector3,hasta: Vector3) -> void:
	actor.position = desde
	actor.velocity = Vector3.ZERO
	actor.set("criogenia",100.0)
	var vida: int = int(actor.get("vida"))
	for destino in [hasta,desde]:
		var tiempo: float = 0.0
		while Vector2(actor.position.x-destino.x,actor.position.z-destino.z).length()>0.7 and tiempo<8.0 and not bool(actor.get("muerto")):
			var d: Vector3 = (destino-actor.position).normalized()
			var cam: Camera3D = actor.get("camara")
			var x: Vector3 = cam.global_basis.x
			x.y=0; x=x.normalized()
			var z: Vector3 = cam.global_basis.z
			z.y=0; z=z.normalized()
			var entrada := Vector2(d.dot(x),d.dot(z)).normalized()
			for accion in ["mover_izquierda","mover_derecha","mover_arriba","mover_abajo"]: Input.action_release(accion)
			if entrada.x < -.1: Input.action_press("mover_izquierda",-entrada.x)
			if entrada.x > .1: Input.action_press("mover_derecha",entrada.x)
			if entrada.y < -.1: Input.action_press("mover_arriba",-entrada.y)
			if entrada.y > .1: Input.action_press("mover_abajo",entrada.y)
			await get_tree().physics_frame
			tiempo += actor.get_physics_process_delta_time()
		for accion in ["mover_izquierda","mover_derecha","mover_arriba","mover_abajo"]: Input.action_release(accion)
		verificar(Vector2(actor.position.x-destino.x,actor.position.z-destino.z).length()<0.8,etiqueta+" tramo alcanzado con entradas y botas")
	verificar(int(actor.get("vida"))==vida and float(actor.get("criogenia"))>0,etiqueta+" ida y vuelta sin caída ni agotar reserva")
