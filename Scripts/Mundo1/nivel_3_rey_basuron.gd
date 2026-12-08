extends NivelBase
## Mundo 1, Nivel 3: "Rey Basurón" (GDD 9.4 y figura 10).
## Recorrido por el vertedero (repaso con Mugrines y un Ala-Sucia), baliza
## antes de la arena, presentación del jefe y batalla en tres fases.
## Si el Guardián cae durante la batalla, al reaparecer conserva lo logrado;
## si se reinicia desde la baliza, el jefe vuelve al inicio de la fase actual.

var jefe: Node3D
var compuerta: Node3D
var compactadores: Array = []
const VISUAL_N3 = preload("res://Scripts/Sistemas/visual_ajustable.gd")
const TERMINAL = preload("res://Scripts/Nivel/terminal_nivel3.gd")
var _terminales: Dictionary = {}
var _puertas: Dictionary = {}
var _abiertas: Dictionary = {"sur": false, "central": false}
var _abriendo: Dictionary = {"sur": false, "central": false}
var _acidos: Array[Dictionary] = []
var _tiempo_acido: float = 0.0
var _residuos_jefe_nuevos: Array[Node3D] = []
var _activando: bool = false
var _restaurando: bool = false
var presentado: bool = false
var _en_cinematica: bool = false
var _cierre_jefe: bool = false
var _encuadre_jefe: Transform3D
var _fov_base: float = 34.8
var _alcance_base: float = 16.0


func _ready() -> void:
	# Continuidad con la cámara de los niveles 1 y 2. El encuadre
	# base también se actualiza para que el retroceso no lo cambie.
	camara.transform = Transform3D(
		Vector3(0.68518287, -0.5672494, 0.45689443),
		Vector3(0, 0.6272825, 0.7787918),
		Vector3(-0.7283711, -0.5336148, 0.42980322),
		Vector3(5.7530866, 9.5425625, 5.541378)
	)
	camara.h_offset = 0.03
	camara.v_offset = -0.795
	camara.fov = 34.8
	camara.size = 8.061
	camara.near = 0.001
	camara.far = 475.77
	jugador.set("encuadre_base", Vector2(camara.h_offset, camara.v_offset))
	_fov_base = camara.fov
	_alcance_base = float(jugador.get("alcance"))
	_encuadre_jefe = $CamaraJefe.global_transform
	_preparar_mapa_final()
	super._ready()


func id_nivel() -> String:
	return "1-3"

func titulo_nivel() -> String:
	return "Rey Basurón"

func subtitulo_nivel() -> String:
	return "Mundo 1 - Nivel 3 (Jefe)"

func frase_final() -> String:
	return "Rey Basurón se desarmó en materiales reciclables. Lo que tiramos puede volver a ser útil si lo separamos bien. ¡La herramienta forestal está lista para el Mundo 2!"

func siguiente_nivel() -> String:
	return "res://Scenes/Mundo2/nivel_1_raices.tscn"


func datos_mision() -> Dictionary:
	return {
		"titulo": "Rey Basurón",
		"subtitulo": "Mundo 1 - Nivel 3 (Jefe)",
		"historia": "La planta de reciclaje está contaminada. Abre sus compuertas, cruza el vertedero y reactiva sus máquinas para derrotar al Rey Basurón.",
		"objetivos": ["Abre la primera compuerta con E en su consola.", "Limpia los montones y enemigos del recorrido; evita el ácido.", "Despeja la entrada, abre la segunda compuerta y activa la baliza.", "Fase 1: limpia las seis placas de la armadura.", "Fase 2: limpia a sus tres ayudantes y clasifica sus seis residuos.", "Pulsa E en una compactadora cargada para desactivar el escudo.", "Fase 3: completa los tres ciclos del núcleo y esquiva los ataques más rápidos."],
		"consejo": "El ácido daña al pisarlo. Usa las plataformas y salta. Las dos compactadoras también permiten clasificar y recargar el EcoBláster; comparten la carga del escudo.",
	}


func _reunir_objetos() -> void:
	super._reunir_objetos()
	jefe = get_tree().get_first_node_in_group("jefe") as Node3D
	for f in focos:
		if bool(f.get("bloquea_paso")):
			compuerta = f
	if jefe != null:
		jefe.connect("fase_cambiada", _al_cambiar_fase)
		jefe.connect("contaminacion_cambiada", _al_cambiar_contaminacion)
		jefe.connect("refuerzo_creado", _al_crear_refuerzo)
		jefe.connect("derrotado", _al_derrotar_jefe)


func _ruta_lista() -> bool:
	var ruta: Array = focos_obligatorios().filter(func(f): return f != compuerta)
	return focos_limpios(ruta) >= ruta.size() and enemigos_neutralizados(_enemigos_ruta()) >= _enemigos_ruta().size()


func _enemigos_ruta() -> Array:
	return enemigos.filter(func(e): return not String(e.call("id_enemigo")).begins_with("RB_"))


func _fase() -> int:
	return int(jefe.get("fase")) if jefe != null else 0


func _definir_pasos() -> Array:
	return [
		{"id": "sur", "objetivo": "Abre la compuerta de entrada", "indicacion": "E junto a la consola", "cumplido": func(): return _abiertas["sur"], "guia": func(): return _terminales["sur"]},
		{"id": "vertedero", "objetivo": "Limpia el vertedero", "indicacion": "Clic: limpiar montones y enemigos. E: recoger. Evita el ácido.", "cumplido": _ruta_lista, "guia": func(): return objetivo_tareas()},
		{"id": "despejar", "objetivo": "Despeja la entrada de la arena", "indicacion": "Clic sobre el montón de basura", "cumplido": func(): return compuerta == null or bool(compuerta.call("esta_limpio")), "guia": func(): return compuerta},
		{"id": "central", "objetivo": "Abre la compuerta central", "indicacion": "E junto a su consola", "cumplido": func(): return _abiertas["central"], "guia": func(): return _terminales["central"]},
		{"id": "baliza", "objetivo": "Activa la baliza antes de pelear", "indicacion": "E: guardar y recargar", "cumplido": func(): return balizas.any(func(b): return bool(b.get("activa"))), "guia": func(): return balizas[0] if not balizas.is_empty() else null},
		{"id": "entrar", "objetivo": "Entra a la arena del Rey Basurón", "indicacion": "Avanza hacia el jefe", "cumplido": func(): return presentado, "guia": func(): return jefe},
		{"id": "fase1", "objetivo": "Fase 1: limpia la armadura", "indicacion": "6 placas; 3 chorros por placa. Esquiva los impactos.", "cumplido": func(): return _fase() >= 2, "guia": _guia_fase1},
		{"id": "fase2", "objetivo": "Fase 2: carga la compactadora", "indicacion": "Limpia 3 ayudantes y clasifica sus 6 residuos.", "cumplido": func(): return _fase() >= 3 or compactadora_lista(), "guia": _guia_fase2},
		{"id": "compactar", "objetivo": "Activa la compactadora", "indicacion": "E junto a cualquiera de las dos máquinas", "cumplido": func(): return _fase() >= 3, "guia": func(): return mas_cercano(compactadores)},
		{"id": "fase3", "objetivo": "Fase 3: limpia el núcleo", "indicacion": "4 chorros y 2 residuos por ciclo (x3). Esquiva las ráfagas.", "cumplido": func(): return _fase() >= 4, "guia": _guia_fase3},
	]


func _guia_fase1() -> Node3D:
	if float(jugador.get("carga")) < float(jugador.get("costo_disparo")):
		return estacion_cercana()
	return jefe.call("placa_pendiente") if jefe != null else null


func _guia_fase2() -> Node3D:
	if compactadora_lista():
		return mas_cercano(compactadores)
	if bool(jugador.call("inventario_lleno")) or float(jugador.get("carga")) < float(jugador.get("costo_disparo")):
		return estacion_cercana()
	var pendientes: Array = jefe.call("refuerzos_pendientes")
	var residuos: Array = residuos_en_suelo().filter(func(r): return String(r.get("id_residuo")).begins_with("RB_"))
	var candidatos: Array = pendientes + residuos
	return estacion_cercana() if candidatos.is_empty() else mas_cercano(candidatos)


func estacion_cercana() -> Node3D:
	if _abiertas["central"] and jugador.global_position.z < 8.8:
		return mas_cercano(compactadores)
	return mas_cercano(estaciones.filter(func(e): return not e in compactadores))


