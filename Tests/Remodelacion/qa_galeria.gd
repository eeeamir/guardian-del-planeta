extends "res://Tests/Integracion/qa_mundos45.gd"
func general(id: String, estado: String) -> void:
	var cam := Camera3D.new()
	nivel.add_child(cam)
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.size=49.0
	cam.position=Vector3(32,65,36)
	cam.look_at(Vector3(0,0,-22))
	cam.current=true
	var pausa_previa: bool = get_tree().paused
	get_tree().paused=true
	nivel.get("hud").get_node("Raiz").hide()
	var rotulos: Dictionary = {}
	for etiqueta in nivel.find_children("*","Label3D",true,false):
		rotulos[etiqueta]=etiqueta.visible
		etiqueta.hide()
	for nombre in ["flecha","marcador","faro"]:
		var guia: Node3D = nivel.get(nombre)
		if guia != null: guia.hide()
	await captura(id+"_revision_"+estado)
	for etiqueta in rotulos:
		if is_instance_valid(etiqueta): etiqueta.visible=rotulos[etiqueta]
	get_tree().paused=pausa_previa
	cam.queue_free()
	(actor.get("camara") as Camera3D).current=true
func _ejecutar() -> void:
	Progreso.nueva_partida()
	for ruta in RUTAS:
		await cargar(ruta)
		var id: String=nivel.call("id_nivel")
		await esperar(4.2)
		await captura(id+"_revision_jugador")
		await general(id,"general")
		# State prepared solely to inspect final lighting and restoration assets.
		var jefe: Node = nivel.get("jefe")
		if jefe != null:
			jefe.set("presentado",true)
			jefe.set("cierre",true)
		for obj in nivel.get("objetivos"):
			if not bool(obj.get("transito")): obj.call("restaurar",(obj.call("secuencia") as Array).size())
		nivel.set("fase",nivel.get("fase_final"))
		nivel.set("clasificados",nivel.call("_residuos_extra_totales"))
		nivel.call("_aplicar_fase")
		nivel.call("_actualizar_todo")
		await esperar(1.3)
		verificar(int(nivel.call("_porcentaje_restauracion"))==100,id+" estado preparado para inspección visual")
		await general(id,"restaurado")
		await descargar()
	print("RESULTADO GALERIA: "+str(pruebas-fallos)+"/"+str(pruebas))
	get_tree().quit(0 if fallos==0 else 1)
