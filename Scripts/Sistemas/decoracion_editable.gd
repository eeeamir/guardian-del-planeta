@tool
extends Node3D
## El FBX es una instancia explícita de la escena. Solo se normaliza el pivote.
const VISUAL = preload("res://Scripts/Sistemas/visual_ajustable.gd")
@export var dimensiones: Vector3 = Vector3(2, 2, 2)
@export var exacto: bool = false
@export var ajuste_exacto: bool = false

func _ready() -> void:
	var pivote := get_node_or_null("ModeloAsset") as Node3D
	if pivote != null:
		VISUAL.ajustar(pivote, dimensiones, false, exacto or ajuste_exacto)
