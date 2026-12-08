extends NivelBase
## Mundo 1, Nivel 2: "Basura desde el aire" (GDD 9.3).
## Calles con desniveles y azoteas, Ala-Sucias que atacan en picada,
## contenedores volcados y residuos reciclables. Hay una baliza en la plaza.

const CLASIFICAR_MINIMO: int = 8
const VISUAL_ESCENARIO = preload("res://Scripts/Sistemas/visual_ajustable.gd")

var ala_tutorial: Node3D
var foco_inicial: Node3D
var foco_azotea: Node3D
var _total_residuos_sueltos: int = 0


func _ready() -> void:
	# Continuidad con la cámara de la comunidad (nivel 1). El encuadre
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
	super._ready()


func id_nivel() -> String:
	return "1-2"

func titulo_nivel() -> String:
	return "Basura desde el aire"

func subtitulo_nivel() -> String:
	return "Mundo 1 - Nivel 2"

func frase_final() -> String:
	return "Cuando no tiramos basura en la calle, las aves y los vecinos comparten un barrio más sano."

func siguiente_nivel() -> String:
	return "res://Scenes/Mundo1/nivel_3_rey_basuron.tscn"


func datos_mision() -> Dictionary:
	return {
		"titulo": "Basura desde el aire",
		"subtitulo": "Mundo 1 - Nivel 2",
		"historia": "En las calles altas del barrio los contenedores están volcados y los Ala-Sucias, aves hechas de desechos, se lanzan en picada para ensuciar todo. Hay que limpiar desde el suelo y desde las azoteas, recoger los residuos y clasificarlos.",
		"objetivos": [
			"Limpia los %d contenedores volcados." % focos_obligatorios().size(),
			"Neutraliza a los %d Ala-Sucias y a los %d Mugrines. Espera la picada del Ala-Sucia (mira su sombra roja)." % [enemigos.filter(func(e): return e.is_in_group("ala_sucia")).size(), enemigos.filter(func(e): return e.is_in_group("mugrin")).size()],
			"Clasifica al menos %d residuos en las estaciones de reciclaje." % CLASIFICAR_MINIMO,
			"Activa la baliza de la plaza y llega a la salida de la calle alta.",
		],
		"consejo": "Cuando veas una sombra roja crecer en el suelo, ¡muévete! El Ala-Sucia bajará ahí y se quedará abajo un momento: ese es el momento de dispararle. Los cajones te sirven para subir a las azoteas con doble salto.",
	}


func _reunir_objetos() -> void:
	super._reunir_objetos()
	for f in focos:
		if bool(f.get("es_opcional")):
			foco_azotea = f
		elif String(f.get("id_foco")) == "D1":
			foco_inicial = f
	for m in enemigos:
		if bool(m.get("empieza_dormido")):
			ala_tutorial = m
	# Contar al inicio: recoger un residuo no debe reducir el total de restauración.
	for r in get_tree().get_nodes_in_group("residuo_suelto"):
		if is_ancestor_of(r):
			_total_residuos_sueltos += 1
			# Estos residuos ya existían antes de conectar node_added en NivelBase.
			if not r.is_connected("recogido", _al_recoger_residuo):
				r.connect("recogido", _al_recoger_residuo)


func _registrar_altos_sin_colision() -> void:
	# Los nuevos FBX están en la raíz de la escena, no en las carpetas del nivel 1.
	super._registrar_altos_sin_colision()
	for nodo in get_tree().get_nodes_in_group("nivel2_solido"):
		if nodo is Node3D and is_ancestor_of(nodo):
			_colision_del_modelo(nodo as Node3D)
	# Guardar límites una sola vez. La transparencia no modifica la física.
	for nodo in get_tree().get_nodes_in_group("nivel2_ocultable"):
		if nodo is Node3D and is_ancestor_of(nodo):
			var caja: AABB = VISUAL_ESCENARIO.limites(nodo as Node3D)
			if caja.size.length_squared() > 0.001:
				_altos_sin_colision.append([nodo, (nodo as Node3D).global_transform * caja])


## Los pies del Guardián quedan ~1,07 m por debajo de su origen: la azotea
## de la tienda está a 3,6 m y la calle alta a 2 m.
func _en_azotea() -> bool:
	return jugador.global_position.y > 4.4


