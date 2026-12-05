extends Node3D
## Sierra visible, telegrafiada por el Talador. No atraviesa obstáculos.
var rumbo: Vector3 = Vector3.FORWARD
var velocidad: float = 16.0
var duracion: float = 1.65
var tiempo: float = 0.0
var ignorar: Array[RID] = []
var disco: Node3D

func configurar(desde: Vector3, hacia: Vector3, excluir: RID) -> void:
	global_position = desde
	rumbo = (hacia - desde).normalized()
	if rumbo.length_squared() < 0.001:
		rumbo = Vector3.FORWARD
	ignorar.append(excluir)

func _ready() -> void:
	add_to_group("proyectil_enemigo")
	disco = Node3D.new()
	add_child(disco)
	var metal := StandardMaterial3D.new()
	metal.albedo_color = Color(0.73, 0.78, 0.81)
	metal.metallic = 0.75
	metal.roughness = 0.32
	var base := MeshInstance3D.new()
	var cilindro := CylinderMesh.new()
	cilindro.top_radius = 0.32
	cilindro.bottom_radius = 0.32
	cilindro.height = 0.10
	cilindro.radial_segments = 24
	cilindro.material = metal
	base.mesh = cilindro
	disco.add_child(base)
	for i in range(12):
		var diente := MeshInstance3D.new()
		var m := BoxMesh.new()
		m.size = Vector3(0.15, 0.10, 0.15)
		m.material = metal
		diente.mesh = m
		var a: float = TAU * float(i) / 12.0
		diente.position = Vector3(cos(a) * 0.34, 0, sin(a) * 0.34)
		diente.rotation.y = -a + 0.45
		disco.add_child(diente)
	var centro := MeshInstance3D.new()
	var nucleo := CylinderMesh.new()
	nucleo.top_radius = 0.12
	nucleo.bottom_radius = 0.12
	nucleo.height = 0.13
	var naranja := StandardMaterial3D.new()
	naranja.albedo_color = Color(1, 0.38, 0.08)
	naranja.emission_enabled = true
	naranja.emission = Color(0.8, 0.16, 0.02)
	nucleo.material = naranja
	centro.mesh = nucleo
	disco.add_child(centro)

func _physics_process(delta: float) -> void:
	tiempo += delta
	if tiempo >= duracion:
		queue_free()
		return
	disco.rotate_y(delta * 34.0)
	var fin: Vector3 = global_position + rumbo * velocidad * delta
	var consulta := PhysicsRayQueryParameters3D.create(global_position, fin)
	consulta.exclude = ignorar
	consulta.hit_from_inside = true
	var choque: Dictionary = get_world_3d().direct_space_state.intersect_ray(consulta)
	if not choque.is_empty():
		var golpeado := choque.get("collider") as Node
		if golpeado != null and golpeado.is_in_group("jugador"):
			golpeado.call("recibir_danio", 1, global_position, "¡Esquiva las sierras del Talador!")
		queue_free()
		return
	global_position = fin
