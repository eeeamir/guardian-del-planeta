extends NivelMundo3
## Mundo 3, Nivel 2: "Filtros bajo ataque" (GDD 6.3 y 9.5).
## Aparecen los robots SABOTEADORES: bajan a dañar dispensadores, racks y
## purificadores. Se apagan con AGUA (Limpieza) mientras sabotean; el robot
## EMISOR, en cambio, se apaga con el PURIFICADOR. El objetivo no es solo
## vencerlos: hay que recuperar el acceso a los filtros, reparar los
## purificadores de calle con cartuchos y apagar los emisores que cubren
## el sector industrial de niebla.

const FILTRO_INICIAL: float = 50.0

var saboteador_tutorial: Node3D
var dispensador_tutorial: Node3D
var purificador_tutorial: Node3D
var racks: Array[Node3D] = []
var nieblas: Array[Node3D] = []
var niebla_tutorial: Node3D


func _ready() -> void:
	super._ready()
	if baliza_actual != null:
		return
	herramientas.filtro = FILTRO_INICIAL
	herramientas.filtro_cambiado.emit(herramientas.filtro, D.FILTRO_MAXIMO)


func id_nivel() -> String:
	return "3-2"

func titulo_nivel() -> String:
	return "Filtros bajo ataque"

func subtitulo_nivel() -> String:
	return "Mundo 3 - Nivel 2"

func frase_final() -> String:
	return "Los filtros y purificadores ayudan, pero lo más importante es que salga menos humo."

func siguiente_nivel() -> String:
	return D.ESCENAS["3-3"]


func datos_mision() -> Dictionary:
	return {
		"titulo": "Filtros bajo ataque",
		"subtitulo": "Mundo 3 - Nivel 2",
		"historia": "Unos robots voladores están dañando los dispensadores de filtros y los purificadores del barrio industrial. Sin ellos el humo se queda en las calles y no se ve nada.",
		"objetivos": [
			"Detén a los %d SABOTEADORES con AGUA cuando bajen a una máquina." % _saboteadores().size(),
			"Repara los %d purificadores de calle con cartuchos del rack." % purificadores.size(),
			"Apaga los %d emisores que llenan de niebla el sector." % emisores.size(),
			"Desactiva al robot emisor con el PURIFICADOR.",
		],
		"consejo": "Saboteador (vuela): AGUA. Robot emisor (rueda y echa humo): PURIFICADOR. Si te quitan un dispensador, la ESTACIÓN DE FILTRADO sigue siendo gratis.",
	}


func _reunir_objetos() -> void:
	super._reunir_objetos()
	for m in get_tree().get_nodes_in_group("maquina_aire"):
		if is_ancestor_of(m) and m is RackCartuchos:
			racks.append(m)
	for n in get_tree().get_nodes_in_group("niebla"):
		if is_ancestor_of(n):
			nieblas.append(n)
			n.connect("despejada", _al_despejar_niebla)
			if String(n.get("id_zona")) == "N1":
				niebla_tutorial = n
	for m in enemigos:
		if String(m.call("id_enemigo")) == "RS1":
			saboteador_tutorial = m
	for e in estaciones_filtro:
		if String(e.get("id_maquina")) == "DF1":
			dispensador_tutorial = e
		e.connect("usada", _al_usar_estacion)
	for p in purificadores:
		if String(p.get("id_maquina")) == "PC1":
			purificador_tutorial = p
	for r in racks:
		r.connect("usada", func(_r): hizo["cartucho"] = true)
	# Señal sobre cada emisor: se ve aunque esté dentro de la niebla.
	for e in emisores:
		var s: Label3D = U.letrero(e, "▼ EMISOR", float(e.get("tamano")) + 2.4, Color(1.0, 0.55, 0.35), 52)
		s.no_depth_test = true
		s.name = "SimboloEmisor"


func _saboteadores() -> Array:
	return enemigos.filter(func(m): return m is RobotSaboteador)


func _al_usar_estacion(m: Node3D) -> void:
	hizo["filtro"] = true
	if m is DispensadorFiltros:
		hizo["dispensador"] = true


func _al_apagar_emisor_nivel(e: Node3D) -> void:
	var s: Node = e.get_node_or_null("SimboloEmisor")
	if s != null:
		s.queue_free()
	for n in nieblas:
		n.call("revisar", emisores, true)


func _al_despejar_niebla(_n: Node3D) -> void:
	hud.mostrar_mensaje("¡La niebla se despeja! Ya se ve la calle.", 3.0)
	_actualizar_todo()


func _process(delta: float) -> void:
	super._process(delta)
	if hud_m3 == null or jugador == null:
		return
	var dentro: bool = false
	for n in nieblas:
		if not n.call("esta_limpia") and n.call("contiene", jugador.global_position):
			dentro = true
			break
	hud_m3.set_niebla(dentro)


