extends RefCounted
## MultiMesh por sectores de 8 m para módulos estáticos revisados. Conserva
## nodos, colisiones y visibilidad; la transparencia de cámara usa el original.
const MODULOS = ["valla_marina.glb","valla_celeste.glb","muelle_modular.glb","poste_muelle.glb","borde_costero.glb","levitador.glb","N49_Limite_rocoso_arena.fbx"]
const PROPIEDADES = preload("res://Scripts/Sistemas/Render/hojas_estaticas.gd").PROPIEDADES

static func aplicar(carpeta: Node3D) -> int:
	var grupos: Dictionary={}
	for origen in carpeta.find_children("*","MeshInstance3D",true,false):
		var pieza:=origen as MeshInstance3D
		if pieza.mesh==null or pieza.skin!=null or pieza.has_meta("lote_repetido") or pieza.get_script()!=null or not pieza.is_visible_in_tree():continue
		var padre: Node3D=pieza.get_parent() as Node3D
		var modulo: bool=pieza.scene_file_path.get_file() in MODULOS
		var dinamico: bool=false
		while padre!=null and padre!=carpeta:
			if padre.scene_file_path.get_file() in MODULOS:modulo=true
			if padre.name in ["Restaurado","Vegetacion","Detalles","Animados"] or padre.is_processing() or padre.is_physics_processing():dinamico=true
			padre=padre.get_parent() as Node3D
		if not modulo or dinamico:continue
		if pieza.material_override!=null or pieza.material_overlay!=null:continue
		var materiales: Array=[]
		var directo: bool=true
		for i in range(pieza.mesh.get_surface_count()):
			materiales.append(pieza.get_active_material(i))
			if pieza.get_active_material(i)!=pieza.mesh.surface_get_material(i):directo=false
		if not directo:continue
		var valores: Array=[]
		for propiedad in PROPIEDADES:valores.append(pieza.get(propiedad))
		var sector:=Vector2i(floori(pieza.global_position.x/8.0),floori(pieza.global_position.z/8.0))
		var clave: String=str([pieza.mesh.get_rid(),materiales,valores,sector])
		if not grupos.has(clave):grupos[clave]=[]
		grupos[clave].append(pieza)
	var reduccion: int=0
	for piezas in grupos.values():
		if piezas.size()<3:continue
		var referencia: MeshInstance3D=piezas[0]
		var visual:=MultiMeshInstance3D.new();visual.name="SectorInstancias"
		for propiedad in PROPIEDADES:visual.set(propiedad,referencia.get(propiedad))
		var multi:=MultiMesh.new();multi.transform_format=MultiMesh.TRANSFORM_3D;multi.mesh=referencia.mesh;multi.instance_count=piezas.size()
		visual.multimesh=multi;carpeta.add_child(visual)
		var inversa: Transform3D=visual.global_transform.affine_inverse()
		for i in range(piezas.size()):
			var original: MeshInstance3D=piezas[i]
			var transformacion: Transform3D=inversa*original.global_transform
			multi.set_instance_transform(i,transformacion)
			original.set_meta("lote_repetido",{"visual":visual,"indice":i,"transformacion":transformacion,"capas":original.layers,"sombra":original.cast_shadow,"separado":false})
			original.layers=0;original.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			original.visibility_changed.connect(_actualizar_visibilidad.bind(original))
		reduccion+=piezas.size()-1
	return reduccion

static func separar(original: MeshInstance3D,separado: bool) -> void:
	if not original.has_meta("lote_repetido"):return
	var datos: Dictionary=original.get_meta("lote_repetido")
	datos["separado"]=separado
	original.layers=datos["capas"] if separado else 0
	original.cast_shadow=datos["sombra"] if separado else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_actualizar_visibilidad(original)

static func _actualizar_visibilidad(original: MeshInstance3D) -> void:
	var datos: Dictionary=original.get_meta("lote_repetido")
	if not is_instance_valid(datos["visual"]):return
	var visible: bool=original.is_visible_in_tree() and not datos["separado"]
	var nula:=Transform3D(Basis(Vector3.ZERO,Vector3.ZERO,Vector3.ZERO),Vector3.ZERO)
	(datos["visual"] as MultiMeshInstance3D).multimesh.set_instance_transform(datos["indice"],datos["transformacion"] if visible else nula)
