extends NivelMundo3
## Mundo 3, Nivel 1: "Ciudad entre humo" (GDD 9.5).
## Enseña a absorber smog con el purificador, a cuidar el filtro de la
## máscara (oxígeno, dispensador y estación gratuita) y a detener las
## fuentes: chimeneas/emisores (E en su terminal) y robots emisores.

const FILTRO_INICIAL: float = 45.0

var nube_tutorial: Node3D
var emisor_tutorial: Node3D
var robot_tutorial: Node3D


func _ready() -> void:
	super._ready()
	if baliza_actual != null:
		return
	herramientas.filtro = FILTRO_INICIAL
	herramientas.filtro_cambiado.emit(herramientas.filtro, D.FILTRO_MAXIMO)


func id_nivel() -> String:
	return "3-1"

func titulo_nivel() -> String:
	return "Ciudad entre humo"

func subtitulo_nivel() -> String:
	return "Mundo 3 - Nivel 1"

func frase_final() -> String:
	return "Menos humo de fábricas y carros significa un aire más limpio para todos."

func siguiente_nivel() -> String:
	return D.ESCENAS["3-2"]


func datos_mision() -> Dictionary:
	return {
		"titulo": "Ciudad entre humo",
		"subtitulo": "Mundo 3 - Nivel 1",
		"historia": "Una nube gris cubre la ciudad. Chimeneas y robots emisores sueltan smog sin parar y cuesta respirar. El Guardián estrena el PURIFICADOR y una máscara con filtro.",
		"objetivos": [
			"Cambia al PURIFICADOR con Q y absorbe las nubes de smog.",
			"Apaga los %d emisores con E en su terminal." % emisores.size(),
			"Desactiva a los %d robots emisores con el purificador." % enemigos.size(),
			"Cuida tu FILTRO: recárgalo con oxígeno o en la estación gratis.",
		],
		"consejo": "Dentro del humo el filtro baja. Si se acaba, caminas lento y toses: sal del humo o busca una ESTACIÓN DE FILTRADO.",
	}


func _reunir_objetos() -> void:
	super._reunir_objetos()
	for f in focos:
		if String(f.get("id_foco")) == "A1":
			nube_tutorial = f
	for e in emisores:
		if String(e.get("id_emisor")) == "E1":
			emisor_tutorial = e
	for m in enemigos:
		if String(m.call("id_enemigo")) == "RE1":
			robot_tutorial = m
	herramientas.modo_cambiado.connect(_al_cambiar_modo)
	for m in estaciones_filtro:
		m.connect("usada", _al_usar_estacion)


func _al_cambiar_modo(modo: String) -> void:
	if modo == D.PURIFICADOR:
		hizo["purificador"] = true


func _al_usar_estacion(m: Node3D) -> void:
	hizo["filtro"] = true
	if m is DispensadorFiltros:
		hizo["dispensador"] = true


