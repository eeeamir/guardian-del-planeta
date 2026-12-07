extends Node
## Pruebas complementarias; no sustituyen una partida humana completa.
const RUTAS: Array[String] = [
	"res://Scenes/Mundo4/nivel_1_costa.tscn", "res://Scenes/Mundo4/nivel_2_amenazas.tscn",
	"res://Scenes/Mundo4/nivel_3_kraken.tscn", "res://Scenes/Mundo5/nivel_1_vuelo.tscn",
	"res://Scenes/Mundo5/nivel_2_escudos.tscn", "res://Scenes/Mundo5/nivel_3_solaris.tscn"]
var pruebas: int = 0
var fallos: int = 0
var nivel: Node3D
var actor: CharacterBody3D
var registros: Array[Dictionary] = []
var rendimiento: Array[Dictionary] = []
var visual: bool
var EVIDENCIAS: String = "res://" + OS.get_environment("QA_EVIDENCE_DIR").trim_suffix("/") + "/" if not OS.get_environment("QA_EVIDENCE_DIR").is_empty() else "res://Docs/Integracion/Mundos4y5/Evidencias/"

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if not String(ProjectSettings.get_setting("application/config/custom_user_dir", "")).begins_with("GuardianCodexQA/"):
		get_tree().quit(2)
		return
	visual = DisplayServer.get_name() != "headless"
	call_deferred("_ejecutar")

func verificar(condicion: bool, texto: String) -> void:
	pruebas += 1
	if not condicion:
		fallos += 1
	print(("PASS | " if condicion else "FAIL | ") + texto)
	registros.append({"nivel": nivel.call("id_nivel") if nivel != null else "regresion", "caso": texto, "aprobado": condicion})

func esperar(segundos: float) -> void:
	await get_tree().create_timer(segundos).timeout

func accion(nombre: String) -> void:
	var evento := InputEventAction.new()
	evento.action = nombre
	evento.pressed = true
	Input.parse_input_event(evento)
	await get_tree().process_frame
	evento = InputEventAction.new()
	evento.action = nombre
	evento.pressed = false
	Input.parse_input_event(evento)
	await get_tree().process_frame

func cargar(ruta: String) -> void:
	var reloj_carga: int=Time.get_ticks_msec()
	print("QA CARGA inicio ",ruta)
	Progreso.reanudar_desde_baliza = false
	var escena:=load(ruta) as PackedScene
	print("QA CARGA recursos ms=",Time.get_ticks_msec()-reloj_carga)
	if escena==null:
		verificar(false,"carga de escena "+ruta)
		get_tree().quit(2)
		await get_tree().process_frame
		return
	nivel = escena.instantiate()
	print("QA CARGA instancia ms=",Time.get_ticks_msec()-reloj_carga)
	get_tree().root.add_child(nivel)
	print("QA CARGA ready ms=",Time.get_ticks_msec()-reloj_carga)
	get_tree().current_scene = nivel
	actor = nivel.get("jugador")
	await esperar(0.2)

func descargar() -> void:
	get_tree().paused = false
	get_tree().current_scene = self
	nivel.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame
	nivel = null

func captura(nombre: String) -> void:
	if not visual:
		return
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(EVIDENCIAS + nombre + ".png")

func _ejecutar() -> void:
	Progreso.nueva_partida()
	for ruta in RUTAS:
		if "--solo-m4" in OS.get_cmdline_user_args() and not "Mundo4" in ruta:
			continue
		await cargar(ruta)
		var id: String = nivel.call("id_nivel")
		verificar(actor.get("MUNDO") == int(nivel.get("MUNDO")), "adaptadores del mundo " + id)
		if int(nivel.get("MUNDO")) == 4:
			var consulta := PhysicsRayQueryParameters3D.create(Vector3(0, 4, 2), Vector3(0, -3, 2), 1)
			consulta.exclude = [actor.get_rid()]
			var suelo := actor.get_world_3d().direct_space_state.intersect_ray(consulta)
			verificar(not suelo.is_empty() and absf((suelo["position"] as Vector3).y) < 0.03, id + " costa física a altura cero")
		await esperar(4.1)
		await captura(id + "_jugador")
		if visual:
			rendimiento.append({"nivel": id, "fps_muestra": Engine.get_frames_per_second(), "memoria_estatica_bytes": Performance.get_monitor(Performance.MEMORY_STATIC), "limite": "Muestra breve; no certifica sesión de 20 minutos"})
		if visual:
			var cam := Camera3D.new()
			nivel.add_child(cam)
			cam.projection = Camera3D.PROJECTION_ORTHOGONAL
			cam.size = 49.0
			cam.position = Vector3(32, 65, 36)
			cam.look_at(Vector3(0, 0, -22))
			cam.current = true
			nivel.get("hud").get_node("Raiz").hide()
			var visibilidad: Dictionary = {}
			for nombre_guia in ["flecha","marcador","faro"]:
				var guia: Node3D = nivel.get(nombre_guia)
				if guia != null:
					visibilidad[guia]=guia.visible
					guia.hide()
			await captura(id + "_general")
			cam.position=Vector3(0,85,-21.99)
			cam.look_at(Vector3(0,0,-22))
			cam.size=106.0
			await captura(id + "_planta")
			for guia in visibilidad: guia.visible=visibilidad[guia]
			nivel.get("hud").get_node("Raiz").show()
			cam.queue_free()
			(actor.get("camara") as Camera3D).current = true
		await accion("pausa")
		verificar(get_tree().paused, "pausa mediante entrada " + id)
		await accion("pausa")
		verificar(not get_tree().paused, "reanudar mediante entrada " + id)
		var inicial: Vector3 = actor.global_position
		Input.action_press("mover_arriba")
		await esperar(0.35)
		Input.action_release("mover_arriba")
		verificar(actor.global_position.distance_to(inicial) > 0.25, "movimiento físico con entrada " + id)
		await probar_municion(id)
		await probar_disparo(id)
		await probar_estaciones(id)
		await probar_botas(id)
		await probar_transporte(id)
		await probar_presentacion(id)
		await probar_nucleo_original(id)
		await probar_todos_los_blancos(id)
		if visual:
			await esperar(1)
			var cam_final := Camera3D.new()
			nivel.add_child(cam_final)
			cam_final.projection=Camera3D.PROJECTION_ORTHOGONAL
			cam_final.size=49.0
			cam_final.position=Vector3(32,65,36)
			cam_final.look_at(Vector3(0,0,-22))
			cam_final.current=true
			nivel.get("hud").get_node("Raiz").hide()
			for nombre_guia in ["flecha","marcador","faro"]:
				var guia: Node3D=nivel.get(nombre_guia)
				if guia != null: guia.hide()
			await captura(id+"_restaurado")
		await descargar()
		# Cinco instancias nuevas, sin dejar nodos de intentos anteriores.
		for intento in range(5):
			await cargar(ruta)
			verificar(nivel.get("por_id").size() == nivel.get("objetivos").size(), "reinicio %d IDs únicos %s" % [intento + 1, id])
			await descargar()
	var nombre: String = "integracion_visual_m4.json" if "--solo-m4" in OS.get_cmdline_user_args() else ("integracion_visual.json" if visual else "integracion.json")
	var archivo := FileAccess.open(EVIDENCIAS + nombre, FileAccess.WRITE)
	archivo.store_string(JSON.stringify({"pruebas": pruebas, "fallos": fallos, "registros": registros, "rendimiento": rendimiento}, "\t"))
	print("RESULTADO INTEGRACION: %d/%d PASS; fallos=%d" % [pruebas-fallos, pruebas, fallos])
	get_tree().quit(0 if fallos == 0 else 1)

