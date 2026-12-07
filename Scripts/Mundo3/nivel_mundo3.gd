class_name NivelMundo3
extends NivelBase
## Base de los niveles del Mundo 3 (Ciudad sin aire).
## Extiende NivelBase sin modificarlo: agrega el purificador, la máscara con
## filtros, el oxígeno, las fuentes de emisión y sus objetivos, y cambia el
## mapa, los desbloqueos y la restauración visual (smog -> cielo limpio).

const D = preload("res://Scripts/Mundo3/datos_mundo3.gd")
const U = preload("res://Scripts/Mundo3/util_m3.gd")
const HERRAMIENTAS = preload("res://Scripts/Mundo3/herramientas_m3.gd")
const HUD_M3 = preload("res://Scripts/Mundo3/hud_m3.gd")

var herramientas: HerramientasM3
var hud_m3: HudM3
var emisores: Array[Node3D] = []
var purificadores: Array[Node3D] = []
var estaciones_filtro: Array[Node3D] = []
var filtros_sueltos: Array[Node3D] = []
var filtros_tomados: Array = []


func _ready() -> void:
	_fusionar_escenario()
	_encuadre_camara()
	herramientas = HERRAMIENTAS.new()
	herramientas.configurar(jugador, hud, D.herramientas_obtenidas())
	hud_m3 = HUD_M3.new()
	hud_m3.configurar(hud, herramientas)
	super._ready()


## Los FBX del escenario traen muchas piezas: se unen al cargar (una malla
## por material) para que el nivel se dibuje rápido, también en web.
func _fusionar_escenario() -> void:
	var edificios: Node = get_node_or_null("05_Edificios")
	if edificios != null:
		for e in edificios.get_children():
			if e is Node3D:
				U.fusionar(e as Node3D)
	var escenario: Node = get_node_or_null("01_Escenario")
	if escenario != null:
		for g in escenario.get_children():
			if g is Node3D and g.get_child_count() > 0:
				U.fusionar(g as Node3D)


## Misma cámara oblicua que los niveles del Mundo 1.
func _encuadre_camara() -> void:
	camara.transform = Transform3D(
		Vector3(0.68518287, -0.5672494, 0.45689443),
		Vector3(0, 0.6272825, 0.7787918),
		Vector3(-0.7283711, -0.5336148, 0.42980322),
		Vector3(5.7530866, 9.5425625, 5.541378)
	)
	camara.h_offset = 0.03
	camara.v_offset = -0.795
	camara.fov = 34.8
	camara.near = 0.05
	camara.far = 475.77
	jugador.set("encuadre_base", Vector2(camara.h_offset, camara.v_offset))


func _reunir_objetos() -> void:
	super._reunir_objetos()
	for e in get_tree().get_nodes_in_group("enemigo_m3"):
		if is_ancestor_of(e) and not e in enemigos:
			enemigos.append(e)
	for e in get_tree().get_nodes_in_group("emisor"):
		if is_ancestor_of(e):
			emisores.append(e)
			e.connect("apagado", _al_apagar_emisor)
	for p in get_tree().get_nodes_in_group("maquina_aire"):
		if not is_ancestor_of(p):
			continue
		if p is PurificadorCalle:
			purificadores.append(p)
			p.connect("reparado", _al_reparar_purificador)
		elif p is EstacionFiltrado or p is DispensadorFiltros:
			estaciones_filtro.append(p)
	for f in get_tree().get_nodes_in_group("filtro_suelto"):
		if is_ancestor_of(f):
			filtros_sueltos.append(f)
			f.connect("recogido_filtro", _al_tomar_filtro)


# ================================================================== Eventos propios

func _al_limpiar_foco(foco: Node3D) -> void:
	var id: String = String(foco.get("id_foco"))
	var grande: bool = int(foco.get("golpes_necesarios")) >= D.GOLPES_NUBE_GRANDE
	var cantidad: int = int(D.XP["nube_grande" if grande else "nube"])
	if bool(foco.get("es_opcional")):
		cantidad = Progreso.XP["zona_opcional"]
	dar_xp("nube/" + id, cantidad)
	hud.mostrar_mensaje("¡Smog absorbido! El aire se aclara.", 2.5)
	_al_limpiar_foco_nivel(foco)
	_actualizar_todo()


func _al_neutralizar_enemigo(enemigo: Node3D) -> void:
	dar_xp("enemigo/" + String(enemigo.call("id_enemigo")), int(enemigo.call("xp_valor")))
	hud.mostrar_mensaje("¡%s fuera de servicio!" % String(enemigo.call("nombre_enemigo")), 3.0)
	_al_neutralizar_enemigo_nivel(enemigo)
	_actualizar_todo()


func _al_apagar_emisor(e: Node3D) -> void:
	dar_xp("emisor/" + String(e.get("id_emisor")), int(D.XP["emisor"]))
	hud.mostrar_mensaje("¡Emisor apagado! Ya no sale smog de ahí.", 3.0)
	_al_apagar_emisor_nivel(e)
	_actualizar_todo()


func _al_reparar_purificador(p: Node3D) -> void:
	dar_xp("purificador/" + String(p.get("id_maquina")), int(D.XP["purificador_calle"]))
	hud.mostrar_mensaje("¡Purificador funcionando! Limpia el aire a su alrededor.", 3.0)
	_actualizar_todo()


func _al_tomar_filtro(f: Node3D) -> void:
	var id: String = String(f.get("id_objeto"))
	if not id in filtros_tomados:
		filtros_tomados.append(id)


func _al_apagar_emisor_nivel(_e: Node3D) -> void:
	pass


func emisores_apagados() -> int:
	return emisores.filter(func(e): return bool(e.call("esta_apagado"))).size()


func purificadores_reparados() -> int:
	return purificadores.filter(func(p): return bool(p.call("esta_reparado"))).size()


## Emisores, purificadores y objetivos propios del nivel cuentan como tareas.
func _tareas_extra() -> Array:
	var extra: Array = _tareas_extra_nivel()
	return [emisores_apagados() + purificadores_reparados() + int(extra[0]), emisores.size() + purificadores.size() + int(extra[1])]


func _tareas_extra_nivel() -> Array:
	return [0, 0]


# ================================================================== Guía

## Tarea más cercana del Mundo 3: si el filtro está bajo, la estación de
## filtrado; si no, nubes, emisores, robots y purificadores pendientes.
func objetivo_tareas(extra: Array = []) -> Node3D:
	if herramientas.filtro <= D.FILTRO_BAJO:
		var est: Node3D = mas_cercano(estaciones_filtro.filter(func(e): return not bool(e.get("saboteada"))))
		if est != null:
			return est
	var candidatos: Array = extra.duplicate()
	for f in focos_obligatorios():
		if not f.call("esta_limpio"):
			candidatos.append(f)
	for e in emisores:
		if not e.call("esta_apagado"):
			candidatos.append(e.call("terminal"))
	for m in enemigos:
		if not m.call("esta_neutralizado") and m.is_visible_in_tree():
			candidatos.append(m)
	return mas_cercano(candidatos)


func estacion_filtro_cercana() -> Node3D:
	return mas_cercano(estaciones_filtro.filter(func(e): return not bool(e.get("saboteada"))))


# ================================================================== Restauración visual

## La ciudad empieza cubierta de smog violeta y se aclara con cada tarea.
func _actualizar_color_mundo() -> void:
	if _entorno == null:
		return
	var p: float = float(_porcentaje_restauracion()) / 100.0
	_entorno.adjustment_enabled = true
	_entorno.fog_enabled = true
	_entorno.fog_light_color = Color(0.55, 0.5, 0.6).lerp(Color(0.75, 0.82, 0.9), p)
	var t: Tween = create_tween()
	t.tween_property(_entorno, "adjustment_saturation", lerpf(0.55, 1.05, p), 1.2)
	t.parallel().tween_property(_entorno, "fog_density", lerpf(densidad_smog_inicial(), 0.001, p), 1.2)


func densidad_smog_inicial() -> float:
	return 0.022


## Al terminar aparecen señales de aire limpio y se despeja el cielo.
func _florecer() -> void:
	var i: int = 0
	for punto in _puntos_florecer():
		var s: Node3D = Node3D.new()
		juego.add_child(s)
		s.global_position = punto
		U.modelo(s, "Funcionales/N43_Senal_de_aire_limpio.fbx", 1.8)
		s.scale = Vector3.ONE * 0.01
		var t: Tween = create_tween()
		t.tween_interval(0.15 * i)
		t.tween_property(s, "scale", Vector3.ONE, 0.8).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
		i += 1
	if _entorno != null:
		var t2: Tween = create_tween()
		t2.tween_property(_entorno, "adjustment_saturation", 1.15, 1.5)
		t2.parallel().tween_property(_entorno, "fog_density", 0.0, 1.5)


