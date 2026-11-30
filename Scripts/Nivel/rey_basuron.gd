extends Node3D
## Rey Basurón, jefe del Mundo 1 (GDD 6.4 y 9.4). Barra: "Contaminación".
##  Fase 1: limpiar las placas de su armadura mientras lanza bolas que ensucian.
##  Fase 2: un escudo lo protege; convoca Mugrines y un Ala-Sucia. Clasificar
##          sus seis residuos carga la compactadora, que se activa con E.
##  Fase 3: tres ciclos: limpiar un núcleo expuesto y clasificar lo que suelta,
##          con ráfagas y ondas de impacto más frecuentes.
##  Cierre: se desarma en materiales reciclables.

signal fase_cambiada(fase: int)
signal contaminacion_cambiada(valor: float, texto: String)
signal refuerzo_creado(enemigo: Node3D)
signal derrotado

@export var clasificaciones_escudo: int = 6
@export var clasificaciones_por_ciclo: int = 2
@export var intervalo_ataque_f1: float = 2.6
@export var intervalo_ataque_f3: float = 1.85

const VISUAL = preload("res://Scripts/Sistemas/visual_ajustable.gd")
const ESCENA_BOLA: PackedScene = preload("res://Scenes/Objetos/bola_mugrin.tscn")
const ESCENA_RESIDUO: PackedScene = preload("res://Scenes/Objetos/residuo.tscn")
const ESCENA_MUGRIN: PackedScene = preload("res://Scenes/Objetos/mugrin.tscn")
const ESCENA_ALA: PackedScene = preload("res://Scenes/Objetos/ala_sucia_nivel2.tscn")
const RESIDUOS_NUCLEO: Array = [["botella_plastico", "lata"], ["caja_carton", "botella_vidrio"], ["resto_manzana", "periodico"]]

var fase: int = 0                 # 0 dormido, 1-3 fases, 4 derrotado
var ciclo: int = 0                # fase 3: 0..2
var clasificados_fase: int = 0
var nucleo_limpio: bool = false
var tiempo_ataque: float = 2.0
var refuerzos: Array[Node3D] = []
var jugador: Node3D
var _limites: AABB = AABB(Vector3(-3.9, 0, -1.4), Vector3(7.8, 4.1, 2.8))
var _caras: PackedVector3Array = PackedVector3Array()
var _escudo_base: Vector3 = Vector3(4.4, 2.8, 2.5)
var _tiempo_visual: float = 0.0
var _impacto: float = 0.0
var _ataque: int = 0
var _numero_ataque: int = 0
var _recuperacion: float = 0.0
var _anillo: MeshInstance3D
var _anillo_material: StandardMaterial3D
const RADIO_GOLPE: float = 6.2
const ANTICIPO: float = 0.85

@onready var cuerpo_visual: Node3D = $Visual
@onready var placas: Node3D = $Placas
@onready var nucleos: Node3D = $Nucleos
@onready var escudo: Node3D = $Escudo
@onready var aviso: Label3D = $Aviso


func _ready() -> void:
	add_to_group("jefe")
	escudo.visible = false
	aviso.visible = false
	_ajustar_al_modelo()
	_crear_aviso_suelo()
	for p in placas.get_children():
		p.connect("limpiada", _al_limpiar_placa)
		p.connect("golpeada", _al_golpear_parte)
		p.call("set_activa", false)
	for n in nucleos.get_children():
		n.connect("limpiada", _al_limpiar_nucleo)
		n.connect("golpeada", _al_golpear_parte)
		n.call("set_activa", false)


# ------------------------------------------------------------------ Ajuste del FBX

