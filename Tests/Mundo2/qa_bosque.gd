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
	comprobar(not Progreso.mundo_2_desbloqueado(), "Mundo 2 bloqueado en partida nueva")
	Progreso.dar_xp("qa/xp", 999)
	comprobar(not Progreso.mundo_2_desbloqueado(), "XP sola no desbloquea Mundo 2")
	Progreso.registrar_resultado("1-3", [true, false, false], 100, {})
	Progreso.cargar()
	comprobar(Progreso.nivel_desbloqueado("2-1") and not Progreso.nivel_desbloqueado("2-2"), "Victoria del Rey Basurón desbloquea solo 2-1")
	comprobar(not REGLAS.aplicar("plantar", 0, REGLAS.AGUA, true, true)["ok"], "No regar antes de sembrar")
	comprobar(REGLAS.aplicar("plantar", 0, "Sembrador", true, true)["estado"] == 1, "Sembrar")
	comprobar(REGLAS.aplicar("plantar", 1, REGLAS.AGUA, true, true)["estado"] == 2, "Regar")
	comprobar(REGLAS.MODOS.size() == 2 and REGLAS.MODOS[0] == REGLAS.AGUA and REGLAS.MODOS[1] == REGLAS.SEMBRADOR, "Solo dos modos forestales")
	comprobar(not REGLAS.aplicar("cortadora", 1, "Desarmador", true, true)["ok"], "Modo retirado no activa objetivos")
	comprobar(REGLAS.restaurar_modo(2) == 0 and REGLAS.restaurar_modo(3) == 0 and REGLAS.restaurar_modo(1) == 1, "Migración de modos guardados")
	for tipo in ["cortadora", "incendiaria", "brazo", "lanzador"]:
		comprobar(not REGLAS.aplicar(tipo, 0, REGLAS.SEMBRADOR, true, true)["ok"], tipo + " no admite semillas")
		var primer: Dictionary = REGLAS.aplicar(tipo, 0, REGLAS.AGUA, true, true)
		comprobar(primer["ok"] and primer["estado"] == 1 and not REGLAS.completo(tipo, 1), tipo + " se enfría con agua")
		var segundo: Dictionary = REGLAS.aplicar(tipo, 1, REGLAS.AGUA, true, true)
		if tipo == "cortadora":
			comprobar(segundo["ok"] and not REGLAS.completo(tipo, 2), "Talador resiste dos impactos")
			var tercero: Dictionary = REGLAS.aplicar(tipo, 2, REGLAS.AGUA, true, true)
			comprobar(tercero["ok"] and REGLAS.completo(tipo, tercero["estado"]), "Talador destruido en tres impactos")
		else:
			comprobar(segundo["ok"] and REGLAS.completo(tipo, segundo["estado"]), tipo + " se desactiva con agua")
	comprobar(REGLAS.aplicar("nucleo", 0, REGLAS.AGUA, true, true)["ok"], "Núcleo expuesto admite agua")
	comprobar(not REGLAS.aplicar("lanzador", 0, REGLAS.AGUA, true, false)["ok"], "Dependencia de fuego")
	comprobar(not REGLAS.aplicar("nucleo", 0, REGLAS.AGUA, true, false)["ok"], "Núcleo protegido")
	comprobar(not REGLAS.aplicar("plantar", 2, REGLAS.AGUA, true, true)["ok"], "No duplicar objetivo")
	comprobar(not REGLAS.aplicar("fuego", 0, REGLAS.AGUA, false, true)["ok"], "Fase cerrada")
	get_tree().current_scene = null
	for i in range(3):
		if i == 0:
			# Simula un jugador que ya recogió estos objetos en una partida previa.
			Progreso.datos["m2_monedas_recogidas"] = ["2-1/moneda/1", "2-2/moneda/1"]
			Progreso.registrar_ecodato("2-1/ed/1")
		var nivel: Node = await cargar_nivel(i, false)
		if nivel == null:
			continue
		var id: String = "2-%d" % (i+1)
		comprobar(nivel.call("id_nivel") == id, id + " identidad")
		comprobar(nivel.get("ecodatos").size() == 3, id + " tres EcoDatos")
		comprobar(not bool(nivel.call("_obligatorios_cumplidos")), id + " salida bloqueada")
		var total: int = nivel.call("_tareas_totales")
		var player: Node = nivel.get("jugador")
		if i == 0:
			comprobar(total == 25, id + " diez objetivos, doce metales y tres EcoDatos")
			var monedas: Array = nivel.call("_monedas_nivel")
			comprobar(monedas.size() == 4 and monedas.all(func(m): return not bool(m.get("tomado")) and m.visible), id + " cuatro monedas visibles al repetir")
			comprobar(nivel.call("_ecodatos_encontrados") == 0, id + " EcoDatos visibles aunque estén en el álbum")
			var saldo: int = Progreso.monedas("nitrogeno")
			monedas[0].call("_al_entrar", player)
			monedas[0].call("_al_entrar", player)
			comprobar(Progreso.monedas("nitrogeno") == saldo + 1, id + " moneda solo se recoge una vez por intento")
			var ed: Node = nivel.get("ecodatos")[0]
			ed.call("_al_entrar", player)
			comprobar(nivel.call("_ecodatos_encontrados") == 1, id + " EcoDato recogido y contado")
		var cam: Camera3D = player.get_node("CamaraIsometrica")
		comprobar(cam.position.is_equal_approx(Vector3(5.7530866, 9.5425625, 5.541378)) and is_equal_approx(cam.fov, 34.8) and is_equal_approx(cam.v_offset, -0.55), id + " cámara del Mundo 1")
		var modelo: Node3D = player.get_node("ReferenciaPersonaje/GuardianModelo")
		var emisor: CPUParticles3D = player.get_node("ReferenciaPersonaje/PropulsorBotas")
		comprobar(emisor.global_position.is_equal_approx(modelo.to_global(Vector3(0, 0.05, 0))), id + " emisor en los pies del modelo")
		var hud: CanvasLayer = nivel.get("hud")
		var botones: Array = nivel.get("botones_modo")
		comprobar(botones.size() == 2 and not hud.has_node("ModosBosque"), id + " solo selector lateral forestal")
		for indice in range(3, 6):
			var futuro: Button = hud.get_node("%Herramientas/Modo" + str(indice)) as Button
			comprobar(futuro.visible and futuro.disabled and not futuro.button_pressed, id + " tarjeta futura bloqueada " + str(indice))
		for modo in range(4):
			var evento := InputEventAction.new()
			evento.action = &"cambiar_modo"
			evento.pressed = true
			player.call("_unhandled_input", evento)
			var esperado: int = (modo + 1) % REGLAS.MODOS.size()
			var activos: int = 0
			for boton in botones:
				if boton.button_pressed:
					activos += 1
			comprobar(int(player.get("modo_forestal")) == esperado and botones[esperado].button_pressed and activos == 1, id + " Q selecciona " + REGLAS.MODOS[esperado])
		botones[1].pressed.emit()
		comprobar(int(player.get("modo_forestal")) == 1 and botones[1].button_pressed, id + " clic lateral selecciona Sembrador")
		player.call("seleccionar_modo", 2)
		comprobar(int(player.get("modo_forestal")) == 1, id + " modo futuro no seleccionable")
		player.call("seleccionar_modo", 0)
		var cp: Node = nivel.get("balizas")[0]
		player.set("carga", 0.0)
		player.set("semillas", 0)
		cp.call("interactuar", player)
		comprobar(float(player.get("carga")) == float(player.get("carga_maxima")) and int(player.get("semillas")) == int(player.get("semillas_maximas")), id + " baliza recarga todo")
		player.set("carga", 0.0)
		player.set("semillas", 0)
		var guardado_cp: Dictionary = Progreso.checkpoint_de(id).duplicate(true)
		cp.call("interactuar", player)
		comprobar(not bool(cp.call("puede_interactuar", player)) and not cp.is_in_group("interactuable"), id + " baliza deja de ofrecer interacción")
		comprobar(float(player.get("carga")) == 0.0 and int(player.get("semillas")) == 0, id + " baliza usada no recarga otra vez")
		comprobar(Progreso.checkpoint_de(id) == guardado_cp, id + " baliza usada no sobrescribe checkpoint")
		var dispensador: Node = get_tree().get_first_node_in_group("recarga_limpiador")
		var semillero: Node = get_tree().get_first_node_in_group("recarga_semillas")
		comprobar(dispensador != null and semillero != null, id + " recargas diferenciadas")
		if dispensador != null and semillero != null:
			Progreso.sumar_monedas("nitrogeno", 6)
			var monedas_antes: int = Progreso.monedas("nitrogeno")
			player.set("semillas", 0)
			dispensador.call("interactuar", player)
			comprobar(float(player.get("carga")) == float(player.get("carga_maxima")) and int(player.get("semillas")) == 0, id + " dispensador solo limpiador")
			player.set("carga", 50.0)
			dispensador.call("interactuar", player)
			comprobar(float(player.get("carga")) == float(player.get("carga_maxima")) and float(dispensador.get("restante")) == 0.0, id + " dispensador igual al Mundo 1")
			player.set("carga", 50.0)
			semillero.call("interactuar", player)
			comprobar(int(player.get("semillas")) == int(player.get("semillas_maximas")) and float(player.get("carga")) == 50.0, id + " semillero solo semillas")
			comprobar(Progreso.monedas("nitrogeno") == monedas_antes - 6, id + " dos recargas pagadas y semillero gratis")
			player.call("seleccionar_modo", 1)
			player.set("carga", 0.0)
			var semillas_antes: int = int(player.get("semillas"))
			comprobar(bool(player.call("consumir_municion")) and int(player.get("semillas")) == semillas_antes - 1 and float(player.get("carga")) == 0.0, id + " semillas independientes del limpiador")
			player.call("seleccionar_modo", 0)
			player.call("recargar", 100.0)
		comprobar(not Progreso.checkpoint_de(id).is_empty(), id + " baliza guarda")
		var xp_cp: int = Progreso.xp_total()
		cp.call("interactuar", player)
		comprobar(Progreso.xp_total() == xp_cp, id + " baliza no duplica XP")
		var objetivos: Array = nivel.get("objetivos_bosque")
		comprobar(nivel.get("por_codigo").size() == objetivos.size(), id + " IDs únicos")
		var capsula := player.get_node("ColisionJugador").shape as CapsuleShape3D
		comprobar(is_equal_approx(capsula.height, 1.7072265), id + " cápsula como Mundo 1")
		if i == 0:
			comprobar(nivel.get("por_codigo").has("C05"), id + " C05 separado de C02")
			var talador: Node = nivel.get("por_codigo")["C05"]
			comprobar(is_equal_approx(float(talador.call("_intervalo_real")), 2.2) and is_equal_approx(float(talador.get("radio_ataque")), 2.2) and is_equal_approx(float(talador.get("aviso_sierra")), 1.2) and float(talador.get("alcance_sierra")) == 16.0, id + " radio e intervalo 2.2, aviso 1.2, alcance de detección conservado")
			comprobar(Progreso.checkpoint_de(id).get("estado", {}).get("extra", {}).get("ecodatos_partida", []).size() == 1, id + " checkpoint guarda EcoDatos de este intento")
			comprobar(not nivel.get("_altos_sin_colision").is_empty(), id + " obstáculos de cámara registrados")
		var primero: Node = objetivos[0]
		comprobar(primero.has_method("recibir_limpieza"), id + " objetivo recibe chorro de agua compartido")
		var estado_previo: int = int(primero.get("estado"))
		var vida_previa: int = int(player.get("vida"))
		var carga_previa: float = float(player.get("carga"))
		var invalido: Dictionary = primero.call("recibir_herramienta", "Purificador")
		comprobar(not bool(invalido.get("ok", true)) and int(primero.get("estado")) == estado_previo and int(player.get("vida")) == vida_previa and float(player.get("carga")) == carga_previa, id + " herramienta inválida no penaliza")
		if i == 2:
			var nucleo: Node = nivel.get("por_codigo")["N01"]
			comprobar(not bool(nucleo.call("recibir_herramienta", REGLAS.AGUA)["ok"]), id + " núcleo bloqueado al entrar")

		var iteraciones: int = 0
		while not bool(nivel.call("_obligatorios_cumplidos")) and iteraciones < 80:
			iteraciones += 1
			var fase_antes: int = int(nivel.get("fase"))
			var avanzo: bool = false
			for obj in nivel.get("objetivos_bosque"):
				if int(obj.get("fase")) != fase_antes or bool(obj.get("opcional")) or bool(obj.call("completo")) or not bool(nivel.call("_dependencias_cumplidas", obj)):
					continue
				var modo: String = REGLAS.herramienta(String(obj.get("tipo")), int(obj.get("estado")))
				var aceptado: bool = false
				if modo == REGLAS.AGUA:
					var anterior: int = int(obj.get("estado"))
					obj.call("recibir_limpieza", 1.0, obj.call("punto_de_mira"))
					aceptado = int(obj.get("estado")) == anterior + 1
				else:
					var r: Dictionary = obj.call("recibir_herramienta", modo)
					aceptado = bool(r.get("ok", false))
				comprobar(aceptado, id + " " + String(obj.get("codigo")) + " " + modo)
				avanzo = avanzo or aceptado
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
				var cp_restaurado: Node = nivel.get("baliza_actual")
				var actor_restaurado: Node = nivel.get("jugador")
				comprobar(cp_restaurado != null and bool(cp_restaurado.get("activa")) and not bool(cp_restaurado.call("puede_interactuar", actor_restaurado)), id + " checkpoint restaurado conserva bloqueo")
		comprobar(bool(nivel.call("_obligatorios_cumplidos")), id + " objetivos completos")
		for obj in nivel.get("objetivos_bosque"):
			if String(obj.get("tipo")) != "cortadora" or not bool(obj.call("completo")):
				continue
			var base: String = id + "/material/" + String(obj.get("codigo"))
			var materiales: Dictionary = nivel.get("salvamento")
			comprobar(materiales.has(base) and materiales.has(base + "/1") and materiales.has(base + "/2"), id + " tres metales de " + String(obj.get("codigo")))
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
		if i == 0:
			comprobar(int(nivel.call("_porcentaje_restauracion")) < 100 and not bool(nivel.call("_secundarios_cumplidos")), id + " faltan metal y EcoDatos")
			# Usa la recogida real y la misma señal de clasificación correcta del HUD.
			for r in nivel.get("salvamento").values():
				if not is_instance_valid(r):
					continue
				r.call("interactuar", player)
				var inventario: Array = player.get("inventario")
				comprobar(not inventario.is_empty(), id + " material recuperable")
				if not inventario.is_empty():
					var item: Dictionary = inventario[0].duplicate()
					player.call("quitar_residuo", 0)
					nivel.call("_al_clasificar", item, true)
			comprobar(int(nivel.get("clasificados")) == 12, id + " doce residuos clasificados")
			for ed in nivel.get("ecodatos"):
				ed.call("_al_entrar", player)
			comprobar(int(nivel.call("_porcentaje_restauracion")) == 100 and bool(nivel.call("_secundarios_cumplidos")), id + " 100 % alcanzable con todas las tareas")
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
	comprobar(not nivel.get("hud").get_node("%PanelMision").visible and not get_tree().paused, "Inicio directo sin pantalla de misión")
	return nivel

func descargar(nivel: Node) -> void:
	get_tree().paused = false
	get_tree().current_scene = null
	nivel.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame

