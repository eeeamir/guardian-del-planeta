@tool
extends Node3D
const VISUAL = preload("res://Scripts/Sistemas/visual_ajustable.gd")
@export var recurso: PackedScene
@export var dimensiones: Vector3 = Vector3(2,2,2)
@export var exacto: bool = false
@export var colision: bool = false
@export var caja_colision: Vector3 = Vector3(1,1,1)

func _ready() -> void:
	if recurso != null and not has_node("ModeloAsset"):
		var pivote: Node3D = VISUAL.instalar(self,recurso,dimensiones)
		if exacto:
			VISUAL.ajustar(pivote,dimensiones,false,true)
	if colision and not has_node("CuerpoPrincipal"):
		var cuerpo := StaticBody3D.new()
		cuerpo.name = "CuerpoPrincipal"
		add_child(cuerpo)
		var forma := CollisionShape3D.new()
		var caja := BoxShape3D.new()
		caja.size = caja_colision
		forma.shape = caja
		forma.position.y = caja_colision.y * 0.5
		cuerpo.add_child(forma)
