extends Node3D
## Parte del Rey Basurón que se limpia con el EcoBláster:
## placas de la armadura (fase 1) y núcleos expuestos (fase 3).

signal limpiada(parte: Node3D)
signal golpeada(parte: Node3D)

@export var golpes_necesarios: int = 3
@export var activa: bool = true

var golpes: int = 0
var limpia: bool = false
var _tween_golpe: Tween

@onready var malla: Node3D = get_node_or_null("Malla")
@onready var cuerpo: CollisionObject3D = get_node_or_null("Cuerpo")


func _ready() -> void:
	set_activa(activa)


func set_activa(si: bool) -> void:
	activa = si and not limpia
	visible = activa
	if cuerpo != null:
		cuerpo.process_mode = Node.PROCESS_MODE_INHERIT if activa else Node.PROCESS_MODE_DISABLED
		for h in cuerpo.get_children():
			if h is CollisionShape3D:
				(h as CollisionShape3D).set_deferred("disabled", not activa)
	if activa:
		add_to_group("limpiable")
	else:
		remove_from_group("limpiable")


func esta_limpio() -> bool:
	return limpia or not activa


func punto_de_mira() -> Vector3:
	return global_position


func recibir_limpieza(_potencia: float, _punto: Vector3) -> void:
	if limpia or not activa:
		return
	golpes += 1
	golpeada.emit(self)
	if malla != null:
		if _tween_golpe != null and _tween_golpe.is_valid():
			_tween_golpe.kill()
		_tween_golpe = create_tween()
		_tween_golpe.tween_property(malla, "scale", Vector3.ONE * 1.10, 0.06)
		_tween_golpe.tween_property(malla, "scale", Vector3.ONE * lerpf(1.0, 0.76, float(golpes) / float(golpes_necesarios)), 0.12)
	if golpes >= golpes_necesarios:
		limpiar(true)


func limpiar(efectos: bool) -> void:
	limpia = true
	set_activa(false)
	limpia = true
	if efectos:
		Sonidos.reproducir("foco_limpio", -3.0, 1.2)
		limpiada.emit(self)