func _definir_pasos() -> Array:
	return [
		{"id": "contenedor", "objetivo": "Limpia el contenedor volcado",
			"cartel": "Limpia el contenedor volcado de la calle", "teclas": "CLIC: limpiar      E: recoger",
			"indicacion": "Clic: limpiar con el EcoBláster\nE: recoger residuos",
			"pistas": ["El contenedor está en la calle, delante de ti.", "Apunta al montón y haz clic varias veces.", "Así se hace: acércate, apunta al centro y haz 5 clics."],
			"cumplido": func(): return foco_inicial == null or bool(foco_inicial.call("esta_limpio")),
			"guia": func(): return foco_inicial},
		{"id": "ala", "objetivo": "Neutraliza al Ala-Sucia de la plaza",
			"cartel": "¡Un Ala-Sucia! Espera su picada y dispárale cuando baje", "teclas": "Muévete al ver la SOMBRA ROJA      CLIC cuando esté abajo (2 chorros)",
			"indicacion": "Sombra roja = picada: muévete\nDispara cuando esté abajo",
			"pistas": ["El Ala-Sucia vuela alto: desde ahí el agua no lo alcanza.", "Antes de bajar marca el suelo con una sombra roja. Sal de ella y espera a que baje.", "Así se hace: muévete fuera de la sombra roja, y cuando el Ala-Sucia quede a ras del suelo, haz clic dos veces sobre él."],
			"cumplido": func(): return ala_tutorial == null or bool(ala_tutorial.call("esta_neutralizado")),
			"guia": func(): return ala_tutorial},
		{"id": "azotea", "objetivo": "Sube a la azotea de la tienda",
			"cartel": "Usa los cajones y el doble salto para subir a la azotea", "teclas": "ESPACIO + ESPACIO en el aire",
			"indicacion": "Espacio dos veces: doble salto\nMantén Espacio al caer: frenar",
			"pistas": ["Hay cajones apilados junto a la tienda de la izquierda.", "Sube al cajón alto y desde ahí haz doble salto hacia el techo.", "Así se hace: Espacio para subir al cajón, Espacio y otra vez Espacio en el aire hacia la azotea."],
			"cumplido": func(): return hizo.has("azotea"),
			"guia": func(): return get_node_or_null("Box4")},
		{"id": "baliza", "objetivo": "Activa la baliza de la plaza media",
			"cartel": "Activa la BALIZA: guarda tu progreso a mitad del camino", "teclas": "E junto a la baliza",
			"indicacion": "E junto a la baliza: guardar\nSi pierdes la vida, vuelves aquí",
			"pistas": ["La baliza azul está en la plaza media, más adelante.", "Acércate al mástil y pulsa E.", "Sigue la flecha hasta la bandera azul y pulsa E."],
			"cumplido": func(): return enemigos.is_empty() or balizas.filter(func(b): return bool(b.get("activa"))).size() > 0,
			"guia": func(): return balizas[0] if not balizas.is_empty() else null},
		{"id": "estacion", "objetivo": "Clasifica en la estación de la plaza",
			"cartel": "Vacía tu inventario en la ESTACIÓN DE RECICLAJE", "teclas": "E junto a la estación",
			"indicacion": "E junto a la estación: clasificar\nTambién recarga el EcoBláster",
			"pistas": ["La estación está a la derecha de la plaza media.", "Pulsa E junto a ella y elige el recipiente de cada residuo.", "Si te equivocas, el recipiente correcto se ilumina. No pierdes nada."],
			"cumplido": func(): return clasificados >= 4,
			"guia": _guia_estacion},
		{"id": "calle_alta", "objetivo": "Restaura la plaza y la calle alta",
			"cartel": "Sube por la rampa: limpia contenedores y enemigos", "teclas": "Sigue la flecha: te lleva a la tarea más cercana",
			"indicacion": "Limpia los focos y enemigos\nClasifica en las estaciones",
			"pistas": ["Sigue la flecha: marca la tarea más cercana.", "Revisa Pausa > Objetivos para ver qué falta.", "Recoge los residuos y clasifícalos en la estación más cercana."],
			"cumplido": _obligatorios_cumplidos,
			"guia": func(): return objetivo_tareas()},
		{"id": "salida", "objetivo": "¡Ve a la salida de la calle alta!",
			"cartel": "¡Calle restaurada! Ve a la bandera verde", "teclas": "Sigue la flecha",
			"indicacion": "Sigue la flecha hasta la bandera verde",
			"pistas": ["La salida está al final de la calle alta.", "Sigue la flecha amarilla.", "Párate sobre el disco verde."],
			"cumplido": func(): return terminado,
			"guia": func(): return salida},
	]


