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
		await descargar()
	var f:=FileAccess.open(EVIDENCIAS+"agua.json",FileAccess.WRITE)
	f.store_string(JSON.stringify({"pruebas":pruebas,"fallos":fallos,"registros":registros,"alcance":"Escenarios físicos preparados; no partida completa."},"\t"))
	get_tree().quit(0 if fallos==0 else 1)
