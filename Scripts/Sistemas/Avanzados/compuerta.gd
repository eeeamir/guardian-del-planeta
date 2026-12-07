extends StaticBody3D
@export var fase_minima: int = 2
@export var objetivos_requeridos: PackedStringArray = []
var abierta: bool = false
func _ready() -> void:
	add_to_group("compuerta_avanzada")
func actualizar(fase: int, objetivos: Dictionary) -> void:
	var cumple: bool = fase >= fase_minima
	for id in objetivos_requeridos:
		cumple = cumple and objetivos.has(id) and bool(objetivos[id].call("completo"))
	if cumple == abierta:
		return
	abierta = cumple
	($Colision as CollisionShape3D).set_deferred("disabled", abierta)
	$Aviso.visible = not abierta
	var tween := create_tween()
	var hoja := get_node_or_null("Visual/Hoja") as Node3D
	tween.tween_property(hoja if hoja != null else $Visual, "position:y", -2.5 if abierta and hoja != null else -4.5 if abierta else 0.0, 0.6)
