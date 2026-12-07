extends Node
const MUNDO: int = 5
const RUTAS: Array[String] = ["res://Scenes/Mundo5/nivel_1_vuelo.tscn","res://Scenes/Mundo5/nivel_2_escudos.tscn","res://Scenes/Mundo5/nivel_3_solaris.tscn"]
var pruebas: int = 0
var fallos: int = 0

func verificar(condicion: bool, texto: String) -> void:
	pruebas += 1
	if condicion:
		print("PASS M%d | " % MUNDO, texto)
	else:
		fallos += 1
		push_error("FAIL M%d | " % MUNDO + texto)

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if not String(ProjectSettings.get_setting("application/config/name")).begins_with("Guardian M%d QA " % MUNDO):
		push_error("QA requiere copia aislada con nombre Guardian M%d QA ..." % MUNDO)
		get_tree().quit(2)
		return
	call_deferred("_ejecutar")

func _ejecutar() -> void:
	Progreso.nueva_partida()
	for i in range(3):
		var nivel: Node = await cargar(i,false)
		if nivel == null:
			continue
		var id: String = "%d-%d" % [MUNDO,i+1]
		var total: int = int(nivel.call("_tareas_totales"))
		var actor: Node = nivel.get("jugador")
		verificar(String(nivel.call("id_nivel")) == id,id+" identificador")
		verificar(nivel.get("ecodatos").size() == 3,id+" tres EcoDatos")
		verificar(not bool(nivel.call("_obligatorios_cumplidos")),id+" salida inicialmente bloqueada")
		var baliza: Node = nivel.get("balizas")[0]
		actor.set("carga",0.0)
		baliza.call("interactuar",actor)
		verificar(float(actor.get("carga")) == 0.0,id+" baliza guarda sin recargar")
		verificar(not Progreso.checkpoint_de(id).is_empty(),id+" checkpoint")
		actor.set("carga", 0.0)
		baliza.call("interactuar", actor)
		verificar(float(actor.get("carga")) == 0.0 and not bool(baliza.call("puede_interactuar", actor)), id+" baliza de un solo uso")
		actor.call("recargar", 1000.0)
		var avance: int = 0
		while not bool(nivel.call("_obligatorios_cumplidos")) and avance < 100:
			avance += 1
			var f: int = int(nivel.get("fase"))
			var cambio: bool = false
			# Escenario lógico: preparar el aterrizaje que habilita los objetivos de cada isla.
			# La trayectoria física y la entrada E se prueban aparte en qa_cielo.
			for cruce in nivel.get("objetivos"):
				if String(cruce.get("tipo"))!="vuelo" or bool(cruce.call("completo")) or not bool(nivel.call("_dependencias",cruce)):continue
				var necesario: bool=false
				for destino in nivel.get("objetivos"):
					if int(destino.get("fase"))==f and not bool(destino.call("completo")) and String(cruce.get("codigo")) in destino.get("dependencias"):necesario=true
				if necesario:
					cruce.call("_al_aterrizar")
					verificar(bool(cruce.call("completo")),id+" aterrizaje lógico requerido "+String(cruce.get("codigo")))
					cambio=true
			for obj in nivel.get("objetivos"):
				if int(obj.get("fase")) != f or bool(obj.get("transito")) or bool(obj.get("opcional")) or bool(obj.call("completo")) or not bool(nivel.call("_dependencias",obj)):
					continue
				var modo: String = String(obj.call("modo_requerido"))
				if modo == "Vuelo":
					# Prueba de transición lógica; vuelo físico y controles se prueban manualmente.
					obj.call("_al_aterrizar")
					cambio = true
					continue
				if modo == "Recoger":
					if bool(actor.call("inventario_lleno")): clasificar(nivel,actor)
					obj.call("interactuar",actor)
					cambio = true
					continue
				if modo == "Clasificar":
					clasificar(nivel,actor)
					cambio = true
					continue
				if bool(actor.call("inventario_lleno")):
					clasificar(nivel,actor)
				var antes: int = int(obj.get("estado"))
				var invalida: Dictionary = obj.call("recibir_modo","modo_invalido",actor)
				verificar(not bool(invalida.get("ok",true)) and int(obj.get("estado")) == antes,id+" rechazo modo "+String(obj.get("codigo")))
				var resultado: Dictionary = obj.call("recibir_modo",modo,actor)
				verificar(bool(resultado.get("ok",false)),id+" "+String(obj.get("codigo"))+" "+modo)
				cambio = cambio or bool(resultado.get("ok",false))
			await get_tree().process_frame
			await get_tree().process_frame
			if not cambio:
				verificar(false,id+" fase bloqueada")
				break
			if i == 2 and int(nivel.get("fase")) != f:
				var nueva: int = int(nivel.get("fase"))
				var cp: Dictionary = Progreso.checkpoint_de(id)
				verificar(int(cp.get("estado",{}).get("extra",{}).get("fase",-1)) == nueva,id+" fase guardada")
				var xp: int = Progreso.xp_total()
				await descargar(nivel)
				nivel = await cargar(i,true)
				if nivel == null:
					get_tree().quit(1)
					return
				actor = nivel.get("jugador")
				verificar(int(nivel.get("fase")) == nueva,id+" fase restaurada")
				verificar(Progreso.xp_total() == xp,id+" XP sin duplicación")
		verificar(bool(nivel.call("_obligatorios_cumplidos")),id+" objetivos obligatorios terminados")
		verificar(int(nivel.call("_tareas_totales")) == total,id+" denominador estable")
		verificar(bool(nivel.get("salida").get("activa")),id+" salida habilitada")
		if i == 2:
			# La salida espera el cierre asíncrono del jefe, igual que una partida real.
			var director: Node = nivel.get("jefe")
			var limite: int = Time.get_ticks_msec() + 12000
			while (not bool(director.get("cierre")) or bool(director.get("en_cinematica"))) and Time.get_ticks_msec() < limite:
				await get_tree().process_frame
			verificar(bool(director.get("cierre")) and not bool(director.get("en_cinematica")), id+" minicinemática de derrota finalizada")
			verificar(not bool(actor.get("bloqueado")) and actor.get("camara").current, id+" cámara y controles devueltos")

		# Cobertura adicional de opcionales y reciclaje: no sustituye recorrido físico.
		for obj in nivel.get("objetivos"):
			if not bool(obj.get("opcional")) or bool(obj.get("transito")):
				continue
			var intentos: int = 0
			while not bool(obj.call("completo")) and intentos < 10:
				intentos += 1
				if bool(actor.call("inventario_lleno")) or String(obj.call("modo_requerido")) == "Clasificar":
					clasificar(nivel, actor)
				elif String(obj.call("modo_requerido")) == "Recoger":
					obj.call("interactuar",actor)
				else:
					var respuesta: Dictionary = obj.call("recibir_modo", obj.call("modo_requerido"), actor)
					verificar(bool(respuesta.get("ok", false)), id+" opcional "+String(obj.get("codigo")))
				await get_tree().process_frame
		clasificar(nivel, actor)
		verificar(int(nivel.call("_porcentaje_restauracion")) == 100, id+" 100 % lógico con opcionales y reciclaje")
		var total_clasificados: int = int(nivel.get("clasificados"))
		clasificar(nivel, actor)
		verificar(int(nivel.get("clasificados")) == total_clasificados, id+" inventario vacío no duplica clasificación")
		if i == 2 and DisplayServer.get_name() != "headless":
			actor.set("global_position", nivel.get("jefe").global_position + Vector3(0, 0.94, 6))
			await get_tree().physics_frame
			await get_tree().physics_frame
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("res://Docs/Integracion/Mundos4y5/Evidencias/%d-3_derrota.png" % MUNDO)
		nivel.call("terminar_nivel")
		verificar(bool(Progreso.info_nivel(id).get("completado",false)),id+" resultado persistente")
		await get_tree().create_timer(3.1).timeout
		await descargar(nivel)
	print("RESULTADO M%d: %d/%d PASS; fallos=%d" % [MUNDO,pruebas-fallos,pruebas,fallos])
	get_tree().quit(0 if fallos == 0 else 1)

func clasificar(nivel: Node,actor: Node) -> void:
	if (actor.get("inventario") as Array).is_empty():
		return
	var hud: CanvasLayer = nivel.get("hud")
	var estacion: Node3D = nivel.call("_estacion_material")
	nivel.call("_abrir_clasificacion", estacion)
	while not (actor.get("inventario") as Array).is_empty():
		var item: Dictionary = actor.get("inventario")[0]
		hud.call("_clasificar", CatalogoResiduos.categoria_de(String(item["tipo"])))
	hud.call("cerrar_clasificacion")

func cargar(i: int,continuar: bool) -> Node:
	Progreso.reanudar_desde_baliza = continuar
	var escena := load(RUTAS[i]) as PackedScene
	verificar(escena != null,"carga "+RUTAS[i])
	if escena == null:
		return null
	var nivel := escena.instantiate()
	get_tree().root.add_child(nivel)
	get_tree().current_scene = nivel
	await get_tree().process_frame
	await get_tree().process_frame
	nivel.get("hud").call("cerrar_mision")
	return nivel

func descargar(nivel: Node) -> void:
	get_tree().paused = false
	get_tree().current_scene = self
	nivel.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame
