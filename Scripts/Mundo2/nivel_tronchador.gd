extends "res://Scripts/Mundo2/nivel_bosque.gd"
## Adaptación del escenario remodelado. Reutiliza objetivos, recargas,
## terminal, proyectiles y guardado compartidos.
const TERMINAL = preload("res://Scripts/Nivel/terminal_nivel3.gd")
const JEFE = preload("res://Scripts/Mundo2/tronchador.gd")
const VISUAL = preload("res://Scripts/Sistemas/visual_ajustable.gd")
var jefe: JEFE
var puerta: Node3D
var bloqueo_puerta: StaticBody3D
var terminal: Node3D
var _abiertas: Dictionary = {"central": false}
var abriendo: bool = false
var puerta_y: float = 0.0
var metal_jefe: Array = []
var presentado: bool = false
var _en_cinematica: bool = false
var _cierre_jefe: bool = false
var _encuadre_jefe: Transform3D
@onready var camara_jefe: Camera3D = $CamaraJefe
const METAL_MODULOS: Array[int] = [3, 3, 1, 1, 3]

func _usa_base_incendios() -> bool:
	return true

func _revision_mapa() -> String:
	return "tronchador_arena_v2"

func _ready() -> void:
	fase = 0
	puerta = get_node("Funcionales2/Barrera Jefe") as Node3D
	puerta_y = puerta.position.y
	var modelo_consola := get_node("Funcionales2/Panel de desactivacion de barrera") as Node3D
	_colision_del_modelo(modelo_consola)
	terminal = TERMINAL.new()
	terminal.name = "ConsolaArena"
	add_child(terminal)
	terminal.call("configurar", self, modelo_consola, "central", modelo_consola.global_transform * VISUAL.limites(modelo_consola))
	# El cierre físico ocupa el hueco entre los dos bloques de roca.
	bloqueo_puerta = _limite(Vector3(1.0, 5.0, -18.7), Vector3(12.0, 12.0, 1.0))
	_limite(Vector3(-16.0, 5.0, -19.1), Vector3(22.0, 12.0, 1.0))
	_limite(Vector3(17.0, 5.0, -19.1), Vector3(20.0, 12.0, 1.0))
	var modelo_jefe := get_node("07_Juego/Objetivos/Arena/Tronchador") as Node3D
	jefe = JEFE.new()
	jefe.name = "CombateTronchador"
	juego.add_child(jefe)
	jefe.call("configurar", self, modelo_jefe)
	# Respetar las estaciones colocadas en la arena; corregir solo las que
	# quedaron fuera por el transform heredado de su carpeta.
	var semillero := get_node("Funcionales/Semillero2") as Node3D
	var dispensador := get_node("Funcionales/Dispensador2") as Node3D
	if not _dentro_arena(semillero.global_position):
		semillero.global_position = Vector3(18.0, 0.9, -49.0)
	if not _dentro_arena(dispensador.global_position):
		dispensador.global_position = Vector3(18.0, 0.9, -37.0)
	# El dispensador de entrada mantiene el costo; el de la arena tiene
	# recarga gratuita con espera para impedir un bloqueo por falta de monedas.
	dispensador.set("costo_nitrogeno", 0)
	dispensador.set("cooldown", 8.0)
	dispensador.call("_actualizar_rotulo")
	# El segundo semillero conserva su funcionamiento gratuito.
	super._ready()
	# Solo 2-3: aplicar otro 20 % sobre el zoom anterior (1.2 × 1.2).
	var punto_mira := jugador.global_position + Vector3(0, 1.4, 0)
	camara.global_position = punto_mira + (camara.global_position - punto_mira) * 1.44
	camara.size *= 1.44
	_encuadre_jefe = camara_jefe.global_transform
	# Aprovechar el encuadre colocado en el editor, orientado al centro del FBX.
	var centro_jefe: Vector3 = jefe.call("punto_de_mira")
	var direccion := _encuadre_jefe.origin - centro_jefe
	if direccion.length_squared() < 0.01:
		direccion = Vector3(0, 5, 18)
	var distancia_minima: float = maxf(12.0, maxf(jefe.dimension.y, jefe.dimension.x * 0.65) * 1.65)
	if direccion.length() < distancia_minima:
		_encuadre_jefe.origin = centro_jefe + direccion.normalized() * distancia_minima
	_encuadre_jefe = _encuadre_jefe.looking_at(centro_jefe, Vector3.UP)
	camara.current = true
	terminal.call("actualizar")
	jefe.call("actualizar")
	_actualizar_barra()

