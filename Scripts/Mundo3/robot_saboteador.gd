class_name RobotSaboteador
extends Node3D
## Robot saboteador volador (GDD 6.3, modelo O17).
## Vuela alto donde el chorro no lo alcanza. Elige una máquina de aire
## limpio activa (grupo "saboteable"), avisa con un anillo rojo y baja a
## sabotearla: mientras la sabotea queda a ras del suelo y se le puede
## mojar con LIMPIEZA (el agua le hace cortocircuito). Al neutralizarlo
## la máquina vuelve a funcionar. Si se va antes, la máquina se puede
## reparar con E (nunca queda bloqueada para siempre).

signal neutralizado(enemigo: Node3D)
signal impacto(enemigo: Node3D)
signal sabotaje(objetivo: Node3D)

enum Estado { VUELO, AVISO, BAJADA, SABOTEANDO, SUBIDA, NEUTRALIZADO }

const U = preload("res://Scripts/Mundo3/util_m3.gd")
const D = preload("res://Scripts/Mundo3/datos_mundo3.gd")

@export var id_robot: String = "RS1"
@export var radio_vuelo: float = 6.0
@export var altura_vuelo: float = 6.5
@export var impactos_necesarios: int = D.GOLPES_SABOTEADOR
## Segundos entre sabotajes.
@export var pausa_entre_sabotajes: float = 8.0
@export var segundos_aviso: float = 2.0
@export var segundos_sabotaje: float = 9.0
## Distancia máxima a la que busca máquinas.
@export var alcance_busqueda: float = 30.0
@export var residuos: Array[String] = []

var estado: Estado = Estado.VUELO
var impactos: int = 0
var centro: Vector3
var suelo_y: float = 0.0
var objetivo: Node3D
var temporizador: float = 0.0
var _t: float = 0.0
var _cuerpo: Node3D
var _modelo: Node3D
var _anillo: MeshInstance3D
var _aviso: Label3D
var _pips: Node3D
var _chispas: CPUParticles3D
var _blanco: StaticBody3D


func _ready() -> void:
	add_to_group("limpiable")
	add_to_group("enemigo_m3")
	add_to_group("saboteador")
	centro = global_position
	suelo_y = global_position.y
	temporizador = pausa_entre_sabotajes * 0.5
	_cuerpo = get_node_or_null("Cuerpo") as Node3D
	if _cuerpo == null:
		_cuerpo = Node3D.new()
		_cuerpo.name = "Cuerpo"
		add_child(_cuerpo)
	_modelo = U.modelo_o_existente(_cuerpo, "Enemigos/O17_Robot_saboteador_volador.fbx", 2.4, "Modelo", true)
	_cuerpo.position.y = altura_vuelo
	_blanco = StaticBody3D.new()
	_blanco.collision_layer = 1 << 9
	_blanco.collision_mask = 0
	var forma: CollisionShape3D = CollisionShape3D.new()
	var esfera: SphereShape3D = SphereShape3D.new()
	esfera.radius = 1.0
	forma.shape = esfera
	_blanco.add_child(forma)
	_cuerpo.add_child(_blanco)
	_aviso = U.letrero(_cuerpo, "¡SABOTAJE!", 1.6, Color(1.0, 0.4, 0.3), 40)
	_aviso.visible = false
	_pips = U.crear_pips(_cuerpo, impactos_necesarios, 1.3, Color(0.4, 0.85, 1.0))
	_pips.visible = false
	_anillo = MeshInstance3D.new()
	var c: CylinderMesh = CylinderMesh.new()
	c.top_radius = 1.6
	c.bottom_radius = 1.6
	c.height = 0.04
	c.radial_segments = 24
	var m: StandardMaterial3D = Resaltado.material_plano(Color(1.0, 0.25, 0.15, 0.5), 1.0)
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	c.material = m
	_anillo.mesh = c
	_anillo.visible = false
	_anillo.add_to_group("sin_contorno")
	add_child(_anillo)
	_chispas = CPUParticles3D.new()
	_chispas.amount = 10
	_chispas.lifetime = 0.4
	_chispas.spread = 70.0
	_chispas.initial_velocity_min = 2.0
	_chispas.initial_velocity_max = 4.0
	_chispas.emitting = false
	var bm: BoxMesh = BoxMesh.new()
	bm.size = Vector3.ONE * 0.08
	var sm: StandardMaterial3D = StandardMaterial3D.new()
	sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sm.albedo_color = Color(1.0, 0.85, 0.3)
	bm.material = sm
	_chispas.mesh = bm
	_cuerpo.add_child(_chispas)


# ------------------------------------------------------------ Contrato de enemigo

func esta_neutralizado() -> bool:
	return estado == Estado.NEUTRALIZADO

func esta_limpio() -> bool:
	return esta_neutralizado()

func id_enemigo() -> String:
	return id_robot

func xp_valor() -> int:
	return int(D.XP["saboteador"])

func nombre_enemigo() -> String:
	return "Robot saboteador"

func punto_de_mira() -> Vector3:
	return _cuerpo.global_position

func reiniciar_posicion() -> void:
	if esta_neutralizado():
		return
	_soltar_objetivo(true)
	estado = Estado.VUELO
	temporizador = pausa_entre_sabotajes
	_cuerpo.position = Vector3(0, altura_vuelo, 0)

func restaurar_neutralizado(_ya: Array = []) -> void:
	_neutralizar(false)

## El jugador puede alcanzarlo solo cuando baja a sabotear.
func al_alcance() -> bool:
	return estado == Estado.SABOTEANDO or estado == Estado.BAJADA


# ------------------------------------------------------------ IA