# ================================================================== Tutorial

func _definir_pasos() -> Array:
	return [
		{"id": "saboteador", "objetivo": "Detén al saboteador",
			"cartel": "¡Un SABOTEADOR va por el dispensador! Mójalo con AGUA cuando baje", "teclas": "LIMPIEZA (Q) + CLIC cuando esté abajo",
			"indicacion": "Anillo rojo: va a bajar ahí\nAbajo se le puede mojar (2 veces)",
			"cumplido": func(): return saboteador_tutorial == null or bool(saboteador_tutorial.call("esta_neutralizado")),
			"guia": func(): return saboteador_tutorial if saboteador_tutorial != null and bool(saboteador_tutorial.call("al_alcance")) else dispensador_tutorial},
		{"id": "dispensador", "objetivo": "Recupera el acceso a los filtros",
			"cartel": "El dispensador funciona otra vez: canjea OXÍGENO por un filtro", "teclas": "E junto al dispensador",
			"indicacion": "2 cubos de oxígeno = filtro al 100 %\nSin oxígeno: estación de filtrado gratis",
			"cumplido": func(): return hizo.has("dispensador") or herramientas.filtro >= D.FILTRO_MAXIMO - 0.5,
			"guia": _guia_filtro},
		{"id": "cartucho", "objetivo": "Toma un cartucho del rack",
			"cartel": "Los purificadores de la calle están apagados: toma un CARTUCHO", "teclas": "E junto al rack de cartuchos",
			"indicacion": "Llevas un cartucho a la vez",
			"cumplido": func(): return hizo.has("cartucho") or purificadores_reparados() > 0,
			"guia": func(): return _rack_disponible()},
		{"id": "purificador", "objetivo": "Repara el purificador de la calle",
			"cartel": "Instala el cartucho en el PURIFICADOR apagado", "teclas": "E junto al purificador",
			"indicacion": "Encendido, absorbe el smog cercano solo",
			"cumplido": func(): return purificador_tutorial == null or bool(purificador_tutorial.call("esta_reparado")),
			"guia": func(): return purificador_tutorial if herramientas.cartucho else _rack_disponible()},
		{"id": "baliza", "objetivo": "Activa la baliza",
			"cartel": "Activa la BALIZA antes de entrar a la niebla", "teclas": "E junto a la baliza",
			"indicacion": "E: guardar progreso\nSi pierdes la vida, vuelves aquí",
			"cumplido": func(): return balizas.filter(func(b): return bool(b.get("activa"))).size() > 0,
			"guia": func(): return balizas[0] if not balizas.is_empty() else null},
		{"id": "niebla", "objetivo": "Despeja la niebla del sector",
			"cartel": "No se ve nada: sigue los símbolos ▼ y apaga los EMISORES", "teclas": "E en la terminal de cada emisor",
			"indicacion": "La niebla no hace daño\nEl humo de las nubes sí gasta filtro",
			"cumplido": func(): return niebla_tutorial == null or bool(niebla_tutorial.call("esta_limpia")),
			"guia": func(): return _terminal_en_niebla(niebla_tutorial)},
		{"id": "fabrica", "objetivo": "Recupera el barrio industrial",
			"cartel": "Repara los purificadores, detén a los robots y apaga los emisores", "teclas": "Sigue la flecha: te lleva a la tarea más cercana",
			"indicacion": "Pausa > Objetivos: lo que falta",
			"cumplido": _obligatorios_cumplidos,
			"guia": _guia_tareas},
		{"id": "salida", "objetivo": "Llega a la salida",
			"cartel": "¡Barrio despejado! Llega a la salida", "teclas": "Sigue la flecha",
			"indicacion": "La salida está al final de la calle",
			"cumplido": func(): return terminado,
			"guia": func(): return salida},
	]


func _guia_filtro() -> Node3D:
	if Progreso.monedas("oxigeno") >= D.OXIGENO_POR_FILTRO and dispensador_tutorial != null and not bool(dispensador_tutorial.get("saboteada")):
		return dispensador_tutorial
	var cubos: Array = get_tree().get_nodes_in_group("moneda").filter(func(m): return is_ancestor_of(m) and not bool(m.get("tomado")) and String(m.get("tipo_moneda")) == "oxigeno")
	var c: Node3D = mas_cercano(cubos)
	return c if c != null else estacion_filtro_cercana()


func _rack_disponible() -> Node3D:
	var libres: Array = racks.filter(func(r): return not bool(r.get("saboteada")))
	return mas_cercano(libres if not libres.is_empty() else racks)


