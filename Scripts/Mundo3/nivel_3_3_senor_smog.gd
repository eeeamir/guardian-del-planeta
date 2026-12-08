extends NivelMundo3
## Mundo 3, Nivel 3: "Señor Smog" (GDD 6.4 y 9.5).
## Calle de repaso con baliza previa y arena del jefe. Señor Smog es un
## torbellino simbólico: no se le "pega", se purifica el aire.
##  Fase 1: absorber sus nubes pequeñas sin quedarse sin filtro.
##  Fase 2: apagar sus fuentes de smog (escudo con purificador + E en la consola).
##  Fase 3: encender las tres torres de aire limpio (A, B y C) y purificar el núcleo.
## Cada cambio de fase guarda el progreso en la baliza; al reaparecer el jefe
## vuelve al inicio de la fase actual sin repetir recompensas.

const FILTRO_INICIAL: float = 80.0
const TITULO_BARRA: String = "SEÑOR SMOG - Contaminación"
## La arena empieza al cruzar esta línea (z) hacia el norte.
const Z_ARENA: float = -36.0

var jefe: SenorSmog
var generadores: Array[Node3D] = []
var torres: Array[Node3D] = []
var presentado: bool = false
var _restaurando: bool = false
var _fov_base: float = 0.0
var _origen_camara: Vector3 = Vector3.ZERO
var _victoria: bool = false
var en_cinematica: bool = false
var _camara_cine: Camera3D
var _pausados_cine: Dictionary = {}
var _fisica_cine: bool = true
var _bloqueo_cine: bool = false
var _barrera: StaticBody3D


func _ready() -> void:
	_crear_barrera()
	super._ready()
	_fov_base = camara.fov
	_revisar_barrera(false)
	if baliza_actual != null:
		return
	herramientas.filtro = FILTRO_INICIAL
	herramientas.filtro_cambiado.emit(herramientas.filtro, D.FILTRO_MAXIMO)


func id_nivel() -> String:
	return "3-3"

func titulo_nivel() -> String:
	return "Señor Smog"

func subtitulo_nivel() -> String:
	return "Mundo 3 - Nivel 3"

func frase_final() -> String:
	return "El cielo se despeja cuando apagamos las fuentes de humo, no solo cuando lo filtramos."

func siguiente_nivel() -> String:
	return "res://Scenes/Mundo4/nivel_1_costa.tscn"


func datos_mision() -> Dictionary:
	return {
		"titulo": "Señor Smog",
		"subtitulo": "Mundo 3 - Nivel 3",
		"historia": "Las chimeneas y los robots alimentaron un torbellino de humo: el Señor Smog. Mientras siga girando, la ciudad no verá el cielo.",
		"objetivos": [
			"Despeja la calle de acceso y activa la baliza.",
			"Fase 1: absorbe las nubes pequeñas que lanza (cuida tu filtro).",
			"Fase 2: apaga sus %d fuentes de smog (escudo + E en la consola)." % generadores.size(),
			"Fase 3: enciende las torres A, B y C y purifica su núcleo.",
		],
		"consejo": "No es una pelea: el Señor Smog se debilita cuando el aire se limpia. Las estaciones de filtrado de la arena son gratis.",
	}


func _reunir_objetos() -> void:
	super._reunir_objetos()
	jefe = get_tree().get_first_node_in_group("jefe") as SenorSmog
	for g in get_tree().get_nodes_in_group("generador_jefe"):
		if is_ancestor_of(g):
			generadores.append(g)
	for m in get_tree().get_nodes_in_group("maquina_aire"):
		if is_ancestor_of(m) and m is TorreAire:
			torres.append(m)
	generadores.sort_custom(func(a, b): return String(a.get("id_generador")) < String(b.get("id_generador")))
	torres.sort_custom(func(a, b): return String(a.get("id_maquina")) < String(b.get("id_maquina")))
	for g in generadores:
		g.connect("apagado", _al_apagar_generador)
	for t in torres:
		t.connect("activada", _al_encender_torre)
	if jefe != null:
		jefe.reunir(generadores, torres)
		jefe.fase_cambiada.connect(_al_cambiar_fase)
		jefe.contaminacion_cambiada.connect(_al_cambiar_contaminacion)
		jefe.refuerzo_creado.connect(_al_crear_refuerzo)
		jefe.derrotado.connect(_al_derrotar_jefe)


func _fase() -> int:
	return jefe.fase if jefe != null else 0


# ================================================================== Barrera de humo

## Muro de humo en la entrada de la arena: se abre al despejar la calle de
## repaso, para que el combate no empiece con objetivos previos pendientes.
func _crear_barrera() -> void:
	_barrera = StaticBody3D.new()
	_barrera.name = "BarreraHumo"
	_barrera.position = Vector3(0, 0, Z_ARENA + 3.0)
	add_child(_barrera)
	var f: CollisionShape3D = CollisionShape3D.new()
	var b: BoxShape3D = BoxShape3D.new()
	b.size = Vector3(31, 6, 1)
	f.shape = b
	f.position.y = 3.0
	_barrera.add_child(f)
	var m: MeshInstance3D = MeshInstance3D.new()
	var bm: BoxMesh = BoxMesh.new()
	bm.size = Vector3(31, 5, 0.6)
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(0.45, 0.35, 0.55, 0.45)
	bm.material = mat
	m.mesh = bm
	m.position.y = 2.5
	m.add_to_group("sin_contorno")
	_barrera.add_child(m)
	for x in [-10.0, 0.0, 10.0]:
		U.humo(_barrera, Vector3(x, 0.5, 0), 1.6)
	var l: Label3D = U.letrero(_barrera, "MURO DE HUMO: despeja la calle para entrar", 5.6, Color(1.0, 0.75, 0.5), 44)
	l.position.z = 0.6


func _revisar_barrera(con_efectos: bool) -> void:
	if _barrera == null or not _repaso_listo():
		return
	var b: StaticBody3D = _barrera
	_barrera = null
	b.collision_layer = 0
	if con_efectos:
		hud.mostrar_mensaje("¡El muro de humo se disipa! Entra a la arena.", 3.0)
		var t: Tween = create_tween()
		t.tween_property(b, "scale:y", 0.01, 1.2)
		t.tween_callback(b.queue_free)
	else:
		b.queue_free()


func _actualizar_todo() -> void:
	super._actualizar_todo()
	_revisar_barrera(true)


# ================================================================== Jefe

func _process(delta: float) -> void:
	if en_cinematica: return
	super._process(delta)
	if terminado or presentado or jefe == null or not _repaso_listo():
		return
	if jugador.global_position.z < Z_ARENA and not bool(jugador.get("muerto")) and not bool(jugador.get("bloqueado")):
		# La baliza previa garantiza la recuperación aunque no se haya usado.
		if baliza_actual == null and not balizas.is_empty():
			balizas[0].call("interactuar", jugador)
		_presentar_jefe()


func _iniciar_cinematica() -> void:
	en_cinematica = true
	_fisica_cine = jugador.is_physics_processing()
	_bloqueo_cine = bool(jugador.get("bloqueado"))
	jugador.set("bloqueado", true)
	jugador.set_physics_process(false)
	jugador.set("accion_disparo", false)
	jugador.set("proyectil_de_esta_animacion", true)
	(jugador.get("clics_pendientes") as Array).clear()
	(jugador.get("objetivos_en_cola") as Array).clear()
	jugador.velocity = Vector3.ZERO
	_pausados_cine.clear()
	var actores: Array = enemigos.duplicate()
	for grupo in ["proyectil_enemigo", "smog"]:
		actores.append_array(get_tree().get_nodes_in_group(grupo))
	for actor in actores:
		if is_instance_valid(actor) and actor != jefe:
			_pausados_cine[actor] = actor.process_mode
			actor.process_mode = Node.PROCESS_MODE_DISABLED
	_camara_cine = Camera3D.new()
	add_child(_camara_cine)
	_camara_cine.global_transform = camara.global_transform
	_camara_cine.fov = camara.fov
	_camara_cine.make_current()

