extends "res://Tests/Integracion/qa_mundos45.gd"
const NIVELES = preload("res://Tests/Definitiva/qa_consolidacion.gd").RUTAS
func foto(id: String) -> void:
	get_tree().paused = true
	await RenderingServer.frame_post_draw
	await captura(id)
	print("FOTO ACCION ",id)
	get_tree().paused = false
func encuadrar(punto: Vector3, distancia: float = 12.0) -> void:
	var cam: Camera3D = actor.get("camara")
	cam.global_position = punto+Vector3(.6,1.0,1.2).normalized()*distancia
	cam.look_at(punto+Vector3.UP)
	cam.current = true
func preparar() -> void:
	nivel.get("hud").call("cerrar_mision")
	nivel.get("hud").get_node("%CartelInicio").hide()
	await esperar(.3)
func _ejecutar() -> void:
	EVIDENCIAS=OS.get_environment("QA_EVIDENCE_DIR").trim_suffix("/")+"/"
	Progreso.nueva_partida()
	await cargar(NIVELES[0]); await preparar()
	await esperar(.8)
	Input.action_press("correr");Input.action_press("mover_arriba")
	await esperar(.5)
	print("RESISTENCIA FOTO ",actor.get("resistencia"))
	await foto("TG02")
	Input.action_release("correr");Input.action_release("mover_arriba")
	await esperar(.2)
	await accion("saltar");await esperar(.18)
	await foto("TG03")
	await esperar(.8)
	var foco: Node3D=nivel.get("focos")[0]
	actor.global_position=foco.global_position+Vector3(0,.94,4)
	actor.velocity=Vector3.ZERO
	encuadrar(foco.global_position)
	actor.call("_empezar_disparo",foco.global_position+Vector3.UP)
	var limite: int=Time.get_ticks_msec()+2500
	var disparo: bool=false
	while Time.get_ticks_msec()<limite:
		for n in nivel.get_children():
			if n.get_script()!=null and String(n.get_script().resource_path).contains("proyectil_ecoblaster"): disparo=true
		if disparo:break
		await get_tree().physics_frame
	await foto("TG04")
	await descargar()
	await cargar(NIVELES[9]);await preparar()
	actor.call("seleccionar_modo",5)
	actor.set("criogenia",100.0)
	actor.global_position=Vector3(3,.94,-7)
	actor.velocity=Vector3.ZERO
	await esperar(.35)
	await foto("TE11")
	await descargar()
	await cargar(NIVELES[10]);await preparar()
	for o in nivel.get("objetivos"):
		if o.get("tipo")!="fauna":continue
		preparar_dependencias(o)
		nivel.set("fase",o.get("fase"));nivel.call("_aplicar_fase");nivel.call("_actualizar_acceso")
		actor.set("criogenia",100.0)
		actor.call("seleccionar_modo",5)
		actor.global_position=o.global_position+Vector3(0,.94,3)
		actor.velocity=Vector3.ZERO
		await esperar(.25)
		await foto("TE12")
		break
	await descargar()
	await cargar(NIVELES[12]);await preparar()
	var vuelo: Node3D=nivel.get("por_id")["V01"]
	preparar_dependencias(vuelo)
	nivel.call("_actualizar_todo")
	await esperar(.2)
	actor.global_position=vuelo.global_position+Vector3(0,.94,1)
	actor.velocity=Vector3.ZERO
	vuelo.call("interactuar",actor)
	await esperar(.55)
	print("VUELO FOTO ",actor.get("volando"))
	await foto("TE14")
	await descargar()
	get_tree().quit()
