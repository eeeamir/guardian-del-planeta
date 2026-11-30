extends Node3D
## Compactador de la arena (GDD 3.1.2 y 9.4): actúa por intervalos.
## Antes de golpear, su zona del suelo parpadea en rojo; si el Guardián está
## dentro cuando baja la prensa, pierde dos segmentos de vida (ataque fuerte).

@export var tamano_zona: float = 4.0
@export var intervalo: float = 4.5
@export var desfase: float = 0.0
@export var segundos_aviso: float = 1.5
@export var activo: bool = false

enum Fase { ESPERA, AVISO, GOLPE, SUBIDA }
var fase: Fase = Fase.ESPERA
var tiempo: float = 0.0
var _zona: MeshInstance3D
var _mat_zona: StandardMaterial3D
var _prensa: Node3D


func _ready() -> void:
	add_to_group("compactador")
	tiempo = intervalo + desfase
	_zona = MeshInstance3D.new()
	_zona.name = "ZonaPeligro"
	var b: BoxMesh = BoxMesh.new()
	b.size = Vector3(tamano_zona, 0.04, tamano_zona)
	_mat_zona = Resaltado.material_plano(Color(1.0, 0.25, 0.2, 0.25))
	_mat_zona.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	b.material = _mat_zona
	_zona.mesh = b
	_zona.position = Vector3(0, 0.06, 0)
	add_child(_zona)
	_prensa = get_node_or_null("Prensa")
	if _prensa == null:
		_prensa = Node3D.new()
		_prensa.name = "Prensa"
		add_child(_prensa)
		_prensa.add_child(Resaltado.caja(Vector3(tamano_zona * 0.9, 0.5, tamano_zona * 0.9), Color(0.35, 0.35, 0.38), Vector3.ZERO, "Placa"))
		_prensa.add_child(Resaltado.caja(Vector3(0.5, 4.0, 0.5), Color(0.25, 0.25, 0.28), Vector3(0, 2.2, 0), "Piston"))
		for i in range(4):
			var franja: MeshInstance3D = Resaltado.caja(Vector3(tamano_zona * 0.9 + 0.02, 0.12, 0.25), Color(0.95, 0.8, 0.1) if i % 2 == 0 else Color(0.1, 0.1, 0.1), Vector3(0, 0, -tamano_zona * 0.35 + i * tamano_zona * 0.23), "Franja%d" % i)
			_prensa.add_child(franja)
	_prensa.position.y = 4.0
	_actualizar_color()


func activar(si: bool) -> void:
	activo = si
	fase = Fase.ESPERA
	tiempo = intervalo * 0.5 + desfase
	_prensa.position.y = 4.0
	_actualizar_color()


func _actualizar_color() -> void:
	_mat_zona.albedo_color = Color(1.0, 0.25, 0.2, 0.35 if activo else 0.15)


func _process(delta: float) -> void:
	if not activo:
		return
	tiempo -= delta
	match fase:
		Fase.ESPERA:
			if tiempo <= 0.0:
				fase = Fase.AVISO
				tiempo = segundos_aviso
				Sonidos.reproducir("aviso_mugrin", -8.0, 0.7)
		Fase.AVISO:
			var parpadeo: bool = int(tiempo * 8.0) % 2 == 0
			_mat_zona.albedo_color = Color(1.0, 0.15, 0.1, 0.75 if parpadeo else 0.3)
			_prensa.position.y = 4.0 + sin(tiempo * 40.0) * 0.04
			if tiempo <= 0.0:
				fase = Fase.GOLPE
				tiempo = 0.15
		Fase.GOLPE:
			_prensa.position.y = lerpf(0.3, 4.0, maxf(0.0, tiempo / 0.15))
			if tiempo <= 0.0:
				_prensa.position.y = 0.3
				_golpear()
				fase = Fase.SUBIDA
				tiempo = 1.2
		Fase.SUBIDA:
			_prensa.position.y = lerpf(4.0, 0.3, maxf(0.0, tiempo / 1.2))
			if tiempo <= 0.0:
				fase = Fase.ESPERA
				tiempo = intervalo
				_actualizar_color()


func _golpear() -> void:
	Sonidos.reproducir("danio", -2.0, 0.6)
	_mat_zona.albedo_color = Color(1.0, 0.25, 0.2, 0.35)
	var j: Node3D = get_tree().get_first_node_in_group("jugador") as Node3D
	if j == null:
		return
	var local: Vector3 = j.global_position - global_position
	var mitad: float = tamano_zona * 0.5
	if absf(local.x) < mitad and absf(local.z) < mitad and local.y < 2.5:
		j.call("recibir_danio", 2, global_position, "¡El compactador te alcanzó! Sal de la zona roja cuando parpadee.")


func contiene(punto: Vector3) -> bool:
	var local: Vector3 = punto - global_position
	return absf(local.x) < tamano_zona * 0.5 and absf(local.z) < tamano_zona * 0.5
