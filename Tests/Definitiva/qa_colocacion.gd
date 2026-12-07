extends "res://Tests/Integracion/qa_mundos45.gd"
## Detecta coleccionables enterrados dentro de colisiones estáticas.
func _ejecutar() -> void:
	Progreso.nueva_partida()
	for ruta in RUTAS:
		await cargar(ruta)
		await esperar(.1)
		var exclusiones: Array[RID]=[actor.get_rid()]
		for obj in nivel.get("objetivos"):
			if obj.is_in_group("enemigo_auxiliar"):exclusiones.append((obj.get("forma").get_parent() as CollisionObject3D).get_rid())
		var objetivos: Array=[]
		for n in nivel.get_node("07_Juego").get_children():
			if n is Node3D and (String(n.name).begins_with("EcoDato") or String(n.name).begins_with("Capsula") or String(n.name).begins_with("Ficha")):objetivos.append(n)
		for n in objetivos:
			var forma:=CapsuleShape3D.new();forma.radius=.4;forma.height=1.7
			var q:=PhysicsShapeQueryParameters3D.new();q.shape=forma;q.collision_mask=1;q.exclude=exclusiones;q.transform=Transform3D(Basis.IDENTITY,n.global_position+Vector3.UP*.92)
			var hits:=actor.get_world_3d().direct_space_state.intersect_shape(q)
			var nombres: Array=[]
			for hit in hits:nombres.append(String((hit["collider"] as Node).get_path()))
			verificar(hits.is_empty(),String(nivel.call("id_nivel"))+" "+String(n.name)+" libre de obstáculos "+str(nombres))
		await descargar()
	var f:=FileAccess.open(EVIDENCIAS+"colocacion.json",FileAccess.WRITE)
	f.store_string(JSON.stringify({"pruebas":pruebas,"fallos":fallos,"registros":registros},"\t"))
	get_tree().quit(0 if fallos==0 else 1)