func _process(delta: float) -> void:
	super._process(delta)
	if terminado:
		return
	if _en_azotea():
		hizo["azotea"] = true


func _guia_estacion() -> Node3D:
	if (jugador.get("inventario") as Array).is_empty():
		return mas_cercano(residuos_en_suelo())
	return estacion_cercana()


func _obligatorios_cumplidos() -> bool:
	var obligatorios: Array = focos_obligatorios()
	return focos_limpios(obligatorios) >= obligatorios.size() \
		and enemigos_neutralizados() >= enemigos.size() \
		and clasificados >= CLASIFICAR_MINIMO


func _secundarios_cumplidos() -> bool:
	return _ecodatos_encontrados() >= ecodatos.size() and (foco_azotea == null or bool(foco_azotea.call("esta_limpio")))


func _texto_progreso() -> String:
	var obligatorios: Array = focos_obligatorios()
	var alas: Array = enemigos.filter(func(e): return e.is_in_group("ala_sucia"))
	var mugs: Array = enemigos.filter(func(e): return e.is_in_group("mugrin"))
	return "Focos %d/%d   Ala-Sucias %d/%d   Mugrines %d/%d   Clasificados %d/%d" % [
		focos_limpios(obligatorios), obligatorios.size(), enemigos_neutralizados(alas), alas.size(),
		enemigos_neutralizados(mugs), mugs.size(),
		mini(clasificados, CLASIFICAR_MINIMO), CLASIFICAR_MINIMO]


func _lista_objetivos() -> Array:
	var obligatorios: Array = focos_obligatorios()
	var alas: Array = enemigos.filter(func(e): return e.is_in_group("ala_sucia"))
	var mugs: Array = enemigos.filter(func(e): return e.is_in_group("mugrin"))
	return [
		["Limpiar los contenedores volcados (%d/%d)" % [focos_limpios(obligatorios), obligatorios.size()], focos_limpios(obligatorios) >= obligatorios.size()],
		["Neutralizar los Ala-Sucias (%d/%d)" % [enemigos_neutralizados(alas), alas.size()], enemigos_neutralizados(alas) >= alas.size()],
		["Neutralizar los Mugrines (%d/%d)" % [enemigos_neutralizados(mugs), mugs.size()], enemigos_neutralizados(mugs) >= mugs.size()],
		["Clasificar al menos %d residuos (%d)" % [CLASIFICAR_MINIMO, clasificados], clasificados >= CLASIFICAR_MINIMO],
		["Alcanzar la salida", terminado],
		["Opcional: encontrar los EcoDatos (%d/%d)" % [_ecodatos_encontrados(), ecodatos.size()], _ecodatos_encontrados() >= ecodatos.size()],
		["Opcional: limpiar la azotea alta", foco_azotea == null or bool(foco_azotea.call("esta_limpio"))],
	]


func _residuos_extra_totales() -> int:
	return _total_residuos_sueltos


func _puntos_florecer() -> Array:
	return [Vector3(-10, 0, 20), Vector3(10, 0, 12), Vector3(-12, 0, -6), Vector3(12, 0, -2),
		Vector3(-12, 0, -22), Vector3(-6, 2, -36), Vector3(6, 2, -52), Vector3(-6, 2, -58)]


func _al_limpiar_foco_nivel(foco: Node3D) -> void:
	if foco == foco_inicial and ala_tutorial != null:
		get_tree().create_timer(1.2).timeout.connect(ala_tutorial.call.bind("despertar"))
		hud.mostrar_mensaje("Algo se acerca volando... ¡Mira arriba!", 3.0)


func _restaurar_extra(_estado: Dictionary) -> void:
	for r in get_tree().get_nodes_in_group("residuo_suelto"):
		if is_ancestor_of(r) and String(r.get("id_residuo")) in recogidos:
			r.queue_free()
	if ala_tutorial != null and foco_inicial != null and bool(foco_inicial.call("esta_limpio")) and not bool(ala_tutorial.call("esta_neutralizado")):
		ala_tutorial.call("despertar")
	hizo["azotea"] = true