func _dentro_arena(p: Vector3) -> bool:
	return absf(p.x) < 21.0 and p.z < -23.0 and p.z > -62.0

func _limite(centro: Vector3, dimensiones: Vector3) -> StaticBody3D:
	var cuerpo := StaticBody3D.new()
	cuerpo.name = "LimiteFisico"
	add_child(cuerpo, true)
	cuerpo.global_position = centro
	cuerpo.add_to_group("no_transparentar")
	var forma := BoxShape3D.new()
	forma.size = dimensiones
	var col := CollisionShape3D.new()
	col.shape = forma
	cuerpo.add_child(col)
	return cuerpo

func _colisiones_mapa_remodelado() -> void:
	var suelo := get_node("Suelo") as StaticBody3D
	suelo.collision_layer |= CAPA_SUELO_M2
	for n in find_children("*", "Node3D", true, false):
		var objeto := n as Node3D
		if not is_instance_valid(objeto):
			continue
		var nombre := String(objeto.name)
		if nombre.contains("Suelo_tierra_expuesta") or nombre.contains("_Suelo_quemado") or nombre == "Terreno quemado":
			objeto.add_to_group("suelo_no_ocultar")
			# Solo las superficies de tierra definen el suelo físico. Las capas
			# quemadas son superposiciones visuales, no plataformas adicionales.
			if nombre.contains("Suelo_tierra_expuesta"):
				_colision_mallas_terreno(objeto)
		elif nombre.begins_with("N49_Limite_rocoso_arena") or nombre.begins_with("O04_Arbol_quemado") or nombre.begins_with("N48_Raices_obstaculo") or nombre.begins_with("N28_Tronco_incendiado"):
			_colision_del_modelo(objeto)
		elif nombre == "Plataforma Jefe":
			_colision_mallas_terreno(objeto)
	# La ruta es más estrecha que la arena. No atravesar el muro de entrada.
	_limite(Vector3(-18.5, 4, 9), Vector3(1, 12, 56))
	_limite(Vector3(19.5, 4, 9), Vector3(1, 12, 56))
	_limite(Vector3(-25.5, 4, -43), Vector3(1, 12, 48))
	_limite(Vector3(26.0, 4, -43), Vector3(1, 12, 48))

func _registrar_altos_sin_colision() -> void:
	super._registrar_altos_sin_colision()
	for ruta in ["Limites Sur", "Limites Este", "Limites Oeste", "Muros Centrales", "Arena Limites", "Funcionales2"]:
		var carpeta := get_node_or_null(ruta)
		if carpeta == null:
			continue
		for n in carpeta.get_children():
			if not n is Node3D or n.has_method("recibir_herramienta") or n == puerta:
				continue
			var caja: AABB = n.global_transform * VISUAL.limites(n)
			if caja.size.y > 1.4:
				_altos_sin_colision.append([n, caja])

func datos_mision() -> Dictionary:
	return {"titulo": titulo_nivel(), "subtitulo": subtitulo_nivel(), "historia": "La maquinaria de Tronchador amenaza los últimos árboles del bosque. Despeja la ruta y abre la barrera para detenerla.", "objetivos": ["Apaga todos los incendios y elimina las máquinas de la ruta. Usa E en la consola.", "Fase 1: destruye los módulos de corte con agua.", "Fase 2: destruye los lanzadores, elimina los refuerzos, apaga los focos y recicla seis metales del jefe.", "Fase 3: siembra y riega cuatro parcelas para exponer el núcleo. Destrúyelo con agua."], "consejo": "Q cambia entre limpieza y siembra; clic dispara; E interactúa. Recarga en las estaciones."}

func _aplicar_fase() -> void:
	for obj in objetivos_bosque:
		var f: int = int(obj.get("fase"))
		# La ruta y los incendios propagados siguen activos tras abrir la puerta.
		obj.call("establecer_fase", f <= 1 or f <= fase)
	if is_instance_valid(jefe):
		jefe.call("actualizar")

func _ruta_lista() -> bool:
	for obj in objetivos_bosque:
		if int(obj.get("fase")) > 1:
			continue
		var tipo: String = String(obj.get("tipo"))
		if tipo == "arbol_incendio" and int(obj.get("estado")) == 0:
			return false
		if tipo in ["fuego", "cortadora", "incendiaria", "nucleo_generador"] and not bool(obj.call("completo")):
			return false
	return true

func consola_disponible(_modo: String) -> bool:
	return not abriendo and not _abiertas["central"] and _ruta_lista()

func estado_terminal(_modo: String) -> String:
	if _abiertas["central"]:
		return "BARRERA ABIERTA"
	return "E · ABRIR BARRERA" if _ruta_lista() else "BLOQUEADA · LIMPIA LA RUTA"

func texto_terminal(_modo: String) -> String:
	return "Abrir barrera" if _ruta_lista() else "Primero apaga los incendios y elimina a los enemigos"

func usar_consola(_modo: String) -> void:
	if _abiertas["central"] or abriendo:
		return
	if not _ruta_lista():
		hud.mostrar_mensaje("Primero apaga todos los incendios y elimina a los enemigos de la ruta.", 3.0)
		return
	abriendo = true
	Sonidos.reproducir("impacto", -7.0, 0.85)
	var caja: AABB = puerta.global_transform * VISUAL.limites(puerta)
	var t := create_tween()
	t.tween_property(puerta, "position:y", puerta_y - maxf(4.0, caja.size.y + 1.0), 0.85).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await t.finished
	_abrir_guardado()
	fase = 1
	_aplicar_fase()
	abriendo = false
	_actualizar_todo()
	_actualizar_barra()
	guardar_checkpoint()
	hud.mostrar_mensaje("¡Barrera abierta! Entra en la arena del Tronchador.", 3.0)

func _abrir_guardado() -> void:
	_abiertas["central"] = true
	puerta.hide()
	bloqueo_puerta.collision_layer = 0
	bloqueo_puerta.collision_mask = 0
	for n in puerta.find_children("*", "CollisionObject3D", true, false):
		(n as CollisionObject3D).collision_layer = 0
		(n as CollisionObject3D).collision_mask = 0
	terminal.call("actualizar")

func parcelas_listas() -> bool:
	var cantidad := 0
	for obj in objetivos_bosque:
		if int(obj.get("fase")) == 3 and String(obj.get("tipo")) == "plantar":
			cantidad += 1
			if not bool(obj.call("completo")):
				return false
	return cantidad == 4

func _fase_fuego_lista() -> bool:
	if int(jefe.modulos[2]) + int(jefe.modulos[3]) < 6 or metal_jefe.size() < 6:
		return false
	for obj in objetivos_bosque:
		if int(obj.get("fase")) == 2 or String(obj.get("tipo")) == "fuego":
			if not bool(obj.call("completo")):
				return false
	return true

func _actualizar_fase() -> void:
	actualizacion_pendiente = false
	actualizar_combate()

func actualizar_combate() -> void:
	if terminado or not is_instance_valid(jefe):
		return
	if fase == 1 and int(jefe.modulos[0]) + int(jefe.modulos[1]) >= 8:
		fase = 2
		_aplicar_fase()
		guardar_checkpoint()
		hud.mostrar_mensaje("Fase 2: apaga incendios, elimina refuerzos y recicla seis metales del jefe.", 4.0)
	elif fase == 2 and _fase_fuego_lista():
		fase = 3
		_aplicar_fase()
		guardar_checkpoint()
		hud.mostrar_mensaje("Fase 3: restaura las cuatro parcelas para exponer el núcleo.", 4.0)
	jefe.call("actualizar")
	_actualizar_todo()
	_actualizar_barra()
	terminal.call("actualizar")

func modulo_destruido(indice: int) -> void:
	_generar_metal_jefe(indice)
	dar_xp("tronchador/modulo/%d" % indice, 25)

func _generar_metal_jefe(indice: int) -> void:
	for i in range(METAL_MODULOS[indice]):
		var id := "%s/jefe/%d/%d" % [id_nivel(), indice, i]
		if id in recogidos or salvamento.has(id):
			continue
		var r := RESIDUO.instantiate() as Node3D
		r.set("id_residuo", id)
		r.set("tipo", "lata" if i == 1 else "tapa_metal")
		# Depositar fuera de la plataforma y de la caja del jefe.
		var p := Vector3(-8.5 + float(indice % 2) * 10.0 + float(i) * 1.25, 1.0, -35.0 - floorf(float(indice) / 2.0) * 2.0)
		r.position = juego.to_local(p)
		juego.add_child(r)
		salvamento[id] = r
		_ajustar_objeto_suelo(r)

func _al_clasificar_nivel(item: Dictionary) -> void:
	var id := String(item.get("id", ""))
	if id.begins_with(id_nivel() + "/jefe/") and not id in metal_jefe:
		metal_jefe.append(id)
	actualizar_combate()

func _obligatorios_cumplidos() -> bool:
	if _en_cinematica or _cierre_jefe or not _abiertas["central"] or not is_instance_valid(jefe) or not bool(jefe.call("completo")):
		return false
	return super._obligatorios_cumplidos()

func _secundarios_cumplidos() -> bool:
	return super._secundarios_cumplidos()

func _residuos_extra_totales() -> int:
	return super._residuos_extra_totales() + 11

func _tareas_extra() -> Array:
	var tareas: Array = super._tareas_extra()
	var hechas: int = 1 if _abiertas["central"] else 0
	if is_instance_valid(jefe):
		for i in range(5):
			if int(jefe.modulos[i]) >= int(JEFE.MAXIMOS[i]):
				hechas += 1
	return [int(tareas[0]) + hechas, int(tareas[1]) + 6]

func _texto_progreso() -> String:
	return "Restauración %d %% · Metal %d/%d · EcoDatos %d/%d" % [_porcentaje_restauracion(), clasificados, _residuos_extra_totales(), _ecodatos_encontrados(), ecodatos.size()]

func _lista_objetivos() -> Array:
	var lista: Array = super._lista_objetivos()
	lista.push_front(["Abrir la barrera", _abiertas["central"]])
	if is_instance_valid(jefe):
		lista.append(["Módulos de corte (%d/8)" % (jefe.modulos[0] + jefe.modulos[1]), jefe.modulos[0] + jefe.modulos[1] >= 8])
		lista.append(["Lanzadores de fuego (%d/6)" % (jefe.modulos[2] + jefe.modulos[3]), jefe.modulos[2] + jefe.modulos[3] >= 6])
		lista.append(["Reciclar metal del jefe (%d/6)" % mini(6, metal_jefe.size()), metal_jefe.size() >= 6])
		lista.append(["Restaurar cuatro parcelas", parcelas_listas()])
		lista.append(["Núcleo (%d/8)" % jefe.modulos[4], jefe.call("completo")])
	return lista

func _guia_recarga(objetivo: Node3D) -> Node3D:
	if not _abiertas["central"] and objetivo != null:
		var modo := REGLAS.herramienta(String(objetivo.get("tipo")), int(objetivo.get("estado")))
		if modo == REGLAS.AGUA and float(jugador.get("carga")) < float(jugador.get("costo_disparo")):
			var libres: Array = balizas.filter(func(b): return not bool(b.get("activa")))
			if Progreso.monedas("nitrogeno") < 3:
				if not libres.is_empty():
					return mas_cercano(libres)
				if not jugador.get("inventario").is_empty():
					return estacion_cercana()
				var residuos: Array = residuos_en_suelo()
				if not residuos.is_empty():
					return mas_cercano(residuos)
				var monedas: Array = _monedas_nivel().filter(func(m): return not bool(m.get("tomado")))
				if not monedas.is_empty():
					return mas_cercano(monedas)
			return get_node("Funcionales/Dispensador") as Node3D
		if modo == REGLAS.SEMBRADOR and int(jugador.get("semillas")) == 0:
			return get_node("Funcionales/Semillero") as Node3D
	return super._guia_recarga(objetivo)

func _guia_bosque() -> Node3D:
	var pendientes: Array = []
	if not _abiertas["central"]:
		if _ruta_lista():
			return terminal
		for obj in objetivos_bosque:
			if int(obj.get("fase")) > 1:
				continue
			var tipo: String = String(obj.get("tipo"))
			if (tipo == "arbol_incendio" and int(obj.get("estado")) == 0) or (tipo in ["fuego", "cortadora", "incendiaria", "nucleo_generador"] and not bool(obj.call("completo"))):
				pendientes.append(obj)
		return _guia_recarga(mas_cercano(pendientes))
	if fase == 1:
		return _guia_recarga(jefe)
	if fase == 2:
		if jefe.modulos[2] + jefe.modulos[3] < 6:
			return _guia_recarga(jefe)
		for obj in objetivos_bosque:
			if (int(obj.get("fase")) == 2 or String(obj.get("tipo")) == "fuego") and not bool(obj.call("completo")):
				pendientes.append(obj)
		if not pendientes.is_empty():
			return _guia_recarga(mas_cercano(pendientes))
		if metal_jefe.size() < 6:
			if not jugador.get("inventario").is_empty():
				return estacion_cercana()
			var metal: Array = residuos_en_suelo().filter(func(r): return String(r.get("id_residuo")).begins_with(id_nivel() + "/jefe/"))
			return mas_cercano(metal)
	if fase == 3 and not parcelas_listas():
		for obj in objetivos_bosque:
			if int(obj.get("fase")) == 3 and not bool(obj.call("completo")):
				pendientes.append(obj)
		return _guia_recarga(mas_cercano(pendientes))
	if not bool(jefe.call("completo")):
		return _guia_recarga(jefe)
	return super._guia_bosque()

func _refrescar_indicacion() -> void:
	if terminado or not is_instance_valid(jefe):
		return
	var n: Node3D = _guia_restauracion() if _obligatorios_cumplidos() else _guia_bosque()
	if n == terminal:
		hud.set_paso(1, 3, "Abre la barrera", "Pulsa E en la consola para acceder a la arena.")
	elif n == jefe:
		var titulo: String = ["Tronchador", "Destruye las sierras", "Destruye los lanzadores", "Destruye el núcleo"][fase]
		hud.set_paso(maxi(1, fase), 3, titulo, "Limpieza y riego · Apunta a los botones rojos y esquiva.")
	else:
		super._refrescar_indicacion()

func _actualizar_barra() -> void:
	if not is_instance_valid(jefe) or not presentado or fase == 0 or terminado or bool(jefe.call("completo")):
		hud.ocultar_barra_jefe()
		return
	hud.mostrar_barra_jefe("Tronchador", float(22 - int(jefe.call("impactos"))), 22.0, "Fase %d/3" % fase)

func _estado_extra() -> Dictionary:
	var estado: Dictionary = super._estado_extra()
	estado["barrera_abierta"] = _abiertas["central"]
	estado["tronchador_presentado"] = presentado
	estado["modulos_tronchador"] = jefe.modulos.duplicate() if is_instance_valid(jefe) else []
	estado["metal_jefe"] = metal_jefe.duplicate()
	return estado

func _restaurar_extra(estado: Dictionary) -> void:
	metal_jefe = estado.get("metal_jefe", []).duplicate()
	presentado = bool(estado.get("tronchador_presentado", false)) or int(estado.get("fase_bosque", 0)) > 1
	if bool(estado.get("barrera_abierta", false)):
		_abrir_guardado()
	super._restaurar_extra(estado)
	jefe.call("restaurar_modulos", estado.get("modulos_tronchador", []))
	if jefe.impactos() > 0:
		presentado = true
	for i in range(5):
		if jefe.modulos[i] >= JEFE.MAXIMOS[i]:
			_generar_metal_jefe(i)
	_aplicar_fase()
	terminal.call("actualizar")

func _process(delta: float) -> void:
	if _en_cinematica:
		return
	super._process(delta)
	if terminado or presentado or not _empezo or not _abiertas["central"]:
		return
	if jugador.global_position.z < -22.0 and _dentro_arena(jugador.global_position) and not bool(jugador.get("muerto")) and not bool(jugador.get("bloqueado")):
		_presentar_jefe()


func _limpiar_encuadre() -> void:
	for nodo in _ocultos.keys():
		if is_instance_valid(nodo):
			_transparencia(nodo, 0.0)
	_ocultos.clear()
	for proyectil in get_tree().get_nodes_in_group("proyectil_enemigo"):
		if is_instance_valid(proyectil):
			proyectil.queue_free()


func _bloquear_cinematica() -> void:
	hud.cerrar_clasificacion()
	jugador.set("bloqueado", true)
	jugador.set("accion_disparo", false)
	jugador.set("proyectil_de_esta_animacion", true)
	(jugador.get("objetivos_en_cola") as Array).clear()
	(jugador.get("clics_pendientes") as Array).clear()
	jugador.set("empuje", Vector3.ZERO)
	jugador.velocity = Vector3.ZERO
	hud.set("menu_final_abierto", true)
	flecha.hide()
	marcador.hide()
	faro.hide()
	hud.set_indicador_borde(false)
	_limpiar_encuadre()
	jefe.call("actualizar")


func _enfocar_jefe(fov_final: float, duracion: float) -> void:
	camara_jefe.global_transform = camara.global_transform
	camara_jefe.fov = camara.fov
	camara_jefe.h_offset = camara.h_offset
	camara_jefe.v_offset = camara.v_offset
	camara_jefe.current = true
	var entrada := create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	entrada.tween_property(camara_jefe, "global_transform", _encuadre_jefe, duracion)
	entrada.tween_property(camara_jefe, "fov", fov_final, duracion)
	entrada.tween_property(camara_jefe, "h_offset", 0.0, duracion)
	entrada.tween_property(camara_jefe, "v_offset", 0.0, duracion)
	await entrada.finished


func _devolver_camara() -> void:
	var regreso := create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	regreso.tween_property(camara_jefe, "global_transform", camara.global_transform, 1.0)
	regreso.tween_property(camara_jefe, "fov", camara.fov, 1.0)
	regreso.tween_property(camara_jefe, "h_offset", camara.h_offset, 1.0)
	regreso.tween_property(camara_jefe, "v_offset", camara.v_offset, 1.0)
	await regreso.finished
	camara.current = true
	hud.get_node("Raiz").show()
	hud.set("menu_final_abierto", false)
	jugador.set("bloqueado", false)
	_en_cinematica = false


func _presentar_jefe() -> void:
	if _en_cinematica or presentado:
		return
	if has_node("MusicaNivel"):
		$MusicaNivel.call("activar_combate")
	_en_cinematica = true
	_bloquear_cinematica()
	hud.mostrar_barra_jefe("TRONCHADOR", 22.0 - float(jefe.impactos()), 22.0, "¡El Tronchador despierta!")
	await _enfocar_jefe(50.0, 1.5)
	await jefe.animar_presentacion(camara_jefe)
	await get_tree().create_timer(0.35, false).timeout
	await _devolver_camara()
	presentado = true
	jefe.reloj = 3.0
	jefe.call("actualizar")
	_actualizar_todo()
	_actualizar_barra()
	guardar_checkpoint()
	hud.mostrar_mensaje("Fase 1: dispara a los botones rojos de las sierras.", 3.0)


func _al_derrotar_tronchador() -> void:
	if _cierre_jefe:
		return
	_cierre_jefe = true
	_en_cinematica = true
	jugador.set("bloqueado", true)
	_cinematica_derrota.call_deferred()


func _cinematica_derrota() -> void:
	_bloquear_cinematica()
	hud.get_node("Raiz").hide()
	await _enfocar_jefe(50.0, 1.15)
	await jefe.animar_derrota(camara_jefe)
	var revelar := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	revelar.tween_property(camara_jefe, "global_transform", _encuadre_jefe.looking_at(jefe.global_position + Vector3.UP * 0.7, Vector3.UP), 0.85)
	await revelar.finished
	await get_tree().create_timer(1.0, false).timeout
	await _devolver_camara()
	_cierre_jefe = false
	_actualizar_todo()
	_actualizar_barra()
	hud.mostrar_mensaje("¡Tronchador derrotado! Recicla el metal restante y completa la restauración.", 4.0)
	# El cierre del nivel sigue dependiendo de la salida, como antes: permite
	# recuperar el metal final y EcoDatos pendientes tras la cinemática.


func _florecer() -> void:
	super._florecer()
	# La salida y las parcelas restauradas materializan la victoria.
	if is_instance_valid(jefe):
		jefe.call("actualizar")
