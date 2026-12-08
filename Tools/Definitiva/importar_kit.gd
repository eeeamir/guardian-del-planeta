@tool
extends EditorScenePostImport
## Blender COLOR_0 is linear and contains the kit's palette. Keep it explicit
## in imported materials, including articulated enemy pivots and editor previews.
func _post_import(scene: Node) -> Object:
	_aplicar(scene)
	return scene
func _aplicar(n: Node) -> void:
	if n is MeshInstance3D:
		var mi:=n as MeshInstance3D
		for i in range(mi.mesh.get_surface_count()):
			var mat:=mi.mesh.surface_get_material(i) as StandardMaterial3D
			if mat!=null and "ColorVertice" in mat.resource_name:
				mat.vertex_color_use_as_albedo=true
				mat.vertex_color_is_srgb=false
	for hijo in n.get_children(): _aplicar(hijo)