func probar_municion(id: String) -> void:
	var modos: Array = actor.get("MODOS_LOCAL")
	for modo in modos:
		actor.call("recargar_todo")
		actor.set("modo_local", modos.find(modo))
		verificar(bool(actor.call("consumir_municion")), id + " consumo " + modo)
		var esperado: Dictionary = {"carga": 100.0, "filtro": 100.0, "red": 100.0, "criogenia": 100.0, "estabilizacion": 100.0, "semillas": 4}
		match modo:
			"Sembrador": esperado["semillas"] = 3
			"Purificador": esperado["filtro"] = 90.0
			"Red": esperado["red"] = 95.0
			"Hielo": esperado["criogenia"] = 85.0
			"Estabilizador": esperado["estabilizacion"] = 95.0
			_: esperado["carga"] = 100.0 - float(actor.get("costo_disparo"))
		var correcto: bool = true
		for propiedad in esperado:
			correcto = correcto and is_equal_approx(float(actor.get(propiedad)), float(esperado[propiedad]))
		verificar(correcto, id + " independencia " + modo)
	actor.call("recargar_todo")
	var disponibles: Array = actor.get("modos_disponibles")
	if not disponibles.is_empty():
		actor.set("modo_local", disponibles[0])
		await accion("cambiar_modo")
		verificar(int(actor.get("modo_local")) in disponibles, id + " Q conserva herramientas disponibles")
		for indice in disponibles:
			var boton: Button = nivel.get("botones")[indice]
			verificar(boton != null and not boton.disabled, id + " botón disponible " + modos[indice])

func preparar_dependencias(obj: Node) -> void:
	for codigo in obj.get("dependencias"):
		var previo: Node = nivel.get("por_id")[codigo]
		preparar_dependencias(previo)
		previo.call("restaurar", (previo.call("secuencia") as Array).size())

func probar_estaciones(id: String) -> void:
	var b: Node3D = nivel.get("balizas")[0]
	actor.global_position = b.global_position + Vector3(0, 0.94, 1.6)
	actor.velocity = Vector3.ZERO
	await esperar(0.2)
	await accion("interactuar")
	verificar(bool(b.get("activa")), id + " E activa baliza")
	actor.set("carga", 0.0)
	await accion("interactuar")
	verificar(is_zero_approx(float(actor.get("carga"))), id + " E no reutiliza baliza")
	for proveedor in get_tree().get_nodes_in_group("recarga_avanzada"):
		if not nivel.is_ancestor_of(proveedor):
			continue
		for propiedad in ["criogenia", "filtro", "red", "estabilizacion", "semillas", "energia"]:
			actor.set(propiedad, 0)
		Progreso.datos["monedas"]["calor"] = 0
		Progreso.datos["monedas"]["oxigeno"] = 0
		proveedor.call("interactuar", actor)
		for propiedad in ["criogenia", "filtro", "red", "estabilizacion", "semillas", "energia"]:
			var entrega: bool = bool(proveedor.call("_entrega", propiedad))
			var minimo: float = {"criogenia":15.0,"filtro":10.0,"red":5.0,"estabilizacion":5.0,"semillas":1.0,"energia":30.0}[propiedad]
			verificar(float(actor.get(propiedad)) >= minimo if entrega else is_zero_approx(float(actor.get(propiedad))), id + " reserva configurada sin monedas: " + propiedad)
		var antes: float = actor.get("criogenia")
		proveedor.call("interactuar", actor)
		verificar(is_equal_approx(float(actor.get("criogenia")), antes), id + " espera de recarga impide duplicación")
		break
	actor.call("recargar_todo")
	var inventario: Array = actor.get("inventario")
	inventario.clear()

	while not bool(actor.call("inventario_lleno")):
		actor.call("agregar_residuo", "botella_plastico", id + "/qa/" + str(inventario.size()))
	var cantidad: int = inventario.size()
	verificar(not bool(actor.call("agregar_residuo", "lata", id + "/qa/exceso")) and inventario.size() == cantidad, id + " inventario respeta capacidad")
	var hud: CanvasLayer = nivel.get("hud")
	nivel.call("_abrir_clasificacion", nivel.get("estaciones")[0])
	var xp: int = Progreso.xp_total()
	hud.call("_clasificar", "metal")
	verificar(inventario.size() == cantidad and Progreso.xp_total() == xp, id + " clasificación incorrecta conserva material y XP")
	hud.call("_clasificar", "plastico")
	verificar(inventario.size() == cantidad - 1 and int(nivel.get("clasificados")) > 0, id + " clasificación correcta por HUD")
	hud.call("cerrar_clasificacion")
	inventario.clear()

