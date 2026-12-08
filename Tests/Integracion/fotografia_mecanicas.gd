extends "res://Tests/Integracion/qa_mundos45.gd"
const NIVELES = preload("res://Tests/Definitiva/qa_consolidacion.gd").RUTAS
var foto_cam: Camera3D
func foto(nombre: String) -> void:
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	await captura(nombre)
	print("FOTO ",nombre)
func encuadrar(obj: Node3D, distancia: float = 11.0) -> void:
	if not is_instance_valid(foto_cam):
		foto_cam = Camera3D.new()
		nivel.add_child(foto_cam)
	foto_cam.fov = 46
	foto_cam.far = 2000
	var centro: Vector3 = obj.global_position + Vector3.UP
	actor.global_position = obj.global_position + Vector3(0,0.94,3.0)
	actor.velocity = Vector3.ZERO
	foto_cam.global_position = centro + Vector3(0.65,1.0,1.2).normalized()*distancia
	foto_cam.look_at(centro)
	foto_cam.current = true
func limpiar_hud() -> void:
	nivel.get("hud").get_node("Raiz").hide()
	for nombre in ["flecha","marcador","faro"]:
		var n: Node3D = nivel.get(nombre)
		if n != null: n.hide()
func _ejecutar() -> void:
	EVIDENCIAS = OS.get_environment("QA_EVIDENCE_DIR").trim_suffix("/")+"/"
	Progreso.nueva_partida()
	for i in range(15):
		var ids: Array = [["TE01"],["TE02"],["TE03"],["TE04","TE05"],["TE06"],["TE07"],["TE08"],["TE09"],["TE10"],["TE11"],["TE12"],["TE13"],["TE14"],["TE15"],["TE16"]][i]
		if FileAccess.file_exists(EVIDENCIAS+String(ids[0])+".png") and (i%3 != 0 or FileAccess.file_exists(EVIDENCIAS+"FIN%02d.png"%(i/3+1))): continue
		await cargar(NIVELES[i])
		nivel.get("hud").call("cerrar_mision")
		nivel.get("hud").get_node("%CartelInicio").hide()
		actor.set_physics_process(false)
		await esperar(0.3)
		get_tree().paused = true
		var objetivo: Node3D = actor
		var distancia: float = 12.0
		if i%3==2:
			if i==5: objetivo = nivel.get("jefe").get("modelo")
			else: objetivo = nivel.get("jefe")
			distancia = 25.0 if i>=11 else 17.0
		elif i<3:
			objetivo = nivel.get("focos")[0] if i==0 else nivel.get("enemigos")[0]
		elif i<6:
			for o in nivel.get("objetivos_bosque"):
				if o.is_visible_in_tree() and String(o.get("tipo")) in (["plantar","joven"] if i==3 else ["fuego","arbol_incendio"]): objetivo=o; break
		elif i<9:
			objetivo = nivel.get("purificadores")[0] if not (nivel.get("purificadores") as Array).is_empty() else nivel.get("emisores")[0]
		else:
			for o in nivel.get("objetivos"):
				if o.is_visible_in_tree() and o.get("tipo") in (["fauna","flotante","residuo"] if i<12 else ["vuelo","nodo","escudo"]): objetivo=o; break
		if objetivo == null: objetivo = actor
		encuadrar(objetivo,distancia)
		for id in ids:
			if i == 3: nivel.call("_seleccionar_modo",1 if id == "TE04" else 0)
			if id=="TE05":
				objetivo.call("restaurar",2)
				get_tree().paused = false
				await esperar(0.3)
				get_tree().paused = true
			await foto(id)
		if i==0: await generales()
		if i%3 == 0:
			await restauracion(i/3+1)
		get_tree().paused = false
		foto_cam = null
		await descargar()
	get_tree().quit()
func generales() -> void:
	nivel.get("hud").get_node("Raiz").show()
	await foto("TG04")
	var baliza: Node3D = nivel.get("balizas")[0]
	encuadrar(baliza)
	nivel.get("hud").call("set_interaccion","Activar baliza")
	await foto("TG05")
	baliza.call("interactuar",actor)
	await foto("TG09")
	var foco: Node3D = nivel.get("focos")[0]
	encuadrar(foco)
	for golpe in range(20): foco.call("recibir_limpieza",1.0,foco.global_position)
	get_tree().paused = false
	await esperar(1.0)
	get_tree().paused = true
	var recogido: bool = false
	for r in get_tree().get_nodes_in_group("interactuable"):
		if nivel.is_ancestor_of(r) and r.get_script()!=null and String(r.get_script().resource_path).ends_with("/residuo.gd"):
			r.call("interactuar",actor)
			recogido = true
			break
	if recogido:
		await foto("TG06")
		nivel.call("_abrir_clasificacion",nivel.get("estaciones")[0])
		await foto("TG07")
		nivel.get("hud").call("cerrar_clasificacion")
	actor.global_position = nivel.get("punto_inicio")
	actor.set_physics_process(true)
	foto_cam.current = false
	actor.get("camara").current = true
	get_tree().paused = false
	await esperar(1.0)
	Input.action_press("correr"); Input.action_press("mover_arriba")
	await esperar(.6)
	get_tree().paused = true
	await foto("TG02")
	Input.action_release("mover_arriba"); Input.action_release("correr")
	get_tree().paused = false
	await accion("saltar")
	await esperar(.12)
	get_tree().paused = true
	await foto("TG03")
	actor.set_physics_process(false)
func restauracion(mundo: int) -> void:
	# Usa los mismos estados de restauración empleados por las balizas y pruebas.
	for f in nivel.get("focos"): f.call("restaurar_limpio",[])
	for e in nivel.get("enemigos"):
		if e.has_method("restaurar_neutralizado"): e.call("restaurar_neutralizado",[])
	if mundo == 2:
		for o in nivel.get("objetivos_bosque"): o.call("restaurar",10)
	elif mundo == 3:
		for e in nivel.get("emisores"): e.call("apagar",false)
		for p in nivel.get("purificadores"): p.call("reparar",false)
	elif mundo >= 4:
		for o in nivel.get("objetivos"): o.call("restaurar",o.call("secuencia").size())
	# El florecimiento es el efecto nativo de victoria, sin recolorear ni remodelar.
	if mundo <= 3: nivel.call("_florecer")
	nivel.call("_actualizar_todo")
	get_tree().paused = false
	await esperar(2.0)
	get_tree().paused = true
	limpiar_hud()
	encuadrar(actor,35.0)
	await foto("FIN%02d" % mundo)
