@tool
extends "res://Scripts/Sistemas/decoracion_editable.gd"
func _ready() -> void:
	if Engine.is_editor_hint():
		super._ready()
	else:
		hide()
