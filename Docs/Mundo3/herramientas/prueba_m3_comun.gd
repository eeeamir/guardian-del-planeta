extends Node
## Funciones comunes de las pruebas del Mundo 3 (se copian al inicio de cada prueba).

var nivel: Node3D
var j: CharacterBody3D
var hud: CanvasLayer
var h: Node
var fallos: Array[String] = []
var n_cap: int = 0
var prefijo: String = "m3"


func ok(cond: bool, texto: String) -> void:
	print(("  OK   " if cond else "  FALLA ") + texto)
	if not cond:
		fallos.append(texto)


func esperar(seg: float) -> void:
	await get_tree().create_timer(seg).timeout


func cap(nombre: String) -> void:
	await RenderingServer.frame_post_draw
	n_cap += 1
	get_viewport().get_texture().get_image().save_png("/tmp/%s_%02d_%s.png" % [prefijo, n_cap, nombre])


func accion(nombre: String) -> void:
	var e := InputEventAction.new()
	e.action = nombre
	e.pressed = true
	Input.parse_input_event(e)
	await get_tree().process_frame
	var e2 := InputEventAction.new()
	e2.action = nombre
	e2.pressed = false
	Input.parse_input_event(e2)


func tecla_q() -> void:
	await accion("cambiar_modo")
	await esperar(0.1)


func modo(nombre: String) -> void:
	var g := 0
	while String(HerramientasM3.modo) != nombre and g < 6:
		await tecla_q()
		g += 1


func ir(pos: Vector3) -> void:
	j.global_position = Vector3(pos.x, maxf(pos.y, 0.0) + 1.1, pos.z)
	j.velocity = Vector3.ZERO
	await get_tree().physics_frame
	await get_tree().physics_frame


## Clic real del ratón sobre un punto 3D (pasa por HerramientasM3 y el Guardián).
func clic_en(p: Vector3) -> void:
	# unproject da coordenadas del viewport (1600x900); el evento entra en
	# coordenadas de ventana (override 1280x720 + stretch canvas_items).
	var pos: Vector2 = get_viewport().get_final_transform() * j.camara.unproject_position(p)
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = true
	e.position = pos
	e.global_position = pos
	Input.parse_input_event(e)
	await get_tree().process_frame
	var e2 := InputEventMouseButton.new()
	e2.button_index = MOUSE_BUTTON_LEFT
	e2.pressed = false
	e2.position = pos
	Input.parse_input_event(e2)


func disparar_a(obj: Node3D, maximo: int = 10) -> void:
	for i in range(maximo):
		if not is_instance_valid(obj) or bool(obj.call("esta_limpio")):
			return
		await clic_en(obj.call("punto_de_mira"))
		await esperar(0.25)
		var g := 0
		while bool(j.get("accion_disparo")) and g < 120:
			await get_tree().physics_frame
			g += 1
		await esperar(0.2)


func usar(obj: Node3D, desplazamiento: Vector3 = Vector3(0, 0, 1.6)) -> void:
	await ir(obj.global_position + desplazamiento)
	await esperar(0.2)
	await accion("interactuar")
	await esperar(0.3)


## Se coloca entre el objeto y la cámara, para que el objetivo quede cerca
## del centro de la pantalla (lejos de los paneles del HUD).
func cerca(obj: Node3D, d: float = 6.0, intento: int = 0) -> void:
	var p: Vector3 = obj.global_position
	# Si algo tapa el tiro (farola, muro), el reintento rodea el objetivo.
	var ang: float = PI / 4.0 + float(intento) * 0.9
	await ir(Vector3(p.x + cos(ang) * d, 0, p.z + sin(ang) * d))
	await esperar(0.8)
	await esperar(0.3)


func cargar_nivel(ruta: String) -> void:
	nivel = load(ruta).instantiate()
	get_tree().root.add_child.call_deferred(nivel)
	await get_tree().process_frame
	await get_tree().process_frame
	get_tree().current_scene = nivel
	await esperar(1.0)
	j = nivel.jugador
	hud = nivel.hud
	h = nivel.herramientas


func cerrar_mision() -> void:
	await accion("ui_accept")
	await esperar(0.4)


func resumen(titulo: String) -> void:
	print("\n==== RESULTADO %s: %d fallas" % [titulo, fallos.size()])
	for f in fallos:
		print("  - ", f)
