extends NivelBase
## Mundo 1, Nivel 1: "Primer problema en la comunidad" (GDD 9.2).
## Tutorial por pasos: moverse, saltar, limpiar, recoger, enfrentar un Mugrín,
## clasificar, activar la baliza y restaurar el parque.
## La lógica compartida está en Scripts/Nivel/nivel_base.gd.

const CLASIFICAR_MINIMO: int = 6

var foco_acceso: Node3D
var foco_opcional: Node3D
var focos_principales: Array = []
var mugrin_tutorial: Node3D
var estacion: Node3D
var baliza: Node3D


func id_nivel() -> String:
	return "1-1"

func titulo_nivel() -> String:
	return "Primer problema en la comunidad"

func subtitulo_nivel() -> String:
	return "Mundo 1 - Nivel 1"

func frase_final() -> String:
	return "Separar los residuos permite recuperar materiales y mantener limpia nuestra comunidad."

func siguiente_nivel() -> String:
	return "res://Scenes/Mundo1/nivel_2_aire.tscn"


func datos_mision() -> Dictionary:
	return {
		"titulo": "Primer problema en la comunidad",
		"subtitulo": "Mundo 1 - Nivel 1",
		"historia": "La plaza junto a la universidad amaneció llena de basura y unas criaturas de desechos, los Mugrines, no dejan que nadie la limpie. Eres el Guardián del Planeta: con tu EcoBláster de agua vas a limpiar la plaza, recoger lo que se pueda reciclar y devolverle el color al parque.",
		"objetivos": [
			"Aprende a moverte y saltar en los bloques de la entrada (el juego te guía paso a paso).",
			"Limpia con el EcoBláster (clic izquierdo) la basura que tapa la entrada de la plaza.",
			"Recoge con E los residuos que quedan y llévalos a la estación de reciclaje.",
			"Limpia a los 3 Mugrines y los 3 focos de basura señalizados.",
			"Clasifica al menos 6 residuos en la estación y llega a la bandera verde de salida.",
		],
		"consejo": "Sigue la flecha amarilla y la columna de luz: siempre marcan lo siguiente que debes hacer. Arriba al centro verás tu objetivo actual. Pulsa H si necesitas ayuda y Esc para pausar.",
	}


func _ready() -> void:
	super._ready()


func _reunir_objetos() -> void:
	super._reunir_objetos()
	for f in focos:
		if bool(f.get("bloquea_paso")):
			foco_acceso = f
		elif bool(f.get("es_opcional")):
			foco_opcional = f
		else:
			focos_principales.append(f)
	for m in enemigos:
		if bool(m.get("empieza_dormido")):
			mugrin_tutorial = m
	estacion = estaciones[0] if not estaciones.is_empty() else null
	baliza = balizas[0] if not balizas.is_empty() else null


func _acceso_listo() -> bool:
	return foco_acceso == null or bool(foco_acceso.call("esta_limpio"))