func _ajustar_al_modelo() -> void:
	var caja: AABB = VISUAL.limites(cuerpo_visual)
	if caja.size.length_squared() > 0.01:
		_limites = caja
	for nodo in cuerpo_visual.find_children("*", "MeshInstance3D", true, false):
		var malla: MeshInstance3D = nodo as MeshInstance3D
		if malla.mesh == null:
			continue
		var tr: Transform3D = global_transform.affine_inverse() * malla.global_transform
		for v in malla.mesh.get_faces():
			_caras.append(tr * v)
	var col: CollisionShape3D = $CuerpoFisico/Colision
	if not _caras.is_empty():
		var forma: ConcavePolygonShape3D = ConcavePolygonShape3D.new()
		forma.backface_collision = true
		forma.set_faces(_caras)
		col.position = Vector3.ZERO
		col.shape = forma
	else:
		var caja_fisica: BoxShape3D = BoxShape3D.new()
		caja_fisica.size = _limites.size
		col.position = _limites.get_center()
		col.shape = caja_fisica
	# Puntos en los paneles del contenedor y en los brazos, sin tapar los ojos.
	var ubicaciones: Array[Vector2] = [Vector2(-0.17, 0.36), Vector2(0.17, 0.36), Vector2(-0.36, 0.43), Vector2(0.36, 0.43), Vector2(-0.15, 0.60), Vector2(0.15, 0.60)]
	for i in range(placas.get_child_count()):
		var p: Node3D = placas.get_child(i) as Node3D
		p.position = _punto_frontal(ubicaciones[i], 0.26)
	var centros: Array[Vector2] = [Vector2(0, 0.49), Vector2(-0.23, 0.54), Vector2(0.23, 0.54)]
	for i in range(nucleos.get_child_count()):
		var n: Node3D = nucleos.get_child(i) as Node3D
		n.position = _punto_frontal(centros[i], 0.30)
	_escudo_base = _limites.size * 0.5 + Vector3(0.6, 0.75, 0.7)
	escudo.position = _limites.get_center()
	escudo.scale = _escudo_base
	aviso.position = Vector3(0, _limites.end.y + 0.7, 0)
	# La geometría solo se necesita para ajustar los objetivos al iniciar.
	_caras.clear()


func _punto_frontal(uv: Vector2, separacion: float) -> Vector3:
	var x: float = _limites.get_center().x + uv.x * _limites.size.x
	var y: float = _limites.position.y + uv.y * _limites.size.y
	var origen: Vector3 = Vector3(x, y, _limites.end.z + 3.0)
	var frente: float = -INF
	for i in range(0, _caras.size() - 2, 3):
		var cruce: Variant = Geometry3D.ray_intersects_triangle(origen, Vector3.FORWARD, _caras[i], _caras[i + 1], _caras[i + 2])
		if cruce is Vector3:
			frente = maxf(frente, (cruce as Vector3).z)
	if frente == -INF:
		frente = _limites.end.z
	return Vector3(x, y, frente + separacion)


func _al_golpear_parte(_parte: Node3D) -> void:
	_destello()


# ------------------------------------------------------------------ Fases

func empezar(desde_fase: int = 1) -> void:
	jugador = get_tree().get_first_node_in_group("jugador") as Node3D
	if desde_fase <= 1:
		_fase_1()
	elif desde_fase == 2:
		for p in placas.get_children():
			p.call("limpiar", false)
		_fase_2()
	else:
		for p in placas.get_children():
			p.call("limpiar", false)
		_fase_3()


func _fase_1() -> void:
	fase = 1
	_reiniciar_ataque(2.5)
	for p in placas.get_children():
		p.call("set_activa", true)
	fase_cambiada.emit(1)
	_emitir()


func _fase_2() -> void:
	fase = 2
	clasificados_fase = 0
	escudo.visible = true
	_reiniciar_ataque(2.5)
	escudo.scale = _escudo_base * 0.1
	create_tween().tween_property(escudo, "scale", _escudo_base, 0.6).set_trans(Tween.TRANS_BACK)
	Sonidos.reproducir("baliza", -2.0, 0.6)
	_convocar()
	fase_cambiada.emit(2)
	_emitir()


func _fase_3() -> void:
	fase = 3
	ciclo = 0
	escudo.visible = false
	_reiniciar_ataque(3.0)
	_abrir_ciclo()
	fase_cambiada.emit(3)
	_emitir()