func _process(delta: float) -> void:
	if estado == Estado.NEUTRALIZADO:
		return
	_t += delta
	match estado:
		Estado.VUELO:
			var p: Vector3 = Vector3(cos(_t * 0.5) * radio_vuelo, altura_vuelo + sin(_t * 1.7) * 0.3, sin(_t * 0.5) * radio_vuelo)
			_cuerpo.position = _cuerpo.position.lerp(p, minf(1.0, delta * 2.0))
			temporizador -= delta
			if temporizador <= 0.0:
				_buscar_objetivo()
		Estado.AVISO:
			var arriba: Vector3 = _local(objetivo.global_position) + Vector3(0, altura_vuelo * 0.7, 0)
			_cuerpo.position = _cuerpo.position.lerp(arriba, minf(1.0, delta * 2.5))
			_anillo.global_position = objetivo.global_position + Vector3(0, 0.08, 0)
			_anillo.scale = Vector3.ONE * (1.0 + 0.15 * sin(_t * 10.0))
			temporizador -= delta
			if temporizador <= 0.0:
				estado = Estado.BAJADA
		Estado.BAJADA:
			var abajo: Vector3 = _local(objetivo.global_position) + Vector3(0, 2.6, 0)
			_cuerpo.position = _cuerpo.position.move_toward(abajo, delta * 7.0)
			if _cuerpo.position.distance_to(abajo) < 0.1:
				estado = Estado.SABOTEANDO
				temporizador = segundos_sabotaje
				_pips.visible = true
				_chispas.emitting = true
				objetivo.call("sabotear", true)
				sabotaje.emit(objetivo)
				var j: Node = get_tree().get_first_node_in_group("jugador")
				if j != null:
					j.emit_signal("mensaje", "¡Un saboteador está dañando una máquina! Mójalo con LIMPIEZA.")
		Estado.SABOTEANDO:
			_cuerpo.position.y = 2.6 + sin(_t * 8.0) * 0.08
			temporizador -= delta
			if temporizador <= 0.0:
				# Se va; la máquina queda averiada hasta repararla con E.
				_soltar_objetivo(false)
				estado = Estado.SUBIDA
		Estado.SUBIDA:
			var p2: Vector3 = Vector3(0, altura_vuelo, 0)
			_cuerpo.position = _cuerpo.position.move_toward(p2, delta * 5.0)
			if _cuerpo.position.distance_to(p2) < 0.2:
				estado = Estado.VUELO
				temporizador = pausa_entre_sabotajes
	_cuerpo.rotation.y += delta * (3.0 if estado == Estado.SABOTEANDO else 0.8)


func _local(global: Vector3) -> Vector3:
	return global - global_position


func _buscar_objetivo() -> void:
	var mejor: Node3D = null
	var mejor_d: float = alcance_busqueda
	for n in get_tree().get_nodes_in_group("saboteable"):
		var n3: Node3D = n as Node3D
		if n3 == null or not n3.is_visible_in_tree() or not bool(n3.call("puede_sabotearse")):
			continue
		var d: float = n3.global_position.distance_to(global_position)
		if d < mejor_d:
			mejor_d = d
			mejor = n3
	if mejor == null:
		temporizador = 3.0
		return
	objetivo = mejor
	objetivo.call("reservar_sabotaje", true)
	estado = Estado.AVISO
	temporizador = segundos_aviso
	_aviso.visible = true
	_anillo.visible = true
	Sonidos.reproducir("aviso_mugrin", -4.0, 1.4)


func _soltar_objetivo(reparar: bool) -> void:
	_aviso.visible = false
	_anillo.visible = false
	_pips.visible = false
	_chispas.emitting = false
	if objetivo != null and is_instance_valid(objetivo):
		objetivo.call("reservar_sabotaje", false)
		if reparar:
			objetivo.call("sabotear", false)
	objetivo = null


# ------------------------------------------------------------ Herramientas

func recibir_limpieza(_potencia: float, _punto: Vector3) -> void:
	if estado == Estado.NEUTRALIZADO:
		return
	if not al_alcance():
		U.aviso_herramienta(self, "¡Muy alto! Espera a que baje a sabotear.")
		return
	if not U.es_limpieza():
		U.aviso_herramienta(self, "El saboteador es una máquina: mójalo con LIMPIEZA (Q).")
		return
	impactos += 1
	impacto.emit(self)
	U.actualizar_pips(_pips, impactos_necesarios - impactos)
	Sonidos.reproducir("impacto", -3.0, 1.2)
	if impactos >= impactos_necesarios:
		_neutralizar(true)


func _neutralizar(con_efectos: bool) -> void:
	if estado == Estado.NEUTRALIZADO:
		return
	_soltar_objetivo(true)
	estado = Estado.NEUTRALIZADO
	remove_from_group("limpiable")
	_blanco.queue_free()
	var t: Tween = create_tween()
	t.tween_property(_cuerpo, "position:y", 0.5, 0.5 if con_efectos else 0.0).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(_cuerpo, "rotation:z", 0.5, 0.5 if con_efectos else 0.0)
	for n in _modelo.find_children("*", "MeshInstance3D", true, false):
		var m: StandardMaterial3D = StandardMaterial3D.new()
		m.albedo_color = Color(0.35, 0.36, 0.4)
		(n as MeshInstance3D).material_override = m
	U.letrero(_cuerpo, "NEUTRALIZADO", 1.6, Color(0.5, 1.0, 0.6), 30)
	if con_efectos:
		Sonidos.reproducir("mugrin_desarmado", 0.0, 1.3)
		neutralizado.emit(self)
