extends RefCounted
## Recupera el pase de sombra liviano de las mallas fusionadas. Sólo une
## posiciones idénticas: conserva todos los triángulos y su orden. Nunca
## reemplaza la geometría visible ni procesa pieles, LODs o billboards.

static func aplicar(raiz: Node3D) -> int:
	var cantidad: int = 0
	for nodo in raiz.find_children("*", "GeometryInstance3D", true, false):
		var instancia := nodo as GeometryInstance3D
		if instancia.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF or instancia.material_override != null or instancia.material_overlay != null:
			continue
		var malla: Mesh
		if instancia is MeshInstance3D:
			if instancia.skin != null: continue
			malla = instancia.mesh
		elif instancia is MultiMeshInstance3D and instancia.multimesh != null:
			malla = instancia.multimesh.mesh
		if malla is ArrayMesh and preparar(malla): cantidad += 1
	return cantidad

static func preparar(malla: ArrayMesh) -> bool:
	if malla.shadow_mesh != null or malla.get_blend_shape_count() != 0:
		return false
	for superficie in range(malla.get_surface_count()):
		if malla.surface_get_primitive_type(superficie) != Mesh.PRIMITIVE_TRIANGLES:
			return false
		if (malla.surface_get_format(superficie) & (Mesh.ARRAY_FORMAT_BONES | Mesh.ARRAY_FORMAT_WEIGHTS)) != 0:
			return false
		var material := malla.surface_get_material(superficie) as StandardMaterial3D
		if material == null or material.get_script() != null or material.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED or material.is_grow_enabled() or material.billboard_mode != BaseMaterial3D.BILLBOARD_DISABLED:
			return false
	# No inventar ni descartar LODs: el pase de sombra debe usar los mismos
	# índices que el visible. Las fusiones actuales no generan LODs.
	var importador := ImporterMesh.from_mesh(malla)
	for superficie in range(importador.get_surface_count()):
		if importador.get_surface_lod_count(superficie) != 0: return false
	var sombra := ArrayMesh.new()
	for superficie in range(malla.get_surface_count()):
		var arrays: Array = malla.surface_get_arrays(superficie)
		var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var unicos := PackedVector3Array()
		var remapeo := PackedInt32Array()
		var posiciones: Dictionary = {}
		for vertice in vertices:
			if not posiciones.has(vertice):
				posiciones[vertice] = unicos.size()
				unicos.append(vertice)
			remapeo.append(posiciones[vertice])
		var indices := PackedInt32Array()
		if arrays[Mesh.ARRAY_INDEX] != null and not arrays[Mesh.ARRAY_INDEX].is_empty():
			for indice in arrays[Mesh.ARRAY_INDEX]: indices.append(remapeo[indice])
		else:
			indices = remapeo
		var datos: Array = []
		datos.resize(Mesh.ARRAY_MAX)
		datos[Mesh.ARRAY_VERTEX] = unicos
		datos[Mesh.ARRAY_INDEX] = indices
		sombra.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, datos)
	sombra.custom_aabb = malla.custom_aabb if malla.custom_aabb != AABB() else malla.get_aabb()
	malla.shadow_mesh = sombra
	return true
