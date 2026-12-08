@tool
extends "res://Scripts/Sistemas/Avanzados/decoracion_tematica.gd"
var rotor: Node3D
func _ready() -> void:
	super._ready()
	rotor=find_child("Rotor",true,false) as Node3D
func _process(delta: float) -> void:
	if rotor!=null:rotor.rotate_z(delta*.8)