func _cerrar_cinematica() -> void:
	camara.make_current()
	_camara_cine.queue_free()
	for actor in _pausados_cine:
		if is_instance_valid(actor): actor.process_mode = _pausados_cine[actor]
	_pausados_cine.clear()
	jugador.set("bloqueado", _bloqueo_cine)
	jugador.set_physics_process(_fisica_cine)
	jugador.set("invulnerable", maxf(1.5, float(jugador.get("invulnerable"))))
	en_cinematica = false

func _presentar_jefe() -> void:
	if has_node("MusicaNivel"):
		$MusicaNivel.call("activar_combate")
	presentado = true
	_iniciar_cinematica()
	hud.mostrar_mensaje("SEÑOR SMOG · Un desequilibrio alimentado por las emisiones", 4.0)
	Sonidos.reproducir("rugido_basuron", -4.0, 0.8)
	var centro: Vector3 = jefe.global_position + Vector3.UP * 3.8
	var llegada: Vector3 = jefe.global_position + Vector3(10, 8, 15)
	var destino := Transform3D(Basis.IDENTITY, llegada).looking_at(centro, Vector3.UP)
	var t: Tween = create_tween()
	t.tween_property(_camara_cine, "global_transform", destino, 1.6).set_trans(Tween.TRANS_SINE)
	t.tween_interval(1.1)
	await t.finished
	_encuadre_arena()
	var regreso: Tween = create_tween()
	regreso.tween_property(_camara_cine, "global_transform", camara.global_transform, 0.8)
	await regreso.finished
	_cerrar_cinematica()
	hud.mostrar_barra_jefe(TITULO_BARRA, 100.0, 100.0, "Purifica sus nubes")
	jefe.empezar(1)

## En la arena la cámara se aleja para ver al jefe, las fuentes y las torres.
## Idempotente: no acumula al reaparecer.
func _encuadre_arena() -> void:
	if _fov_base <= 0.0:
		_fov_base = camara.fov
	if _origen_camara == Vector3.ZERO:
		_origen_camara = camara.transform.origin
	camara.fov = _fov_base * 1.25
	camara.transform.origin = _origen_camara * 1.45


func _al_cambiar_fase(fase: int) -> void:
	if fase >= 1 and fase <= 3 and not _restaurando:
		guardar_checkpoint()
		if fase >= 2:
			hud.mostrar_mensaje(["", "", "Fase 2: se esconde tras un escudo. ¡Apaga sus FUENTES DE SMOG!", "Fase 3: las torres tienen energía. ¡Enciende A, B y C!"][fase], 4.0)
	_actualizar_color_mundo()
	_actualizar_todo()


func _al_cambiar_contaminacion(valor: float) -> void:
	if _fase() >= 1 and _fase() <= 3:
		hud.mostrar_barra_jefe(TITULO_BARRA, valor, 100.0, jefe.texto_estado())


func _al_crear_refuerzo(enemigo: Node3D) -> void:
	enemigos.append(enemigo)
	conectar_enemigo(enemigo)


func _al_apagar_generador(g: Node3D) -> void:
	if _restaurando:
		return
	dar_xp("generador/" + String(g.get("id_generador")), int(D.XP["generador_jefe"]))
	hud.mostrar_mensaje("¡Fuente de smog apagada!", 2.5)
	_actualizar_todo()


func _al_encender_torre(t: Node3D) -> void:
	dar_xp("torre/" + String(t.get("id_maquina")), int(D.XP["torre"]))
	hud.mostrar_mensaje("¡Torre %s encendida! El torbellino se encoge." % String(t.get("id_maquina")), 3.0)
	_actualizar_color_mundo()
	_actualizar_todo()


func _al_derrotar_jefe() -> void:
	if _victoria:
		return
	_victoria = true
	_iniciar_cinematica()
	var centro: Vector3 = jefe.global_position + Vector3.UP * 3.8
	_camara_cine.global_position = jefe.global_position + Vector3(9,8,17)
	_camara_cine.look_at(centro)
	hud.ocultar_barra_jefe()
	hud.mostrar_mensaje("¡El Señor Smog se deshace! El cielo vuelve a verse azul.", 4.0)
	for e in emisores:
		if not e.call("esta_apagado"):
			e.call("apagar", false)
	for r in jefe.refuerzos_pendientes():
		r.call("restaurar_neutralizado", [])
	_actualizar_todo()
	await get_tree().create_timer(3.8, false).timeout
	_cerrar_cinematica()
	terminar_nivel(int(D.XP["nivel_jefe"]))


