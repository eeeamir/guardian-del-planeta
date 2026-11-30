extends CharacterBody3D
## Mugrín: criatura de basura compactada (GDD 6.1).
## IA de estados sencillos: patrulla, aviso, ataque, recuperación y neutralización.
## Recibe tres impactos efectivos de limpieza y se convierte en residuos.

signal neutralizado(mugrin: Node3D)
signal impacto(mugrin: Node3D)

enum Estado { DORMIDO, PATRULLA, AVISO, ATAQUE, RECUPERACION, NEUTRALIZADO }

@export var id_mugrin: String = "MG"
## Puntos de patrulla relativos a la posición inicial.
@export var puntos_patrulla: Array[Vector3] = [Vector3(-3, 0, 0), Vector3(3, 0, 0)]
@export var velocidad: float = 1.8
@export var radio_deteccion: float = 9.0
@export var radio_olvido: float = 14.0
@export var impactos_necesarios: int = 3
@export var segundos_aviso: float = 1.0
@export var segundos_recuperacion: float = 1.6
@export var tiempo_vuelo_bola: float = 0.95
@export var residuos: Array[String] = ["bolsa_plastico", "resto_manzana"]
## Si empieza dormido, el nivel lo despierta al llegar a su sector.
@export var empieza_dormido: bool = false

const ESCENA_BOLA: PackedScene = preload("res://Scenes/Objetos/bola_mugrin.tscn")
const ESCENA_RESIDUO: PackedScene = preload("res://Scenes/Objetos/residuo.tscn")

var estado: Estado = Estado.PATRULLA
var impactos: int = 0
var origen: Vector3
var indice_punto: int = 0
var temporizador: float = 0.0
var jugador: Node3D
var gravedad: float = 18.0
var tween_pose: Tween
var tween_impacto: Tween
var fase_paso: float = 0.0

@onready var cuerpo: Node3D = $Cuerpo
@onready var modelo: Node3D = $Cuerpo/VisualAsset
@onready var aviso: Label3D = get_node_or_null("Aviso")
@onready var pips: Node3D = get_node_or_null("Pips")


func _ready() -> void:
	add_to_group("limpiable")
	add_to_group("mugrin")
	origen = global_position
	if aviso != null:
		aviso.visible = false
	estado = Estado.DORMIDO if empieza_dormido else Estado.PATRULLA
	if empieza_dormido:
		visible = false
		process_mode = Node.PROCESS_MODE_DISABLED
	_actualizar_pips()