func _abrir_ciclo() -> void:
	nucleo_limpio = false
	clasificados_fase = 0
	var n: Node3D = nucleos.get_child(ciclo) as Node3D
	n.call("set_activa", true)
	_emitir()


func _convocar() -> void:
	var puntos: Array[Vector3] = [Vector3(-12, 0, 5), Vector3(12, 0, 5)]
	var padre: Node = get_parent()
	for i in range(puntos.size()):
		var m: Node3D = ESCENA_MUGRIN.instantiate() as Node3D
		m.set("id_mugrin", "RB_MG%d" % (i + 1))
		m.set("residuos", Array(["botella_plastico", "caja_carton"] if i == 0 else ["lata", "resto_manzana"], TYPE_STRING, "", null))
		m.set("puntos_patrulla", Array([Vector3(-2, 0, 0), Vector3(2, 0, 0)], TYPE_VECTOR3, "", null))
		# Se posiciona antes de entrar al árbol: su _ready guarda el punto de origen.
		var punto: Vector3 = global_position + puntos[i]
		punto.y = 0.05
		m.position = (padre as Node3D).to_local(punto)
		padre.add_child(m)
		refuerzos.append(m)
		refuerzo_creado.emit(m)
	var a: Node3D = ESCENA_ALA.instantiate() as Node3D
	a.set("id_ala", "RB_AS1")
	a.set("radio_vuelo", 6.0)
	a.set("radio_zona", 14.0)
	a.set("residuos", Array(["periodico", "botella_vidrio"], TYPE_STRING, "", null))
	a.position = (padre as Node3D).to_local(Vector3(global_position.x, 0.05, global_position.z + 7.0))
	padre.add_child(a)
	refuerzos.append(a)
	refuerzo_creado.emit(a)


# ------------------------------------------------------------------ Eventos

func _al_limpiar_placa(_placa: Node3D) -> void:
	_destello()
	_emitir()
	if _placas_limpias() >= placas.get_child_count():
		_fase_2()


func _al_limpiar_nucleo(_nucleo: Node3D) -> void:
	_destello()
	nucleo_limpio = true
	_soltar_residuos(RESIDUOS_NUCLEO[ciclo], "RB_c%d" % ciclo)
	_emitir()


## Lo llama el nivel por cada residuo bien clasificado.
func compactadora_lista() -> bool:
	return fase == 2 and clasificados_fase >= clasificaciones_escudo and refuerzos_pendientes().is_empty()

func romper_escudo() -> void:
	if compactadora_lista():
		_fase_3()

func registrar_clasificacion(id: String) -> void:
	if fase == 2 and (id.begins_with("RB_MG") or id.begins_with("RB_AS")):
		clasificados_fase = mini(clasificaciones_escudo, clasificados_fase + 1)
		_emitir()
	elif fase == 3 and nucleo_limpio and id.begins_with("RB_c%d_" % ciclo):
		clasificados_fase += 1
		_emitir()
		if clasificados_fase >= clasificaciones_por_ciclo:
			ciclo += 1
			if ciclo >= nucleos.get_child_count():
				_derrotar()
			else:
				Sonidos.reproducir("foco_limpio", -2.0, 0.8)
				_abrir_ciclo()


func _derrotar() -> void:
	if fase == 4:
		return
	fase = 4
	escudo.visible = false
	aviso.visible = false
	_anillo.visible = false
	_emitir()
	for p in placas.get_children() + nucleos.get_children():
		p.call("set_activa", false)
	var cuerpo_fisico: Node = get_node_or_null("CuerpoFisico")
	if cuerpo_fisico != null:
		cuerpo_fisico.queue_free()
	for bola in get_tree().get_nodes_in_group("proyectil_enemigo"):
		bola.queue_free()
	for r in refuerzos:
		if is_instance_valid(r) and not bool(r.call("esta_neutralizado")):
			r.call("restaurar_neutralizado", [])
	# Congelar la pose y avisar al nivel: la caída empieza tras el enfoque.
	derrotado.emit()


