class_name RobotEmisor
extends CharacterBody3D
## Robot emisor terrestre (GDD 6.3, modelo O16).
## Estados: PATRULLA -> AVISO -> EMISION -> RECUPERACION, y DESACTIVADO.
## Es una fuente de emisión móvil: mientras patrulla deja nubes de smog
## (como mucho "max_nubes" a la vez) y, si ve al Guardián, avisa y lanza
## una bocanada. Se desactiva absorbiendo su núcleo con el PURIFICADOR.
## Cumple el contrato de enemigos de NivelBase (señal "neutralizado").

signal neutralizado(enemigo: Node3D)
signal impacto(enemigo: Node3D)

enum Estado { PATRULLA, AVISO, EMISION, RECUPERACION, DESACTIVADO }

const U = preload("res://Scripts/Mundo3/util_m3.gd")
const D = preload("res://Scripts/Mundo3/datos_mundo3.gd")
const BOLA = preload("res://Scripts/Mundo3/bola_smog.gd")
const NUBE = preload("res://Scripts/Mundo3/nube_smog.gd")

@export var id_robot: String = "RE1"
@export var puntos_patrulla: Array[Vector3] = [Vector3(-4, 0, 0), Vector3(4, 0, 0)]
@export var velocidad: float = 1.6
@export var radio_deteccion: float = 10.0
@export var impactos_necesarios: int = D.GOLPES_ROBOT_EMISOR
@export var segundos_aviso: float = 1.2
@export var segundos_recuperacion: float = 2.2
@export var intervalo_nubes: float = 9.0
@export var max_nubes: int = 2
## Contrato de NivelBase: los robots no sueltan residuos reciclables.
@export var residuos: Array[String] = []

var estado: Estado = Estado.PATRULLA
var impactos: int = 0
var origen: Vector3
var indice: int = 0
var temporizador: float = 0.0
var jugador: Node3D
var nubes: Array[Node3D] = []
var _tiempo_nube: float = 4.0
var _cuerpo: Node3D
var _modelo: Node3D
var _humo: CPUParticles3D
var _aviso: Label3D
var _pips: Node3D
var _fase: float = 0.0


func _ready() -> void:
	add_to_group("limpiable")
	add_to_group("enemigo_m3")
	add_to_group("robot_emisor")
	origen = global_position
	collision_layer = 1
	collision_mask = 1
	var forma: CollisionShape3D = CollisionShape3D.new()
	forma.name = "Colision"
	var caja: BoxShape3D = BoxShape3D.new()
	caja.size = Vector3(1.6, 2.4, 1.4)
	forma.shape = caja
	forma.position.y = 1.2
	add_child(forma)
	_cuerpo = get_node_or_null("Cuerpo") as Node3D
	if _cuerpo == null:
		_cuerpo = Node3D.new()
		_cuerpo.name = "Cuerpo"
		add_child(_cuerpo)
	_modelo = U.modelo_o_existente(_cuerpo, "Enemigos/O16_Robot_emisor_terrestre.fbx", 2.6)
	_humo = U.humo(_cuerpo, Vector3(0, 2.6, 0), 0.8)
	_aviso = U.letrero(self, "!", 3.4, Color(1.0, 0.35, 0.25), 90)
	_aviso.visible = false
	_pips = U.crear_pips(self, impactos_necesarios, 3.0, Color(0.8, 0.9, 1.0))


# ------------------------------------------------------------ Contrato de enemigo

func esta_neutralizado() -> bool:
	return estado == Estado.DESACTIVADO

func esta_limpio() -> bool:
	return esta_neutralizado()

func id_enemigo() -> String:
	return id_robot

func xp_valor() -> int:
	return int(D.XP["robot_emisor"])

func nombre_enemigo() -> String:
	return "Robot emisor"

func punto_de_mira() -> Vector3:
	return global_position + Vector3.UP * 1.4

func reiniciar_posicion() -> void:
	if esta_neutralizado():
		return
	global_position = origen
	estado = Estado.PATRULLA
	_aviso.visible = false

func restaurar_neutralizado(_ya: Array = []) -> void:
	_desactivar(false)


# ------------------------------------------------------------ IA

