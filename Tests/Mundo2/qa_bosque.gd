extends Node
const REGLAS = preload("res://Scripts/Mundo2/reglas_bosque.gd")
const RUTAS = ["res://Scenes/Mundo2/nivel_1_raices.tscn", "res://Scenes/Mundo2/nivel_2_incendios.tscn", "res://Scenes/Mundo2/nivel_3_tronchador.tscn"]
var fallos: int = 0
var pruebas: int = 0

func comprobar(condicion: bool, texto: String) -> void:
	pruebas += 1
	if condicion:
		print("PASS M2 | ", texto)
	else:
		fallos += 1
		push_error("FAIL M2 | " + texto)

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if not String(ProjectSettings.get_setting("application/config/name")).begins_with("Guardian M2 QA "):
		push_error("QA rechazada: usa copia con nombre de proyecto aislado.")
		get_tree().quit(2)
		return
	call_deferred("_ejecutar")

func _ejecutar() -> void:
	Progreso.nueva_partida()
	comprobar(not REGLAS.aplicar("plantar", 0, "Riego", true, true)["ok"], "No regar antes de sembrar")
	comprobar(REGLAS.aplicar("plantar", 0, "Sembrador", true, true)["estado"] == 1, "Sembrar")
	comprobar(REGLAS.aplicar("plantar", 1, "Riego", true, true)["estado"] == 2, "Regar")
	comprobar(not REGLAS.aplicar("cortadora", 0, "Desarmador", true, true)["ok"], "No desarmar caliente")
	comprobar(not REGLAS.aplicar("lanzador", 0, "Riego", true, false)["ok"], "Dependencia de fuego")
	comprobar(not REGLAS.aplicar("nucleo", 0, "Desarmador", true, false)["ok"], "Núcleo protegido")
	comprobar(not REGLAS.aplicar("plantar", 2, "Riego", true, true)["ok"], "No duplicar objetivo")
	comprobar(not REGLAS.aplicar("fuego", 0, "Riego", false, true)["ok"], "Fase cerrada")
	get_tree().current_scene = null
	for i in range(3):
		var nivel: Node = await cargar_nivel(i, false)
		if nivel == null:
			continue
		var id: String = "2-%d" % (i+1)
		comprobar(nivel.call("id_nivel") == id, id + " identidad")
		comprobar(nivel.get("ecodatos").size() == 3, id + " tres EcoDatos")
		comprobar(not bool(nivel.call("_obligatorios_cumplidos")), id + " salida bloqueada")
		var total: int = nivel.call("_tareas_totales")
		var player: Node = nivel.get("jugador")
		var cp: Node = nivel.get("balizas")[0]
		player.set("carga", 0.0)
		cp.call("interactuar", player)
		comprobar(float(player.get("carga")) == float(player.get("carga_maxima")), id + " baliza recarga")
		comprobar(not Progreso.checkpoint_de(id).is_empty(), id + " baliza guarda")
		var xp_cp: int = Progreso.xp_total()
		cp.call("interactuar", player)
		comprobar(Progreso.xp_total() == xp_cp, id + " baliza no duplica XP")
		var objetivos: Array = nivel.get("objetivos_bosque")
		var primero: Node = objetivos[0]
		var estado_previo: int = int(primero.get("estado"))
		var vida_previa: int = int(player.get("vida"))
		var carga_previa: float = float(player.get("carga"))
		var invalido: Dictionary = primero.call("recibir_herramienta", "Purificador")
		comprobar(not bool(invalido.get("ok", true)) and int(primero.get("estado")) == estado_previo and int(player.get("vida")) == vida_previa and float(player.get("carga")) == carga_previa, id + " herramienta inválida no penaliza")
		if i == 2:
			var nucleo: Node = nivel.get("por_codigo")["N01"]
			comprobar(not bool(nucleo.call("recibir_herramienta", "Desarmador")["ok"]), id + " núcleo bloqueado al entrar")

		var iteraciones: int = 0
		while not bool(nivel.call("_obligatorios_cumplidos")) and iteraciones < 80:
			iteraciones += 1
			var fase_antes: int = int(nivel.get("fase"))
			var avanzo: bool = false
			for obj in nivel.get("objetivos_bosque"):
				if int(obj.get("fase")) != fase_antes or bool(obj.get("opcional")) or bool(obj.call("completo")) or not bool(nivel.call("_dependencias_cumplidas", obj)):
					continue
				var modo: String = REGLAS.herramienta(String(obj.get("tipo")), int(obj.get("estado")))
				var r: Dictionary = obj.call("recibir_herramienta", modo)
				comprobar(bool(r.get("ok", false)), id + " " + String(obj.get("codigo")) + " " + modo)
				avanzo = avanzo or bool(r.get("ok", false))
			await get_tree().process_frame
			await get_tree().process_frame
			if not avanzo:
				comprobar(false, id + " bloqueo de objetivos")
				break
			if i == 2 and int(nivel.get("fase")) != fase_antes:
				var nueva_fase: int = int(nivel.get("fase"))
				var snapshot: Dictionary = Progreso.checkpoint_de(id)
				comprobar(int(snapshot.get("estado", {}).get("extra", {}).get("fase_bosque", -1)) == nueva_fase, id + " checkpoint fase " + str(nueva_fase))
				var xp: int = Progreso.xp_total()
				await descargar(nivel)
				nivel = await cargar_nivel(i, true)
				if nivel == null:
					get_tree().quit(1)
					return
				comprobar(int(nivel.get("fase")) == nueva_fase, id + " restaura fase " + str(nueva_fase))
				comprobar(Progreso.xp_total() == xp, id + " XP no duplicada")
		comprobar(bool(nivel.call("_obligatorios_cumplidos")), id + " objetivos completos")
		var opcionales: Array = []
		for objetivo in nivel.get("objetivos_bosque"):
			if bool(objetivo.get("opcional")):
				opcionales.append(objetivo)
		comprobar(opcionales.size() == 1 and not bool(opcionales[0].call("completo")), id + " opcional no bloquea victoria")
		if not opcionales.is_empty():
			var opcional: Node = opcionales[0]
			var modo: String = REGLAS.herramienta(String(opcional.get("tipo")), int(opcional.get("estado")))
			comprobar(bool(opcional.call("recibir_herramienta", modo)["ok"]), id + " opcional disponible")
			modo = REGLAS.herramienta(String(opcional.get("tipo")), int(opcional.get("estado")))
			comprobar(bool(opcional.call("recibir_herramienta", modo)["ok"]), id + " opcional completo")
			var xp_opcional: int = Progreso.xp_total()
			comprobar(not bool(opcional.call("recibir_herramienta", modo)["ok"]) and Progreso.xp_total() == xp_opcional, id + " objetivo repetido sin recompensa")
		await get_tree().process_frame
		await get_tree().process_frame
		comprobar(int(nivel.call("_tareas_totales")) == total, id + " denominador estable")
		comprobar(bool(nivel.get("salida").get("activa")), id + " salida activa")
		nivel.call("terminar_nivel")
		comprobar(bool(Progreso.info_nivel(id).get("completado", false)), id + " resultado persistente")
		await get_tree().create_timer(3.0).timeout
		await descargar(nivel)
	print("RESULTADO M2: ", pruebas - fallos, "/", pruebas, " PASS; fallos=", fallos)
	get_tree().quit(0 if fallos == 0 else 1)

func cargar_nivel(i: int, continuar: bool) -> Node:
	var packed := load(RUTAS[i]) as PackedScene
	comprobar(packed != null, "carga de escena " + RUTAS[i])
	if packed == null:
		return null
	Progreso.reanudar_desde_baliza = continuar
	var nivel := packed.instantiate()
	get_tree().root.add_child(nivel)
	get_tree().current_scene = nivel
	await get_tree().process_frame
	await get_tree().process_frame
	nivel.get("hud").call("cerrar_mision")
	return nivel

func descargar(nivel: Node) -> void:
	get_tree().paused = false
	get_tree().current_scene = null
	nivel.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame

