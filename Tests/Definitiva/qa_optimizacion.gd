extends Node
## Contratos de render: geometría, límites, pivotes, materiales y caché.
const SUPERFICIES=preload("res://Scripts/Sistemas/Render/superficies_cubicas.gd")
const HOJAS=preload("res://Scripts/Sistemas/Render/hojas_estaticas.gd")
var fallos: int=0
var modelos: Array=[]
var articulaciones: Dictionary={}
const ARCHIVOS = [
	"Mundo 2/Contaminacion/N27_Arbol_llamas.fbx","Mundo 2/Contaminacion/N28_Tronco_incendiado.fbx","Mundo 2/Contaminacion/O09_Foco_incendio.fbx","Mundo 2/Funcionales/N32_Parcela_siembra.fbx","Mundo 2/Funcionales/O11_Dispositivo_sembrador.fbx","Mundo 2/Obstaculos/N43_Roca_mediana.fbx","Mundo 2/Obstaculos/N46_Flor_silvestre.fbx","Mundo 2/Obstaculos/N48_Raices_obstaculo.fbx",
	"Mundo 3/Contaminacion/N34_Nube_smog_densa.fbx","Mundo 3/Funcionales/O14_Cubo_de_aire_limpio.fbx",
	"Mundo 4/Contaminacion/N23_Red_enredada.fbx","Mundo 4/Contaminacion/O07_Residuos_marinos_flotantes.fbx","Mundo 4/Enemigos/O15_Barco_contaminante.fbx","Mundo 4/Enemigos/O16_Maquina_submarina_contaminante.fbx","Mundo 4/Fauna/N27_Tortuga_atrapada.fbx","Mundo 4/Jefes/O17_Original.glb",
	"Mundo 5/Enemigos/O17_Enemigo_volador_atmosferico.fbx","Mundo 5/Funcionales/N16_Nodo_inestable.fbx","Mundo 5/Funcionales/O05_Escudo_atmosferico_fracturado.fbx","Mundo 5/Jefes/O19_Original.glb",
	"Mundo 1/Enemigos/Rey Basuron.fbx","Mundo 2/Enemigos/Tronchador.fbx"]

func verificar(condicion: bool,texto: String) -> void:
	if not condicion:fallos+=1
	print(("PASS | " if condicion else "FAIL | ")+texto)

func resumen(raiz: Node3D, solo_renderizables: bool = false) -> Dictionary:
	var datos: Dictionary={"triangulos":0,"superficies":0,"mallas":0}
	for pieza in raiz.find_children("*","MeshInstance3D",true,false):
		if pieza.mesh==null:continue
		if solo_renderizables and (pieza.layers == 0 or not pieza.is_visible_in_tree()): continue
		datos.mallas+=1
		for i in range(pieza.mesh.get_surface_count()):
			datos.superficies+=1
			var indices: int=pieza.mesh.surface_get_array_index_len(i)
			datos.triangulos+=(indices if indices>0 else pieza.mesh.surface_get_array_len(i))/3
	return datos

func malla_prueba(materiales: Array[StandardMaterial3D]) -> ArrayMesh:
	var resultado:=ArrayMesh.new()
	for material in materiales:
		var herramienta:=SurfaceTool.new();herramienta.begin(Mesh.PRIMITIVE_TRIANGLES)
		herramienta.set_material(material)
		for vertice in [Vector3.ZERO,Vector3.RIGHT,Vector3.UP]:
			herramienta.set_normal(Vector3.FORWARD);herramienta.add_vertex(vertice)
		herramienta.commit(resultado)
	return resultado

func _ready() -> void:
	if not String(ProjectSettings.get_setting("application/config/custom_user_dir", "")).begins_with("GuardianCodexQA/"):
		get_tree().quit(2)
		return
	call_deferred("ejecutar")
func ejecutar() -> void:
	# Inicializar con un material sin luz reproduce la lista condicional que
	# antes hacía omitir roughness al procesar después materiales iluminados.
	var sin_luz := StandardMaterial3D.new()
	sin_luz.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	preload("res://Scripts/Sistemas/Render/materiales_compatibles.gd").describir(sin_luz)
	var actor:=preload("res://Scripts/Personajes/guardian.gd").new()
	var textos: Array=[]
	actor.interaccion_cambiada.connect(func(texto):textos.append(texto))
	actor.call("_informar_interaccion","Recoger")
	actor.call("_informar_interaccion","Recoger")
	actor.call("_informar_interaccion","Inventario lleno")
	verificar(textos==["Recoger","Inventario lleno"],"HUD recibe cambios reales sin omitir texto dinámico del inventario")
	actor.free()
	if DisplayServer.get_name() != "headless":
		await probar_color_renderizado()
		# El RenderingServer dummy no conserva los buffers MultiMesh para
		# get_instance_transform(). Su contrato visual requiere render nativo.
		probar_instancias()
	await probar_articulaciones()
	var raiz:=Node3D.new();add_child(raiz)
	var rojo:=StandardMaterial3D.new();rojo.albedo_color=Color.RED
	var azul:=StandardMaterial3D.new();azul.albedo_color=Color.BLUE
	var original: ArrayMesh=malla_prueba([rojo,azul])
	var a:=MeshInstance3D.new();a.mesh=original;raiz.add_child(a)
	verificar(SUPERFICIES.aplicar(raiz)==1,"colores compatibles reducen dos superficies a una")
	var b:=MeshInstance3D.new();b.mesh=original;raiz.add_child(b);SUPERFICIES.aplicar(raiz)
	verificar(a.mesh==b.mesh,"instancias comparten resultado de caché")
	rojo.albedo_color=Color.GREEN
	var c:=MeshInstance3D.new();c.mesh=original;raiz.add_child(c);SUPERFICIES.aplicar(raiz)
	verificar(c.mesh!=a.mesh,"cambiar un material invalida la firma de caché")
	var rugoso:=azul.duplicate() as StandardMaterial3D;rugoso.roughness=.15
	var d:=MeshInstance3D.new();d.mesh=malla_prueba([rojo,rugoso]);raiz.add_child(d)
	verificar(SUPERFICIES.aplicar(raiz)==0 and d.mesh.get_surface_count()==2,"roughness diferente impide agrupar")
	var emisor_a := StandardMaterial3D.new()
	emisor_a.emission_enabled = true
	emisor_a.emission = Color(0.40001, 0.2, 0.1)
	var emisor_b := emisor_a.duplicate() as StandardMaterial3D
	emisor_b.emission = Color(0.40002, 0.2, 0.1)
	var firmas = preload("res://Scripts/Sistemas/Render/materiales_compatibles.gd")
	verificar(firmas.firma(emisor_a, true) != firmas.firma(emisor_b, true), "firma conserva precisión de emisión sin redondeo de Color")
	var transparente:=azul.duplicate() as StandardMaterial3D;transparente.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	var e:=MeshInstance3D.new();e.mesh=malla_prueba([rojo,transparente]);raiz.add_child(e)
	verificar(SUPERFICIES.aplicar(raiz)==0 and e.mesh.get_surface_count()==2,"transparencia conserva orden y material")
	var resultado_debil: WeakRef = weakref(a.mesh)
	raiz.free()
	verificar(resultado_debil.get_ref() == null, "descargar instancias libera la malla optimizada de la caché")
	for archivo in ARCHIVOS:
		var ruta: String="res://Assets/"+archivo
		verificar(ResourceLoader.exists(ruta),"recurso prioritario "+archivo)
		if not ResourceLoader.exists(ruta):continue
		var modelo: Node3D=load(ruta).instantiate();add_child(modelo)
		var antes: Dictionary=resumen(modelo)
		var limites_antes: AABB=preload("res://Scripts/Sistemas/visual_ajustable.gd").limites(modelo)
		var pivotes: Dictionary={}
		for nodo in modelo.find_children("*","Node3D",true,false):pivotes[str(modelo.get_path_to(nodo))]=nodo.transform
		if HOJAS.modelo_revisado(ruta):HOJAS.aplicar(modelo)
		SUPERFICIES.aplicar(modelo)
		var despues: Dictionary=resumen(modelo)
		var limites_despues: AABB=preload("res://Scripts/Sistemas/visual_ajustable.gd").limites(modelo)
		verificar(antes.triangulos==despues.triangulos,"triángulos preservados "+archivo)
		verificar(limites_antes.position.is_equal_approx(limites_despues.position) and limites_antes.size.is_equal_approx(limites_despues.size),"límites preservados "+archivo)
		var pivotes_ok: bool=true
		for ruta_pivote in pivotes:
			var nodo: Node3D=modelo.get_node_or_null(ruta_pivote)
			if nodo==null or not nodo.transform.is_equal_approx(pivotes[ruta_pivote]):pivotes_ok=false
		verificar(pivotes_ok,"pivotes preservados "+archivo)
		modelos.append({"archivo":archivo,"antes":antes,"despues":despues,"limites_antes":str(limites_antes),"limites_despues":str(limites_despues),"pivotes_preservados":pivotes_ok})
		modelo.free()
	var destino: String=OS.get_environment("QA_MODELOS_RESULT")
	if not destino.is_empty():
		var f=FileAccess.open(destino,FileAccess.WRITE);f.store_string(JSON.stringify({"fallos":fallos,"modelos":modelos,"articulaciones":articulaciones},"\t"));f.close()
	get_tree().quit(0 if fallos==0 else 1)

func probar_color_renderizado() -> void:
	var vista := SubViewport.new()
	vista.size = Vector2i(128, 128)
	vista.own_world_3d = true
	vista.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(vista)
	var raiz := Node3D.new()
	vista.add_child(raiz)
	var camara := Camera3D.new()
	camara.projection = Camera3D.PROJECTION_ORTHOGONAL
	camara.size = 4.0
	camara.position = Vector3(0.5, 0.5, 4)
	raiz.add_child(camara)
	var marron := StandardMaterial3D.new()
	marron.albedo_color = Color(0.5, 0.25, 0.1)
	marron.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	marron.cull_mode = BaseMaterial3D.CULL_DISABLED
	var gris := marron.duplicate() as StandardMaterial3D
	gris.albedo_color = Color(0.4, 0.5, 0.6)
	var pieza := MeshInstance3D.new()
	pieza.mesh = malla_prueba([marron, gris])
	raiz.add_child(pieza)
	await RenderingServer.frame_post_draw
	var antes: Image = vista.get_texture().get_image()
	SUPERFICIES.aplicar(raiz)
	await RenderingServer.frame_post_draw
	var despues: Image = vista.get_texture().get_image()
	var error: float = 0.0
	var pixeles: int = 0
	for y in range(128):
		for x in range(128):
			var a: Color = antes.get_pixel(x,y)
			var b: Color = despues.get_pixel(x,y)
			if a.r > 0.1 and a.b > 0.1:
				pixeles += 1
				error = maxf(error, maxf(absf(a.r-b.r), maxf(absf(a.g-b.g), absf(a.b-b.b))))
	verificar(pixeles > 50 and error <= 0.0041, "horneado conserva color renderizado en Compatibility (error " + str(error) + ")")
	vista.queue_free()