# ================================================================== Tutorial

func _definir_pasos() -> Array:
	return [
		{"id": "repaso", "objetivo": "Despeja la calle de acceso",
			"cartel": "Absorbe el smog y apaga el emisor de la calle", "teclas": "Q: herramientas - E: terminales",
			"indicacion": "Repaso: purificador, filtro y terminal",
			"cumplido": _repaso_listo,
			"guia": func(): return objetivo_tareas()},
		{"id": "baliza", "objetivo": "Activa la baliza",
			"cartel": "Activa la BALIZA antes de entrar a la arena", "teclas": "E junto a la baliza",
			"indicacion": "Cada fase del jefe se guarda aquí",
			"cumplido": func(): return balizas.filter(func(b): return bool(b.get("activa"))).size() > 0,
			"guia": func(): return balizas[0] if not balizas.is_empty() else null},
		{"id": "arena", "objetivo": "Entra a la arena",
			"cartel": "Entra a la arena del Señor Smog", "teclas": "Sigue la flecha",
			"indicacion": "Lleva el filtro cargado",
			"cumplido": func(): return _fase() >= 1,
			"guia": func(): return jefe},
		{"id": "fase1", "objetivo": "Absorbe sus nubes pequeñas",
			"cartel": "Fase 1: absorbe las nubes que lanza", "teclas": "PURIFICADOR + CLIC en cada nube",
			"indicacion": "Filtro bajo: ESTACIÓN de la arena (gratis)",
			"cumplido": func(): return _fase() >= 2,
			"guia": _guia_fase1},
		{"id": "fase2", "objetivo": "Apaga sus fuentes de smog",
			"cartel": "Fase 2: absorbe el escudo de cada FUENTE y apágala con E", "teclas": "PURIFICADOR (escudo) + E en la consola",
			"indicacion": "Los símbolos FUENTE marcan dónde están",
			"cumplido": func(): return _fase() >= 3,
			"guia": _guia_fase2},
		{"id": "fase3", "objetivo": "Enciende las tres torres",
			"cartel": "Fase 3: enciende las torres de aire limpio A, B y C", "teclas": "E en cada torre (usa 30 % de filtro)",
			"indicacion": "Sin filtro suficiente: estación gratis",
			"cumplido": func(): return jefe == null or jefe.nucleo_expuesto() or _fase() >= 4,
			"guia": _guia_fase3},
		{"id": "nucleo", "objetivo": "Purifica su núcleo",
			"cartel": "¡Núcleo expuesto! Purifícalo con el PURIFICADOR", "teclas": "CLIC en el núcleo",
			"indicacion": "Esquiva sus bolas de humo",
			"cumplido": func(): return _fase() >= 4,
			"guia": func(): return _con_filtro(jefe)},
		{"id": "salida", "objetivo": "¡Cielo despejado!",
			"cartel": "¡Cielo despejado!", "teclas": "",
			"indicacion": "",
			"cumplido": func(): return terminado,
			"guia": func(): return salida},
	]


func _repaso_listo() -> bool:
	if emisores.is_empty():
		return false
	return focos_limpios(focos_obligatorios()) >= focos_obligatorios().size() and emisores_apagados() >= emisores.size()


## Con el filtro bajo, primero la estación más cercana.
func _con_filtro(objetivo: Node3D, minimo: float = D.FILTRO_BAJO) -> Node3D:
	if herramientas.filtro <= minimo:
		var e: Node3D = estacion_filtro_cercana()
		if e != null:
			return e
	return objetivo


func _guia_fase1() -> Node3D:
	if jefe == null:
		return null
	var n: Node3D = jefe.nube_pendiente()
	return _con_filtro(n if n != null else jefe)


func _guia_fase2() -> Node3D:
	if jefe == null:
		return null
	var g: Node3D = jefe.generador_pendiente()
	if g == null:
		return jefe
	if bool(g.call("escudo_activo")):
		return _con_filtro(g)
	return g.get("_terminal")