func _definir_pasos() -> Array:
	return [
		{"id": "purificador", "objetivo": "Cambia al PURIFICADOR",
			"cartel": "Pulsa Q para cambiar al PURIFICADOR", "teclas": "Q: cambiar herramienta",
			"indicacion": "Q: cambiar herramienta\nTambién puedes hacer clic en su botón",
			"cumplido": func(): return hizo.has("purificador"),
			"guia": func(): return nube_tutorial},
		{"id": "nube", "objetivo": "Absorbe la nube de smog",
			"cartel": "Absorbe la nube de smog con el purificador", "teclas": "CLIC sobre la nube (2 veces)",
			"indicacion": "Clic: absorber el smog\nEl purificador gasta filtro",
			"cumplido": func(): return nube_tutorial == null or bool(nube_tutorial.call("esta_limpio")),
			"guia": func(): return nube_tutorial},
		{"id": "filtro", "objetivo": "Canjea oxígeno por un filtro nuevo",
			"cartel": "Recoge 2 cubos de OXÍGENO y canjéalos en el DISPENSADOR", "teclas": "E junto al dispensador",
			"indicacion": "Los cubos celestes son oxígeno\nE en el dispensador: filtro al 100 %",
			"cumplido": func(): return hizo.has("filtro"),
			"guia": _guia_filtro},
		{"id": "plaza", "objetivo": "Limpia el aire de la plaza",
			"cartel": "Absorbe el smog de la plaza", "teclas": "Si el filtro baja: ESTACIÓN DE FILTRADO (gratis)",
			"indicacion": "Nube densa: 4 absorciones\nEstación de filtrado: recarga gratis",
			"cumplido": func(): return _nubes_limpias(["B1", "B2"]),
			"guia": func(): return _nube_pendiente(["B1", "B2"])},
		{"id": "emisor", "objetivo": "Apaga la chimenea emisora",
			"cartel": "La chimenea crea más smog: apágala en su TERMINAL", "teclas": "E junto a la terminal",
			"indicacion": "E en la terminal: apagar\nLas nubes que ya salieron se purifican",
			"cumplido": func(): return emisor_tutorial == null or bool(emisor_tutorial.call("esta_apagado")),
			"guia": func(): return emisor_tutorial.call("terminal") if emisor_tutorial != null else null},
		{"id": "robot", "objetivo": "Desactiva al robot emisor",
			"cartel": "¡Un robot emisor! Absorbe su humo con el PURIFICADOR", "teclas": "CLIC con el purificador (3 veces)",
			"indicacion": "Esquiva su bocanada (anillo rojo)\nEl agua no lo apaga",
			"cumplido": func(): return robot_tutorial == null or bool(robot_tutorial.call("esta_neutralizado")),
			"guia": func(): return robot_tutorial},
		{"id": "baliza", "objetivo": "Activa la baliza",
			"cartel": "Activa la BALIZA para guardar tu progreso", "teclas": "E junto a la baliza",
			"indicacion": "E: guardar progreso\nSi pierdes la vida, vuelves aquí",
			"cumplido": func(): return balizas.filter(func(b): return bool(b.get("activa"))).size() > 0,
			"guia": func(): return balizas[0] if not balizas.is_empty() else null},
		{"id": "ciudad", "objetivo": "Despeja el resto de la ciudad",
			"cartel": "Apaga los emisores, desactiva al robot y absorbe el smog", "teclas": "Sigue la flecha: te lleva a la tarea más cercana",
			"indicacion": "Pausa > Objetivos: lo que falta",
			"cumplido": _obligatorios_cumplidos,
			"guia": func(): return objetivo_tareas()},
		{"id": "salida", "objetivo": "Llega a la salida",
			"cartel": "¡Calle despejada! Llega a la salida", "teclas": "Sigue la flecha",
			"indicacion": "La salida está al final de la calle",
			"cumplido": func(): return terminado,
			"guia": func(): return salida},
	]


func _guia_filtro() -> Node3D:
	if Progreso.monedas("oxigeno") >= D.OXIGENO_POR_FILTRO:
		return mas_cercano(estaciones_filtro.filter(func(e): return e is DispensadorFiltros))
	var cubos: Array = get_tree().get_nodes_in_group("moneda").filter(func(m): return is_ancestor_of(m) and not bool(m.get("tomado")) and String(m.get("tipo_moneda")) == "oxigeno")
	var c: Node3D = mas_cercano(cubos)
	return c if c != null else estacion_filtro_cercana()


func _nubes_limpias(ids: Array) -> bool:
	for f in focos:
		if String(f.get("id_foco")) in ids and not f.call("esta_limpio"):
			return false
	return true


func _nube_pendiente(ids: Array) -> Node3D:
	if herramientas.filtro <= D.FILTRO_BAJO:
		var e: Node3D = estacion_filtro_cercana()
		if e != null:
			return e
	return mas_cercano(focos.filter(func(f): return String(f.get("id_foco")) in ids and not f.call("esta_limpio")))


func _obligatorios_cumplidos() -> bool:
	return focos_limpios(focos_obligatorios()) >= focos_obligatorios().size() \
		and emisores_apagados() >= emisores.size() \
		and enemigos_neutralizados() >= enemigos.size()


func _texto_progreso() -> String:
	return "Smog %d/%d - Emisores %d/%d - Robots %d/%d" % [
		focos_limpios(focos_obligatorios()), focos_obligatorios().size(),
		emisores_apagados(), emisores.size(),
		enemigos_neutralizados(), enemigos.size()]


func _lista_objetivos() -> Array:
	return [
		["Absorber el smog (%d/%d)" % [focos_limpios(focos_obligatorios()), focos_obligatorios().size()], focos_limpios(focos_obligatorios()) >= focos_obligatorios().size()],
		["Apagar los emisores (%d/%d)" % [emisores_apagados(), emisores.size()], emisores_apagados() >= emisores.size()],
		["Desactivar los robots emisores (%d/%d)" % [enemigos_neutralizados(), enemigos.size()], enemigos_neutralizados() >= enemigos.size()],
		["Opcional: EcoDatos (%d/%d)" % [_ecodatos_encontrados(), ecodatos.size()], _ecodatos_encontrados() >= ecodatos.size()],
		["Opcional: nube del callejón", focos.filter(func(f): return bool(f.get("es_opcional")) and f.call("esta_limpio")).size() > 0],
	]


func _puntos_florecer() -> Array:
	return [Vector3(-5, 0, -20), Vector3(5, 0, -40), Vector3(-5, 0, -60), Vector3(5, 0, -80), Vector3(-5, 0, -98)]