func probar_instancias() -> void:
	var lotes = preload("res://Scripts/Sistemas/Render/lotes_repetidos.gd")
	var carpeta := Node3D.new()
	add_child(carpeta)
	var recurso: PackedScene = load("res://Assets/RemodelacionDefinitiva/valla_marina.glb")
	var originales: Array[MeshInstance3D] = []
	for i in range(4):
		var modulo: Node3D = recurso.instantiate()
		carpeta.add_child(modulo)
		modulo.position = Vector3(2 + i * 0.5 if i < 3 else 12, 0, 2)
		if modulo is MeshInstance3D: originales.append(modulo)
		for pieza in modulo.find_children("*", "MeshInstance3D", true, false):
			originales.append(pieza)
	verificar(lotes.aplicar(carpeta) > 0, "módulos estáticos repetidos generan MultiMesh por sector")
	var agrupados: int = 0
	for original in originales:
		if not original.has_meta("lote_repetido"): continue
		agrupados += 1
		var datos: Dictionary = original.get_meta("lote_repetido")
		var multi: MultiMesh = datos["visual"].multimesh
		var indice: int = datos["indice"]
		var esperado: Transform3D = datos["visual"].global_transform.affine_inverse() * original.global_transform
		verificar(multi.get_instance_transform(indice).is_equal_approx(esperado), "instancia conserva transformación original")
		original.get_parent().hide()
		verificar(multi.get_instance_transform(indice).basis.determinant() == 0.0, "ocultar padre retira instancia del lote")
		original.get_parent().show()
		lotes.separar(original, true)
		verificar(original.layers != 0 and multi.get_instance_transform(indice).basis.determinant() == 0.0, "cámara recupera original sin duplicado MultiMesh")
		lotes.separar(original, false)
		verificar(original.layers == 0 and multi.get_instance_transform(indice).is_equal_approx(esperado), "cámara devuelve instancia al lote")
	verificar(agrupados == 3, "tres instancias comparten lote y la de otro sector queda independiente")
	carpeta.free()

func probar_articulaciones() -> void:
	var modelo: Node3D=load("res://Scenes/Mundo5/jefe_visual.tscn").instantiate()
	add_child(modelo)
	var pose: Node3D=modelo.get_node("Pose")
	SUPERFICIES.aplicar(pose,true,true)
	var render_antes: Dictionary = resumen(pose, true)
	var rig=preload("res://Scripts/Sistemas/Render/articulaciones_agrupadas.gd").new()
	pose.add_child(rig)
	rig.configurar(pose)
	articulaciones = {"antes":render_antes, "despues":resumen(pose, true), "fuentes":rig.fuentes.size(), "grupos":rig.grupos.size()}
	print("SOLARIS RENDER ", JSON.stringify(articulaciones))
	verificar(rig.fuentes.size()>0 and rig.grupos.size()<rig.fuentes.size(),"Solaris agrupa piezas rígidas sin sustituir pivotes")
	var pivotes: Array=[]
	for nodo in pose.find_children("*PIVOTE","Node3D",true,false):
		if "_Ala_" in String(nodo.name) or "_Brazo_" in String(nodo.name):pivotes.append([nodo,nodo.rotation])
	var error_maximo: float=0.0
	for muestra in range(12):
		for dato in pivotes:dato[0].rotation=dato[1]+Vector3(sin(muestra*.7)*.2,0,sin(muestra*.6)*.35)
		rig.actualizar()
		for i in range(rig.fuentes.size()):
			var datos: Dictionary=rig.fuentes[i]
			var fuente: MeshInstance3D=datos["nodo"]
			var esperado: Transform3D=rig.global_transform.affine_inverse()*fuente.global_transform
			var actual: Transform3D=rig.esqueleto.get_bone_global_pose(i)
			for punto in [Vector3.ZERO,Vector3.ONE,Vector3(-1,2,.5)]:error_maximo=maxf(error_maximo,(esperado*punto).distance_to(actual*punto))
	verificar(error_maximo<.0001,"doce poses de alas/brazos conservan matrices (error "+str(error_maximo)+")")
	var fuente: MeshInstance3D=rig.fuentes[0]["nodo"]
	fuente.hide();rig.actualizar()
	verificar(rig.esqueleto.get_bone_pose_scale(0).is_zero_approx(),"ocultar una pieza no genera una base/Quaternion inválido")
	fuente.show();rig.actualizar()
	rig.separar(fuente,true);rig.actualizar()
	verificar(fuente.layers!=0 and rig.esqueleto.get_bone_pose_scale(0).is_zero_approx(),"transparencia de cámara usa la pieza original sin duplicarla")
	rig.separar(fuente,false);rig.actualizar()
	verificar(fuente.layers==0 and not rig.esqueleto.get_bone_pose_scale(0).is_zero_approx(),"la pieza vuelve a su render agrupado al restaurar cámara")
	rig.desactivar()
	verificar(fuente.layers!=0 and not fuente.has_meta("render_articulado"),"restauración final recupera originales y materiales")
	modelo.free()
