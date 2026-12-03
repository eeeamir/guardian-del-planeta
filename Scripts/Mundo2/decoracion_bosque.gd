@tool
extends Node3D
const VISUAL = preload("res://Scripts/Sistemas/visual_ajustable.gd")
@export var recurso: PackedScene
@export var dimensiones: Vector3 = Vector3(2, 3, 2)
@export var colision: bool = true
@export var ancho_colision: float = 0.8

func _ready() -> void:
	if recurso == null or has_node("ModeloAsset"):
		return
	VISUAL.instalar(self, recurso, dimensiones)
	if colision:
		var cuerpo := StaticBody3D.new()
		add_child(cuerpo)
		var forma := CollisionShape3D.new()
		var caja := BoxShape3D.new()
		caja.size = Vector3(ancho_colision, dimensiones.y, ancho_colision)
		forma.shape = caja
		forma.position.y = dimensiones.y * 0.5
		cuerpo.add_child(forma)