func despertar() -> void:
	if estado != Estado.DORMIDO:
		return
	visible = true
	process_mode = Node.PROCESS_MODE_INHERIT
	estado = Estado.PATRULLA
	cuerpo.scale = Vector3.ONE * 0.05
	tween_pose = create_tween()
	tween_pose.tween_property(cuerpo, "scale", Vector3.ONE, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func esta_neutralizado() -> bool:
	return estado == Estado.NEUTRALIZADO


func id_enemigo() -> String:
	return id_mugrin


func xp_valor() -> int:
	return int(Progreso.XP["mugrin"])


func nombre_enemigo() -> String:
	return "Mugrín"


func esta_limpio() -> bool:
	return estado == Estado.NEUTRALIZADO or estado == Estado.DORMIDO


func punto_de_mira() -> Vector3:
	return global_position + Vector3.UP * 0.9


func _physics_process(delta: float) -> void:
	if estado == Estado.NEUTRALIZADO or estado == Estado.DORMIDO:
		return
	if jugador == null or not is_instance_valid(jugador):
		jugador = get_tree().get_first_node_in_group("jugador") as Node3D
	var distancia: float = INF
	var jugador_disponible: bool = jugador != null and not bool(jugador.get("muerto")) and not bool(jugador.get("bloqueado"))
	if jugador_disponible:
		distancia = _plano(jugador.global_position - global_position).length()

	var mover: Vector3 = Vector3.ZERO
	match estado:
		Estado.PATRULLA:
			if distancia < radio_deteccion:
				_entrar_aviso()
			else:
				mover = _paso_patrulla()
		Estado.AVISO:
			temporizador -= delta
			_mirar(jugador.global_position if jugador != null else global_position)
			if temporizador <= 0.0:
				_lanzar_bola()
		Estado.ATAQUE:
			temporizador -= delta
			if temporizador <= 0.0:
				estado = Estado.RECUPERACION
				temporizador = segundos_recuperacion
		Estado.RECUPERACION:
			temporizador -= delta
			if temporizador <= 0.0:
				if distancia < radio_olvido:
					_entrar_aviso()
				else:
					estado = Estado.PATRULLA

	velocity.x = mover.x * velocidad
	velocity.z = mover.z * velocidad
	if is_on_floor():
		velocity.y = -0.1
	else:
		velocity.y -= gravedad * delta
	move_and_slide()
	# Balanceo suave sin alterar el cuerpo físico ni la posición de patrulla.
	if estado == Estado.PATRULLA:
		fase_paso += delta * 8.0
		var caminando: bool = mover.length_squared() > 0.01
		var altura: float = absf(sin(fase_paso)) * 0.12 if caminando else 0.025 * (1.0 + sin(fase_paso * 0.25))
		var inclinacion: float = sin(fase_paso) * 0.06 if caminando else 0.0
		cuerpo.position.y = lerpf(cuerpo.position.y, altura, minf(delta * 12.0, 1.0))
		cuerpo.rotation.z = lerpf(cuerpo.rotation.z, inclinacion, minf(delta * 12.0, 1.0))


func _plano(v: Vector3) -> Vector3:
	return Vector3(v.x, 0.0, v.z)


func _paso_patrulla() -> Vector3:
	if puntos_patrulla.is_empty():
		return Vector3.ZERO
	var destino: Vector3 = origen + puntos_patrulla[indice_punto]
	var hacia: Vector3 = _plano(destino - global_position)
	if hacia.length() < 0.3:
		indice_punto = (indice_punto + 1) % puntos_patrulla.size()
		return Vector3.ZERO
	_mirar(destino)
	return hacia.normalized()


func _mirar(punto: Vector3) -> void:
	var d: Vector3 = _plano(punto - global_position)
	if d.length_squared() > 0.001:
		cuerpo.rotation.y = lerp_angle(cuerpo.rotation.y, atan2(d.x, d.z), 0.25)


func _entrar_aviso() -> void:
	estado = Estado.AVISO
	temporizador = segundos_aviso
	if aviso != null:
		aviso.visible = true
	Sonidos.reproducir("aviso_mugrin", -6.0)
	_animar_aviso()


func _lanzar_bola() -> void:
	if aviso != null:
		aviso.visible = false
	estado = Estado.ATAQUE
	temporizador = 0.3
	_animar_ataque()
	if jugador == null or not is_instance_valid(jugador):
		return
	var bola: Node3D = ESCENA_BOLA.instantiate() as Node3D
	get_tree().current_scene.add_child(bola)
	var salida: Vector3 = global_position + Vector3.UP * 1.3
	bola.global_position = salida
	var destino: Vector3 = jugador.global_position
	destino.y = jugador.global_position.y - 1.0
	bola.call("lanzar", salida, destino, tiempo_vuelo_bola, [get_rid()])
	Sonidos.reproducir("lanzamiento", -4.0)


func recibir_limpieza(_potencia: float, _punto: Vector3) -> void:
	if estado == Estado.NEUTRALIZADO or estado == Estado.DORMIDO:
		return
	impactos += 1
	impacto.emit(self)
	_actualizar_pips()
	_destello()
	if impactos >= impactos_necesarios:
		_neutralizar(true, [])
	elif estado == Estado.PATRULLA:
		_entrar_aviso()


func _actualizar_pips() -> void:
	if pips == null:
		return
	for i in range(pips.get_child_count()):
		(pips.get_child(i) as Node3D).visible = i >= impactos


func _nueva_pose() -> Tween:
	if tween_pose != null and tween_pose.is_valid():
		tween_pose.kill()
	tween_pose = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	return tween_pose


func _animar_aviso() -> void:
	# Anticipación: se agacha y se inclina hacia atrás antes del lanzamiento.
	var duracion: float = maxf(0.05, segundos_aviso)
	var t: Tween = _nueva_pose()
	t.set_parallel(true)
	t.tween_property(cuerpo, "scale", Vector3(1.12, 0.80, 1.12), duracion)
	t.tween_property(cuerpo, "rotation:x", -0.24, duracion)
	t.tween_property(cuerpo, "rotation:z", 0.0, duracion)
	t.tween_property(cuerpo, "position:y", 0.0, duracion)


func _animar_ataque() -> void:
	# Impulso, overshoot y recuperación sin esqueleto ni cambio de colisión.
	var t: Tween = _nueva_pose()
	t.set_parallel(true)
	t.tween_property(cuerpo, "rotation:x", 0.30, 0.10)
	t.tween_property(cuerpo, "scale", Vector3(0.94, 1.15, 0.94), 0.10)
	t.tween_property(cuerpo, "position:y", 0.12, 0.10)
	t.chain().tween_property(cuerpo, "rotation:x", 0.0, 0.20)
	t.parallel().tween_property(cuerpo, "scale", Vector3.ONE, 0.20)
	t.parallel().tween_property(cuerpo, "position:y", 0.0, 0.20)


func _destello() -> void:
	if tween_impacto != null and tween_impacto.is_valid():
		tween_impacto.kill()
	# Una capa independiente de la pose del ataque evita que los tweens compitan.
	tween_impacto = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween_impacto.tween_property(modelo, "scale", Vector3(1.15, 0.86, 1.15), 0.07)
	tween_impacto.tween_property(modelo, "scale", Vector3.ONE, 0.15)


func _neutralizar(efectos: bool, ya_recogidos: Array) -> void:
	estado = Estado.NEUTRALIZADO
	remove_from_group("limpiable")
	if aviso != null:
		aviso.visible = false
	if pips != null:
		pips.visible = false
	$Colision.set_deferred("disabled", true)
	visible = true
	_soltar_residuos(efectos, ya_recogidos)
	if efectos:
		Sonidos.reproducir("mugrin_desarmado")
		# El FBX es una sola malla: cae y se encoge mientras suelta residuos.
		if tween_impacto != null and tween_impacto.is_valid():
			tween_impacto.kill()
		modelo.scale = Vector3.ONE
		var t: Tween = _nueva_pose()
		t.set_parallel(true)
		t.tween_property(cuerpo, "rotation:z", 0.85, 0.38)
		t.tween_property(cuerpo, "scale", Vector3.ONE * 0.01, 0.45)
		t.tween_property(cuerpo, "position:y", 0.15, 0.25)
		t.chain().tween_callback(hide)
		neutralizado.emit(self)
	else:
		if tween_pose != null and tween_pose.is_valid():
			tween_pose.kill()
		if tween_impacto != null and tween_impacto.is_valid():
			tween_impacto.kill()
		hide()
		process_mode = Node.PROCESS_MODE_DISABLED


func restaurar_neutralizado(ya_recogidos: Array) -> void:
	process_mode = Node.PROCESS_MODE_INHERIT
	_neutralizar(false, ya_recogidos)


func _soltar_residuos(efectos: bool, ya_recogidos: Array) -> void:
	var contenedor: Node = get_parent()
	for i in range(residuos.size()):
		var id_r: String = "%s_r%d" % [id_mugrin, i]
		if id_r in ya_recogidos:
			continue
		var r: Node3D = ESCENA_RESIDUO.instantiate() as Node3D
		r.set("tipo", residuos[i])
		r.set("id_residuo", id_r)
		r.add_to_group("residuo_de_" + id_mugrin)
		contenedor.add_child(r)
		var angulo: float = TAU * float(i) / float(maxi(1, residuos.size()))
		var destino: Vector3 = global_position + Vector3(cos(angulo), 0.0, sin(angulo)) * 1.2
		destino.y = global_position.y - 0.0
		r.global_position = destino
		if efectos:
			r.scale = Vector3.ONE * 0.05
			r.create_tween().tween_property(r, "scale", Vector3.ONE, 0.3).set_delay(0.3)


## Vuelve a su sitio tras reaparecer el Guardián (los enemigos pueden reaparecer).
func reiniciar_posicion() -> void:
	if estado == Estado.NEUTRALIZADO or estado == Estado.DORMIDO:
		return
	global_position = origen
	velocity = Vector3.ZERO
	indice_punto = 0
	if tween_pose != null and tween_pose.is_valid():
		tween_pose.kill()
	if tween_impacto != null and tween_impacto.is_valid():
		tween_impacto.kill()
	cuerpo.position = Vector3.ZERO
	cuerpo.rotation = Vector3.ZERO
	cuerpo.scale = Vector3.ONE
	modelo.scale = Vector3.ONE
	estado = Estado.PATRULLA
	if aviso != null:
		aviso.visible = false