func probar_presentacion(id: String) -> void:
	var jefe: Node3D = nivel.get("jefe")
	if jefe == null:
		return
	actor.set("invulnerable", 0.0)
	var vida: int = actor.get("vida")
	jefe.set("presentado", false)
	actor.global_position = jefe.global_position + Vector3(0, 0.94, 4)
	actor.velocity = Vector3.ZERO
	await esperar(0.3)
	verificar(bool(jefe.get("en_cinematica")) and bool(actor.get("bloqueado")), id + " presentación bloquea controles")
	var sin_danio: bool = int(actor.get("vida")) == vida
	await esperar(1.2)
	await captura(id + "_presentacion")
	var rotulos_ocultos: bool = true
	for etiqueta in nivel.find_children("*","Label3D",true,false):
		if etiqueta != jefe.get("_rotulo"): rotulos_ocultos = rotulos_ocultos and not etiqueta.is_visible_in_tree()
	verificar(rotulos_ocultos,id+" presentación sin rótulos que distraigan")
	var limite: int = Time.get_ticks_msec() + 9000
	while bool(jefe.get("en_cinematica")) and Time.get_ticks_msec() < limite:
		sin_danio = sin_danio and int(actor.get("vida")) == vida
		await get_tree().process_frame
	verificar(not bool(jefe.get("en_cinematica")) and not bool(actor.get("bloqueado")) and bool(actor.get("camara").current), id + " presentación devuelve cámara y controles")
	verificar(sin_danio, id + " sin daño durante presentación")
	verificar(bool(Progreso.checkpoint_de(id).get("estado", {}).get("extra", {}).get("jefe_presentado", false)), id + " presentación guardada en checkpoint")

func probar_botas(id: String) -> void:
	if int(nivel.get("MUNDO")) != 4:
		return
	actor.call("recargar_todo")
	actor.set("modo_local", 5)
	if nivel.get("por_id").has("ACCESO"):
		var acceso: Node = nivel.get("por_id")["ACCESO"]
		acceso.call("restaurar", (acceso.call("secuencia") as Array).size())
		nivel.call("_actualizar_acceso")
	actor.global_position = Vector3(3.0, 0.94, -7.0)
	actor.velocity = Vector3.ZERO
	await esperar(0.25)
	var botas: Node = actor.get("botas_criogenicas")
	verificar(not (botas.get("placas") as Dictionary).is_empty() and float(actor.get("criogenia")) < 100.0, id + " botas crean apoyo y consumen criogenia")
	verificar(await caminar_hacia(Vector3(3.0, 0.94, -14.0)), id + " caminar libre sobre océano con Red activa")
	verificar(int(actor.get("modo_local")) == 5, id + " botas independientes del modo Red")
	await captura(id + "_botas")
	actor.global_position = Vector3(0, 0.94, 2)
	actor.velocity = Vector3.ZERO
	for registro in (botas.get("placas") as Dictionary).values():
		registro["tiempo"] = 0.01
	await esperar(0.15)
	verificar((botas.get("placas") as Dictionary).is_empty(), id + " placas de botas expiran y liberan cuerpos")
	actor.set("criogenia", 0.0)
	actor.set("invulnerable", 100.0)
	actor.global_position = Vector3(3.0, 0.94, -7.0)
	actor.velocity = Vector3.ZERO
	await esperar(2.0)
	verificar(actor.global_position.y > 0.0 and actor.is_on_floor(), id + " agotamiento en agua recupera punto seguro")
	actor.call("recargar_todo")

