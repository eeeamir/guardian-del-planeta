extends RefCounted
## Agrupa superficies estáticas por material dentro de cada objeto decorativo.
## Conserva sus padres (ocultación), modelos originales, colisiones y geometría.
static func aplicar(carpeta: Node3D) -> int:
	var reducidas: int = 0
	for raiz in carpeta.get_children():
		if not raiz is Node3D or raiz.name == "Restaurado" or String(raiz.name).begins_with("Coral"):
			continue
		var grupos: Dictionary = {}
		var originales: Array[MeshInstance3D] = []
		for nodo in raiz.find_children("*", "MeshInstance3D", true, false):
			var malla := nodo as MeshInstance3D
			if not malla.is_visible_in_tree() or not malla.mesh is ArrayMesh or malla.global_basis.determinant() <= 0.0:
				continue
			originales.append(malla)
			for superficie in range(malla.mesh.get_surface_count()):
				var material: Material = malla.get_active_material(superficie)
				if material == null:
					continue
				var clave: String = str(material.get_instance_id()) + "/" + str(malla.cast_shadow)
				if not grupos.has(clave):
					grupos[clave] = {"material": material, "sombras": malla.cast_shadow, "superficies": []}
				grupos[clave]["superficies"].append([malla, superficie])
		if originales.size() < 4 or grupos.size() >= originales.size():
			continue
		var contenedor := Node3D.new()
		contenedor.name = "VisualAgrupado"
		raiz.add_child(contenedor)
		var transformar: Transform3D = contenedor.global_transform.affine_inverse()
		for grupo in grupos.values():
			var superficie := SurfaceTool.new()
			superficie.begin(Mesh.PRIMITIVE_TRIANGLES)
			for dato in grupo["superficies"]:
				var origen: MeshInstance3D = dato[0]
				superficie.append_from(origen.mesh, int(dato[1]), transformar * origen.global_transform)
			superficie.set_material(grupo["material"])
			var visual := MeshInstance3D.new()
			visual.mesh = superficie.commit()
			visual.cast_shadow = grupo["sombras"]
			contenedor.add_child(visual)
		for original in originales:
			original.hide()
		reducidas += originales.size() - grupos.size()
	return reducidas
