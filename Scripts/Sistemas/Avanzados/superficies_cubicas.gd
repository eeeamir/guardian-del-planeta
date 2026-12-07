extends RefCounted
## Consolida colores planos en colores de vértice. La geometría, los pivotes,
## las texturas y todas las demás propiedades físicas del material se conservan.
static func aplicar(raiz: Node3D) -> int:
	var reduccion: int = 0
	for nodo in raiz.find_children("*","MeshInstance3D",true,false):
		var instancia := nodo as MeshInstance3D
		if instancia.skin != null or not instancia.mesh is ArrayMesh: continue
		var original: ArrayMesh = instancia.mesh as ArrayMesh
		if original.get_blend_shape_count() > 0: continue
		var grupos: Dictionary = {}
		var valido: bool = true
		for i in range(original.get_surface_count()):
			var mat := instancia.get_active_material(i) as StandardMaterial3D
			if mat == null or original.surface_get_primitive_type(i) != Mesh.PRIMITIVE_TRIANGLES:
				valido = false
				break
			var propiedades: Array = []
			for propiedad in mat.get_property_list():
				var nombre: String = propiedad["name"]
				if int(propiedad["usage"]) & PROPERTY_USAGE_STORAGE == 0: continue
				if nombre in ["resource_name","resource_path","resource_local_to_scene","albedo_color","vertex_color_use_as_albedo","vertex_color_is_srgb"]: continue
				var valor: Variant = mat.get(nombre)
				if valor is Texture2D or nombre == "next_pass" and valor != null:
					valido = false
					break
				propiedades.append([nombre,valor])
			if not valido: break
			var clave: String = str(propiedades)
			if not grupos.has(clave): grupos[clave] = {"material":mat,"indices":[]}
			grupos[clave]["indices"].append(i)
		if not valido or grupos.size() >= original.get_surface_count(): continue
		var resultado := ArrayMesh.new()
		for grupo in grupos.values():
			var st := SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			for indice in grupo["indices"]:
				var mat := instancia.get_active_material(indice) as StandardMaterial3D
				var arrays: Array = original.surface_get_arrays(indice)
				var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
				var previos: PackedColorArray = arrays[Mesh.ARRAY_COLOR] if arrays[Mesh.ARRAY_COLOR] != null else PackedColorArray()
				var colores := PackedColorArray()
				var base: Color = mat.albedo_color.srgb_to_linear()
				for j in range(vertices.size()):
					var color: Color = previos[j] if mat.vertex_color_use_as_albedo and previos.size()==vertices.size() else Color.WHITE
					if mat.vertex_color_is_srgb: color = color.srgb_to_linear()
					colores.append(color * base)
				arrays[Mesh.ARRAY_COLOR] = colores
				var temporal := ArrayMesh.new()
				temporal.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
				st.append_from(temporal,0,Transform3D.IDENTITY)
			var material := (grupo["material"] as StandardMaterial3D).duplicate() as StandardMaterial3D
			material.albedo_color = Color.WHITE
			material.vertex_color_use_as_albedo = true
			material.vertex_color_is_srgb = false
			st.set_material(material)
			st.commit(resultado)
		reduccion += original.get_surface_count()-resultado.get_surface_count()
		instancia.mesh = resultado
		for i in range(resultado.get_surface_count()): instancia.set_surface_override_material(i,null)
	return reduccion