# ================================================================== Baliza

func _estado_extra() -> Dictionary:
	var e: Dictionary = {
		"herramientas": herramientas.estado(),
		"emisores": [],
		"purificadores": [],
		"filtros": filtros_tomados.duplicate(),
		"nivel": _estado_extra_nivel(),
	}
	for em in emisores:
		if em.call("esta_apagado"):
			e["emisores"].append(String(em.get("id_emisor")))
	for p in purificadores:
		if p.call("esta_reparado"):
			e["purificadores"].append(String(p.get("id_maquina")))
	return e


func _restaurar_extra(e: Dictionary) -> void:
	herramientas.restaurar(e.get("herramientas", {}))
	for em in emisores:
		if String(em.get("id_emisor")) in e.get("emisores", []):
			em.call("apagar", false)
	for p in purificadores:
		if String(p.get("id_maquina")) in e.get("purificadores", []):
			p.call("reparar", false)
	filtros_tomados = e.get("filtros", [])
	for f in filtros_sueltos:
		if String(f.get("id_objeto")) in filtros_tomados:
			f.call("retirar")
	_restaurar_extra_nivel(e.get("nivel", {}))


func _estado_extra_nivel() -> Dictionary:
	return {}


func _restaurar_extra_nivel(_e: Dictionary) -> void:
	pass


## Al reaparecer, la máscara vuelve con algo de filtro para no quedar atascado.
func _al_reaparecer_nivel() -> void:
	if baliza_actual != null:
		jugador.call("recargar_todo")
	elif herramientas.filtro < D.FILTRO_ESTACION_GRATIS:
		herramientas.recargar_filtro(D.FILTRO_ESTACION_GRATIS)
	_al_reaparecer_m3()


func _al_reaparecer_m3() -> void:
	pass


# ================================================================== Cierre y mapa

func _id_de_escena(ruta: String) -> String:
	return D.id_de_escena(ruta)


## Igual que NivelBase.terminar_nivel, pero el desbloqueo del Mundo 3 usa
## DatosMundo3 (Progreso solo conoce los umbrales del Mundo 1).
func terminar_nivel(xp_cierre: int = -1) -> void:
	if terminado:
		return
	terminado = true
	paso = pasos.size()
	_actualizar_todo()
	flecha.visible = false
	marcador.visible = false
	faro.visible = false
	hud.set_indicador_borde(false)
	hud.set_distancia_objetivo(-1.0)
	Sonidos.reproducir("victoria")
	dar_xp("completar", int(D.XP["nivel"]) if xp_cierre < 0 else xp_cierre)
	var restauracion: int = _porcentaje_restauracion()
	var medallas: Array = [true, restauracion >= 75, restauracion >= 100 and _secundarios_cumplidos()]
	Progreso.registrar_resultado(id_nivel(), medallas, restauracion, materiales)
	_florecer()
	jugador.call("celebrar")
	await get_tree().create_timer(2.8).timeout
	var siguiente: String = siguiente_nivel()
	var id_sig: String = _id_de_escena(siguiente)
	hud.mostrar_victoria({
		"xp_ganada": xp_nivel,
		"xp_total": Progreso.xp_total(),
		"medallas": medallas,
		"restauracion": restauracion,
		"materiales": materiales,
		"frase": frase_final(),
		"siguiente_disponible": siguiente != "" and Progreso.nivel_desbloqueado(id_sig),
		"xp_faltante": 0,
		"hay_siguiente": siguiente != "",
	})
	# El HUD común dice "Mundo 2 en preparación" cuando no hay siguiente
	# nivel; al final del Mundo 3 corresponde el Mundo 4.
	if siguiente == "":
		var b: Button = hud.get_node_or_null("%Siguiente") as Button
		if b != null:
			b.text = "Mundo 4 en preparación"


func _ir_siguiente() -> void:
	get_tree().paused = false
	var siguiente: String = siguiente_nivel()
	if siguiente != "" and Progreso.nivel_desbloqueado(_id_de_escena(siguiente)):
		Progreso.reanudar_desde_baliza = false
		get_tree().change_scene_to_file(siguiente)
	else:
		_volver_niveles()


func _volver_niveles() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(D.MAPA)
