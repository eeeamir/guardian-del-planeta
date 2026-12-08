extends Node3D
## Ráfaga de fuego hecha con partículas. La trayectoria y el impacto se
## resuelven por rayos para no atravesar paredes ni dañar detrás de ellas.
var inicio: Vector3
var destino: Vector3
var tiempo: float = 0.0
var duracion: float = 0.75
var ignorar: Array[RID] = []
var al_suelo: Callable
var listo: bool = false
var llamas: CPUParticles3D

func _ready() -> void:
	add_to_group("proyectil_enemigo")
	llamas = CPUParticles3D.new()
	llamas.amount = 65
	llamas.lifetime = 0.35
	llamas.local_coords = false
	llamas.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	llamas.emission_sphere_radius = 0.19
	llamas.direction = Vector3.UP
	llamas.spread = 55.0
	llamas.gravity = Vector3(0, 2.5, 0)
	llamas.initial_velocity_min = 0.4
	llamas.initial_velocity_max = 2.2
	llamas.scale_amount_min = 0.4
	llamas.scale_amount_max = 1.2
	var curva := Gradient.new()
	curva.colors = PackedColorArray([Color(1, 0.95, 0.28, 1), Color(1, 0.22, 0.015, 0)])
	llamas.color_ramp = curva
	var malla := SphereMesh.new()
	malla.radius = 0.14
	malla.height = 0.28
	malla.radial_segments = 6
	malla.rings = 3
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.vertex_color_use_as_albedo = true
	malla.material = material
	llamas.mesh = malla
	llamas.emitting = false
	add_child(llamas)

func configurar(desde: Vector3, hacia: Vector3, excluir: RID, callback: Callable) -> void:
	inicio = desde
	destino = hacia - Vector3.UP * 0.12
	global_position = desde
	duracion = clampf(desde.distance_to(hacia) / 12.0, 0.28, 1.2)
	ignorar.append(excluir)
	al_suelo = callback
	llamas.emitting = true
	listo = true

func _physics_process(delta: float) -> void:
	if not listo:
		return
	tiempo += delta
	var t := minf(tiempo / duracion, 1.0)
	var siguiente := inicio.lerp(destino, t) + Vector3.UP * sin(t * PI) * 0.85
	var consulta := PhysicsRayQueryParameters3D.create(global_position, siguiente)
	consulta.exclude = ignorar
	consulta.hit_from_inside = true
	var golpe := get_world_3d().direct_space_state.intersect_ray(consulta)
	if not golpe.is_empty():
		var cuerpo := golpe.get("collider") as CollisionObject3D
		var punto: Vector3 = golpe["position"]
		global_position = punto
		if cuerpo != null:
			if cuerpo.is_in_group("jugador"):
				cuerpo.call("recibir_danio", 1, punto, "¡Esquiva el fuego de la incendiaria!")
			elif (cuerpo.collision_layer & (1 << 19)) != 0 and golpe["normal"].y > 0.5 and al_suelo.is_valid():
				al_suelo.call(punto)
		_finalizar()
		return
	global_position = siguiente
	if t >= 1.0:
		_finalizar()

func _finalizar() -> void:
	listo = false
	llamas.emitting = false
	get_tree().create_timer(0.4, false).timeout.connect(queue_free)
