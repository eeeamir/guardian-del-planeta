class_name NieblaZona
extends Node3D
## Zona de baja visibilidad del Mundo 3 (GDD 9.5, nivel 3-2).
## Humo espeso que sale de uno o más emisores. Mientras alguno siga
## encendido, la zona se ve cubierta y dentro de ella la vista se nubla un
## poco (nunca hasta perder la orientación: la flecha y los símbolos de los
## emisores siguen visibles). Al apagar todos sus emisores se despeja.
## No hace daño ni gasta filtro por sí sola (eso lo hacen las nubes).

signal despejada(zona: Node3D)

const U = preload("res://Scripts/Mundo3/util_m3.gd")

@export var id_zona: String = "N1"
## Ancho (x), alto (y) y largo (z) de la zona, centrada en el nodo.
@export var tamano: Vector3 = Vector3(26, 5, 24)
## IDs de los emisores que alimentan esta niebla.
@export var emisores_ids: Array[String] = []

var limpia: bool = false
var _humo: CPUParticles3D
var _letrero: Label3D
var _material: StandardMaterial3D


func _ready() -> void:
	add_to_group("niebla")
	_humo = CPUParticles3D.new()
	_humo.name = "Humo"
	_humo.amount = 70
	_humo.lifetime = 9.0
	_humo.preprocess = 9.0
	_humo.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_humo.emission_box_extents = Vector3(tamano.x * 0.5, 0.6, tamano.z * 0.5)
	_humo.direction = Vector3.UP
	_humo.spread = 25.0
	_humo.gravity = Vector3.ZERO
	_humo.initial_velocity_min = 0.15
	_humo.initial_velocity_max = 0.4
	_humo.scale_amount_min = 0.8
	_humo.scale_amount_max = 1.4
	var curva: Curve = Curve.new()
	curva.add_point(Vector2(0, 0.6))
	curva.add_point(Vector2(0.5, 1.0))
	curva.add_point(Vector2(1, 0.7))
	_humo.scale_amount_curve = curva
	var grad: Gradient = Gradient.new()
	grad.set_color(0, Color(1, 1, 1, 0.0))
	grad.set_color(1, Color(1, 1, 1, 0.0))
	grad.add_point(0.2, Color(1, 1, 1, 1))
	grad.add_point(0.8, Color(1, 1, 1, 1))
	_humo.color_ramp = grad
	var q: QuadMesh = QuadMesh.new()
	q.size = Vector2(10, 7)
	_material = StandardMaterial3D.new()
	_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_material.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	_material.vertex_color_use_as_albedo = true
	_material.albedo_color = Color(0.46, 0.42, 0.52, 0.38)
	_material.albedo_texture = _textura_suave()
	_material.disable_receive_shadows = true
	q.material = _material
	_humo.mesh = q
	_humo.position.y = 1.2
	_humo.add_to_group("sin_contorno")
	add_child(_humo)
	_letrero = U.letrero(self, "NIEBLA: APAGA SUS EMISORES", 4.2, Color(1.0, 0.75, 0.5), 40)
	_letrero.position.z = tamano.z * 0.5


## Mancha redonda con borde suave para que el humo no se vea en cuadros.
func _textura_suave() -> Texture2D:
	var g: Gradient = Gradient.new()
	g.set_color(0, Color(1, 1, 1, 1))
	g.set_color(1, Color(1, 1, 1, 0))
	var t: GradientTexture2D = GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	t.width = 64
	t.height = 64
	return t


func contiene(p: Vector3) -> bool:
	var l: Vector3 = to_local(p)
	return absf(l.x) <= tamano.x * 0.5 and absf(l.z) <= tamano.z * 0.5 and l.y < tamano.y + 2.0


func esta_limpia() -> bool:
	return limpia


## Comprueba si ya no queda ningún emisor encendido entre "emisores".
func revisar(emisores: Array, con_efectos: bool) -> void:
	if limpia:
		return
	for e in emisores:
		if String(e.get("id_emisor")) in emisores_ids and not bool(e.call("esta_apagado")):
			return
	despejar(con_efectos)


func despejar(con_efectos: bool) -> void:
	if limpia:
		return
	limpia = true
	_letrero.visible = false
	if con_efectos:
		_humo.emitting = false
		var t: Tween = create_tween()
		t.tween_property(_material, "albedo_color:a", 0.0, 2.5)
		t.tween_callback(func(): _humo.visible = false)
		despejada.emit(self)
	else:
		_humo.emitting = false
		_humo.visible = false
