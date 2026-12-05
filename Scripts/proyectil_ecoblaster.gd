extends Node3D
## Chorro de agua con espuma del EcoBláster (GDD 5.2).
## Avanza al punto 3D bajo el cursor; al tocar algo limpiable le aplica limpieza
## y confirma el impacto con salpicadura y sonido.
@export var velocidad: float = 32.0
@export var vida_maxima: float = 2.5
## Radio en el que el chorro limpia al llegar a su destino (manchas en el suelo).
@export var radio_salpicadura: float = 0.9

var objetivo: Vector3
var rumbo: Vector3
var tiempo: float = 0.0
var ignorar: Array[RID] = []
var potencia: float = 1.0
var es_semilla: bool = false
var tirador: Node

func usar_semilla(jugador: Node) -> void:
	es_semilla = true
	tirador = jugador
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.65, 0.9, 0.2)
	mat.emission_enabled = true
	mat.emission = Color(0.35, 0.75, 0.12)
	$NucleoLuminoso.material_override = mat
	$LuzSuave.light_color = Color(0.65, 0.9, 0.2)


func configurar(punto: Vector3, cuerpos_excluidos: Array, fuerza: float = 1.0) -> void:
	objetivo = punto
	potencia = fuerza
	ignorar.clear()
	for cuerpo in cuerpos_excluidos:
		if cuerpo is RID:
			ignorar.append(cuerpo)
	rumbo = (objetivo - global_position).normalized()
	if rumbo.length_squared() < 0.0001:
		queue_free()

func _physics_process(delta: float) -> void:
	tiempo += delta
	if tiempo >= vida_maxima:
		queue_free()
		return
	var paso: Vector3 = rumbo * velocidad * delta
	var restante: float = global_position.distance_to(objetivo)
	var ultimo_paso := restante <= paso.length()
	if ultimo_paso:
		paso = objetivo - global_position
	# Pequeña tolerancia numérica para detectar la superficie exacta al final.
	var fin_rayo: Vector3 = global_position + paso
	if ultimo_paso:
		fin_rayo += rumbo * 0.025
	var consulta: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(global_position, fin_rayo)
	consulta.exclude = ignorar
	consulta.hit_from_inside = true
	var choque: Dictionary = get_world_3d().direct_space_state.intersect_ray(consulta)
	if not choque.is_empty():
		_impactar(choque["position"], choque["collider"], choque["normal"])
		return
	if ultimo_paso:
		_impactar(objetivo, null, Vector3.ZERO)
		return
	global_position += paso

func _impactar(punto: Vector3, colisionador: Object, normal: Vector3) -> void:
	if es_semilla:
		var blanco: Node = colisionador as Node
		while blanco != null and not blanco.has_method("recibir_herramienta"):
			blanco = blanco.get_parent()
		if blanco != null:
			var respuesta: Dictionary = blanco.call("recibir_herramienta", "Sembrador")
			if is_instance_valid(tirador):
				tirador.emit_signal("mensaje", String(respuesta.get("texto", "")))
			if bool(respuesta.get("ok", false)):
				Sonidos.reproducir("impacto", -4.0)
		queue_free()
		return
	var limpiado: bool = false
	var nodo: Node = colisionador as Node
	while nodo != null:
		if nodo.has_method("recibir_limpieza"):
			nodo.call("recibir_limpieza", potencia, punto)
			limpiado = true
			break
		nodo = nodo.get_parent()
	if not limpiado:
		# Las manchas no tienen cuerpo físico: permitir limpiarlas al tocar
		# su superficie, sin alcanzar enemigos detrás de muros o pisos.
		for candidato in get_tree().get_nodes_in_group("limpiable"):
			var c3: Node3D = candidato as Node3D
			if c3 == null or not c3.is_visible_in_tree() or not c3.has_method("recibir_limpieza"):
				continue
			if c3.has_method("esta_limpio") and c3.call("esta_limpio"):
				continue
			if colisionador != null and not c3.is_in_group("mancha"):
				continue
			var centro: Vector3 = c3.call("punto_de_mira") if c3.has_method("punto_de_mira") else c3.global_position
			if centro.distance_to(punto) <= radio_salpicadura:
				c3.call("recibir_limpieza", potencia, punto)
				limpiado = true
				break
	# No inventar una salpicadura al agotar el alcance en el aire.
	if colisionador != null or limpiado:
		var direccion: Vector3 = normal.normalized() if normal.length_squared() > 0.001 else -rumbo
		_salpicadura(punto, limpiado, direccion)
	queue_free()

func _salpicadura(punto: Vector3, efectivo: bool, normal: Vector3) -> void:
	var p: CPUParticles3D = CPUParticles3D.new()
	p.emitting = false
	p.local_coords = false
	p.one_shot = true
	p.amount = 12 if efectivo else 6
	p.lifetime = 0.32
	p.explosiveness = 1.0
	p.direction = normal
	p.spread = 48.0
	p.initial_velocity_min = 0.8
	p.initial_velocity_max = 1.8
	p.gravity = Vector3(0, -9.8, 0)
	var malla: SphereMesh = SphereMesh.new()
	malla.radius = 0.045
	malla.height = 0.09
	malla.radial_segments = 6
	malla.rings = 3
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(0.85, 1.0, 1.0) if efectivo else Color(0.4, 0.9, 0.85)
	malla.material = mat
	p.mesh = malla
	get_tree().current_scene.add_child(p)
	p.global_position = punto + normal * 0.035
	p.restart()
	p.emitting = true
	get_tree().create_timer(1.0).timeout.connect(p.queue_free)
	if efectivo:
		Sonidos.reproducir("impacto", -3.0, randf_range(0.9, 1.1))