func _terminal_en_niebla(n: Node3D) -> Node3D:
	if n == null:
		return null
	var pend: Array = []
	for e in emisores:
		if String(e.get("id_emisor")) in n.get("emisores_ids") and not e.call("esta_apagado"):
			pend.append(e.call("terminal"))
	return mas_cercano(pend)


## Tarea más cercana: robots y emisores como en 3-1, más los purificadores
## apagados (con cartucho) o el rack (sin cartucho). Los saboteadores solo
## cuentan cuando bajan: mientras vuelan alto no se les puede alcanzar.
func _guia_tareas() -> Node3D:
	var extra: Array = []
	var pend_pc: Array = purificadores.filter(func(p): return not p.call("esta_reparado"))
	if not pend_pc.is_empty():
		if herramientas.cartucho:
			extra.append(mas_cercano(pend_pc))
		else:
			extra.append(_rack_disponible())
	return objetivo_tareas(extra)


func objetivo_tareas(extra: Array = []) -> Node3D:
	var t: Node3D = super.objetivo_tareas(extra)
	if t is RobotSaboteador and not bool(t.call("al_alcance")):
		# Mientras vuela, guiar a otra tarea si la hay.
		var otras: Array = extra.duplicate()
		for f in focos_obligatorios():
			if not f.call("esta_limpio"):
				otras.append(f)
		for e in emisores:
			if not e.call("esta_apagado"):
				otras.append(e.call("terminal"))
		for m in enemigos:
			if not m.call("esta_neutralizado") and m.is_visible_in_tree() and (not m is RobotSaboteador or bool(m.call("al_alcance"))):
				otras.append(m)
		var o: Node3D = mas_cercano(otras)
		if o != null:
			return o
	return t


# ================================================================== Objetivos

func _obligatorios_cumplidos() -> bool:
	return focos_limpios(focos_obligatorios()) >= focos_obligatorios().size() \
		and emisores_apagados() >= emisores.size() \
		and enemigos_neutralizados() >= enemigos.size() \
		and purificadores_reparados() >= purificadores.size()


func _robots_emisores() -> Array:
	return enemigos.filter(func(m): return not m is RobotSaboteador)


func _texto_progreso() -> String:
	var sab: Array = _saboteadores()
	return "Saboteadores %d/%d - Purificadores %d/%d - Emisores %d/%d - Smog %d/%d" % [
		sab.filter(func(m): return m.call("esta_neutralizado")).size(), sab.size(),
		purificadores_reparados(), purificadores.size(),
		emisores_apagados(), emisores.size(),
		focos_limpios(focos_obligatorios()), focos_obligatorios().size()]


func _lista_objetivos() -> Array:
	var sab: Array = _saboteadores()
	var rob: Array = _robots_emisores()
	var ns: int = sab.filter(func(m): return m.call("esta_neutralizado")).size()
	var nr: int = rob.filter(func(m): return m.call("esta_neutralizado")).size()
	return [
		["Detener a los saboteadores (%d/%d)" % [ns, sab.size()], ns >= sab.size()],
		["Reparar los purificadores (%d/%d)" % [purificadores_reparados(), purificadores.size()], purificadores_reparados() >= purificadores.size()],
		["Apagar los emisores (%d/%d)" % [emisores_apagados(), emisores.size()], emisores_apagados() >= emisores.size()],
		["Desactivar el robot emisor (%d/%d)" % [nr, rob.size()], nr >= rob.size()],
		["Absorber el smog (%d/%d)" % [focos_limpios(focos_obligatorios()), focos_obligatorios().size()], focos_limpios(focos_obligatorios()) >= focos_obligatorios().size()],
		["Opcional: EcoDatos (%d/%d)" % [_ecodatos_encontrados(), ecodatos.size()], _ecodatos_encontrados() >= ecodatos.size()],
	]


# ================================================================== Baliza

func _restaurar_extra_nivel(_e: Dictionary) -> void:
	for n in nieblas:
		n.call("revisar", emisores, false)
	for e in emisores:
		if e.call("esta_apagado"):
			var s: Node = e.get_node_or_null("SimboloEmisor")
			if s != null:
				s.queue_free()
	_actualizar_color_mundo()


## Al reaparecer, ninguna máquina queda averiada para siempre.
func _al_reaparecer_m3() -> void:
	for m in get_tree().get_nodes_in_group("maquina_aire"):
		if is_ancestor_of(m) and bool(m.get("saboteada")) and not bool(m.get("reservada")):
			m.call("sabotear", false)


func densidad_smog_inicial() -> float:
	return 0.026


func _puntos_florecer() -> Array:
	return [Vector3(-5, 0, -15), Vector3(5, 0, -35), Vector3(-5, 0, -60), Vector3(5, 0, -80), Vector3(-5, 0, -100)]
