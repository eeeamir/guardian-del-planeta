extends Node3D
## Bola de basura que lanza el Mugrín en arco. Un anillo en el suelo avisa
## dónde caerá para que se pueda esquivar. Quita un segmento de vida y deja
## una mancha pequeña al tocar el suelo (GDD 6.1).

const ESCENA_MANCHA: PackedScene = preload("res://Scenes/Objetos/mancha.tscn")

var inicio: Vector3
var velocidad_inicial: Vector3
var gravedad: Vector3 = Vector3(0, -14.0, 0)
var t: float = 0.0
var ignorar: Array[RID] = []
var marca: MeshInstance3D


func _ready() -> void:
	add_to_group("proyectil_enemigo")


func lanzar(desde: Vector3, hacia: Vector3, tiempo_vuelo: float, excluir: Array) -> void:
	inicio = desde
	for e in excluir:
		if e is RID:
			ignorar.append(e)
	velocidad_inicial = (hacia - desde - 0.5 * gravedad * tiempo_vuelo * tiempo_vuelo) / tiempo_vuelo
	_crear_marca(hacia)


func _crear_marca(punto: Vector3) -> void:
	marca = MeshInstance3D.new()
	var c: CylinderMesh = CylinderMesh.new()
	c.top_radius = 0.8
	c.bottom_radius = 0.8
	c.height = 0.03
	c.radial_segments = 20
	var m: StandardMaterial3D = Resaltado.material_plano(Color(1.0, 0.25, 0.15, 0.45), 0.8)
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	c.material = m
	marca.mesh = c
	get_tree().current_scene.add_child(marca)
	marca.global_position = Vector3(punto.x, punto.y + 0.06, punto.z)


func _physics_process(delta: float) -> void:
	var antes: Vector3 = global_position
	t += delta
	var ahora: Vector3 = inicio + velocidad_inicial * t + 0.5 * gravedad * t * t
	rotation += Vector3(4.0, 3.0, 0.0) * delta
	var jugador: Node3D = get_tree().get_first_node_in_group("jugador") as Node3D
	if jugador != null and ahora.distance_to(jugador.global_position + Vector3.UP * 0.2) < 0.85:
		jugador.call("recibir_danio", 1, ahora)
		_terminar(false, ahora)
		return
	var consulta: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(antes, ahora)
	consulta.exclude = ignorar
	var choque: Dictionary = get_world_3d().direct_space_state.intersect_ray(consulta)
	if not choque.is_empty():
		var golpeado: Node = choque["collider"] as Node
		if golpeado != null and golpeado.is_in_group("jugador"):
			golpeado.call("recibir_danio", 1, ahora)
			_terminar(false, choque["position"])
			return
		var normal: Vector3 = choque["normal"]
		_terminar(normal.y > 0.6, choque["position"])
		return
	global_position = ahora
	if t > 4.0:
		_terminar(false, ahora)


func _terminar(dejar_mancha: bool, punto: Vector3) -> void:
	if dejar_mancha:
		var m: Node3D = ESCENA_MANCHA.instantiate() as Node3D
		get_tree().current_scene.add_child(m)
		m.global_position = punto
	if marca != null and is_instance_valid(marca):
		marca.queue_free()
	queue_free()


func _exit_tree() -> void:
	if is_instance_valid(marca) and not marca.is_queued_for_deletion():
		marca.queue_free()