func animar_derrota(cam: Camera3D) -> void:
	# Animación procedural del FBX sin esqueleto, exclusiva del final.
	var reposo: Vector3 = Vector3.ZERO
	var grito: Tween = create_tween().set_trans(Tween.TRANS_SINE)
	grito.tween_property(cuerpo_visual, "rotation", Vector3(-0.30, 0.0, 0.10), 0.45)
	grito.parallel().tween_property(cuerpo_visual, "position", Vector3(0, 0.35, 0), 0.45)
	await grito.finished
	Sonidos.reproducir("rugido_basuron", 2.0, 0.82)
	_sacudir_camara(cam, 0.16, 0.65)
	var temblor: Tween = create_tween()
	for i in range(6):
		temblor.tween_property(cuerpo_visual, "rotation:z", 0.10 if i % 2 == 0 else -0.10, 0.09)
	await temblor.finished
	for i in range(2):
		var lado: float = -1.0 if i == 0 else 1.0
		var pisoton: Tween = create_tween().set_trans(Tween.TRANS_SINE)
		pisoton.tween_property(cuerpo_visual, "position", Vector3(lado * 0.16, 0.62, 0), 0.30)
		pisoton.parallel().tween_property(cuerpo_visual, "rotation", Vector3(-0.12, 0, lado * 0.16), 0.30)
		pisoton.tween_property(cuerpo_visual, "position", reposo, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		pisoton.parallel().tween_property(cuerpo_visual, "rotation", Vector3(0.14, 0, -lado * 0.06), 0.16)
		await pisoton.finished
		Sonidos.reproducir("impacto", 3.0, 0.62)
		_onda_final(Color(1.0, 0.71, 0.28, 0.8), 0.55)
		await _sacudir_camara(cam, 0.24, 0.38).finished
	var caida: Tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	caida.tween_property(cuerpo_visual, "rotation", Vector3(-0.08, 0, -0.16), 0.28)
	caida.tween_property(cuerpo_visual, "rotation", Vector3(-0.70, 0, -0.85), 0.68)
	caida.parallel().tween_property(cuerpo_visual, "position", Vector3(0, 0.15, -0.25), 0.68)
	await caida.finished
	Sonidos.reproducir("impacto", 3.0, 0.48)
	await _sacudir_camara(cam, 0.30, 0.40).finished
	# Estallido de fragmentos reciclables y destello verde, sin daño al jugador.
	Sonidos.reproducir("mugrin_desarmado", 3.0, 0.52)
	_fragmentos_derrota()
	_onda_final(Color(0.48, 1.0, 0.30, 0.95), 0.85)
	var desaparicion: Tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	desaparicion.tween_property(cuerpo_visual, "scale", Vector3.ONE * 0.01, 0.24)
	desaparicion.tween_callback(cuerpo_visual.hide)
	await _sacudir_camara(cam, 0.38, 0.65).finished
	await _hacer_brotar_flores()


func _sacudir_camara(cam: Camera3D, intensidad: float, duracion: float) -> Tween:
	var t: Tween = create_tween()
	var pasos: int = maxi(2, int(ceil(duracion / 0.055)))
	for i in range(pasos):
		var f: float = intensidad * (1.0 - float(i) / float(pasos))
		t.tween_property(cam, "h_offset", randf_range(-f, f), duracion / float(pasos))
		t.parallel().tween_property(cam, "v_offset", randf_range(-f, f), duracion / float(pasos))
	t.tween_property(cam, "h_offset", 0.0, 0.07)
	t.parallel().tween_property(cam, "v_offset", 0.0, 0.07)
	return t


func _onda_final(color: Color, duracion: float) -> void:
	var onda: MeshInstance3D = MeshInstance3D.new()
	var malla: TorusMesh = TorusMesh.new()
	malla.inner_radius = 0.85
	malla.outer_radius = 1.0
	malla.rings = 32
	malla.ring_segments = 6
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = color
	malla.material = mat
	onda.mesh = malla
	onda.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(onda)
	onda.position = Vector3(0, 0.12, 0)
	var t: Tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(onda, "scale", Vector3(5.5, 0.24, 5.5), duracion)
	t.parallel().tween_property(mat, "albedo_color:a", 0.0, duracion)
	t.tween_callback(onda.queue_free)


func _hacer_brotar_flores() -> void:
	# Flores low poly construidas con mallas compartidas, sin añadir colisiones.
	var jardin: Node3D = Node3D.new()
	jardin.name = "FloresDeRestauracion"
	add_child(jardin)
	var tallo: CylinderMesh = CylinderMesh.new()
	tallo.top_radius = 0.045
	tallo.bottom_radius = 0.065
	tallo.height = 0.55
	tallo.radial_segments = 5
	var verde: StandardMaterial3D = StandardMaterial3D.new()
	verde.albedo_color = Color(0.25, 0.64, 0.20)
	tallo.material = verde
	var petalos: Array[SphereMesh] = []
	for color in [Color(1.0, 0.40, 0.59), Color(1.0, 0.82, 0.18), Color(0.70, 0.52, 1.0), Color(0.95, 0.97, 0.85)]:
		var petalo: SphereMesh = SphereMesh.new()
		petalo.radius = 0.20
		petalo.height = 0.25
		petalo.radial_segments = 6
		petalo.rings = 3
		var material: StandardMaterial3D = StandardMaterial3D.new()
		material.albedo_color = color
		petalo.material = material
		petalos.append(petalo)
	var centro: SphereMesh = SphereMesh.new()
	centro.radius = 0.15
	centro.height = 0.18
	centro.radial_segments = 6
	centro.rings = 3
	var dorado: StandardMaterial3D = StandardMaterial3D.new()
	dorado.albedo_color = Color(1.0, 0.73, 0.15)
	centro.material = dorado
	var crecer: Tween = create_tween().set_parallel(true)
	for i in range(19):
		var flor: Node3D = Node3D.new()
		jardin.add_child(flor)
		var angulo: float = float(i) * 2.399963
		var radio: float = sqrt(float(i) / 18.0)
		flor.position = Vector3(cos(angulo) * radio * 3.4, 0.10, sin(angulo) * radio * 2.8)
		flor.rotation.y = angulo
		_agregar_malla_flor(flor, tallo, Vector3(0, 0.275, 0))
		for j in range(5):
			var a: float = TAU * float(j) / 5.0
			_agregar_malla_flor(flor, petalos[i % petalos.size()], Vector3(cos(a) * 0.18, 0.58, sin(a) * 0.18))
		_agregar_malla_flor(flor, centro, Vector3(0, 0.65, 0))
		flor.scale = Vector3.ONE * 0.01
		crecer.tween_property(flor, "scale", Vector3.ONE * randf_range(0.8, 1.4), 0.65).set_delay(float(i) * 0.055).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	Sonidos.reproducir("foco_limpio", 1.0, 1.2)
	await crecer.finished


func _agregar_malla_flor(padre: Node3D, malla: Mesh, posicion: Vector3) -> void:
	var instancia: MeshInstance3D = MeshInstance3D.new()
	instancia.mesh = malla
	padre.add_child(instancia)
	instancia.position = posicion


func _fragmentos_derrota() -> void:
	for color in [Color(0.32, 0.59, 0.35), Color(0.92, 0.68, 0.20), Color(0.52, 0.60, 0.65)]:
		var piezas: CPUParticles3D = CPUParticles3D.new()
		piezas.emitting = false
		piezas.one_shot = true
		piezas.amount = 20
		piezas.lifetime = 1.1
		piezas.explosiveness = 1.0
		piezas.direction = Vector3.UP
		piezas.spread = 80.0
		piezas.initial_velocity_min = 3.0
		piezas.initial_velocity_max = 9.0
		piezas.gravity = Vector3(0, -14, 0)
		piezas.angular_velocity_min = -180.0
		piezas.angular_velocity_max = 180.0
		var malla: BoxMesh = BoxMesh.new()
		malla.size = Vector3(0.23, 0.20, 0.27)
		var mat: StandardMaterial3D = StandardMaterial3D.new()
		mat.albedo_color = color
		malla.material = mat
		piezas.mesh = malla
		add_child(piezas)
		piezas.position = to_local(cuerpo_visual.to_global(_limites.get_center()))
		piezas.restart()
		piezas.emitting = true
		get_tree().create_timer(1.5).timeout.connect(piezas.queue_free)


func _destello() -> void:
	_impacto = 0.22


func _soltar_residuos(tipos: Array, prefijo: String) -> void:
	var padre: Node = get_parent()
	for i in range(tipos.size()):
		var r: Node3D = ESCENA_RESIDUO.instantiate() as Node3D
		r.set("tipo", tipos[i])
		r.set("id_residuo", "%s_r%d" % [prefijo, i])
		r.add_to_group("residuo_del_jefe")
		# Los dos residuos aparecen a ambos lados, fuera de la tarima de 9 x 9.
		var lado: float = -1.0 if i % 2 == 0 else 1.0
		var punto: Vector3 = global_position + Vector3(lado * 12.0, 0, 4.0)
		punto.y = 0.08
		r.position = (padre as Node3D).to_local(punto)
		padre.add_child(r)


# ------------------------------------------------------------------ Ataques

func _crear_aviso_suelo() -> void:
	_anillo = MeshInstance3D.new()
	_anillo.name = "AvisoImpacto"
	var toro: TorusMesh = TorusMesh.new()
	toro.inner_radius = RADIO_GOLPE - 0.17
	toro.outer_radius = RADIO_GOLPE
	toro.rings = 48
	toro.ring_segments = 6
	_anillo_material = StandardMaterial3D.new()
	_anillo_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_anillo_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_anillo_material.albedo_color = Color(1, 0.22, 0.07, 0.85)
	toro.material = _anillo_material
	_anillo.mesh = toro
	_anillo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_anillo)
	_anillo.position = Vector3(0, 0.09 - global_position.y, 0)
	_anillo.visible = false


