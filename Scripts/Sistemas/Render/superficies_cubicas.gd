extends RefCounted
## Consolida colores planos en colores de vértice. La geometría, los pivotes,
## las texturas y todas las demás propiedades físicas del material se conservan.
const MATERIALES = preload("res://Scripts/Sistemas/Render/materiales_compatibles.gd")
const MAX_CACHE: int = 256
static var _cache: Dictionary = {}

static func aplicar(raiz: Node3D, permitir_transparentes: bool = false, color_heredado: bool = false) -> int:
	var reduccion: int = 0
	var materiales: Dictionary={}
	# Compatibility trabaja en sRGB y omite vertex_color_is_srgb. La
	# conversión lineal sólo corresponde a Forward+/Mobile. Los dos jefes
	# conservan el horneado histórico para no alterar su diseño aprobado.
	# Usar la configuración también durante importaciones sin pantalla.
	var metodo: String = ProjectSettings.get_setting("rendering/renderer/rendering_method", "gl_compatibility")
	var lineal: bool = color_heredado or metodo != "gl_compatibility"
	for nodo in raiz.find_children("*","MeshInstance3D",true,false):
		var instancia := nodo as MeshInstance3D
		if instancia.skin != null or not instancia.mesh is ArrayMesh: continue
		if instancia.material_override != null: continue
		var original: ArrayMesh = instancia.mesh as ArrayMesh
		if original.get_blend_shape_count() > 0 or original.get_surface_count()<2: continue
		var grupos: Dictionary = {}
		var valido: bool = true
		var firma_cache: String = str([original.get_rid(),permitir_transparentes,lineal])
		for i in range(original.get_surface_count()):
			var mat := instancia.get_active_material(i) as StandardMaterial3D
			if mat==null or mat.get_script()!=null or original.surface_get_primitive_type(i) != Mesh.PRIMITIVE_TRIANGLES:
				valido = false
				break
			if not materiales.has(mat):materiales[mat]=MATERIALES.describir(mat)
			var descripcion: Dictionary=materiales[mat]
			if not descripcion["sin_texturas"] or not permitir_transparentes and not descripcion["opaco"]:
				valido=false
				break
			firma_cache += descripcion["firma"]
			# SurfaceTool expande compresión/colores y conserva UV/tangentes.
			# Los flags de compresión del importador no son diferencias visuales.
			var formato: int=original.surface_get_format(i) & Mesh.ARRAY_FORMAT_NORMAL
			var clave: String = descripcion["colores"]+str(formato)
			if not grupos.has(clave): grupos[clave] = {"material":mat,"indices":[]}
			grupos[clave]["indices"].append(i)
		if not valido or grupos.size() >= original.get_surface_count(): continue
		# Clave compacta: no retener listas de propiedades de cada superficie
		# durante toda la sesión. SHA-256 conserva la firma completa de entrada.
		firma_cache = firma_cache.sha256_text()
		if _cache.has(firma_cache) and _cache[firma_cache]["origen"].get_ref()==original:
			var compartida: ArrayMesh=_cache[firma_cache]["resultado"].get_ref()
			if compartida != null:
				reduccion+=original.get_surface_count()-compartida.get_surface_count()
				instancia.mesh=compartida
				for i in range(compartida.get_surface_count()): instancia.set_surface_override_material(i,null)
				continue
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
				var base: Color = mat.albedo_color.srgb_to_linear() if lineal else mat.albedo_color
				for j in range(vertices.size()):
					var color: Color = previos[j] if mat.vertex_color_use_as_albedo and previos.size()==vertices.size() else Color.WHITE
					if lineal and mat.vertex_color_is_srgb: color = color.srgb_to_linear()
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
		resultado.custom_aabb=original.custom_aabb if original.custom_aabb!=AABB() else original.get_aabb()
		reduccion += original.get_surface_count()-resultado.get_surface_count()
		instancia.mesh = resultado
		for i in range(resultado.get_surface_count()): instancia.set_surface_override_material(i,null)
		# Sólo las instancias vivas retienen el resultado. Descargar un nivel
		# libera también sus mallas; la caché no prolonga su vida artificialmente.
		if _cache.size()>=MAX_CACHE:_cache.erase(_cache.keys()[0])
		_cache[firma_cache]={"origen":weakref(original),"resultado":weakref(resultado)}
	return reduccion