func probar_nucleo_original(id: String) -> void:
	if int(nivel.get("numero")) != 3:
		return
	var mundo: int = nivel.get("MUNDO")
	var obj: Node3D = nivel.get("por_id")["N01" if mundo == 4 else "S01"]
	preparar_dependencias(obj)
	nivel.set("fase", int(nivel.get("fase_final")))
	nivel.call("_aplicar_fase")
	nivel.call("_actualizar_acceso")
	actor.call("recargar_todo")
	actor.set("invulnerable", 100.0)
	actor.global_position = nivel.get("jefe").global_position + Vector3(0, 0.94, 6)
	actor.velocity = Vector3.ZERO
	actor.call("seleccionar_modo", 5 if mundo == 4 else 7)
	await esperar(0.2)
	var antes: int = obj.get("estado")
	var cam: Camera3D = actor.get("camara")
	var pantalla: Vector2 = get_viewport().get_final_transform() * cam.unproject_position(obj.call("punto_de_mira"))
	for presionado in [true, false]:
		var evento := InputEventMouseButton.new()
		evento.button_index = MOUSE_BUTTON_LEFT
		evento.position = pantalla
		evento.global_position = pantalla
		evento.pressed = presionado
		Input.parse_input_event(evento)
		await get_tree().process_frame
	await esperar(1.8)
	verificar(int(obj.get("estado")) == antes + 1, id + " clic real alcanza núcleo del modelo original")

func probar_disparo(id: String) -> void:
	for obj in nivel.get("objetivos"):
		if obj.get("tipo") in ["hielo", "vuelo"] or not bool(obj.call("apuntable")):
			continue
		var modos: Array = actor.get("MODOS_LOCAL")
		var indice: int = modos.find(obj.call("modo_requerido"))
		if indice < 0:
			continue
		actor.global_position = obj.global_position + Vector3(0, 0.94, 4)
		actor.velocity = Vector3.ZERO
		actor.set("invulnerable", 100.0)
		actor.call("seleccionar_modo", indice)
		await esperar(0.2)
		var antes: int = obj.get("estado")
		var cam: Camera3D = actor.get("camara")
		var pantalla: Vector2 = get_viewport().get_final_transform() * cam.unproject_position(obj.call("punto_de_mira"))
		var evento := InputEventMouseButton.new()
		evento.button_index = MOUSE_BUTTON_LEFT
		evento.position = pantalla
		evento.global_position = pantalla
		evento.pressed = true
		Input.parse_input_event(evento)
		await get_tree().process_frame
		evento = InputEventMouseButton.new()
		evento.button_index = MOUSE_BUTTON_LEFT
		evento.position = pantalla
		evento.global_position = pantalla
		evento.pressed = false
		Input.parse_input_event(evento)
		await esperar(1.8)
		verificar(int(obj.get("estado")) == antes + 1, id + " clic real / animación / raycast " + String(obj.get("codigo")))
		return

func caminar_hacia(destino: Vector3) -> bool:
	var limite: int = Time.get_ticks_msec() + 5000
	while Time.get_ticks_msec() < limite:
		var diferencia: Vector3 = destino - actor.global_position
		diferencia.y = 0.0
		if diferencia.length() < 0.35:
			break
		var cam: Camera3D = actor.get("camara")
		var adelante: Vector3 = -cam.global_basis.z
		adelante.y = 0.0
		adelante = adelante.normalized()
		var derecha: Vector3 = cam.global_basis.x
		derecha.y = 0.0
		derecha = derecha.normalized()
		var direccion: Vector3 = diferencia.normalized()
		var x: float = direccion.dot(derecha)
		var y: float = direccion.dot(adelante)
		for accion_mov in ["mover_izquierda", "mover_derecha", "mover_arriba", "mover_abajo"]:
			Input.action_release(accion_mov)
		Input.action_press("mover_derecha" if x > 0.0 else "mover_izquierda", absf(x))
		Input.action_press("mover_arriba" if y > 0.0 else "mover_abajo", absf(y))
		await get_tree().physics_frame
	for accion_mov in ["mover_izquierda", "mover_derecha", "mover_arriba", "mover_abajo"]:
		Input.action_release(accion_mov)
	var delta: Vector3 = destino - actor.global_position
	return Vector2(delta.x, delta.z).length() < 0.5 and actor.global_position.y > 0.0