func _reiniciar_ataque(espera: float) -> void:
	tiempo_ataque = espera
	_numero_ataque = 0
	_ataque = 0
	_recuperacion = 0.0
	aviso.visible = false
	_anillo.visible = false


func _physics_process(delta: float) -> void:
	if fase == 0 or fase == 4:
		return
	_tiempo_visual += delta
	_impacto = maxf(0.0, _impacto - delta)
	_recuperacion = maxf(0.0, _recuperacion - delta)
	var puede_atacar: bool = is_instance_valid(jugador) and not bool(jugador.get("muerto")) and not bool(jugador.get("bloqueado"))
	if fase == 2 or not puede_atacar:
		aviso.visible = false
		_anillo.visible = false
		if fase != 2:
			tiempo_ataque = maxf(tiempo_ataque, ANTICIPO + 0.2)
		_animar_pose(0.0)
		return
	tiempo_ataque -= delta
	var carga: float = clampf(1.0 - tiempo_ataque / ANTICIPO, 0.0, 1.0)
	aviso.visible = tiempo_ataque <= ANTICIPO
	if aviso.visible:
		aviso.text = "¡IMPACTO! ALÉJATE O SALTA" if _ataque == 1 else "¡LLUVIA DE BASURA!"
	_anillo.visible = aviso.visible and _ataque == 1
	if _anillo.visible:
		_anillo_material.albedo_color = Color(1, 0.22, 0.07, 0.56 + sin(_tiempo_visual * 19.0) * 0.28)
	if tiempo_ataque <= 0.0:
		aviso.visible = false
		_anillo.visible = false
		if _ataque == 1:
			_golpe_suelo()
		else:
			_lanzar()
		_recuperacion = 0.35
		_numero_ataque += 1
		# Alternar ataques; la fase final aumenta la frecuencia de impactos.
		_ataque = 1 if (_numero_ataque % (3 if fase == 1 else 2)) == 1 else 0
		tiempo_ataque = intervalo_ataque_f1 if fase == 1 else intervalo_ataque_f3
		carga = 0.0
	_animar_pose(carga)


