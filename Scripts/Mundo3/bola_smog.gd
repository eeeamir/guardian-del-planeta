extends Node3D
## Bocanada de humo en arco (robot emisor y Señor Smog). Un anillo rojo
## avisa dónde caerá. Si toca al Guardián le quita "danio" segmentos;
## al caer deja una nube de smog pequeña y temporal.

const NUBE = preload("res://Scripts/Mundo3/nube_smog.gd")

var inicio: Vector3
var velocidad_inicial: Vector3
var gravedad: Vector3 = Vector3(0, -14.0, 0)
var t: float = 0.0
var ignorar: Array[RID] = []
var marca: MeshInstance3D
var danio: int = 1
var deja_nube: bool = true
var vida_nube: float = 9.0


func _ready() -> void:
	add_to_group("proyectil_enemigo")
	var malla: MeshInstance3D = MeshInstance3D.new()
	var b: BoxMesh = BoxMesh.new()
	b.size = Vector3.ONE * 0.55
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = Color(0.48, 0.38, 0.6)
	m.emission_enabled = true
	m.emission = Color(0.35, 0.2, 0.45)
	b.material = m
	malla.mesh = b
	add_child(malla)
	var b2: MeshInstance3D = MeshInstance3D.new()
	var bm: BoxMesh = BoxMesh.new()
	bm.size = Vector3.ONE * 0.35
	bm.material = m
	b2.mesh = bm
	b2.position = Vector3(0.3, 0.2, -0.1)
	add_child(b2)


func lanzar(desde: Vector3, hacia: Vector3, tiempo_vuelo: float, excluir: Array) -> void:
	inicio = desde
	for e in excluir:
		if e is RID:
			ignorar.append(e)
	velocidad_inicial = (hacia - desde - 0.5 * gravedad * tiempo_vuelo * tiempo_vuelo) / tiempo_vuelo
	marca = MeshInstance3D.new()
	var c: CylinderMesh = CylinderMesh.new()
	c.top_radius = 1.0
	c.bottom_radius = 1.0
	c.height = 0.03
	c.radial_segments = 20
	var mm: StandardMaterial3D = Resaltado.material_plano(Color(1.0, 0.25, 0.15, 0.45), 0.8)
	mm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	c.material = mm
	marca.mesh = c
	get_tree().current_scene.add_child(marca)
	marca.global_position = Vector3(hacia.x, hacia.y + 0.08, hacia.z)


func _physics_process(delta: float) -> void:
	var antes: Vector3 = global_position
	t += delta
	var ahora: Vector3 = inicio + velocidad_inicial * t + 0.5 * gravedad * t * t
	rotation += Vector3(3.0, 2.0, 0.0) * delta
	var jugador: Node3D = get_tree().get_first_node_in_group("jugador") as Node3D
	if jugador != null and ahora.distance_to(jugador.global_position + Vector3.UP * 0.2) < 0.95:
		jugador.call("recibir_danio", danio, ahora, "¡Bocanada de smog!")
		_terminar(false, ahora)
		return
	var consulta: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(antes, ahora)
	consulta.exclude = ignorar
	consulta.collision_mask = 1
	var choque: Dictionary = get_world_3d().direct_space_state.intersect_ray(consulta)
	if not choque.is_empty():
		var golpeado: Node = choque["collider"] as Node
		if golpeado != null and golpeado.is_in_group("jugador"):
			golpeado.call("recibir_danio", danio, ahora, "¡Bocanada de smog!")
			_terminar(false, choque["position"])
			return
		_terminar((choque["normal"] as Vector3).y > 0.6, choque["position"])
		return
	global_position = ahora
	if t > 4.0:
		_terminar(false, ahora)


func _terminar(dejar_nube: bool, punto: Vector3) -> void:
	if dejar_nube and deja_nube:
		var n: Node3D = Node3D.new()
		n.set_script(NUBE)
		n.set("tipo", "ligera")
		n.set("cuenta_como_objetivo", false)
		n.set("golpes_necesarios", 1)
		n.set("radio", 1.8)
		n.set("altura_nube", 1.8)
		n.set("vida", vida_nube)
		n.name = "NubePequena"
		get_tree().current_scene.add_child(n)
		n.global_position = punto
	if marca != null and is_instance_valid(marca):
		marca.queue_free()
	queue_free()


func _exit_tree() -> void:
	if is_instance_valid(marca) and not marca.is_queued_for_deletion():
		marca.queue_free()