func probar_transporte(id: String) -> void:
	# Estados previos preparados explícitamente: se prueba física del transporte,
	# no se certifica aquí la progresión ni una partida completa del nivel.
	actor.set("invulnerable", 100.0)
	var jefe: Node = nivel.get("jefe")
	if jefe != null:
		# La presentación se prueba aparte: no interrumpir escenarios de transporte.
		jefe.set("presentado", true)
	for obj in nivel.get("objetivos"):
		var tipo: String = obj.get("tipo")
		if tipo not in ["vuelo", "hielo"]:
			continue
		preparar_dependencias(obj)
		# Reflejar en las barreras los requisitos preparados del escenario físico.
		nivel.set("fase", maxi(int(nivel.get("fase")), int(obj.get("fase"))))
		nivel.call("_actualizar_acceso")
		obj.call("establecer_fase", true)
		actor.call("recargar_todo")
		actor.set("energia", 100.0)
		actor.global_position = obj.global_position + Vector3(0, 1.2, 1.0)
		actor.velocity = Vector3.ZERO
		await esperar(0.15)
		var codigo: String = obj.get("codigo")
		if tipo == "vuelo":
			obj.call("interactuar", actor)
			verificar(bool(actor.get("volando")) and is_equal_approx(float(actor.get("energia")), 70.0), id + " despegue/costo " + codigo)
			await esperar(3.0)
			var destino: Vector3 = obj.get("destino")
			var delta: Vector3 = actor.global_position - destino
			verificar(not bool(actor.get("volando")) and Vector2(delta.x, delta.z).length() < 0.5 and actor.is_on_floor(), id + " vuelo físico y aterrizaje " + codigo + " real=" + str(actor.global_position))
		else:
			var criogenia_antes: float = actor.get("criogenia")
			obj.call("interactuar", actor)
			await get_tree().physics_frame
			await get_tree().physics_frame
			var placa: Node3D = obj.get("placa")
			var consulta := PhysicsRayQueryParameters3D.create(placa.global_position + Vector3.UP * 2, placa.global_position + Vector3.DOWN * 2, 1)
			var hit := actor.get_world_3d().direct_space_state.intersect_ray(consulta)
			verificar(not hit.is_empty() and hit.get("collider") == placa and is_equal_approx(float(actor.get("criogenia")), criogenia_antes - 15.0), id + " hielo físico/costo " + codigo)
			var lado: float = -1.0 if codigo.ends_with("R") else 1.0
			var margen: float = float(obj.get("longitud_hielo")) * 0.5 + 0.6
			actor.global_position = Vector3(placa.global_position.x, 0.94, placa.global_position.z + margen * lado)
			actor.velocity = Vector3.ZERO
			await esperar(0.1)
			var destino_cruce := Vector3(placa.global_position.x, 0.94, placa.global_position.z - margen * lado)
			verificar(await caminar_hacia(destino_cruce), id + " caminar sobre hielo " + codigo + " real=" + str(actor.global_position))
			obj.set("hielo_t", 0.01)
			await esperar(0.1)
			verificar(bool(obj.get("hielo_col").disabled), id + " hielo derretido sin colisión " + codigo)