func _definir_pasos() -> Array:
	return [
		{"id": "mover", "objetivo": "Muévete por la entrada de la plaza",
			"cartel": "Muévete hacia los bloques grises", "teclas": "W A S D  o  flechas      Mayús: correr",
			"indicacion": "WASD o flechas: moverte\nMayús: correr (gasta resistencia)",
			"pistas": ["Sigue la flecha amarilla junto al Guardián.", "Mantén W para avanzar y usa A o D para ir a los lados.", "Pulsa W y la flecha juntas: el Guardián camina hacia arriba de la pantalla."],
			"cumplido": func(): return hizo.has("mover") or _acceso_listo(),
			"guia": func(): return juego.get_node_or_null("SectorA_Entrada/BloqueBajo")},
		{"id": "saltar", "objetivo": "Salta sobre el bloque bajo",
			"cartel": "Salta sobre el bloque bajo", "teclas": "ESPACIO",
			"indicacion": "Espacio: saltar",
			"pistas": ["Los bloques grises de la izquierda sirven para practicar.", "Camina hacia el bloque bajo y pulsa Espacio justo antes de tocarlo.", "Así se hace: acércate al bloque, pulsa Espacio y sigue caminando en el aire."],
			"cumplido": func(): return hizo.has("saltar") or _acceso_listo(),
			"guia": func(): return juego.get_node_or_null("SectorA_Entrada/BloqueBajo")},
		{"id": "doble_salto", "objetivo": "Sube al bloque alto con un doble salto",
			"cartel": "Doble salto: pulsa ESPACIO otra vez en el aire", "teclas": "ESPACIO + ESPACIO      (mantén ESPACIO al caer para frenar)",
			"indicacion": "Espacio en el aire: doble salto\nMantén Espacio al caer: frenar",
			"pistas": ["El bloque alto tiene un EcoDato dorado arriba.", "Sube primero al bloque mediano. Desde ahí salta y, en el aire, pulsa Espacio otra vez.", "Así se hace: Espacio, espera a estar arriba, Espacio de nuevo mientras avanzas hacia el bloque alto."],
			"cumplido": func(): return hizo.has("doble_salto") or _acceso_listo(),
			"guia": func(): return juego.get_node_or_null("SectorA_Entrada/BloqueAlto")},
		{"id": "acceso", "objetivo": "Limpia la basura que tapa la entrada",
			"cartel": "Apunta a la basura con el ratón y haz CLIC", "teclas": "CLIC IZQUIERDO: disparar agua (5 chorros)",
			"indicacion": "Apunta con el ratón y haz clic izquierdo\npara limpiar con el EcoBláster",
			"pistas": ["La montaña de basura tapa la única entrada a la plaza.", "Pon el puntero del ratón sobre la basura y haz clic varias veces.", "Así se hace: acércate, apunta al centro del montón y haz 5 clics. La barra marrón encima baja con cada chorro."],
			"cumplido": _acceso_listo,
			"guia": func(): return foco_acceso},
		{"id": "recoger", "objetivo": "Recoge los residuos que quedaron",
			"cartel": "Acércate a cada residuo y pulsa E", "teclas": "E: recoger      (caben 6 en el inventario, abajo al centro)",
			"indicacion": "Acércate y pulsa E para recoger\nInventario: 6 espacios",
			"pistas": ["Los objetos con un símbolo de color flotando encima se pueden recoger.", "Párate junto a un residuo hasta que aparezca «E» abajo a la izquierda y púlsala.", "Así se hace: camina hasta tocar el residuo, mira el texto amarillo abajo a la izquierda y pulsa E."],
			"cumplido": func(): return residuos_de(foco_acceso).is_empty() or recogidos.size() >= 3,
			"guia": func(): return mas_cercano(residuos_de(foco_acceso))},
		{"id": "mugrin", "objetivo": "Limpia al Mugrín de la plaza",
			"cartel": "¡Un Mugrín! Dispárale 3 veces y esquiva su bola", "teclas": "CLIC: disparar      Muévete cuando veas el «!» y el anillo rojo",
			"indicacion": "Clic: limpiar (3 impactos)\nMuévete al ver el anillo rojo",
			"pistas": ["El Mugrín muestra «!» antes de lanzar su bola.", "Cuando veas el anillo rojo en el suelo, camina hacia un lado y vuelve a disparar.", "Así se hace: dispara, muévete al ver el «!», y repite. Tres chorros lo desarman."],
			"cumplido": func(): return mugrin_tutorial == null or bool(mugrin_tutorial.call("esta_neutralizado")),
			"guia": func(): return mugrin_tutorial},
		{"id": "estacion", "objetivo": "Clasifica los residuos en la estación",
			"cartel": "Lleva los residuos a la ESTACIÓN DE RECICLAJE", "teclas": "E junto a la estación, luego elige el recipiente correcto",
			"indicacion": "E junto a la estación: clasificar\nAllí también se recarga el EcoBláster",
			"pistas": ["La estación de reciclaje está a la derecha de la plaza; el menú permite clasificar en 5 categorías.", "Pulsa E junto a la estación, elige un residuo y luego su recipiente.", "Así se hace: botellas y bolsas al triángulo amarillo, cajas al cuadrado azul, comida al círculo marrón, latas al hexágono gris y vidrio al rombo verde."],
			"cumplido": func(): return clasificados >= 3,
			"guia": _guia_estacion},
		{"id": "baliza", "objetivo": "Activa la baliza del parque",
			"cartel": "Activa la BALIZA azul para guardar tu progreso", "teclas": "E junto a la baliza",
			"indicacion": "E junto a la baliza: guardar progreso\nSi pierdes la vida, vuelves aquí",
			"pistas": ["La baliza azul está al norte de la plaza.", "Acércate al mástil y pulsa E para activarla.", "Así se hace: camina hasta la bandera azul, pulsa E y la bandera subirá."],
			"cumplido": func(): return baliza == null or bool(baliza.get("activa")),
			"guia": func(): return baliza},
		{"id": "parque", "objetivo": "Restaura la plaza y el parque",
			"cartel": "Limpia los 3 focos y los Mugrines, y clasifica 6 residuos", "teclas": "Sigue la flecha: te lleva a la tarea más cercana",
			"indicacion": "Limpia focos y Mugrines, recoge con E\ny clasifica en la estación",
			"pistas": ["Sigue la flecha: te lleva a la tarea más cercana.", "Revisa la lista en Pausa > Objetivos para ver qué falta.", "Si el inventario está lleno, vacíalo en la estación. Si no tienes carga, recarga en la estación, el dispensador o una baliza sin activar."],
			"cumplido": _obligatorios_cumplidos,
			"guia": func(): return objetivo_tareas()},
		{"id": "salida", "objetivo": "¡Ve a la salida!",
			"cartel": "¡Plaza restaurada! Ve a la bandera verde", "teclas": "Sigue la flecha hasta la salida",
			"indicacion": "Sigue la flecha hasta la bandera verde",
			"pistas": ["La bandera verde está al norte del parque.", "Camina hasta el disco verde junto a la calle norte.", "Sigue la flecha hasta la bandera verde y párate encima."],
			"cumplido": func(): return terminado,
			"guia": func(): return salida},
	]


