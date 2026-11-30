extends Node3D
## Mancha o charco contaminado (GDD 6.1 y 9.3).
## Mientras exista hace que el Guardián vaya más lento. Se limpia con el
## EcoBláster: las manchas pequeñas con un chorro, los charcos con varios.

signal limpiada(mancha: Node3D)

@export var radio: float = 0.9
@export var golpes_necesarios: int = 1
@export var color: Color = Color(0.28, 0.22, 0.12, 0.85)
## Los charcos del escenario cuentan como tarea de restauración.
@export var cuenta_como_tarea: bool = false
@export var id_mancha: String = ""

var limpia: bool = false
var golpes: int = 0
var _malla: MeshInstance3D


func _ready() -> void:
	add_to_group("limpiable")
	add_to_group("mancha")
	if cuenta_como_tarea:
		add_to_group("charco")
	_malla = MeshInstance3D.new()
	_malla.name = "Mancha"
	var c: CylinderMesh = CylinderMesh.new()
	c.top_radius = radio
	c.bottom_radius = radio
	c.height = 0.04
	c.radial_segments = 12
	c.material = Resaltado.material_plano(color)
	_malla.mesh = c
	_malla.position.y = 0.04
	add_child(_malla)
	if cuenta_como_tarea:
		# Burbujas para que se lea como charco contaminado.
		for i in range(4):
			var b: MeshInstance3D = Resaltado.caja(Vector3.ONE * 0.12, color.lightened(0.3), Vector3(randf_range(-radio, radio) * 0.6, 0.08, randf_range(-radio, radio) * 0.6), "Burbuja")
			add_child(b)
	else:
		scale = Vector3(0.2, 1, 0.2)
		create_tween().tween_property(self, "scale", Vector3.ONE, 0.25)


func esta_limpio() -> bool:
	return limpia


func punto_de_mira() -> Vector3:
	return global_position + Vector3.UP * 0.05


func recibir_limpieza(_potencia: float, _punto: Vector3) -> void:
	if limpia:
		return
	golpes += 1
	if golpes < golpes_necesarios:
		var restante: float = 1.0 - float(golpes) / float(golpes_necesarios)
		create_tween().tween_property(_malla, "scale", Vector3(lerpf(0.35, 1.0, restante), 1, lerpf(0.35, 1.0, restante)), 0.15)
		return
	limpia = true
	remove_from_group("limpiable")
	limpiada.emit(self)
	var t: Tween = create_tween()
	t.tween_property(self, "scale", Vector3(0.01, 1, 0.01), 0.25)
	t.tween_callback(_terminar)


func _terminar() -> void:
	if cuenta_como_tarea:
		hide()
	else:
		queue_free()


func restaurar_limpia() -> void:
	limpia = true
	remove_from_group("limpiable")
	hide()


func contiene(punto: Vector3) -> bool:
	return not limpia and Vector2(punto.x - global_position.x, punto.z - global_position.z).length() < radio * scale.x and absf(punto.y - global_position.y) < 2.2
