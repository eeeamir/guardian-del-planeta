class_name NivelBase
extends Node3D
## Lógica común de los niveles del Mundo 1.
## Cada nivel hereda de esta clase y define su misión (pasos, objetivos,
## textos y lo que pasa con sus objetos). Aquí está todo lo compartido:
## HUD, guía al objetivo, XP, balizas, reaparición, restauración
## del color, guardado y pantallas de cierre.
##
## Nodos que el nivel debe tener: JugadorGuia (con CamaraIsometrica), HUD,
## Ambiente (WorldEnvironment) y 07_Juego con los objetos jugables.

@onready var jugador: CharacterBody3D = $JugadorGuia
@onready var camara: Camera3D = $JugadorGuia/CamaraIsometrica
@onready var hud: CanvasLayer = $HUD
@onready var juego: Node3D = $"07_Juego"
@onready var ambiente: WorldEnvironment = $Ambiente

var focos: Array[Node3D] = []
var enemigos: Array[Node3D] = []
var estaciones: Array[Node3D] = []
var balizas: Array[Node3D] = []
var salida: Node3D
var ecodatos: Array[Node3D] = []

## Pasos de la misión: lista de diccionarios creada por _definir_pasos().
var pasos: Array = []
var paso: int = 0
var tiempo_moviendo: float = 0.0
var hizo: Dictionary = {}               # acciones del tutorial ya realizadas
var clasificados: int = 0
var materiales: Dictionary = {}         # categoria -> unidades clasificadas
var recogidos: Array = []               # ids de residuos recogidos
var monedas_tomadas: Array = []
var capsulas_tomadas: Array = []
var xp_nivel: int = 0
var punto_inicio: Vector3
var terminado: bool = false
var baliza_actual: Node3D

var flecha: Node3D
var marcador: Node3D
var faro: MeshInstance3D
var _ocultos: Dictionary = {}           # nodos transparentados por la cámara
var _altos_sin_colision: Array = []     # [nodo, AABB global] de árboles altos
var _entorno: Environment
var _empezo: bool = false


# ================================================================== A definir en cada nivel

func id_nivel() -> String:
	return "1-1"

func titulo_nivel() -> String:
	return ""

func subtitulo_nivel() -> String:
	return ""

func frase_final() -> String:
	return ""

## Nivel que se abre con "Siguiente nivel" ("" = volver al mapa).
func siguiente_nivel() -> String:
	return ""

## {titulo, subtitulo, historia, objetivos: [..], consejo}
func datos_mision() -> Dictionary:
	return {}

## Lista de pasos. Cada uno: {objetivo, indicacion, cartel, teclas, pistas: [3], cumplido: Callable, guia: Callable}
func _definir_pasos() -> Array:
	return []

func _obligatorios_cumplidos() -> bool:
	return false

func _secundarios_cumplidos() -> bool:
	return _ecodatos_encontrados() >= ecodatos.size()

func _texto_progreso() -> String:
	return ""

## [[texto, hecho], ...] para la pausa.
func _lista_objetivos() -> Array:
	return []

## Puntos donde brotan árboles al terminar.
func _puntos_florecer() -> Array:
	return []

func _estado_extra() -> Dictionary:
	return {}

func _restaurar_extra(_estado: Dictionary) -> void:
	pass

func _al_limpiar_foco_nivel(_foco: Node3D) -> void:
	pass

func _al_neutralizar_enemigo_nivel(_enemigo: Node3D) -> void:
	pass

func _al_clasificar_nivel(_item: Dictionary) -> void:
	pass

func _al_activar_baliza_nivel(_b: Node3D) -> void:
	pass

func _al_reaparecer_nivel() -> void:
	pass

## Residuos que no salen de focos ni enemigos (bolsas, jefe), para el porcentaje.
func _residuos_extra_totales() -> int:
	return 0

## Tareas ambientales extra (charcos, partes del jefe...).
func _tareas_extra() -> Array:
	return [0, 0]


# ================================================================== Inicio

func _ready() -> void:
	Configuracion.aplicar_calidad.call_deferred(self)
	call_deferred("_optimizar_superficies")
	camara.look_at(jugador.global_position + Vector3(0, 1.4, 0), Vector3.UP)
	punto_inicio = jugador.global_position
	if ambiente.environment != null:
		_entorno = ambiente.environment.duplicate() as Environment
		ambiente.environment = _entorno
	_reunir_objetos()
	_conectar_senales()
	_crear_guias()
	_registrar_altos_sin_colision()
	_preparar_ecodatos()
	pasos = _definir_pasos()
	var restaurado: bool = _restaurar_baliza()
	hud.set_xp(Progreso.xp_total(), xp_nivel)
	hud.set_monedas(Progreso.monedas("nitrogeno"))
	_avanzar_pasos(true)
	_actualizar_todo()
	_iniciar_musica()
	if restaurado:
		CinematicasReservadas.entrada_nivel(id_nivel(),self)
		hud.titulo_inicio(titulo_nivel(), "Continúas desde la baliza")
		_empezo = true
	else:
		_empezar()