func _animar_pose(carga: float) -> void:
	# El FBX es una única malla. Las partes y el cuerpo físico acompañan
	# la pose sin escalar los colliders ni alterar la posición del jefe.
	var oscilacion: float = sin(_tiempo_visual * 2.1)
	var balanceo: float = oscilacion * 0.022
	var inclinacion: float = -carga * 0.11
	var elevacion: float = 0.02 + absf(oscilacion) * 0.035 + carga * 0.12
	if _ataque == 1:
		inclinacion = -carga * 0.15
		elevacion += carga * 0.14
	if _recuperacion > 0.0:
		inclinacion += sin(_recuperacion / 0.35 * PI) * 0.11
	if _impacto > 0.0:
		balanceo += sin(_impacto * 65.0) * 0.035
	var pose: Transform3D = Transform3D(Basis.from_euler(Vector3(inclinacion, 0, balanceo)), Vector3(0, elevacion, 0))
	cuerpo_visual.transform = pose
	placas.transform = pose
	nucleos.transform = pose
	$CuerpoFisico.transform = pose


func _golpe_suelo() -> void:
	Sonidos.reproducir("impacto", 1.0, 0.65)
	var hacia: Vector3 = jugador.global_position - global_position
	var distancia: float = Vector2(hacia.x, hacia.z).length()
	# El salto permite evitar la onda; la altura se mide desde el suelo de arena.
	if distancia <= RADIO_GOLPE and hacia.y < 1.65:
		jugador.call("recibir_danio", 1, global_position, "Onda del Rey Basurón: aléjate del círculo o salta.")
	var onda: MeshInstance3D = MeshInstance3D.new()
	var toro: TorusMesh = TorusMesh.new()
	toro.inner_radius = RADIO_GOLPE - 0.28
	toro.outer_radius = RADIO_GOLPE
	toro.rings = 48
	toro.ring_segments = 6
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(1, 0.60, 0.14, 0.9)
	toro.material = mat
	onda.mesh = toro
	onda.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(onda)
	onda.position = Vector3(0, 0.09 - global_position.y, 0)
	onda.scale = Vector3(0.12, 1, 0.12)
	var t: Tween = create_tween()
	t.tween_property(onda, "scale", Vector3(1.1, 1, 1.1), 0.34).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(mat, "albedo_color:a", 0.0, 0.4)
	t.tween_callback(onda.queue_free)


