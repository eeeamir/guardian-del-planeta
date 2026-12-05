extends SceneTree
var args: PackedStringArray
var output: String
func _initialize() -> void:
	args = OS.get_cmdline_user_args()
	output = args[1]
	call_deferred("run")
func files(folder: String, extension: String) -> Array[String]:
	var result: Array[String] = []
	var d = DirAccess.open(folder)
	if d == null: return result
	for name in d.get_files():
		if name.ends_with(extension): result.append(folder.path_join(name))
	for name in d.get_directories():
		result.append_array(files(folder.path_join(name), extension))
	result.sort()
	return result
func save_json(path: String, value: Variant) -> void:
	var f = FileAccess.open(path, FileAccess.WRITE)
	f.store_string(JSON.stringify(value, "  "))
func walk(n: Node, data: Dictionary, tr: Transform3D = Transform3D.IDENTITY, prefix: String = "") -> void:
	var key = prefix + String(n.name)
	if n is Node3D:
		tr = tr * n.transform
		data.nodes[key] = {"type": n.get_class(), "transform": str(tr)}
	if n is CollisionShape3D: data.collisions[key] = {"transform": str(tr), "shape": str(n.shape), "aabb": str(n.shape.get_debug_mesh().get_aabb()) if n.shape else "null"}
	if n is AnimationPlayer: data.animations[key] = Array(n.get_animation_list())
	if n is MeshInstance3D and n.mesh:
		data.meshes += 1
		for surface in range(n.mesh.get_surface_count()):
			data.surfaces += 1
			var arrays = n.mesh.surface_get_arrays(surface)
			var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
			data.triangles += int(indices.size() / 3) if not indices.is_empty() else int(vertices.size() / 3)
			data.vertices += vertices.size()
			var mat = n.get_active_material(surface)
			if mat == null: data.errors.append(key + ": missing material")
			else: data.materials[mat.resource_path] = mat.resource_name
			for v in vertices:
				var p: Vector3 = tr * v
				for i in range(3):
					data.bounds[0][i] = minf(data.bounds[0][i], p[i])
					data.bounds[1][i] = maxf(data.bounds[1][i], p[i])
	for child in n.get_children(): walk(child, data, tr, key + "/")
func inspect(n: Node) -> Dictionary:
	var data = {"nodes": {}, "collisions": {}, "animations": {}, "meshes": 0, "surfaces": 0, "triangles": 0, "vertices": 0, "materials": {}, "errors": [], "bounds": [[INF,INF,INF],[-INF,-INF,-INF]]}
	walk(n, data)
	return data
func snapshot() -> void:
	var rows = []
	for world in range(1,6):
		for path in files("res://Assets/Mundo %d" % world, ".fbx"):
			var packed = load(path)
			if not packed is PackedScene:
				rows.append({"path": path, "errors": ["cannot load"]}); continue
			var instance = packed.instantiate()
			var data = inspect(instance)
			data.path = path
			rows.append(data)
			instance.free()
			print("SNAPSHOT ", path, " ", data.triangles, " ", data.meshes)
	save_json(output, rows)
func render_pilot() -> void:
	var rows = JSON.parse_string(FileAccess.get_file_as_string(args[2]))
	var baseline = JSON.parse_string(FileAccess.get_file_as_string(args[3]))
	var vp = SubViewport.new()
	vp.size = Vector2i(512,512); vp.own_world_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var stage = Node3D.new(); vp.add_child(stage)
	var we = WorldEnvironment.new(); var env = Environment.new()
	env.background_mode = Environment.BG_COLOR; env.background_color = Color(0.12,0.15,0.2)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color = Color.WHITE; env.ambient_light_energy = 0.5
	we.environment = env; stage.add_child(we)
	var light = DirectionalLight3D.new(); light.rotation_degrees = Vector3(-50,-35,0); light.light_energy = 0.9; stage.add_child(light)
	var camera = Camera3D.new(); camera.projection = Camera3D.PROJECTION_ORTHOGONAL; stage.add_child(camera); camera.current = true
	var directions = [Vector3(0,0,1), Vector3(1,0,0), Vector3(0,0,-1), Vector3(0,1,0.001), Vector3(1,0.8,1)]
	for row in rows:
		var path = "res://" + String(row.path)
		var bounds = []
		for b in baseline:
			if b.path == path: bounds = b.bounds
		if bounds.is_empty(): continue
		var lo = Vector3(bounds[0][0],bounds[0][1],bounds[0][2]); var hi = Vector3(bounds[1][0],bounds[1][1],bounds[1][2]); var center = (lo+hi)*0.5
		var size = maxf((hi-lo).length(),0.1)
		var model = load(path).instantiate(); stage.add_child(model)
		camera.size = size * 1.12
		await create_timer(1.5).timeout
		for i in range(directions.size()):
			camera.position = center + directions[i].normalized()*size*3
			camera.look_at(center)
			for frame in range(4): await process_frame
			await RenderingServer.frame_post_draw
			vp.get_texture().get_image().save_png(output.path_join("M%d_%s_%d.png" % [row.world,row.code,i]))
		model.free()
		print("RENDER ", path)
func levels() -> Array[String]:
	var result: Array[String] = ["res://Scenes/Mundo1/nivel_1_comunidad.tscn", "res://Scenes/Mundo1/nivel_2_aire.tscn", "res://Scenes/Mundo1/nivel_3_rey_basuron.tscn"]
	for world in range(2,6):
		for path in files("res://Scenes/Mundo%d" % world,".tscn"):
			if path.get_file().begins_with("nivel_"): result.append(path)
	return result
func benchmark() -> void:
	root.size = Vector2i(1280,720)
	var rows = []
	for path in levels():
		for repetition in range(2):
			seed(20261204)
			var start = Time.get_ticks_msec()
			var packed = load(path)
			if not packed is PackedScene:
				rows.append({"path":path,"error":"cannot load"}); continue
			var instance = packed.instantiate()
			var static_scene = inspect(instance)
			root.add_child(instance); current_scene = instance
			var load_ms = Time.get_ticks_msec()-start
			for i in range(45):
				paused = false
				await process_frame
			var mission = instance.find_child("PanelMision", true, false)
			if mission is CanvasItem: mission.hide()
			var snapshot_data = inspect(instance)
			var samples = []; var draws = []; var triangles = []
			for i in range(90):
				paused = false
				var begin = Time.get_ticks_usec()
				await process_frame
				samples.append((Time.get_ticks_usec()-begin)/1000.0)
				draws.append(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
				triangles.append(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
			if repetition == 0:
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png(output.get_base_dir().path_join(path.get_file().get_basename()+".png"))
			rows.append({"path":path,"repetition":repetition,"load_ms":load_ms,"frame_ms":samples,"draw_calls":draws,"rendered_primitives":triangles,"ram_bytes":Performance.get_monitor(Performance.MEMORY_STATIC),"video_bytes":Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED),"static_scene":static_scene,"scene":snapshot_data})
			current_scene = null; instance.free(); paused = false
			for i in range(3): await process_frame
			save_json(output,rows)
			print("BENCH ",path," repeat ",repetition)
func run() -> void:
	match args[0]:
		"snapshot": snapshot()
		"render": await render_pilot()
		"benchmark": await benchmark()
	quit()
