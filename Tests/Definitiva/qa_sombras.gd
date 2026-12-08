extends Node
## Compara el pase auxiliar con la geometría visible y su imagen real.
const SOMBRAS = preload("res://Scripts/Sistemas/Render/sombras_exactas.gd")
var fallos: int = 0

func verificar(condicion: bool, texto: String) -> void:
	if not condicion: fallos += 1
	print(("PASS | " if condicion else "FAIL | ") + texto)

func _ready() -> void:
	if DisplayServer.get_name() == "headless" or not String(ProjectSettings.get_setting("application/config/custom_user_dir", "")).begins_with("GuardianCodexQA/"):
		get_tree().quit(2)
		return
	call_deferred("ejecutar")

func ejecutar() -> void:
	var vista := SubViewport.new()
	vista.size = Vector2i(256, 256)
	vista.own_world_3d = true
	vista.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(vista)
	var raiz := Node3D.new()
	vista.add_child(raiz)
	var camara := Camera3D.new()
	raiz.add_child(camara)
	camara.projection = Camera3D.PROJECTION_ORTHOGONAL
	camara.size = 5.0
	camara.position = Vector3(3, 3, 4)
	camara.look_at(Vector3.ZERO)
	var luz := DirectionalLight3D.new()
	luz.shadow_enabled = true
	luz.rotation_degrees = Vector3(-55, -25, 0)
	raiz.add_child(luz)
	var suelo := MeshInstance3D.new()
	var plano := PlaneMesh.new()
	plano.size = Vector2(6, 6)
	suelo.mesh = plano
	suelo.position.y = -0.51
	raiz.add_child(suelo)
	var herramienta := SurfaceTool.new()
	herramienta.create_from(BoxMesh.new(), 0)
	var malla: ArrayMesh = herramienta.commit()
	malla.surface_set_material(0, StandardMaterial3D.new())
	var cubo := MeshInstance3D.new()
	cubo.mesh = malla
	raiz.add_child(cubo)
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var antes: Image = vista.get_texture().get_image()
	var preparado: bool = SOMBRAS.preparar(malla)
	verificar(preparado, "pase auxiliar creado sólo para geometría estática compatible")
	if not preparado:
		get_tree().quit(1)
		return
	var principal: Array = malla.surface_get_arrays(0)
	var auxiliar: Array = malla.shadow_mesh.surface_get_arrays(0)
	var original: PackedInt32Array = principal[Mesh.ARRAY_INDEX]
	var nuevos: PackedInt32Array = auxiliar[Mesh.ARRAY_INDEX]
	var exactas: bool = original.size() == nuevos.size()
	for i in range(original.size()):
		exactas = exactas and principal[Mesh.ARRAY_VERTEX][original[i]] == auxiliar[Mesh.ARRAY_VERTEX][nuevos[i]]
	verificar(exactas, "cada vértice de cada triángulo conserva posición y orden exactos")
	verificar(auxiliar[Mesh.ARRAY_VERTEX].size() < principal[Mesh.ARRAY_VERTEX].size(), "sombra usa menos vértices sin reducir triángulos")
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var despues: Image = vista.get_texture().get_image()
	var error: float = 0.0
	var visibles: int = 0
	for y in range(256):
		for x in range(256):
			var a: Color = antes.get_pixel(x, y)
			var b: Color = despues.get_pixel(x, y)
			if a.r > 0.05: visibles += 1
			error = maxf(error, maxf(absf(a.r-b.r), maxf(absf(a.g-b.g), absf(a.b-b.b))))
	verificar(visibles > 1000 and error <= 0.0041, "imagen de sombra conserva iluminación y silueta (error " + str(error) + ")")
	var alpha: ArrayMesh = malla.duplicate()
	alpha.shadow_mesh = null
	var material := StandardMaterial3D.new()
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	alpha.surface_set_material(0, material)
	verificar(not SOMBRAS.preparar(alpha), "transparencias no reciben un pase opaco incorrecto")
	var destino: String = OS.get_environment("QA_SOMBRAS_DIR")
	if not destino.is_empty():
		antes.save_png(destino.path_join("antes.png"))
		despues.save_png(destino.path_join("despues.png"))
		var f := FileAccess.open(destino.path_join("resultado.json"), FileAccess.WRITE)
		f.store_string(JSON.stringify({"fallos":fallos,"posiciones_exactas":exactas,"vertices_principal":principal[Mesh.ARRAY_VERTEX].size(),"vertices_sombra":auxiliar[Mesh.ARRAY_VERTEX].size(),"triangulos":original.size()/3,"error_pixel":error}, "\t"))
		f.close()
	get_tree().quit(0 if fallos == 0 else 1)
