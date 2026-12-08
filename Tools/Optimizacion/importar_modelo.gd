@tool
extends EditorScenePostImport
## Preparación reproducible en importación: no modifica FBX/Blender ni cambia
## rutas jugables. El resultado se guarda en la caché importada de Godot.
func _post_import(escena: Node) -> Object:
	if not escena is Node3D:return escena
	preload("res://Scripts/Sistemas/Render/hojas_estaticas.gd").aplicar(escena)
	preload("res://Scripts/Sistemas/Render/superficies_cubicas.gd").aplicar(escena)
	preload("res://Scripts/Sistemas/Render/sombras_exactas.gd").aplicar(escena)
	return escena