func _guia_fase3() -> Node3D:
	if jefe == null:
		return null
	var t: Node3D = jefe.torre_pendiente()
	return _con_filtro(t if t != null else jefe, D.FILTRO_POR_TORRE - 0.5)


# ================================================================== Objetivos

func _obligatorios_cumplidos() -> bool:
	return _repaso_listo() and _fase() >= 4


func _texto_progreso() -> String:
	if jefe != null and _fase() >= 1 and _fase() <= 3:
		return jefe.texto_estado()
	return "Smog %d/%d - Emisores %d/%d" % [focos_limpios(focos_obligatorios()), focos_obligatorios().size(), emisores_apagados(), emisores.size()]


func _lista_objetivos() -> Array:
	var gens: int = generadores.filter(func(g): return g.call("esta_apagado")).size()
	var trs: int = torres.filter(func(t): return t.get("activa")).size()
	return [
		["Despejar la calle de acceso", _repaso_listo()],
		["Fase 1: absorber sus nubes", _fase() >= 2],
		["Fase 2: apagar las fuentes (%d/%d)" % [gens, generadores.size()], _fase() >= 3],
		["Fase 3: encender las torres (%d/%d)" % [trs, torres.size()], jefe != null and (jefe.nucleo_expuesto() or _fase() >= 4)],
		["Purificar al Señor Smog", _fase() >= 4],
		["Opcional: EcoDatos (%d/%d)" % [_ecodatos_encontrados(), ecodatos.size()], _ecodatos_encontrados() >= ecodatos.size()],
	]


## Fuentes y torres cuentan para la restauración del mundo.
func _tareas_extra_nivel() -> Array:
	var gens: int = generadores.filter(func(g): return g.call("esta_apagado")).size()
	var trs: int = torres.filter(func(t): return t.get("activa")).size()
	return [gens + trs + (1 if _fase() >= 4 else 0), generadores.size() + torres.size() + 1]


func _actualizar_color_mundo() -> void:
	if not _victoria:
		super._actualizar_color_mundo()
		return
	if _entorno == null: return
	var t: Tween = create_tween()
	t.tween_property(_entorno,"fog_density",0.0,3.2)
	t.parallel().tween_property(_entorno,"adjustment_saturation",1.05,3.2)
	_entorno.background_color = Color(0.30,0.62,0.87)

func densidad_smog_inicial() -> float:
	return 0.03


# ================================================================== Baliza

func _estado_extra_nivel() -> Dictionary:
	var e: Dictionary = {"fase": _fase() if presentado else 0, "generadores": [], "torres": []}
	for g in generadores:
		if g.call("esta_apagado"):
			e["generadores"].append(String(g.get("id_generador")))
	for t in torres:
		if t.get("activa"):
			e["torres"].append(String(t.get("id_maquina")))
	return e


func _restaurar_extra_nivel(e: Dictionary) -> void:
	var fase: int = int(e.get("fase", 0))
	if fase < 1 or jefe == null:
		return
	_restaurando = true
	# Solo se conservan las fuentes/torres de fases ya superadas o guardadas.
	for g in generadores:
		if String(g.get("id_generador")) in e.get("generadores", []):
			g.call("apagar", false)
	for t in torres:
		if String(t.get("id_maquina")) in e.get("torres", []):
			t.call("encender", false)
	presentado = true
	_encuadre_arena()
	hud.mostrar_barra_jefe(TITULO_BARRA, 100.0, 100.0, "")
	jefe.empezar(clampi(fase, 1, 3))
	hud.mostrar_barra_jefe(TITULO_BARRA, jefe.contaminacion(), 100.0, jefe.texto_estado())
	_restaurando = false


func _al_reaparecer_m3() -> void:
	# Al caer, el jefe reinicia la fase actual (sin repetir recompensas).
	if jefe != null and presentado and _fase() >= 1 and _fase() <= 3:
		_restaurando = true
		jefe.empezar(_fase())
		_restaurando = false


func _puntos_florecer() -> Array:
	return [Vector3(-8, 0, -45), Vector3(8, 0, -45), Vector3(-10, 0, -70), Vector3(10, 0, -70), Vector3(0, 0, -80), Vector3(0, 0, -15)]