func _lanzar() -> void:
	var centro: Vector3 = jugador.global_position
	var destinos: Array[Vector3] = [centro]
	if fase == 3 or _numero_ataque % 2 == 0:
		var lateral: Vector3 = Vector3(centro.z - global_position.z, 0, global_position.x - centro.x).normalized()
		if lateral.length_squared() < 0.01:
			lateral = Vector3.RIGHT
		destinos.append(centro + lateral * 2.4)
		if fase == 3:
			destinos.append(centro - lateral * 2.4)
	var excluir: Array[RID] = [$CuerpoFisico.get_rid()]
	for parte in placas.get_children() + nucleos.get_children():
		var cuerpo: StaticBody3D = parte.get_node("Cuerpo") as StaticBody3D
		excluir.append(cuerpo.get_rid())
	var salida: Vector3 = cuerpo_visual.to_global(Vector3(0, _limites.end.y + 0.20, _limites.get_center().z))
	for d in destinos:
		# La marca y la trayectoria comparten la superficie real del suelo.
		var destino: Vector3 = d
		var excluir_suelo: Array[RID] = excluir.duplicate()
		if jugador is CollisionObject3D:
			excluir_suelo.append((jugador as CollisionObject3D).get_rid())
		var consulta: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(d + Vector3.UP * 4.0, d - Vector3.UP * 18.0)
		consulta.exclude = excluir_suelo
		var suelo: Dictionary = get_world_3d().direct_space_state.intersect_ray(consulta)
		destino.y = 0.05
		if not suelo.is_empty():
			destino = (suelo["position"] as Vector3)
		var bola: Node3D = ESCENA_BOLA.instantiate() as Node3D
		get_tree().current_scene.add_child(bola)
		bola.global_position = salida
		bola.scale = Vector3.ONE * 1.4
		bola.call("lanzar", salida, destino, 1.25 if fase == 1 else 1.05, excluir)
	Sonidos.reproducir("lanzamiento", 0.0, 0.7)


