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
func stable_name(n: Node) -> String:
	if not String(n.name).begins_with("@"): return String(n.name)
	var ordinal = 0
	if n.get_parent():
		for sibling in n.get_parent().get_children():
			if sibling == n: break
			if String(sibling.name).begins_with("@") and sibling.get_class() == n.get_class(): ordinal += 1
	return "@" + n.get_class() + "#" + str(ordinal)
func walk(n: Node, data: Dictionary, tr: Transform3D = Transform3D.IDENTITY, prefix: String = "") -> void:
	var key = prefix + stable_name(n)
	if n is Node3D:
		tr = n.transform if n.top_level else tr * n.transform
		data.nodes[key] = {"type": n.get_class(), "transform": str(tr)}
	if n is CollisionShape3D:
		data.collisions[key] = {"transform": str(tr), "shape": str(n.shape), "shape_type":n.shape.get_class() if n.shape else "null", "aabb": str(n.shape.get_debug_mesh().get_aabb()) if n.shape else "null", "concave_vertices":n.shape.get_faces().size() if n.shape is ConcavePolygonShape3D else 0, "geometry_sha256":""}
		if n.shape is ConcavePolygonShape3D:
			var hash_context = HashingContext.new(); hash_context.start(HashingContext.HASH_SHA256)
			hash_context.update(n.shape.get_faces().to_byte_array())
			data.collisions[key].geometry_sha256 = hash_context.finish().hex_encode()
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
	if args[0] == "render_all":
		vp.size = Vector2i(256,256)
		directions = [Vector3(1,0.8,1)]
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
		await create_timer(0.05 if args[0] == "render_all" else 1.5).timeout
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
	var selected_paths = levels()
	if args[0] == "benchmark_frozen":
		selected_paths = ["res://Scenes/Mundo3/nivel_3_2_filtros.tscn","res://Scenes/Mundo3/nivel_3_3_senor_smog.tscn","res://Scenes/Mundo4/nivel_1_costa.tscn","res://Scenes/Mundo4/nivel_3_kraken.tscn"]
	if args[0] == "benchmark_m3":
		selected_paths = ["res://Scenes/Mundo3/nivel_3_1_ciudad_humo.tscn","res://Scenes/Mundo3/nivel_3_2_filtros.tscn","res://Scenes/Mundo3/nivel_3_3_senor_smog.tscn"]
	for path in selected_paths:
		for repetition in range(2):
			Engine.time_scale = 1.0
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
			if args[0] == "benchmark_frozen":
				instance.process_mode = Node.PROCESS_MODE_DISABLED
				Engine.time_scale = 0.0
				for i in range(15): await process_frame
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
				var image_prefix = "frozen_" if args[0] == "benchmark_frozen" else ("m3_" if args[0] == "benchmark_m3" else "")
				root.get_texture().get_image().save_png(output.get_base_dir().path_join(image_prefix+path.get_file().get_basename()+".png"))
			rows.append({"path":path,"repetition":repetition,"load_ms":load_ms,"frame_ms":samples,"draw_calls":draws,"rendered_primitives":triangles,"ram_bytes":Performance.get_monitor(Performance.MEMORY_STATIC),"video_bytes":Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED),"static_scene":static_scene,"scene":snapshot_data})
			current_scene = null; instance.free(); paused = false
			for i in range(3): await process_frame
			save_json(output,rows)
			print("BENCH ",path," repeat ",repetition)
	Engine.time_scale = 1.0
func runtime_collisions() -> void:
	root.get_node("Progreso").call("nueva_partida")
	var rows = []
	for path in levels():
		seed(20261204)
		var instance = load(path).instantiate()
		instance.process_mode = Node.PROCESS_MODE_DISABLED
		root.add_child(instance); current_scene = instance
		for i in range(5):
			paused = false
			await process_frame
		var data = inspect(instance)
		rows.append({"path":path,"collisions":data.collisions,"animations":data.animations})
		current_scene = null; instance.free(); paused = false
		for i in range(2): await process_frame
		print("RUNTIME COLLISIONS ",path," ",data.collisions.size())
	save_json(output,rows)
func probe_terminal() -> void:
	root.get_node("Progreso").call("nueva_partida")
	var instance = load("res://Scenes/Mundo3/nivel_3_1_ciudad_humo.tscn").instantiate()
	root.add_child(instance); current_scene = instance
	for i in range(10):
		paused = false
		await physics_frame
	var mission = instance.find_child("PanelMision", true, false)
	if mission is CanvasItem: mission.hide()
	var actor: Node3D = instance.get("jugador")
	var emitter: Node3D = instance.get("emisor_tutorial")
	var terminal: Node3D = emitter.call("terminal")
	# Pin position to remove enemies, movement and timing from the proximity test.
	actor.set_physics_process(false)
	var rows = []
	for offset in [Vector3(0,1.1,1.5),Vector3(1.5,1.1,0),Vector3(0,1.1,-1.5)]:
		emitter.set("activo",true)
		actor.global_position = terminal.global_position + offset
		actor.call("_buscar_interactuable")
		var candidate = actor.get("interactuable_actual")
		var ev = InputEventAction.new(); ev.action = "interactuar"; ev.pressed = true
		Input.parse_input_event(ev)
		await process_frame
		ev = InputEventAction.new(); ev.action = "interactuar"; ev.pressed = false
		Input.parse_input_event(ev)
		await process_frame
		var success: bool = emitter.call("esta_apagado")
		rows.append({"offset":str(offset),"candidate":str(candidate.get_path()) if is_instance_valid(candidate) else "null","expected_terminal":str(terminal.get_path()),"emitter_shutdown":success,"status":"PASS" if candidate == terminal and success else "FAIL"})
		print("PROBE TERMINAL ",rows[-1])
	save_json(output,rows)
	current_scene = null; instance.free(); paused = false
func box_contracts_m3() -> void:
	var utility = load("res://Scripts/Mundo3/util_m3.gd")
	var codes = ["N27","N28","N32","N33","N50","N52","O04","O12","O13"]
	var rows = []
	for path in files("res://Assets/Mundo 3", ".fbx"):
		if not path.get_file().left(3) in codes: continue
		var contracts = []
		for centered in [false,true]:
			var holder = Node3D.new(); root.add_child(holder)
			var model: Node3D = utility.modelo(holder,path.trim_prefix("res://Assets/Mundo 3/"),3.6,"Modelo",centered)
			var body = StaticBody3D.new(); holder.add_child(body)
			utility.colision_de(model,body,0.8)
			var shape_node: CollisionShape3D = body.get_child(0)
			var size: Vector3 = shape_node.shape.size
			var position: Vector3 = shape_node.position
			contracts.append({"centered":centered,"size":[size.x,size.y,size.z],"position":[position.x,position.y,position.z],"model_scale":[model.scale.x,model.scale.y,model.scale.z],"model_position":[model.position.x,model.position.y,model.position.z]})
			holder.free()
		rows.append({"path":path,"contracts":contracts})
		print("BOX CONTRACT ",path)
	save_json(output,rows)
func run() -> void:
	match args[0]:
		"snapshot": snapshot()
		"render", "render_all": await render_pilot()
		"benchmark": await benchmark()
		"benchmark_frozen": await benchmark()
		"benchmark_m3": await benchmark()
		"probe": await probe_terminal()
		"runtime_collisions": await runtime_collisions()
		"box_contracts_m3": box_contracts_m3()
	quit()