# Escenarios aislados por blanco: posiciona al actor y prepara fases/dependencias.
# Comprueba alcance real con clic, colisiones y HUD; no equivale a una partida continua.
func probar_todos_los_blancos(id: String) -> void:
	var jefe: Node = nivel.get("jefe")
	if jefe != null: jefe.set("presentado", true)
	# This suite isolates target reachability. Combat timing is exercised separately.
	for riesgo in nivel.get_node("07_Juego").get_children():
		if riesgo.get_script() != null and String(riesgo.get_script().resource_path).ends_with("riesgo_ambiental.gd"):
			riesgo.set_physics_process(false)
	var lista: Array = nivel.get("objetivos").duplicate()
	for obj in lista: obj.set("amenaza",false)
	if jefe != null:
		jefe.set("carga",0.0)
		jefe.set("recuperacion",0.0)
	lista.sort_custom(func(a: Node,b: Node): return int(a.get("fase")) < int(b.get("fase")))
	for obj in lista:
		if bool(obj.get("transito")) or obj.get("tipo") in ["vuelo","hielo"]: continue
		obj.call("restaurar", 0)
	for obj in lista:
		if bool(obj.get("transito")) or obj.get("tipo") in ["vuelo","hielo"]: continue
		preparar_dependencias(obj)
		obj.call("restaurar", 0)
		nivel.set("fase",int(obj.get("fase")))
		nivel.call("_aplicar_fase")
		nivel.call("_actualizar_acceso")
		for paso in range((obj.call("secuencia") as Array).size()):
			var espera_jefe: int = Time.get_ticks_msec()+10000
			while jefe != null and bool(jefe.get("en_cinematica")) and Time.get_ticks_msec()<espera_jefe:
				await get_tree().process_frame
			var modo: String = obj.call("modo_requerido")
			if modo == "" or modo == "Clasificar": break
			actor.call("recargar_todo")
			actor.set("invulnerable",100.0)
			var cerca: float = 1.8 if int(nivel.get("MUNDO"))==5 and int(nivel.call("_sector",obj.global_position))==1 else 3.8
			actor.global_position = Vector3(obj.global_position.x,0.94,obj.global_position.z+cerca)
			actor.velocity = Vector3.ZERO
			await esperar(0.35)
			espera_jefe = Time.get_ticks_msec()+10000
			while jefe != null and bool(jefe.get("en_cinematica")) and Time.get_ticks_msec()<espera_jefe:
				await get_tree().process_frame
			if obj.get("tipo")=="submarino":
				var limite: int = Time.get_ticks_msec()+7000
				while not bool(obj.get("superficie")) and Time.get_ticks_msec()<limite: await esperar(0.1)
			actor.call("seleccionar_modo", (actor.get("MODOS_LOCAL") as Array).find(modo))
			var antes: int = obj.get("estado")
			var cam: Camera3D = actor.get("camara")
			var punto: Vector2 = get_viewport().get_final_transform()*cam.unproject_position(obj.call("punto_de_mira"))
			for presionado in [true,false]:
				var evento := InputEventMouseButton.new()
				evento.button_index=MOUSE_BUTTON_LEFT
				evento.position=punto
				evento.global_position=punto
				evento.pressed=presionado
				Input.parse_input_event(evento)
				await get_tree().process_frame
			await esperar(1.8)
			verificar(int(obj.get("estado"))==antes+1,id+" blanco accesible con clic "+String(obj.get("codigo"))+" · "+modo)
			if int(obj.get("estado"))==antes:
				var rayo := PhysicsRayQueryParameters3D.create(actor.global_position+Vector3.UP*0.5,obj.call("punto_de_mira"),3)
				rayo.exclude=[actor.get_rid()]
				var hit: Dictionary = actor.get_world_3d().direct_space_state.intersect_ray(rayo)
				print("DETALLE BLANCO ",obj.get("codigo")," actor=",actor.global_position," objetivo=",obj.global_position," hit=",(hit.get("collider").get_path() if hit.has("collider") else "vacío")," bloqueado=",actor.get("bloqueado")," modo=",actor.get("modo_local"))
				break
		# Empty inventory through the actual shared classification UI.
		var inventario: Array = actor.get("inventario")
		if not inventario.is_empty():
			nivel.call("_abrir_clasificacion",nivel.call("_estacion_material"))
			var hud: CanvasLayer = nivel.get("hud")
			var limite: int = 8
			while not inventario.is_empty() and limite>0:
				limite-=1
				hud.call("_clasificar",CatalogoResiduos.categoria_de(String(inventario[0]["tipo"])))
			hud.call("cerrar_clasificacion")
			await get_tree().process_frame
	if int(nivel.call("_porcentaje_restauracion"))!=100:
		print("DETALLE RESTAURACION ", nivel.call("_tareas_extra"), " clasificados=",nivel.get("clasificados")," residuos=",nivel.call("_residuos_extra_totales"))
	verificar(int(nivel.call("_porcentaje_restauracion"))==100,id+" blancos/reciclaje alcanzan 100 % en escenarios preparados")