func _guia_fase3() -> Node3D:
	if float(jugador.get("carga")) < float(jugador.get("costo_disparo")):
		return estacion_cercana()
	var nucleo: Node3D = jefe.call("nucleo_actual")
	if nucleo != null:
		return nucleo
	var residuos: Array = get_tree().get_nodes_in_group("residuo_del_jefe").filter(func(r): return is_instance_valid(r) and bool(r.call("puede_interactuar", jugador)))
	if not residuos.is_empty() and not bool(jugador.call("inventario_lleno")):
		return mas_cercano(residuos)
	return estacion_cercana()


func _process(delta: float) -> void:
	if _cierre_jefe:
		return
	super._process(delta)
	if terminado or _en_cinematica or presentado or jefe == null or not _empezo:
		return
	if _abiertas["central"] and jugador.global_position.z < 1.0 and not bool(jugador.get("muerto")) and not bool(jugador.get("bloqueado")):
		# La baliza queda dentro de la segunda compuerta. Si se pasó sin usarla,
		# se activa antes de la cinemática para garantizar la recuperación.
		if baliza_actual == null and not balizas.is_empty():
			balizas[0].call("interactuar", jugador)
		_presentar_jefe()


func _presentar_jefe() -> void:
	if has_node("MusicaNivel"):
		$MusicaNivel.call("activar_combate")
	_en_cinematica = true
	jugador.set("bloqueado", true)
	var cam: Camera3D = $CamaraJefe
	var centro: Vector3 = jefe.call("punto_de_mira")
	var destino: Transform3D = _encuadre_jefe
	destino = destino.looking_at(centro + Vector3.UP * 0.4, Vector3.UP)
	var fov_final: float = 43.0
	cam.global_transform = camara.global_transform
	cam.fov = camara.fov
	cam.current = true
	var t: Tween = create_tween().set_parallel(true)
	t.tween_property(cam, "global_transform", destino, 1.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_property(cam, "fov", fov_final, 1.5)
	hud.mostrar_barra_jefe("REY BASURÓN - Contaminación", 100.0, 100.0, "¡El Rey Basurón despierta!")
	await t.finished
	var visual: Node3D = jefe.get_node("Visual")
	var pose: Transform3D = visual.transform
	var grito: Tween = create_tween()
	grito.tween_property(visual, "rotation", Vector3(-0.20, 0, 0.06), 0.38).set_trans(Tween.TRANS_SINE)
	grito.parallel().tween_property(visual, "position:y", pose.origin.y + 0.22, 0.38)
	await grito.finished
	Sonidos.reproducir("rugido_basuron", 0.0)
	var golpe: Tween = create_tween()
	golpe.tween_property(visual, "rotation", Vector3(0.14, 0, -0.04), 0.14)
	golpe.parallel().tween_property(visual, "position:y", pose.origin.y, 0.14)
	golpe.tween_property(visual, "transform", pose, 0.50).set_trans(Tween.TRANS_SINE)
	var sacudida: Tween = create_tween()
	for i in range(12):
		var fuerza: float = 0.13 * (1.0 - float(i) / 12.0)
		sacudida.tween_property(cam, "h_offset", randf_range(-fuerza, fuerza), 0.055)
		sacudida.parallel().tween_property(cam, "v_offset", randf_range(-fuerza, fuerza), 0.055)
	sacudida.tween_property(cam, "h_offset", 0.0, 0.10)
	sacudida.parallel().tween_property(cam, "v_offset", 0.0, 0.10)
	await sacudida.finished
	await get_tree().create_timer(0.35, false).timeout
	var regreso: Tween = create_tween().set_parallel(true)
	regreso.tween_property(cam, "global_transform", camara.global_transform, 1.0).set_trans(Tween.TRANS_SINE)
	_ampliar_encuadre_combate()
	regreso.tween_property(cam, "fov", camara.fov, 1.0)
	await regreso.finished
	camara.current = true
	jugador.set("bloqueado", false)
	_en_cinematica = false
	presentado = true
	jefe.call("empezar", 1)


func _ampliar_encuadre_combate() -> void:
	# Idempotente: no acumula el 10 % al cambiar de fase o reaparecer.
	camara.fov = _fov_base * 1.30
	jugador.set("alcance", _alcance_base * 1.10)


func _al_cambiar_fase(fase: int) -> void:
	if fase >= 1 and fase <= 3:
		_ampliar_encuadre_combate()
	_actualizar_terminales()
	if fase >= 1 and fase <= 3 and not _restaurando:
		guardar_checkpoint()
	_actualizar_todo()


func _al_cambiar_contaminacion(valor: float, texto: String) -> void:
	hud.mostrar_barra_jefe("REY BASURÓN - Contaminación", valor, 100.0, texto)
	hud.set_progreso(texto)


func _al_crear_refuerzo(enemigo: Node3D) -> void:
	enemigos.append(enemigo)
	conectar_enemigo(enemigo)


func _al_clasificar_nivel(item: Dictionary) -> void:
	if jefe != null:
		jefe.call("registrar_clasificacion", String(item.get("id", "")))
	_actualizar_terminales()


func _al_derrotar_jefe() -> void:
	if _cierre_jefe:
		return
	_cierre_jefe = true
	_en_cinematica = true
	jugador.set("bloqueado", true)
	# La última clasificación emite la señal antes de refrescar su interfaz.
	# Esperar a que termine ese callback evita que el menú desbloquee al jugador.
	_cinematica_derrota.call_deferred()


func _cinematica_derrota() -> void:
	hud.cerrar_clasificacion()
	jugador.set("bloqueado", true)
	jugador.set("accion_disparo", false)
	jugador.set("empuje", Vector3.ZERO)
	jugador.velocity = Vector3.ZERO
	hud.set("menu_final_abierto", true)
	hud.get_node("Raiz").hide()
	flecha.visible = false
	marcador.visible = false
	faro.visible = false
	hud.set_indicador_borde(false)
	for nodo in _ocultos.keys():
		if is_instance_valid(nodo):
			_transparencia(nodo, 0.0)
	_ocultos.clear()
	_actualizar_terminales()
	var cam: Camera3D = $CamaraJefe
	var centro: Vector3 = jefe.call("punto_de_mira")
	var destino: Transform3D = _encuadre_jefe.looking_at(centro, Vector3.UP)
	cam.global_transform = camara.global_transform
	cam.fov = camara.fov
	cam.h_offset = camara.h_offset
	cam.v_offset = camara.v_offset
	cam.current = true
	var entrada: Tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	entrada.tween_property(cam, "global_transform", destino, 1.15)
	entrada.tween_property(cam, "fov", 47.0, 1.15)
	entrada.tween_property(cam, "h_offset", 0.0, 1.15)
	entrada.tween_property(cam, "v_offset", 0.0, 1.15)
	await entrada.finished
	await jefe.call("animar_derrota", cam)
	# Bajar el encuadre para revelar las flores sobre la plataforma.
	var revelar: Tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	revelar.tween_property(cam, "global_transform", _encuadre_jefe.looking_at(jefe.global_position + Vector3.UP * 0.7, Vector3.UP), 0.85)
	await revelar.finished
	await get_tree().create_timer(1.25, false).timeout
	var regreso: Tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	regreso.tween_property(cam, "global_transform", camara.global_transform, 1.0)
	regreso.tween_property(cam, "fov", camara.fov, 1.0)
	regreso.tween_property(cam, "h_offset", camara.h_offset, 1.0)
	regreso.tween_property(cam, "v_offset", camara.v_offset, 1.0)
	await regreso.finished
	camara.current = true
	hud.get_node("Raiz").show()
	hud.ocultar_barra_jefe()
	hud.set("menu_final_abierto", false)
	dar_xp("jefe", Progreso.XP["nivel_jefe"])
	_en_cinematica = false
	terminar_nivel(0)


func _obligatorios_cumplidos() -> bool:
	return _fase() >= 4


func _secundarios_cumplidos() -> bool:
	return _ecodatos_encontrados() >= ecodatos.size()


func _texto_progreso() -> String:
	if presentado and jefe != null:
		return String(jefe.call("texto_estado"))
	var ruta: Array = focos_obligatorios().filter(func(f): return f != compuerta)
	return "Montones %d/%d   Enemigos %d/%d   Clasificados %d" % [
		focos_limpios(ruta), ruta.size(), enemigos_neutralizados(_enemigos_ruta()), _enemigos_ruta().size(), clasificados]


func _lista_objetivos() -> Array:
	var lista: Array = []
	for p in pasos:
		lista.append([String(p["objetivo"]), bool((p["cumplido"] as Callable).call())])
	lista.append(["Opcional: EcoDatos (%d/%d)" % [_ecodatos_encontrados(), ecodatos.size()], _ecodatos_encontrados() >= ecodatos.size()])
	return lista


func _tareas_extra() -> Array:
	var total: int = 0
	var hechas: int = 0
	if jefe != null:
		total = jefe.get_node("Placas").get_child_count() + 3 + 1
		hechas = int(jefe.call("_placas_limpias")) + int(jefe.get("ciclo")) + int(_fase() >= 3)
		if _fase() >= 4:
			hechas = total
	if _fase() >= 3 and (jefe.get("refuerzos") as Array).is_empty():
		hechas += 3
	return [hechas, total]


func _residuos_extra_totales() -> int:
	return 6 + (9 if jefe == null or (jefe.get("refuerzos") as Array).is_empty() else 0)


func _puntos_florecer() -> Array:
	return []


func _estado_extra() -> Dictionary:
	return {"fase_jefe": _fase() if presentado else 0, "puerta_sur": _abiertas["sur"], "puerta_central": _abiertas["central"]}


func _restaurar_extra(estado: Dictionary) -> void:
	var fase: int = int(estado.get("fase_jefe", 0))
	if bool(estado.get("puerta_sur", true)) or fase >= 1:
		_abrir_puerta("sur", false)
	if bool(estado.get("puerta_central", true)) or fase >= 1:
		_abrir_puerta("central", false)
	if fase >= 1 and jefe != null:
		_restaurando = true
		presentado = true
		hud.mostrar_barra_jefe("REY BASURÓN - Contaminación", 100.0, 100.0, "")
		jefe.call("empezar", clampi(fase, 1, 3))
		_restaurando = false
	_actualizar_terminales()


func _al_reaparecer_nivel() -> void:
	if jefe != null:
		jefe.call("reiniciar_ataque_despues_de_caida")
	_actualizar_terminales()


# ------------------------------------------------------------------ Mapa final: colisión, puertas y ácido
func _preparar_mapa_final() -> void:
	for carpeta in ["Muro Limite Sur", "Muro Limite Este", "Muro Central Antes del Boss", "Muro Limite Oeste", "Muro Limite Norte", "Plataformas", "Basura Decorativa"]:
		for objeto in get_node(carpeta).get_children():
			if objeto is Node3D:
				_colision_del_modelo(objeto)
				# Los muros sólidos no ocultan permanentemente al personaje.
				if String(objeto.name).begins_with("Muro"):
					var caja_muro: AABB = objeto.global_transform * VISUAL_N3.limites(objeto)
					if caja_muro.size.length_squared() > 0.01:
						_altos_sin_colision.append([objeto, caja_muro])
	for nombre in ["Plataforma de Jefe", "Plataforma Superior", "Plataforma Superior2", "Compactadora", "Compactadora2"]:
		_colision_del_modelo(get_node(nombre) as Node3D)
	_puertas["sur"] = get_node("Muro Limite Sur/Puerta Compuerta")
	_puertas["central"] = get_node("Muro Central Antes del Boss/Compuerta Central")
	_crear_terminal(get_node("Muro Limite Sur/Maquina de compuerta Sur"), "sur")
	_crear_terminal(get_node("Muro Central Antes del Boss/Consola de Compuerta Central"), "central")
	for nombre in ["Compactadora", "Compactadora2"]:
		_crear_terminal(get_node(nombre), "compactadora")
	# Límites invisibles por detrás de los muros exteriores; no bloquean puertas interiores.
	_limite(Vector3(-27.8, 6, 12), Vector3(1, 16, 86))
	_limite(Vector3(26.8, 6, 12), Vector3(1, 16, 86))
	_limite(Vector3(-0.5, 6, -31), Vector3(56, 16, 1))
	_limite(Vector3(-0.5, 6, 54.8), Vector3(56, 16, 1))
	for acido in get_node("Acidos").get_children():
		var n: Node3D = acido as Node3D
		var caja: AABB = n.global_transform * VISUAL_N3.limites(n)
		var caras: PackedVector3Array = PackedVector3Array()
		var mallas: Array[Node] = n.find_children("*", "MeshInstance3D", true, false)
		if n is MeshInstance3D:
			mallas.push_front(n)
		for m in mallas:
			var mi: MeshInstance3D = m as MeshInstance3D
			if mi.mesh != null:
				caras.append_array(mi.global_transform * mi.mesh.get_faces())
		_acidos.append({"caja": caja, "caras": caras})


func _limite(centro: Vector3, dimensiones: Vector3) -> void:
	var cuerpo: StaticBody3D = StaticBody3D.new()
	cuerpo.name = "LimiteInvisible"
	add_child(cuerpo, true)
	cuerpo.global_position = centro
	cuerpo.add_to_group("no_transparentar")
	var col: CollisionShape3D = CollisionShape3D.new()
	var forma: BoxShape3D = BoxShape3D.new()
	forma.size = dimensiones
	col.shape = forma
	cuerpo.add_child(col)


func _crear_terminal(modelo: Node3D, tipo: String) -> void:
	var terminal: Node3D = TERMINAL.new()
	terminal.name = "Interaccion_" + tipo
	add_child(terminal, true)
	var caja: AABB = modelo.global_transform * VISUAL_N3.limites(modelo)
	terminal.call("configurar", self, modelo, tipo, caja)
	if tipo == "compactadora":
		compactadores.append(terminal)
	else:
		_terminales[tipo] = terminal


func _al_agregar_nodo(nodo: Node) -> void:
	super._al_agregar_nodo(nodo)
	if nodo is Node3D and nodo.has_signal("recogido") and nodo.get("id_residuo") != null:
		if String(nodo.get("id_residuo")).begins_with("RB_"):
			_residuos_jefe_nuevos.append(nodo as Node3D)


func _ajustar_residuos_jefe() -> void:
	# Solo residuos generados durante la pelea: no se alteran assets del editor.
	for r in _residuos_jefe_nuevos:
		if not is_instance_valid(r):
			continue
		var pos: Vector3 = r.global_position
		pos.x = clampf(pos.x, -23.0, 22.0)
		pos.z = clampf(pos.z, -26.0, 6.0)
		var consulta: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(pos + Vector3.UP * 12.0, Vector3(pos.x, -1.0, pos.z))
		consulta.exclude = [jugador.get_rid()]
		var suelo: Dictionary = get_world_3d().direct_space_state.intersect_ray(consulta)
		var altura: float = 0.0
		if not suelo.is_empty():
			altura = (suelo["position"] as Vector3).y
		if altura > 2.0:
			# Evitar que quede arriba del jefe, muro o máquina.
			pos.x = -12.5 if pos.x < 0.0 else 12.5
			pos.z = -7.5 + float(abs(hash(String(r.get("id_residuo")))) % 4) * 1.1
			altura = 0.0
		pos.y = altura + 0.08
		r.global_position = pos
	_residuos_jefe_nuevos.clear()


func _physics_process(delta: float) -> void:
	_ajustar_residuos_jefe()
	if not _empezo or terminado or bool(jugador.get("muerto")) or bool(jugador.get("bloqueado")):
		return
	if jugador.global_position.y < -6.0:
		jugador.call("reaparecer", punto_reaparicion())
		return
	_tiempo_acido -= delta
	if _tiempo_acido > 0.0:
		return
	var pos: Vector3 = jugador.global_position
	var pie: float = pos.y - 1.075
	for zona in _acidos:
		var caja: AABB = zona["caja"]
		if pie > caja.end.y + 0.18 or pie < caja.position.y - 0.5:
			continue
		if pos.x < caja.position.x or pos.x > caja.end.x or pos.z < caja.position.z or pos.z > caja.end.z:
			continue
		var caras: PackedVector3Array = zona["caras"]
		var dentro: bool = caras.is_empty()
		for i in range(0, caras.size() - 2, 3):
			var a: Vector3 = caras[i]
			var b: Vector3 = caras[i + 1]
			var c: Vector3 = caras[i + 2]
			if absf(Vector2(b.x-a.x, b.z-a.z).cross(Vector2(c.x-a.x, c.z-a.z))) < 0.00001:
				continue
			var p2: Vector2 = Vector2(pos.x, pos.z)
			var a2: Vector2 = Vector2(a.x, a.z)
			var b2: Vector2 = Vector2(b.x, b.z)
			var c2: Vector2 = Vector2(c.x, c.z)
			var d1: float = (b2 - a2).cross(p2 - a2)
			var d2: float = (c2 - b2).cross(p2 - b2)
			var d3: float = (a2 - c2).cross(p2 - c2)
			if (d1 >= -0.0001 and d2 >= -0.0001 and d3 >= -0.0001) or (d1 <= 0.0001 and d2 <= 0.0001 and d3 <= 0.0001):
				dentro = true
				break
		if dentro:
			jugador.call("recibir_danio", 1, caja.get_center(), "¡Ácido! Sal de la zona verde o salta a una plataforma.")
			_tiempo_acido = 0.8
			break


func estado_terminal(modo: String) -> String:
	if modo != "compactadora":
		return "COMPUERTA ABIERTA" if _abiertas.get(modo, false) else "CONSOLA DE COMPUERTA"
	if _fase() == 2:
		return "COMPACTADORA LISTA · E" if compactadora_lista() else "COMPACTADORA %d/6" % int(jefe.get("clasificados_fase"))
	return "COMPACTADORA · ESCUDO DESACTIVADO" if _fase() >= 3 else "COMPACTADORA · EN ESPERA"


func texto_terminal(modo: String) -> String:
	if modo == "compactadora":
		return "Activar compactadora y romper escudo" if compactadora_lista() else "Clasificar residuos y recargar EcoBláster"
	return "Compuerta abierta" if _abiertas.get(modo, false) else "Abrir compuerta"


func _actualizar_terminales() -> void:
	for terminal in _terminales.values() + compactadores:
		terminal.call("actualizar")


func usar_consola(modo: String) -> void:
	if _abiertas.get(modo, false):
		hud.mostrar_mensaje("La compuerta ya está abierta.")
		return
	if modo == "central" and (not _ruta_lista() or (compuerta != null and not bool(compuerta.call("esta_limpio")))):
		hud.mostrar_mensaje("Primero limpia los montones, los enemigos y la entrada de la arena.", 3.0)
		return
	if _abriendo.get(modo, false):
		return
	await _abrir_puerta(modo, true)
	_actualizar_todo()
	guardar_checkpoint()


func _abrir_puerta(modo: String, animada: bool) -> void:
	if _abiertas.get(modo, false):
		return
	var puerta: Node3D = _puertas[modo]
	var caja: AABB = puerta.global_transform * VISUAL_N3.limites(puerta)
	var destino: float = puerta.position.y - maxf(2.0, caja.end.y + 0.5)
	var cuerpo: StaticBody3D = puerta.get_node_or_null("ColisionModelo") as StaticBody3D
	_abriendo[modo] = true
	if animada:
		Sonidos.reproducir("impacto", -7.0, 0.85)
		var t: Tween = create_tween()
		t.tween_property(puerta, "position:y", destino, 0.85).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		await t.finished
	else:
		puerta.position.y = destino
	if cuerpo != null:
		cuerpo.collision_layer = 0
		cuerpo.collision_mask = 0
	puerta.hide()
	_abiertas[modo] = true
	_abriendo[modo] = false
	_actualizar_terminales()


func compactadora_lista() -> bool:
	return jefe != null and not _activando and bool(jefe.call("compactadora_lista"))


func activar_compactadora(terminal: Node3D) -> void:
	if not compactadora_lista():
		return
	_activando = true
	jugador.set("bloqueado", true)
	hud.mostrar_mensaje("¡Compactando materiales! Descarga hacia el escudo.", 3.0)
	Sonidos.reproducir("impacto", -4.0, 0.65)
	var modelo: Node3D = terminal.get("equipo") as Node3D
	var base: Vector3 = modelo.position
	var vibrar: Tween = create_tween()
	for i in range(8):
		vibrar.tween_property(modelo, "position", base + Vector3(0, 0.045 if i % 2 == 0 else -0.045, 0), 0.06)
	vibrar.tween_property(modelo, "position", base, 0.10)
	await vibrar.finished
	var inicio: Vector3 = terminal.global_position + Vector3.UP * 2.0
	var fin: Vector3 = jefe.call("punto_de_mira")
	var haz: MeshInstance3D = MeshInstance3D.new()
	var tubo: CylinderMesh = CylinderMesh.new()
	tubo.height = inicio.distance_to(fin)
	tubo.top_radius = 0.22
	tubo.bottom_radius = 0.22
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(0.34, 1.0, 0.62)
	tubo.material = mat
	haz.mesh = tubo
	haz.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(haz)
	haz.global_position = (inicio + fin) * 0.5
	var eje: Vector3 = (fin - inicio).normalized()
	haz.global_basis = Basis(Quaternion(Vector3.UP, eje))
	Sonidos.reproducir("baliza", 0.0, 0.65)
	await get_tree().create_timer(0.65, false).timeout
	haz.queue_free()
	jefe.call("romper_escudo")
	_activando = false
	jugador.set("bloqueado", false)
	_actualizar_terminales()
	_actualizar_todo()