func _physics_process(delta: float) -> void:
	if estado == Estado.DESACTIVADO:
		return
	if jugador == null or not is_instance_valid(jugador):
		jugador = get_tree().get_first_node_in_group("jugador") as Node3D
	var disponible: bool = jugador != null and not bool(jugador.get("muerto")) and not bool(jugador.get("bloqueado"))
	var distancia: float = INF
	if disponible:
		distancia = _plano(jugador.global_position - global_position).length()
	var mover: Vector3 = Vector3.ZERO
	match estado:
		Estado.PATRULLA:
			mover = _paso_patrulla()
			if distancia < radio_deteccion:
				estado = Estado.AVISO
				temporizador = segundos_aviso
				_aviso.visible = true
				Sonidos.reproducir("aviso_mugrin", -6.0, 0.8)
		Estado.AVISO:
			temporizador -= delta
			if disponible:
				_mirar(jugador.global_position)
			_cuerpo.scale = Vector3.ONE * (1.0 + 0.06 * sin(temporizador * 30.0))
			if temporizador <= 0.0:
				_emitir()
		Estado.EMISION:
			temporizador -= delta
			if temporizador <= 0.0:
				estado = Estado.RECUPERACION
				temporizador = segundos_recuperacion
		Estado.RECUPERACION:
			temporizador -= delta
			if temporizador <= 0.0:
				estado = Estado.AVISO if distancia < radio_deteccion else Estado.PATRULLA
				temporizador = segundos_aviso
				_aviso.visible = estado == Estado.AVISO
	# Fuente persistente: deja nubes mientras está activo.
	nubes = nubes.filter(func(n): return is_instance_valid(n) and not bool(n.get("absorbida")))
	_tiempo_nube -= delta
	if _tiempo_nube <= 0.0:
		_tiempo_nube = intervalo_nubes
		if nubes.size() < max_nubes:
			_soltar_nube()
	velocity.x = mover.x * velocidad
	velocity.z = mover.z * velocidad
	velocity.y = -0.1 if is_on_floor() else velocity.y - 18.0 * delta
	move_and_slide()
	if mover.length_squared() > 0.01:
		_fase += delta * 10.0
		_cuerpo.position.y = absf(sin(_fase)) * 0.06
	if estado != Estado.AVISO:
		_cuerpo.scale = _cuerpo.scale.lerp(Vector3.ONE, minf(1.0, delta * 8.0))


func _plano(v: Vector3) -> Vector3:
	return Vector3(v.x, 0.0, v.z)


func _paso_patrulla() -> Vector3:
	if puntos_patrulla.is_empty():
		return Vector3.ZERO
	var destino: Vector3 = origen + puntos_patrulla[indice]
	var hacia: Vector3 = _plano(destino - global_position)
	if hacia.length() < 0.4:
		indice = (indice + 1) % puntos_patrulla.size()
		return Vector3.ZERO
	_mirar(destino)
	return hacia.normalized()


func _mirar(punto: Vector3) -> void:
	var d: Vector3 = _plano(punto - global_position)
	if d.length_squared() > 0.001:
		_cuerpo.rotation.y = lerp_angle(_cuerpo.rotation.y, atan2(d.x, d.z), 0.2)


func _emitir() -> void:
	estado = Estado.EMISION
	temporizador = 0.6
	_aviso.visible = false
	if jugador == null:
		return
	var bola: Node3D = Node3D.new()
	bola.set_script(BOLA)
	get_tree().current_scene.add_child(bola)
	var salida: Vector3 = global_position + Vector3.UP * 2.4
	bola.global_position = salida
	var destino: Vector3 = jugador.global_position + Vector3.DOWN * 1.0
	bola.call("lanzar", salida, destino, 1.1, [get_rid()])
	Sonidos.reproducir("lanzamiento", -4.0, 0.8)


func _soltar_nube() -> void:
	var n: Node3D = Node3D.new()
	n.set_script(NUBE)
	n.set("tipo", "ligera")
	n.set("cuenta_como_objetivo", false)
	n.set("golpes_necesarios", 1)
	n.set("radio", 2.2)
	n.set("altura_nube", 2.0)
	n.name = "NubeRobot"
	get_parent().add_child(n)
	n.global_position = global_position + Vector3(randf_range(-1, 1), 0, randf_range(-1, 1))
	nubes.append(n)


# ------------------------------------------------------------ Herramientas

func recibir_limpieza(_potencia: float, _punto: Vector3) -> void:
	if estado == Estado.DESACTIVADO:
		return
	if not U.es_purificador():
		U.aviso_herramienta(self, "El agua no apaga al robot emisor. Usa el PURIFICADOR (Q).")
		return
	impactos += 1
	impacto.emit(self)
	U.absorcion(get_tree().current_scene, punto_de_mira())
	U.actualizar_pips(_pips, impactos_necesarios - impactos)
	Sonidos.reproducir("impacto", -3.0, 0.9)
	var t: Tween = create_tween()
	t.tween_property(_modelo, "scale", _modelo.scale * 1.12, 0.06)
	t.tween_property(_modelo, "scale", _modelo.scale, 0.12)
	if impactos >= impactos_necesarios:
		_desactivar(true)


func _desactivar(con_efectos: bool) -> void:
	if estado == Estado.DESACTIVADO:
		return
	estado = Estado.DESACTIVADO
	remove_from_group("limpiable")
	_humo.emitting = false
	_aviso.visible = false
	if _pips != null:
		_pips.visible = false
	var l: Label3D = U.letrero(self, "DESACTIVADO", 3.2, Color(0.5, 1.0, 0.6), 34)
	l.name = "Desactivado"
	# Se inclina y queda apagado como chatarra inofensiva.
	var t: Tween = create_tween()
	t.tween_property(_cuerpo, "rotation:x", 0.18, 0.4 if con_efectos else 0.0)
	_oscurecer(_modelo)
	if con_efectos:
		Sonidos.reproducir("mugrin_desarmado")
		neutralizado.emit(self)


func _oscurecer(raiz: Node) -> void:
	for n in raiz.find_children("*", "MeshInstance3D", true, false):
		(n as GeometryInstance3D).transparency = 0.0
		var mi: MeshInstance3D = n as MeshInstance3D
		var m: StandardMaterial3D = StandardMaterial3D.new()
		m.albedo_color = Color(0.35, 0.36, 0.4)
		mi.material_override = m