func _guia_estacion() -> Node3D:
	if (jugador.get("inventario") as Array).is_empty():
		return mas_cercano(residuos_en_suelo())
	return estacion


func _obligatorios_cumplidos() -> bool:
	return focos_limpios(focos_principales) >= focos_principales.size() \
		and enemigos_neutralizados() >= enemigos.size() \
		and clasificados >= CLASIFICAR_MINIMO and _acceso_listo()


func _secundarios_cumplidos() -> bool:
	return _ecodatos_encontrados() >= ecodatos.size() and (foco_opcional == null or bool(foco_opcional.call("esta_limpio")))


func _texto_progreso() -> String:
	if paso <= 2:
		return "Tutorial: moverse, saltar y doble salto"
	return "Focos %d/%d   Mugrines %d/%d   Clasificados %d/%d" % [
		focos_limpios(focos_principales), focos_principales.size(), enemigos_neutralizados(), enemigos.size(),
		mini(clasificados, CLASIFICAR_MINIMO), CLASIFICAR_MINIMO]


func _lista_objetivos() -> Array:
	var opcional_ok: bool = foco_opcional == null or bool(foco_opcional.call("esta_limpio"))
	return [
		["Despejar el acceso a la plaza", _acceso_listo()],
		["Limpiar los focos de basura señalizados (%d/%d)" % [focos_limpios(focos_principales), focos_principales.size()], focos_limpios(focos_principales) >= focos_principales.size()],
		["Neutralizar los Mugrines (%d/%d)" % [enemigos_neutralizados(), enemigos.size()], enemigos_neutralizados() >= enemigos.size()],
		["Clasificar al menos %d residuos (%d)" % [CLASIFICAR_MINIMO, clasificados], clasificados >= CLASIFICAR_MINIMO],
		["Alcanzar la salida", terminado],
		["Opcional: encontrar los EcoDatos (%d/%d)" % [_ecodatos_encontrados(), ecodatos.size()], _ecodatos_encontrados() >= ecodatos.size()],
		["Opcional: limpiar el desvío del parque", opcional_ok],
	]


func _puntos_florecer() -> Array:
	return [Vector3(-6, 0, -12), Vector3(8, 0, -23), Vector3(-24, 0, -23), Vector3(24, 0, -10),
		Vector3(-14, 0, 5), Vector3(14, 0, 5), Vector3(-8, 0, -22), Vector3(-28, 0, 14), Vector3(26, 0, 22)]


func _al_limpiar_foco_nivel(foco: Node3D) -> void:
	if foco == foco_acceso:
		hud.mostrar_mensaje("¡Entrada despejada! La basura se convirtió en residuos: recógelos con E.", 4.5)
		if mugrin_tutorial != null:
			get_tree().create_timer(1.5).timeout.connect(mugrin_tutorial.call.bind("despertar"))


func _restaurar_extra(_estado: Dictionary) -> void:
	# Si el acceso ya estaba limpio, el Mugrín de la plaza ya despertó.
	if mugrin_tutorial != null and _acceso_listo() and not bool(mugrin_tutorial.call("esta_neutralizado")):
		mugrin_tutorial.call("despertar")