## Tras construir/restaurar los objetos: cubre también modelos declarados en
## escena y fusiones M3. Sólo cambia superficies de color plano compatibles.
func _optimizar_superficies() -> void:
	var hojas=preload("res://Scripts/Sistemas/Render/hojas_estaticas.gd")
	for nodo in find_children("*","Node3D",true,false):
		if hojas.modelo_revisado(nodo.scene_file_path):hojas.aplicar(nodo)
	preload("res://Scripts/Sistemas/Render/superficies_cubicas.gd").aplicar(self)
	for ruta in ["Decoracion","LimitesVisuales"]:
		var carpeta:=get_node_or_null(ruta) as Node3D
		if carpeta!=null:preload("res://Scripts/Sistemas/Render/lotes_repetidos.gd").aplicar(carpeta)
	preload("res://Scripts/Sistemas/Render/sombras_exactas.gd").aplicar(self)

func _empezar() -> void:
	CinematicasReservadas.entrada_nivel(id_nivel(),self)
	_empezo = true
	hud.titulo_inicio(titulo_nivel(), subtitulo_nivel())


func _iniciar_musica() -> void:
	if has_node("MusicaNivel"):
		var musica: AudioStreamPlayer = $MusicaNivel
		if musica.has_method("iniciar"):
			musica.call("iniciar")
			return
		if musica.stream is AudioStreamWAV:
			(musica.stream as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_FORWARD
		musica.play()


func _reunir_objetos() -> void:
	for f in get_tree().get_nodes_in_group("foco"):
		if is_ancestor_of(f):
			focos.append(f)
	for grupo in ["mugrin", "ala_sucia"]:
		for m in get_tree().get_nodes_in_group(grupo):
			if is_ancestor_of(m):
				enemigos.append(m)
	for e in get_tree().get_nodes_in_group("estacion"):
		if is_ancestor_of(e):
			estaciones.append(e)
	for b in get_tree().get_nodes_in_group("baliza"):
		if is_ancestor_of(b):
			balizas.append(b)
	for s in get_tree().get_nodes_in_group("salida"):
		if is_ancestor_of(s):
			salida = s
	for e in get_tree().get_nodes_in_group("ecodato"):
		if is_ancestor_of(e):
			ecodatos.append(e)


func _conectar_senales() -> void:
	jugador.connect("vida_cambiada", hud.set_vida)
	jugador.connect("energia_cambiada", hud.set_energia)
	jugador.connect("resistencia_cambiada", hud.set_resistencia)
	jugador.connect("carga_cambiada", hud.set_carga)
	jugador.connect("inventario_cambiado", _al_cambiar_inventario)
	jugador.connect("interaccion_cambiada", hud.set_interaccion)
	jugador.connect("mensaje", hud.mostrar_mensaje)
	jugador.connect("derrotado", _al_ser_derrotado)
	jugador.connect("accion_tutorial", _al_hacer_accion)
	hud.reaparecer.connect(_reaparecer)
	hud.reiniciar_baliza.connect(_reiniciar_desde_baliza)
	hud.volver_mapa.connect(_volver_niveles)
	hud.repetir_nivel.connect(_repetir)
	hud.siguiente_nivel.connect(_ir_siguiente)
	hud.residuo_clasificado.connect(_al_clasificar)
	Progreso.monedas_cambiadas.connect(_al_cambiar_monedas)
	for f in focos:
		f.connect("limpiado", _al_limpiar_foco)
	for m in enemigos:
		conectar_enemigo(m)
	for e in estaciones:
		e.connect("abrir_clasificacion", _abrir_clasificacion)
	for b in balizas:
		b.connect("activada", _al_activar_baliza)
	if salida != null:
		salida.connect("alcanzada", _al_llegar_salida)
	for r in get_tree().get_nodes_in_group("recolectable"):
		if is_ancestor_of(r):
			r.connect("recogido", _al_recolectar)
	# Los residuos aparecen durante el juego: se conectan al entrar al árbol.
	get_tree().node_added.connect(_al_agregar_nodo)


func conectar_enemigo(m: Node3D) -> void:
	if not m.is_connected("neutralizado", _al_neutralizar_enemigo):
		m.connect("neutralizado", _al_neutralizar_enemigo)


func _al_agregar_nodo(nodo: Node) -> void:
	if nodo.has_signal("recogido") and nodo.has_method("puede_interactuar") and nodo.get("id_residuo") != null:
		if not nodo.is_connected("recogido", _al_recoger_residuo):
			nodo.connect("recogido", _al_recoger_residuo)


# ================================================================== Bucle y pasos

func _process(delta: float) -> void:
	if terminado:
		return
	_avanzar_pasos(false)
	_actualizar_guias(delta)
	_ocultar_obstaculos()


func _al_hacer_accion(accion: String) -> void:
	if id_nivel() == "1-1" and accion == "correr": CinematicasReservadas.solicitar("TG02")
	if accion == "mover":
		tiempo_moviendo += get_process_delta_time()
		if tiempo_moviendo > 1.2:
			hizo["mover"] = true
	else:
		hizo[accion] = true


func paso_actual() -> Dictionary:
	if paso < pasos.size():
		return pasos[paso]
	return {}


func paso_id() -> String:
	return String(paso_actual().get("id", "fin"))


func _avanzar_pasos(silencioso: bool) -> void:
	var anterior: int = paso
	# Los pasos pueden cumplirse en otro orden: se salta al primero pendiente.
	while paso < pasos.size() and bool((pasos[paso]["cumplido"] as Callable).call()):
		paso += 1
	if paso != anterior:
		_actualizar_todo()
		if not silencioso and _empezo:
			Sonidos.reproducir("ecodato", -8.0)


func _actualizar_todo() -> void:
	var p: Dictionary = paso_actual()
	CinematicasReservadas.paso_contextual(String(p.get("id","")))
	var indicacion: String = String(p.get("indicacion", ""))
	if indicacion.is_empty():
		indicacion = String(p.get("teclas", ""))
	hud.set_paso(paso + 1, pasos.size(), String(p.get("objetivo", "¡Zona restaurada!")), indicacion)
	hud.set_progreso(_texto_progreso())
	var lista: Array = _lista_objetivos()
	var porcentaje: int=_porcentaje_restauracion()
	lista.append(["Restauración actual: %d %%" % porcentaje, porcentaje >= 75])
	hud.set_objetivos_lista(lista)
	_actualizar_color_mundo()
	if salida != null and _obligatorios_cumplidos():
		salida.call("activar")


# ================================================================== Conteos

func focos_obligatorios() -> Array:
	return focos.filter(func(f): return not bool(f.get("es_opcional")))


func focos_limpios(lista: Array) -> int:
	var n: int = 0
	for f in lista:
		if f.call("esta_limpio"):
			n += 1
	return n


func enemigos_neutralizados(lista: Array = enemigos) -> int:
	var n: int = 0
	for m in lista:
		if m.call("esta_neutralizado"):
			n += 1
	return n


func _ecodatos_encontrados() -> int:
	var n: int = 0
	for e in ecodatos:
		if bool(e.get("tomado")):
			n += 1
	return n


func residuos_de(origen: Node3D) -> Array:
	if origen == null:
		return []
	var id: String = String(origen.get("id_foco")) if origen.get("id_foco") != null else String(origen.call("id_enemigo"))
	var lista: Array = []
	for r in get_tree().get_nodes_in_group("residuo_de_" + id):
		if is_instance_valid(r) and bool(r.call("puede_interactuar", jugador)):
			lista.append(r)
	return lista


func residuos_en_suelo() -> Array:
	return get_tree().get_nodes_in_group("residuo").filter(func(r): return is_instance_valid(r) and bool(r.call("puede_interactuar", jugador)))


# ================================================================== Guía visual

func _crear_guias() -> void:
	flecha = Node3D.new()
	flecha.name = "FlechaGuia"
	add_child(flecha)
	var mat: StandardMaterial3D = Resaltado.material_plano(Color(1, 0.92, 0.35, 0.9), 0.8)
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var cuerpo: MeshInstance3D = MeshInstance3D.new()
	var caja: BoxMesh = BoxMesh.new()
	caja.size = Vector3(0.3, 0.06, 1.1)
	caja.material = mat
	cuerpo.mesh = caja
	cuerpo.position = Vector3(0, 0, 1.4)
	flecha.add_child(cuerpo)
	var punta: MeshInstance3D = MeshInstance3D.new()
	var prisma: PrismMesh = PrismMesh.new()
	prisma.size = Vector3(0.9, 0.7, 0.06)
	prisma.material = mat
	punta.mesh = prisma
	punta.rotation = Vector3(deg_to_rad(90), 0, 0)
	punta.position = Vector3(0, 0, 2.25)
	flecha.add_child(punta)

	marcador = Node3D.new()
	marcador.name = "MarcadorObjetivo"
	add_child(marcador)
	var m2: StandardMaterial3D = Resaltado.material_plano(Color(1.0, 0.85, 0.2), 1.2)
	m2.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var chevron: MeshInstance3D = MeshInstance3D.new()
	var p2: PrismMesh = PrismMesh.new()
	p2.size = Vector3(0.9, 0.8, 0.25)
	p2.material = m2
	chevron.mesh = p2
	chevron.rotation.z = PI
	marcador.add_child(chevron)

	# Faro: columna de luz que se ve de lejos sobre el objetivo actual.
	faro = MeshInstance3D.new()
	faro.name = "FaroObjetivo"
	var col: CylinderMesh = CylinderMesh.new()
	col.top_radius = 0.35
	col.bottom_radius = 0.7
	col.height = 30.0
	col.radial_segments = 12
	col.rings = 1
	col.cap_top = false
	col.cap_bottom = false
	var mf: StandardMaterial3D = StandardMaterial3D.new()
	mf.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mf.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mf.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mf.cull_mode = BaseMaterial3D.CULL_DISABLED
	mf.albedo_color = Color(1.0, 0.85, 0.25, 0.28)
	col.material = mf
	faro.mesh = col
	faro.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(faro)


func _objetivo_guia() -> Node3D:
	var p: Dictionary = paso_actual()
	if p.is_empty() or not p.has("guia"):
		return null
	var objetivo: Variant = (p["guia"] as Callable).call()
	return objetivo as Node3D if objetivo is Node3D and is_instance_valid(objetivo) else null


## Tarea más cercana: estación si el inventario está lleno o no hay carga;
## si no, focos, enemigos y residuos pendientes.
func objetivo_tareas(extra: Array = []) -> Node3D:
	var inventario: Array = jugador.get("inventario")
	if bool(jugador.call("inventario_lleno")) or float(jugador.get("carga")) < float(jugador.get("costo_disparo")):
		return estacion_cercana()
	var candidatos: Array = extra.duplicate()
	for f in focos_obligatorios():
		if not f.call("esta_limpio"):
			candidatos.append(f)
	for m in enemigos:
		if not m.call("esta_neutralizado") and m.is_visible_in_tree():
			candidatos.append(m)
	candidatos.append_array(residuos_en_suelo())
	if candidatos.is_empty() and not inventario.is_empty():
		return estacion_cercana()
	return mas_cercano(candidatos)


func estacion_cercana() -> Node3D:
	return mas_cercano(estaciones)


func mas_cercano(lista: Array) -> Node3D:
	var mejor: Node3D = null
	var mejor_d: float = INF
	for n in lista:
		var n3: Node3D = n as Node3D
		if n3 == null or not is_instance_valid(n3):
			continue
		var d: float = n3.global_position.distance_squared_to(jugador.global_position)
		if d < mejor_d:
			mejor_d = d
			mejor = n3
	return mejor


func _actualizar_guias(delta: float) -> void:
	var objetivo: Node3D = _objetivo_guia()
	var ver: bool = objetivo != null and _empezo and not bool(jugador.get("bloqueado"))
	if not ver:
		hud.set_distancia_objetivo(-1.0)
		flecha.visible = false
		marcador.visible = false
		faro.visible = false
		hud.set_indicador_borde(false)
		return
	var destino: Vector3 = objetivo.global_position
	var hacia: Vector3 = destino - jugador.global_position
	hacia.y = 0.0
	var distancia: float = hacia.length()
	# La flecha grande del suelo se elimina para no duplicar la guía visual.
	flecha.visible = false
	# Los residuos ya tienen su propio marcador; no superponer el prisma amarillo.
	var es_residuo: bool = objetivo.is_in_group("residuo")
	marcador.visible = not es_residuo
	var alto: float = 3.6 if objetivo.is_in_group("foco") or objetivo.is_in_group("estacion") or objetivo.is_in_group("baliza") else 2.6
	marcador.global_position = destino + Vector3(0, alto + sin(Time.get_ticks_msec() * 0.005) * 0.25, 0)
	marcador.rotation.y += delta * 2.0
	faro.visible = distancia > 6.0 and not es_residuo
	faro.global_position = Vector3(destino.x, destino.y + 15.0, destino.z)
	hud.set_distancia_objetivo(distancia)
	# La flecha pequeña ahora va alrededor del Guardián, no en el borde de la pantalla.
	var vista: Rect2 = get_viewport().get_visible_rect()
	var origen3: Vector3 = jugador.global_position + Vector3.UP * 1.0
	var punto3: Vector3 = destino + Vector3.UP * 1.0
	var origen_pantalla: Vector2 = camara.unproject_position(origen3)
	var pantalla: Vector2 = camara.unproject_position(punto3)
	var detras: bool = camara.is_position_behind(punto3)
	var dir: Vector2 = pantalla - origen_pantalla
	if detras:
		dir = -dir
	if dir.length_squared() < 1.0:
		dir = Vector2.RIGHT
	dir = dir.normalized()
	var radio: float = 66.0
	var pos_icono: Vector2 = origen_pantalla + dir * radio
	var margen_icono: Vector2 = Vector2(30, 30)
	pos_icono.x = clampf(pos_icono.x, margen_icono.x, vista.size.x - margen_icono.x)
	pos_icono.y = clampf(pos_icono.y, margen_icono.y, vista.size.y - margen_icono.y)
	hud.set_indicador_borde(true, pos_icono, dir.angle(), distancia)


## Si el Guardián queda detrás de un objeto alto, el objeto se vuelve
## parcialmente transparente (GDD 8.1).
func _ocultar_obstaculos() -> void:
	var hasta: Vector3 = jugador.global_position + Vector3.UP * 0.9
	var desde := camara.project_ray_origin(camara.unproject_position(hasta))
	var excluir: Array[RID] = [jugador.get_rid()]
	var encontrados: Dictionary = {}
	var consulta: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(desde, hasta)
	for i in range(4):
		consulta.exclude = excluir
		var choque: Dictionary = get_world_3d().direct_space_state.intersect_ray(consulta)
		if choque.is_empty():
			break
		var cuerpo: Node = choque["collider"] as Node
		excluir.append(choque["rid"])
		if cuerpo.is_in_group("no_transparentar"):
			continue
		var raiz: Node3D = cuerpo.get_parent() as Node3D if cuerpo.name == "CuerpoPrincipal" or cuerpo.name == "CuerpoFisico" or cuerpo.name.begins_with("Barrera") else cuerpo as Node3D
		if raiz != null:
			encontrados[raiz] = true
	for par in _altos_sin_colision:
		if not is_instance_valid(par[0]) or not par[0].is_visible_in_tree():
			continue
		var caja: AABB = par[1]
		if caja.has_point(desde) or caja.intersects_segment(desde, hasta):
			encontrados[par[0]] = true
	for nodo in _ocultos.keys():
		if not encontrados.has(nodo) and is_instance_valid(nodo):
			_transparencia(nodo, 0.0)
			_ocultos.erase(nodo)
	for nodo in encontrados.keys():
		if not _ocultos.has(nodo):
			_transparencia(nodo, 0.78)
			_ocultos[nodo] = true


func _registrar_altos_sin_colision() -> void:
	var candidatos: Array[Node] = []
	for grupo in ["03_ParqueYVegetacion", "05_Edificios", "04_MobiliarioUrbano"]:
		var carpeta := get_node_or_null(NodePath(grupo))
		if carpeta == null:
			continue
		for objeto in carpeta.get_children():
			var edificio: bool = grupo == "05_Edificios"
			if edificio or grupo == "03_ParqueYVegetacion":
				candidatos.append(objeto)
			if edificio or objeto.name.begins_with("Valla") or objeto.name.begins_with("Verja") or objeto.name.begins_with("Poste") or objeto.name.begins_with("Arbol"):
				_colision_del_modelo(objeto)
	for hijo in candidatos:
		var caja: AABB = AABB()
		var primero: bool = true
		var pila: Array[Node] = [hijo]
		while not pila.is_empty():
			var n: Node = pila.pop_back()
			if n is MeshInstance3D:
				var mi: MeshInstance3D = n as MeshInstance3D
				var c: AABB = mi.global_transform * mi.get_aabb()
				caja = c if primero else caja.merge(c)
				primero = false
			for h in n.get_children():
				pila.append(h)
		if not primero and (caja.size.y > 2.5 or hijo.name.begins_with("Arbol") or hijo.get_parent().name == "05_Edificios"):
			_altos_sin_colision.append([hijo, caja])


## Hornea la escala y orientación de cada FBX en las caras del cuerpo estático.
func _colision_del_modelo(objeto: Node3D) -> void:
	if objeto.has_node("ColisionModelo"):
		return
	var caras := PackedVector3Array()
	var mallas: Array[Node] = objeto.find_children("*", "MeshInstance3D", true, false)
	if objeto is MeshInstance3D:
		mallas.push_front(objeto)
	for nodo in mallas:
		var malla := nodo as MeshInstance3D
		if malla.mesh != null and malla.is_visible_in_tree():
			caras.append_array(malla.global_transform * malla.mesh.get_faces())
	if caras.is_empty():
		return
	var cuerpo := StaticBody3D.new()
	cuerpo.name = "ColisionModelo"
	objeto.add_child(cuerpo)
	cuerpo.top_level = true
	cuerpo.global_transform = Transform3D.IDENTITY
	cuerpo.add_to_group("no_transparentar")
	var forma := ConcavePolygonShape3D.new()
	forma.backface_collision = true
	forma.set_faces(caras)
	var colision := CollisionShape3D.new()
	colision.shape = forma
	cuerpo.add_child(colision)


func _transparencia(raiz: Node, valor: float) -> void:
	# El renderizador Compatibility (web) no aplica GeometryInstance3D.transparency,
	# así que se cambian temporalmente los materiales por copias semitransparentes.
	var pila: Array[Node] = [raiz]
	while not pila.is_empty():
		var n: Node = pila.pop_back()
		for h in n.get_children():
			pila.append(h)
		if not (n is MeshInstance3D):
			continue
		var mi: MeshInstance3D = n as MeshInstance3D
		if mi.mesh == null or mi.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY:
			continue
		if valor>0.0:preload("res://Scripts/Sistemas/Render/lotes_repetidos.gd").separar(mi,true)
		if valor>0.0:preload("res://Scripts/Sistemas/Render/articulaciones_agrupadas.gd").separar(mi,true)
		if valor > 0.0:
			if mi.has_meta("mats_originales"):
				continue
			if mi.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
				var sombra := MeshInstance3D.new()
				sombra.name = "SombraOclusion"
				sombra.mesh = mi.mesh
				sombra.layers = mi.layers
				sombra.material_override = mi.material_override
				for superficie in range(mi.mesh.get_surface_count()):
					sombra.set_surface_override_material(superficie, mi.get_surface_override_material(superficie))
				sombra.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
				mi.add_child(sombra)
				mi.set_meta("sombra_original", mi.cast_shadow)
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var originales: Array = []
			for i in range(mi.mesh.get_surface_count()):
				originales.append(mi.get_surface_override_material(i))
				var base: Material = mi.get_active_material(i)
				if base is BaseMaterial3D:
					var copia: BaseMaterial3D = base.duplicate() as BaseMaterial3D
					copia.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
					copia.albedo_color.a = 1.0 - valor
					copia.cull_mode = BaseMaterial3D.CULL_BACK
					mi.set_surface_override_material(i, copia)
			mi.set_meta("mats_originales", originales)
		elif mi.has_meta("mats_originales"):
			if mi.has_meta("sombra_original"):
				mi.cast_shadow = mi.get_meta("sombra_original")
				mi.remove_meta("sombra_original")
				var sombra := mi.get_node("SombraOclusion")
				mi.remove_child(sombra)
				sombra.queue_free()
			var originales2: Array = mi.get_meta("mats_originales")
			for i in range(mini(originales2.size(), mi.mesh.get_surface_count())):
				mi.set_surface_override_material(i, originales2[i])
			mi.remove_meta("mats_originales")
		if valor<=0.0:preload("res://Scripts/Sistemas/Render/lotes_repetidos.gd").separar(mi,false)
		if valor<=0.0:preload("res://Scripts/Sistemas/Render/articulaciones_agrupadas.gd").separar(mi,false)


# ================================================================== Eventos

func _al_limpiar_foco(foco: Node3D) -> void:
	var id: String = String(foco.get("id_foco"))
	var cantidad: int = Progreso.XP["zona_opcional"] if bool(foco.get("es_opcional")) else Progreso.XP["foco"]
	dar_xp("foco/" + id, cantidad)
	if bool(foco.get("es_opcional")):
		hud.mostrar_mensaje("¡Zona opcional restaurada!", 3.0)
	else:
		hud.mostrar_mensaje("¡Foco limpio! Recoge con E los residuos que soltó.", 3.0)
	_al_limpiar_foco_nivel(foco)
	_actualizar_todo()


func _al_neutralizar_enemigo(enemigo: Node3D) -> void:
	dar_xp("enemigo/" + String(enemigo.call("id_enemigo")), int(enemigo.call("xp_valor")))
	hud.mostrar_mensaje("¡%s limpio! Se desarmó en residuos reciclables." % String(enemigo.call("nombre_enemigo")), 3.0)
	_al_neutralizar_enemigo_nivel(enemigo)
	_actualizar_todo()


func _al_recoger_residuo(residuo: Node3D) -> void:
	var id: String = String(residuo.get("id_residuo"))
	if not id in recogidos:
		recogidos.append(id)


func _al_cambiar_inventario(inventario: Array) -> void:
	hud.set_inventario(inventario, int(jugador.get("capacidad_inventario")))
	if bool(jugador.call("inventario_lleno")):
		hud.mostrar_mensaje("Inventario lleno: lleva los residuos a una estación de reciclaje.", 3.5)


func _abrir_clasificacion(est: Node3D) -> void:
	hud.abrir_clasificacion(jugador, est)


func _al_clasificar(item: Dictionary, correcto: bool) -> void:
	if not correcto:
		return
	clasificados += 1
	var cat: String = CatalogoResiduos.categoria_de(String(item["tipo"]))
	materiales[cat] = int(materiales.get(cat, 0)) + 1
	var id_clasificacion: String = "clas/" + String(item["id"])
	if (id_nivel().begins_with("1-") or id_nivel().begins_with("2-")) and not Progreso.ya_recompensado(id_nivel() + "/" + id_clasificacion):
		Progreso.sumar_monedas("nitrogeno", 1)
	dar_xp(id_clasificacion, Progreso.XP["clasificar"])
	_al_clasificar_nivel(item)
	_actualizar_todo()


func _al_activar_baliza(b: Node3D) -> void:
	baliza_actual = b
	dar_xp("baliza/" + String(b.get("id_baliza")), Progreso.XP["baliza"])
	guardar_checkpoint()
	hud.mostrar_mensaje("Baliza activada: progreso guardado y municiones recargadas.", 3.5)
	_al_activar_baliza_nivel(b)
	_actualizar_todo()


func _al_recolectar(objeto: Node3D) -> void:
	var clase: String = String(objeto.get("clase"))
	var id: String = String(objeto.get("id_objeto"))
	match clase:
		"ecodato":
			Progreso.registrar_ecodato(id)
			hud.mostrar_ecodato(String(objeto.get("titulo")), String(objeto.get("texto")))
		"moneda":
			monedas_tomadas.append(id)
		"capsula":
			capsulas_tomadas.append(id)
			hud.mostrar_mensaje("Cápsula de reparación: +2 de vida.", 2.5)
	_actualizar_todo()


func _al_cambiar_monedas(tipo: String, cantidad: int) -> void:
	if tipo == "nitrogeno":
		hud.set_monedas(cantidad)


func dar_xp(id: String, cantidad: int) -> void:
	xp_nivel += Progreso.dar_xp(id_nivel() + "/" + id, cantidad)
	hud.set_xp(Progreso.xp_total(), xp_nivel)


# ================================================================== Restauración

func _tareas_totales() -> int:
	var total: int = 0
	var residuos_totales: int = _residuos_extra_totales()
	for f in focos:
		total += 1
		residuos_totales += (f.get("residuos") as Array).size()
	for m in enemigos:
		total += 1
		residuos_totales += (m.get("residuos") as Array).size()
	return total + residuos_totales + int(_tareas_extra()[1])


func _tareas_hechas() -> int:
	return clasificados + enemigos_neutralizados() + focos_limpios(focos) + int(_tareas_extra()[0])


func _porcentaje_restauracion() -> int:
	var total: int = _tareas_totales()
	if total == 0:
		return 100
	return mini(100, int(round(100.0 * float(_tareas_hechas()) / float(total))))


## El escenario empieza apagado y recupera color con cada tarea (GDD 9.6).
func _actualizar_color_mundo() -> void:
	if _entorno == null:
		return
	var p: float = float(_porcentaje_restauracion()) / 100.0
	_entorno.adjustment_enabled = true
	var t: Tween = create_tween()
	t.tween_property(_entorno, "adjustment_saturation", lerpf(0.6, 1.05, p), 1.2)
	_entorno.fog_enabled = true
	_entorno.fog_light_color = Color(0.62, 0.6, 0.55)
	t.parallel().tween_property(_entorno, "fog_density", lerpf(0.006, 0.0, p), 1.2)


func _florecer() -> void:
	var arbol_escena: PackedScene = load("res://Assets/Mundo 1/Vegetacion/Arbol.fbx")
	var i: int = 0
	for punto in _puntos_florecer():
		var arbol: Node3D = arbol_escena.instantiate() as Node3D
		juego.add_child(arbol)
		arbol.global_position = punto + Vector3(0, 0.4, 0)
		arbol.scale = Vector3.ONE * 0.01
		var t: Tween = create_tween()
		t.tween_interval(0.15 * i)
		t.tween_property(arbol, "scale", Vector3.ONE, 0.8).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
		t.finished.connect(func():
			_colision_del_modelo(arbol)
		)
		i += 1
	if _entorno != null:
		var t2: Tween = create_tween()
		t2.tween_property(_entorno, "adjustment_saturation", 1.15, 1.5)
		t2.parallel().tween_property(_entorno, "fog_density", 0.0, 1.5)


# ================================================================== Baliza y reaparición

func guardar_checkpoint() -> void:
	if baliza_actual == null:
		return
	var estado: Dictionary = {
		"focos": [], "enemigos": [], "recogidos": recogidos.duplicate(),
		"clasificados": clasificados, "materiales": materiales.duplicate(),
		"inventario": (jugador.get("inventario") as Array).duplicate(true),
		"monedas": monedas_tomadas.duplicate(), "capsulas": capsulas_tomadas.duplicate(),
		"xp_nivel": xp_nivel, "hizo": hizo.duplicate(), "balizas": [],
		"extra": _estado_extra(),
	}
	for f in focos:
		if f.call("esta_limpio"):
			estado["focos"].append(String(f.get("id_foco")))
	for m in enemigos:
		if m.call("esta_neutralizado"):
			estado["enemigos"].append(String(m.call("id_enemigo")))
	for b in balizas:
		if bool(b.get("activa")):
			estado["balizas"].append(String(b.get("id_baliza")))
	Progreso.guardar_checkpoint(id_nivel(), String(baliza_actual.get("id_baliza")), estado)


func _restaurar_baliza() -> bool:
	if not Progreso.reanudar_desde_baliza:
		return false
	Progreso.reanudar_desde_baliza = false
	var cp: Dictionary = Progreso.checkpoint_de(id_nivel())
	if cp.is_empty() or balizas.is_empty():
		return false
	var estado: Dictionary = cp.get("estado", {})
	recogidos = estado.get("recogidos", [])
	clasificados = int(estado.get("clasificados", 0))
	materiales = estado.get("materiales", {})
	monedas_tomadas = estado.get("monedas", [])
	capsulas_tomadas = estado.get("capsulas", [])
	xp_nivel = int(estado.get("xp_nivel", 0))
	hizo = estado.get("hizo", {})
	var ya: Array = recogidos.duplicate()
	for f in focos:
		if String(f.get("id_foco")) in estado.get("focos", []):
			f.call("restaurar_limpio", ya)
	# Compatibilidad con guardados anteriores ("mugrines").
	var neutralizados: Array = estado.get("enemigos", estado.get("mugrines", []))
	for m in enemigos:
		if String(m.call("id_enemigo")) in neutralizados:
			m.call("restaurar_neutralizado", ya)
	for r in get_tree().get_nodes_in_group("recolectable"):
		var id: String = String(r.get("id_objeto"))
		if id in monedas_tomadas or id in capsulas_tomadas:
			r.call("retirar", false)
	var inventario: Array = jugador.get("inventario")
	inventario.clear()
	for item in estado.get("inventario", []):
		inventario.append(item)
	var activas: Array = estado.get("balizas", [cp.get("baliza", "")])
	for b in balizas:
		if String(b.get("id_baliza")) in activas:
			b.call("encender", false)
		if String(b.get("id_baliza")) == String(cp.get("baliza", "")):
			baliza_actual = b
	if baliza_actual == null:
		baliza_actual = balizas[0]
		baliza_actual.call("encender", false)
	_restaurar_extra(estado.get("extra", {}))
	jugador.call("reaparecer", baliza_actual.call("punto_reaparicion"))
	if id_nivel().left(2) in ["1-", "2-", "3-"]:
		jugador.call("recargar_todo")
	return true


func _preparar_ecodatos() -> void:
	# Los EcoDatos encontrados en otra partida no vuelven a aparecer.
	for e in ecodatos:
		if Progreso.tiene_ecodato(String(e.get("id_objeto"))):
			e.call("retirar", false)


func _al_ser_derrotado() -> void:
	Sonidos.reproducir("derrota")
	await get_tree().create_timer(0.8).timeout
	hud.mostrar_derrota(baliza_actual != null)


func punto_reaparicion() -> Vector3:
	if baliza_actual != null:
		return baliza_actual.call("punto_reaparicion")
	return punto_inicio


func _reaparecer() -> void:
	jugador.call("reaparecer", punto_reaparicion())
	# Los enemigos pueden volver a su punto de patrulla.
	for m in enemigos:
		m.call("reiniciar_posicion")
	for bola in get_tree().get_nodes_in_group("proyectil_enemigo"):
		bola.queue_free()
	_al_reaparecer_nivel()
	hud.mostrar_mensaje("¡De vuelta! Los objetivos que cumpliste se conservan.", 3.0)


func _reiniciar_desde_baliza() -> void:
	Progreso.reanudar_desde_baliza = not Progreso.checkpoint_de(id_nivel()).is_empty()
	get_tree().paused = false
	NavegacionGuardian.ir(get_tree().current_scene.scene_file_path,false)


# ================================================================== Cierre

func _al_llegar_salida() -> void:
	terminar_nivel()


func terminar_nivel(xp_cierre: int = -1) -> void:
	if terminado:
		return
	terminado = true
	hud.menu_final_abierto = true
	paso = pasos.size()
	_actualizar_todo()
	flecha.visible = false
	marcador.visible = false
	faro.visible = false
	hud.set_indicador_borde(false)
	hud.set_distancia_objetivo(-1.0)
	Sonidos.reproducir("victoria")
	dar_xp("completar", Progreso.XP["nivel"] if xp_cierre < 0 else xp_cierre)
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
		"xp_faltante": Progreso.xp_faltante(id_sig) if siguiente != "" else 0,
		"hay_siguiente": siguiente != "",
		"texto_siguiente": "Ir al Mundo 2" if id_sig == "2-1" else "Siguiente nivel",
	})


func _id_de_escena(ruta: String) -> String:
	return NavegacionGuardian.id_de_ruta(ruta)

func _repetir() -> void:
	Progreso.reanudar_desde_baliza = false
	get_tree().paused = false
	NavegacionGuardian.ir(get_tree().current_scene.scene_file_path,false)


func _ir_siguiente() -> void:
	get_tree().paused = false
	var siguiente: String = siguiente_nivel()
	if siguiente != "" and Progreso.nivel_desbloqueado(_id_de_escena(siguiente)):
		Progreso.reanudar_desde_baliza = false
		NavegacionGuardian.ir(siguiente)
	else:
		_volver_niveles()


func _volver_niveles() -> void:
	get_tree().paused = false
	NavegacionGuardian.ir("res://Scenes/niveles_mundo_1.tscn")
