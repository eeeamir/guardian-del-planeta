extends RefCounted
## Une sólo hojas hermanas de modelos explícitamente revisados. Los padres y
## sus pivotes permanecen; jamás atraviesa una articulación para crear un lote.
const MATERIALES = preload("res://Scripts/Sistemas/Render/materiales_compatibles.gd")
const PROPIEDADES = ["cast_shadow","layers","transparency","material_overlay","gi_mode","lod_bias","visibility_range_begin","visibility_range_end","visibility_range_begin_margin","visibility_range_end_margin","visibility_range_fade_mode","extra_cull_margin","ignore_occlusion_culling"]

static func modelo_revisado(ruta: String) -> bool:
	var codigo: String=ruta.get_file().substr(0,3)
	return ("/Mundo 2/" in ruta and codigo in ["N27","N28","O09","N32","O11","N43","N46","N48"]) or ("/Mundo 4/" in ruta and codigo in ["N23","O07","O15","O16","N27"]) or ("/Mundo 5/" in ruta and codigo in ["O17","N16","O05"])

static func aplicar(raiz: Node3D) -> int:
	var reducidas: int=0
	var firmas: Dictionary={}
	var padres: Array[Node]=[raiz]
	padres.append_array(raiz.find_children("*","Node3D",true,false))
	for padre in padres:
		var grupos: Dictionary={}
		for hijo in padre.get_children():
			if not hijo is MeshInstance3D: continue
			var pieza:=hijo as MeshInstance3D
			if not pieza.mesh is ArrayMesh or pieza.skin!=null or pieza.get_script()!=null or pieza.get_child_count()>0 or not pieza.visible or pieza.transform.basis.determinant()<=0.0 or pieza.material_override!=null or pieza.is_in_group("no_fusionar"): continue
			if (pieza.mesh as ArrayMesh).get_blend_shape_count()>0: continue
			var valida: bool=true
			for i in range(pieza.mesh.get_surface_count()):
				if pieza.get_active_material(i)==null or pieza.mesh.surface_get_primitive_type(i)!=Mesh.PRIMITIVE_TRIANGLES: valida=false
			if not valida:continue
			var valores: Array=[]
			for propiedad in PROPIEDADES:valores.append(pieza.get(propiedad))
			var clave: String=str(valores)
			if not grupos.has(clave):grupos[clave]={"piezas":[],"propiedades":valores}
			grupos[clave]["piezas"].append(pieza)
		for grupo in grupos.values():
			if grupo["piezas"].size()<2:continue
			var superficies: Dictionary={}
			var limites: AABB=grupo["piezas"][0].transform*grupo["piezas"][0].get_aabb()
			for pieza in grupo["piezas"]:
				limites=limites.merge(pieza.transform*pieza.get_aabb())
				for i in range(pieza.mesh.get_surface_count()):
					var material: Material=pieza.get_active_material(i)
					if not firmas.has(material):firmas[material]=MATERIALES.firma(material)
					var clave: String=firmas[material]+"/"+str(pieza.mesh.surface_get_format(i))
					if not superficies.has(clave):
						var herramienta:=SurfaceTool.new();herramienta.begin(Mesh.PRIMITIVE_TRIANGLES)
						superficies[clave]={"herramienta":herramienta,"material":material}
					(superficies[clave]["herramienta"] as SurfaceTool).append_from(pieza.mesh,i,pieza.transform)
			var resultado:=ArrayMesh.new()
			for superficie in superficies.values():
				(superficie["herramienta"] as SurfaceTool).set_material(superficie["material"])
				(superficie["herramienta"] as SurfaceTool).commit(resultado)
			# Los FBX usan cajas conservadoras transformadas. Recalcular sólo
			# desde vértices las estrecha y alteraría ajuste/colisiones derivados.
			resultado.custom_aabb=limites
			var lote:=MeshInstance3D.new();lote.name="HojasEstaticas";lote.mesh=resultado
			for i in range(PROPIEDADES.size()):lote.set(PROPIEDADES[i],grupo["propiedades"][i])
			padre.add_child(lote)
			lote.owner=raiz
			for pieza in grupo["piezas"]:pieza.mesh=null
			reducidas+=grupo["piezas"].size()-1
	return reducidas
