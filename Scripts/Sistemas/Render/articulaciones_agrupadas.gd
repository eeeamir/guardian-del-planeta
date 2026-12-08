extends Node3D
## Render rígido de Solaris: cada malla conserva exactamente el movimiento de
## su nodo mediante un hueso con peso 1. Los pivotes y controladores originales
## siguen mandando; no se deforma la geometría ni se reescribe el GLB.
const MATERIALES = preload("res://Scripts/Sistemas/Render/materiales_compatibles.gd")
var esqueleto: Skeleton3D
var vinculos := Skin.new()
var fuentes: Array[Dictionary] = []
var grupos: Dictionary = {}
var activo: bool = true

func configurar(pose: Node3D) -> void:
	process_priority = 100 # Después de las poses/controladores, antes del render.
	esqueleto = Skeleton3D.new()
	esqueleto.name = "ArticulacionesRender"
	add_child(esqueleto)
	var originales: Array = pose.find_children("*", "MeshInstance3D", true, false)
	var inversa: Transform3D = global_transform.affine_inverse()
	for nodo in originales:
		var fuente := nodo as MeshInstance3D
		if not fuente.mesh is ArrayMesh or fuente.skin != null or fuente.material_override != null or fuente.material_overlay != null:
			continue
		if fuente.mesh.get_blend_shape_count() > 0 or fuente.global_basis.determinant() <= 0.0 or fuente.visibility_range_begin != 0.0 or fuente.visibility_range_end != 0.0:
			continue
		var admisible: bool = true
		for superficie in range(fuente.mesh.get_surface_count()):
			var material := fuente.get_active_material(superficie) as StandardMaterial3D
			if material == null or material.get_script() != null or material.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
				admisible = false
		if not admisible: continue
		var indice: int = fuentes.size()
		var reposo: Transform3D = inversa * fuente.global_transform
		esqueleto.add_bone("Pieza%d" % indice)
		esqueleto.set_bone_rest(indice, reposo)
		vinculos.add_bind(indice, reposo.affine_inverse())
		var limites: AABB=fuente.mesh.custom_aabb if fuente.mesh.custom_aabb!=AABB() else fuente.get_aabb()
		var datos: Dictionary = {"nodo":fuente, "capas":fuente.layers, "sombras":fuente.cast_shadow, "reposo":reposo, "separado":false, "limites":limites}
		fuentes.append(datos)
		fuente.set_meta("render_articulado", datos)
		for superficie in range(fuente.mesh.get_surface_count()):
			var material: Material = fuente.get_active_material(superficie)
			# El nombre también se conserva: la restauración distingue energía y metal.
			var clave: String = MATERIALES.firma(material) + str([material.resource_name, fuente.cast_shadow, fuente.layers, fuente.gi_mode])
			if not grupos.has(clave):
				var herramienta := SurfaceTool.new()
				herramienta.begin(Mesh.PRIMITIVE_TRIANGLES)
				herramienta.set_material(material)
				grupos[clave] = {"herramienta":herramienta, "sombras":fuente.cast_shadow, "capas":fuente.layers, "gi":fuente.gi_mode, "indices":{}}
			grupos[clave]["indices"][indice]=true
			var arrays: Array = fuente.mesh.surface_get_arrays(superficie)
			var cantidad: int = arrays[Mesh.ARRAY_VERTEX].size()
			var huesos := PackedInt32Array()
			huesos.resize(cantidad * 4)
			var pesos := PackedFloat32Array()
			pesos.resize(cantidad * 4)
			for vertice in range(cantidad):
				huesos[vertice * 4] = indice
				pesos[vertice * 4] = 1.0
			arrays[Mesh.ARRAY_BONES] = huesos
			arrays[Mesh.ARRAY_WEIGHTS] = pesos
			var temporal := ArrayMesh.new()
			temporal.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
			(grupos[clave]["herramienta"] as SurfaceTool).append_from(temporal, 0, reposo)
		fuente.layers = 0
		fuente.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for grupo in grupos.values():
		var pieza := MeshInstance3D.new()
		pieza.name = "RenderRigido"
		pieza.mesh = (grupo["herramienta"] as SurfaceTool).commit()
		pieza.skin = vinculos
		pieza.cast_shadow = grupo["sombras"]
		pieza.layers = grupo["capas"]
		pieza.gi_mode = grupo["gi"]
		add_child(pieza)
		pieza.skeleton = pieza.get_path_to(esqueleto)
		grupo["visual"]=pieza
	actualizar()

func _process(_delta: float) -> void:
	actualizar()

func actualizar() -> void:
	if not activo: return
	var inversa: Transform3D = global_transform.affine_inverse()
	var limites_actuales: Dictionary={}
	for indice in range(fuentes.size()):
		var datos: Dictionary = fuentes[indice]
		var fuente: MeshInstance3D = datos["nodo"]
		if not is_instance_valid(fuente) or not fuente.is_visible_in_tree() or datos["separado"]:
			# Una base nula no se puede descomponer en Quaternion. Ocultar sólo
			# por escala después de establecer una transformación válida.
			esqueleto.set_bone_global_pose(indice, Transform3D.IDENTITY)
			esqueleto.set_bone_pose_scale(indice, Vector3.ZERO)
			continue
		var transformacion: Transform3D=inversa * fuente.global_transform
		esqueleto.set_bone_global_pose(indice, transformacion)
		limites_actuales[indice]=transformacion*datos["limites"]
	# Cajas actuales por lote, en vez de una caja gigante que mantenga todo el
	# jefe dentro del frustum cuando sólo entra un extremo de un ala.
	for grupo in grupos.values():
		var primera: bool=true
		var limites: AABB
		for indice in grupo["indices"]:
			if not limites_actuales.has(indice):continue
			limites=limites_actuales[indice] if primera else limites.merge(limites_actuales[indice])
			primera=false
		var visual: MeshInstance3D=grupo["visual"]
		visual.visible=not primera
		if not primera:visual.custom_aabb=limites

static func separar(fuente: MeshInstance3D, separado: bool) -> void:
	if not fuente.has_meta("render_articulado"): return
	var datos: Dictionary = fuente.get_meta("render_articulado")
	datos["separado"] = separado
	fuente.layers = datos["capas"] if separado else 0
	fuente.cast_shadow = datos["sombras"] if separado else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func desactivar() -> void:
	activo = false
	set_process(false)
	hide()
	for datos in fuentes:
		var fuente: MeshInstance3D = datos["nodo"]
		if not is_instance_valid(fuente): continue
		fuente.layers = datos["capas"]
		fuente.cast_shadow = datos["sombras"]
		fuente.remove_meta("render_articulado")