## El chorro contra el cuerpo: avisa qué hacer según la fase.
func recibir_limpieza(_potencia: float, _punto: Vector3) -> void:
	if jugador == null:
		return
	match fase:
		1:
			jugador.emit_signal("mensaje", "Apunta a las placas oscuras de su armadura.")
		2:
			jugador.emit_signal("mensaje", "El escudo lo protege: clasifica los seis residuos de sus ayudantes y activa la compactadora con E.")
		3:
			if not nucleo_limpio:
				jugador.emit_signal("mensaje", "Apunta al núcleo rojo brillante.")


func punto_de_mira() -> Vector3:
	return cuerpo_visual.to_global(_limites.get_center())


# ------------------------------------------------------------------ Barra

func contaminacion() -> float:
	match fase:
		0, 1:
			return 100.0 - 34.0 * float(_placas_limpias()) / float(maxi(1, placas.get_child_count()))
		2:
			return 66.0 - 23.0 * float(clasificados_fase) / float(clasificaciones_escudo)
		3:
			var por_ciclo: float = 33.0 / float(nucleos.get_child_count())
			var parcial: float = (0.4 if nucleo_limpio else 0.0) + 0.6 * float(clasificados_fase) / float(clasificaciones_por_ciclo)
			return maxf(0.0, 33.0 - por_ciclo * (float(ciclo) + parcial))
	return 0.0


func texto_estado() -> String:
	match fase:
		1:
			return "Fase 1 de 3: limpia las placas de su armadura (%d/%d)" % [_placas_limpias(), placas.get_child_count()]
		2:
			if compactadora_lista():
				return "Fase 2: compactadora lista. Acércate y pulsa E"
			return "Fase 2: carga la compactadora (%d/%d)" % [clasificados_fase, clasificaciones_escudo]
		3:
			if not nucleo_limpio:
				return "Fase 3 de 3, ciclo %d/3: limpia el núcleo rojo" % (ciclo + 1)
			return "Fase 3 de 3, ciclo %d/3: clasifica lo que soltó (%d/%d)" % [ciclo + 1, clasificados_fase, clasificaciones_por_ciclo]
		4:
			return "¡Rey Basurón desarmado!"
	return ""


func _placas_limpias() -> int:
	var n: int = 0
	for p in placas.get_children():
		if bool(p.get("limpia")):
			n += 1
	return n


func _emitir() -> void:
	contaminacion_cambiada.emit(contaminacion(), texto_estado())


func refuerzos_pendientes() -> Array:
	return refuerzos.filter(func(r): return is_instance_valid(r) and not bool(r.call("esta_neutralizado")))


func nucleo_actual() -> Node3D:
	if fase != 3 or nucleo_limpio or ciclo >= nucleos.get_child_count():
		return null
	return nucleos.get_child(ciclo) as Node3D


func placa_pendiente() -> Node3D:
	for p in placas.get_children():
		if not bool(p.get("limpia")):
			return p
	return null


func reiniciar_ataque_despues_de_caida() -> void:
	if fase == 1 or fase == 3:
		_reiniciar_ataque(2.5)
