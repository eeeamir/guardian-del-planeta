extends SceneTree
## Offline capture only. Runs against detached worktrees with isolated saves.
const FIT = preload("res://Scripts/Sistemas/visual_ajustable.gd")
const CATALOG = preload("res://Scripts/Sistemas/catalogo_residuos.gd")
var scene: Node
var actor: Node3D
var hud: Node
var camera: Camera3D
var output: String
var log_rows: Array = []
var current_scene_path := ""
var viewport: SubViewport
var render_camera: Camera3D

func _initialize() -> void:
	call_deferred("run")

func wait_frames(count: int = 8) -> void:
	for i in range(count):
		await process_frame

func run() -> void:
	var args := OS.get_cmdline_user_args()
	assert(args.size() == 2, "Expected jobs JSON and output directory")
	assert("Captura" in OS.get_user_data_dir(), "Refusing to use the player's save directory")
	output = args[1]
	root.size = Vector2i(1920, 1080)
	root.content_scale_size = Vector2i(1920, 1080)
	viewport = SubViewport.new()
	viewport.size = Vector2i(1920,1080)
	viewport.own_world_3d = false
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	var jobs: Array = JSON.parse_string(FileAccess.get_file_as_string(args[0]))
	if not jobs.is_empty():
		var previous_file := output.path_join("Evidencias/capturas_M"+str(int(jobs[0]["world"]))+".json")
		if FileAccess.file_exists(previous_file):
			var previous: Variant=JSON.parse_string(FileAccess.get_file_as_string(previous_file))
			if previous is Array:log_rows=previous
	for job in jobs:
		print("INICIO ",job["id"],"/",job["shot"])
		var scene_path: String = job["scene"]
		if scene_path != current_scene_path or bool(job.get("reset", false)):
			paused = false
			if is_instance_valid(scene):
				scene.free()
			current_scene_path = scene_path
			root.get_node("Progreso").call("nueva_partida")
			if scene_path == "stage":
				scene = make_stage(int(job["shot"]))
			else:
				var packed = load(scene_path)
				print("CARGADO ",scene_path)
				if packed == null:
					push_error("Missing scene: " + scene_path)
					continue
				scene = packed.instantiate()
			var pending_hud = scene.get_node_or_null("HUD")
			if pending_hud is CanvasLayer:pending_hud.custom_viewport = viewport
			root.add_child(scene)
			print("INSTANCIADO ",scene_path)
			current_scene = scene
			await wait_frames(20)
			if scene_path == "stage":
				for holder in scene.get_children():
					if holder.has_meta("fit_size"):
						FIT.ajustar(holder.get_child(0),holder.get_meta("fit_size"))
			actor = scene.get_node_or_null("JugadorGuia")
			hud = scene.get_node_or_null("HUD")
			if hud != null and hud.has_method("cerrar_mision"):
				hud.call("cerrar_mision")
			await wait_frames(6)
			camera = root.get_camera_3d()
			if scene is Node3D:
				viewport.world_3d = scene.get_world_3d()
				if is_instance_valid(render_camera):render_camera.free()
				render_camera = Camera3D.new()
				viewport.add_child(render_camera)
				render_camera.current = true
		paused = false
		var target: Node3D = resolve_target(job.get("target", ""))
		if target != null and actor != null and bool(job.get("approach", true)):
			actor.global_position = target.global_position + Vector3(2.8, 0.6, 3.0)
			actor.set("velocity", Vector3.ZERO)
			await wait_frames(8)
		var actions: Array = []
		for action in job.get("actions", []):
			print("ACCION ",action)
			actions.append(await perform(str(action), target))
			print("ACCION LISTA ",action)
		if bool(job.get("narrative", false)) and scene_path != "stage":
			if hud != null:
				hud.hide()
			for guide in ["FlechaGuia", "MarcadorObjetivo", "FaroObjetivo"]:
				var node = scene.get_node_or_null(guide)
				if node != null: node.hide()
			if camera != null:
				var center := target.global_position if target != null else (actor.global_position if actor != null else Vector3.ZERO)
				var offset: Array = job.get("offset", [13,12,16])
				camera.global_position = center + Vector3(offset[0],offset[1],offset[2])
				camera.look_at(center + Vector3.UP)
				camera.fov = float(job.get("fov",55))
		var settle := 1.2 if "respawn" in job.get("actions",[]) or "heal" in job.get("actions",[]) else (0.02 if "jump" in job.get("actions",[]) or "run" in job.get("actions",[]) else 0.35)
		await create_timer(settle).timeout
		if camera != null and is_instance_valid(render_camera):
			render_camera.global_transform = camera.global_transform
			render_camera.fov = camera.fov
			render_camera.projection = camera.projection
			render_camera.size = camera.size
			render_camera.near = camera.near
			render_camera.far = camera.far
		paused = true
		await wait_frames(5)
		print("DIBUJANDO ",job["id"],"/",job["shot"])
		RenderingServer.force_draw(false,0.0)
		var image := viewport.get_texture().get_image()
		if not scene is Node3D:
			image = root.get_texture().get_image()
			image.resize(1920,1080,Image.INTERPOLATE_LANCZOS)
		var colors: Dictionary = {}
		for x in range(32,image.get_width(),64):
			for y in range(32,image.get_height(),64):colors[image.get_pixel(x,y).to_html()] = true
		if colors.size() < 16:
			push_error("Rejected empty capture: "+str(job["id"])+"/"+str(job["shot"]))
			quit(2)
			return
		var path := output.path_join("Capturas/" + str(job["id"]) + "/" + str(job["shot"]) + ".png")
		DirAccess.make_dir_recursive_absolute(path.get_base_dir())
		var error := image.save_png(path)
		Input.action_release("mover_derecha")
		Input.action_release("correr")
		var resources: Array = []
		collect_resources(scene, resources)
		log_rows.append({"id":job["id"],"shot":job["shot"],"source_commit":job["commit"],"scene":scene_path,"resources":resources,"actions":actions,"target":str(target.get_path()) if target != null else "", "camera_transform":str(camera.global_transform) if camera != null else "UI", "image":path,"save_error":error,"save_directory":OS.get_user_data_dir()})
		for old_index in range(log_rows.size()-2,-1,-1):
			if log_rows[old_index]["id"]==job["id"] and log_rows[old_index]["shot"]==job["shot"]:log_rows.remove_at(old_index)
		FileAccess.open(output.path_join("Evidencias/capturas_M"+str(int(job["world"]))+".json"),FileAccess.WRITE).store_string(JSON.stringify(log_rows,"\t"))
		print("CAPTURA ",job["id"],"/",job["shot"]," error=",error)
	paused = false
	quit()

func collect_resources(node: Node, paths: Array) -> void:
	if not node.scene_file_path.is_empty() and node.scene_file_path not in paths:
		paths.append(node.scene_file_path)
	for child in node.get_children(): collect_resources(child,paths)

func resolve_target(query: String) -> Node3D:
	if query.is_empty(): return actor
	if query.begins_with("type:"):
		for node in scene.find_children("*","Node3D",true,false):
			if "tipo" in node and str(node.get("tipo")) == query.trim_prefix("type:"):return node
	for node in get_nodes_in_group(query):
		if node is Node3D:return node
	for node in scene.find_children("*","Node3D",true,false):
		if str(node.name).to_lower().contains(query.to_lower()): return node
	for node in get_nodes_in_group(query):
		if node is Node3D: return node
	return actor

func perform(action: String, target: Node3D) -> Dictionary:
	var result: Variant = null
	if action == "move" or action == "run":
		Input.action_press("mover_derecha")
		if action == "run": Input.action_press("correr")
		await create_timer(0.65).timeout
		if action != "run":
			Input.action_release("mover_derecha")
			Input.action_release("correr")
	elif action == "jump":
		Input.action_press("saltar")
		await wait_frames(2)
		Input.action_release("saltar")
		await create_timer(0.18).timeout
	elif action == "damage":
		actor.call("recibir_danio",2,actor.global_position-Vector3.RIGHT,"Evita las amenazas; busca una cápsula.")
	elif action == "heal": target.call("_al_entrar",actor)
	elif action == "checkpoint": target.call("interactuar",actor)
	elif action == "respawn": scene.call("_reaparecer")
	elif action == "pause": hud.call("alternar_pausa")
	elif action == "help":
		hud.call("alternar_pausa")
		hud.call("_mostrar_subpanel","Ayuda")
	elif action == "close_pause": hud.call("_cerrar_pausa")
	elif action == "classify":
		var inventory: Array = actor.get("inventario")
		for item in inventory.duplicate():
			actor.call("quitar_residuo",0)
			scene.call("_al_clasificar",item,true)
	elif action == "classification_ui": hud.call("abrir_clasificacion",actor,target)
	elif action == "classify_ui_correct":
		var item: Dictionary = hud.call("_item_actual")
		if not item.is_empty():hud.call("_clasificar",CATALOG.categoria_de(str(item["tipo"])))
	elif action == "prepare_inventory":
		for node in get_nodes_in_group("foco"):
			for hit in range(8):node.call("recibir_limpieza",1.0,node.global_position)
		await wait_frames(12)
		for item in get_nodes_in_group("residuo"):
			if is_instance_valid(item) and item.has_method("interactuar"):item.call("interactuar",actor)
	elif action == "wake":
		if target.has_method("despertar"):target.call("despertar")
	elif action == "reward":
		var focus: Node3D=resolve_target("foco")
		for hit in range(10):focus.call("recibir_limpieza",1.0,focus.global_position)
	elif action == "result":
		await restore_level()
		assert(bool(scene.call("_obligatorios_cumplidos")),"Do not stage a victory before completing its objectives")
		scene.call("_al_llegar_salida")
		await create_timer(3.1).timeout
	elif action == "pickup":
		var residues := get_nodes_in_group("residuo")
		for item in residues:
			if is_instance_valid(item) and item.has_method("interactuar"): item.call("interactuar",actor)
	elif action == "clean":
		for i in range(12):
			if target != null and target.has_method("recibir_limpieza"): target.call("recibir_limpieza",1.0,target.global_position)
			await wait_frames(2)
	elif action == "shot":
		actor.set("objetivo_disparo",target.global_position+Vector3.UP*.7)
		actor.call("_empezar_disparo",target.global_position+Vector3.UP*.7)
		await create_timer(.3).timeout
		Input.action_release("disparar")
	elif action.begins_with("tool:"):
		var mode := action.trim_prefix("tool:")
		if target.has_method("recibir_herramienta"):
			result=target.call("recibir_herramienta",mode)
		elif target.has_method("recibir_modo"):
			result=target.call("recibir_modo",mode,actor)
		elif mode in ["Purificador", "Desarmador"]:
			var tools = actor.get_node_or_null("HerramientasM3")
			if tools != null: tools.call("cambiar_modo",mode.to_lower())
			for i in range(6 if mode == "Purificador" else 1):
				if target.has_method("recibir_limpieza"):target.call("recibir_limpieza",1.0,target.global_position)
				await wait_frames(2)
	elif action == "interact":
		if target.has_method("interactuar"): result=target.call("interactuar",actor)
		elif target.has_method("terminal_usar"): result=target.call("terminal_usar",actor)
	elif action == "filter_refill":
		var tools=actor.get_node_or_null("HerramientasM3")
		if tools!=null:
			# Controlled depletion through the real mask API, followed by the
			# real station interaction; no HUD values are painted or substituted.
			tools.call("gastar_filtro",80.0)
			if target.has_method("interactuar"):target.call("interactuar",actor)
			result={"filter":tools.get("filtro")}
	elif action == "restore":
		await restore_level()
	elif action.begins_with("restore_phase:"):
		await restore_level(null,int(action.trim_prefix("restore_phase:")))
	elif action == "prepare_target":
		await restore_level(target)
	elif action == "land":
		for tick in range(60):
			if not bool(actor.get("volando")):break
			await create_timer(0.1).timeout
	elif action.begins_with("boss:"):
		var phase := int(action.trim_prefix("boss:"))
		if target.has_method("empezar"): target.call("empezar",phase)
	elif action == "flight":
		if target.has_method("interactuar"):target.call("interactuar",actor)
		await create_timer(.45).timeout
	await wait_frames(2)
	return {"action":action,"result":result,"actor_position":str(actor.global_position) if actor!=null else "","life":actor.get("vida") if actor!=null else null,"inventory":actor.get("inventario").duplicate(true) if actor!=null else [],"target_state":target.get("estado") if target!=null and "estado" in target else null,"target_taken":target.get("tomado") if target!=null and "tomado" in target else null}

func restore_level(excluded: Node = null, stop_phase: int = 0) -> void:
	# Advance through the actual objective APIs; dependencies and phase gates stay active.
	for iteration in range(16):
		for group in ["foco","mugrin","ala_sucia"]:
			for node in get_nodes_in_group(group):
				if node == excluded:continue
				if node.has_method("despertar"):node.call("despertar")
				if node.has_method("recibir_limpieza"):
					for hit in range(8):node.call("recibir_limpieza",1.0,node.global_position)
		for group in ["m2_objetivo","mundo4_objetivo","mundo5_objetivo"]:
			for node in get_nodes_in_group(group):
				if node == excluded:continue
				if node.has_method("recibir_herramienta"):
					for mode in ["Sembrador","Riego","Desarmador"]:node.call("recibir_herramienta",mode)
				elif node.has_method("modo_requerido"):
					if bool(node.call("completo")) and str(node.get("tipo")) != "hielo":continue
					var mode: String=node.call("modo_requerido")
					if mode == "Clasificar":node.call("clasificar_material",node.call("id_material"))
					elif mode == "Vuelo":node.call("interactuar",actor)
					elif not mode.is_empty():node.call("recibir_modo",mode,actor)
		for node in get_nodes_in_group("nube_smog"):
			if node.has_method("absorber"):node.call("absorber",false)
		for node in get_nodes_in_group("emisor"):
			if node.has_method("apagar"):node.call("apagar",false)
		if actor!=null:
			if "volando" in actor:
				for tick in range(60):
					if not bool(actor.get("volando")):break
					await create_timer(0.1).timeout
			for item in get_nodes_in_group("residuo"):
				if is_instance_valid(item) and item.has_method("interactuar"):item.call("interactuar",actor)
			var inventory: Array=actor.get("inventario")
			for item in inventory.duplicate():
				actor.call("quitar_residuo",0)
				if scene.has_method("_al_clasificar"):scene.call("_al_clasificar",item,true)
		await wait_frames(3)
		if stop_phase > 0 and "fase" in scene and int(scene.get("fase")) >= stop_phase:return
	if scene.has_method("_florecer"):scene.call("_florecer")
	if scene.has_method("_actualizar_todo"):scene.call("_actualizar_todo")

func add_asset(stage: Node3D,path: String,point: Vector3,size: Vector3,rotation_y: float=0) -> Node3D:
	var holder := Node3D.new()
	stage.add_child(holder)
	holder.position=point
	holder.rotation_degrees.y=rotation_y
	if "Guardian with Idle" in path:
		# Skinned mesh rest AABBs exclude the bone deformation. Its authored
		# scale is already the game's scale; fitting the rest AABB inflates it.
		var model: Node3D=load(path).instantiate()
		holder.add_child(model)
		model.position.y=-.75
		return holder
	holder.set_meta("fit_size",size)
	FIT.instalar(holder,load(path),size)
	return holder

func make_stage(shot: int) -> Node3D:
	var stage := Node3D.new()
	# Add to the tree now so fitting and cameras use valid global transforms.
	root.add_child(stage)
	var env := WorldEnvironment.new()
	var settings := Environment.new()
	settings.background_mode=Environment.BG_COLOR
	settings.background_color=Color("111e37")
	settings.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	settings.ambient_light_color=Color("a3c5ec")
	settings.ambient_light_energy=.25
	settings.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	env.environment=settings
	stage.add_child(env)
	var key := DirectionalLight3D.new()
	key.rotation_degrees=Vector3(-32,-35,0)
	key.light_color=Color("bfdcff")
	key.light_energy=.65
	key.shadow_enabled=true
	stage.add_child(key)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees=Vector3(-25,140,0)
	fill.light_color=Color("ffba79")
	fill.light_energy=.3
	stage.add_child(fill)
	add_asset(stage,"res://Assets/Mundo 1/Edificios/Azotea.fbx",Vector3(0,-.4,0),Vector3(18,8,16))
	add_asset(stage,"res://Assets/Mundo 1/Edificios/Universidad.fbx",Vector3(-5,-2,-13),Vector3(15,9,8))
	add_asset(stage,"res://Assets/Mundo 1/Edificios/Edificio.fbx",Vector3(7,-5,-12),Vector3(7,12,7))
	add_asset(stage,"res://Assets/Mundo 1/Edificios/Apartamento.fbx",Vector3(-10,-5,-6),Vector3(6,10,6))
	var hero:=add_asset(stage,"res://Assets/Guardian/Guardian with Idle.fbx",Vector3(-3,4,3),Vector3(2.3,3.2,2.3),20)
	for animation in hero.find_children("*","AnimationPlayer",true,false):
		for clip in animation.get_animation_list():
			if "idle" in str(clip).to_lower():animation.play(clip)
	if shot==5:
		hero.position=Vector3(-4,4,-2)
		add_asset(stage,"res://Assets/Guardian/Blaster.fbx",Vector3(1,4,0),Vector3(3.8,2.2,2.6),-35)
	camera=Camera3D.new()
	stage.add_child(camera)
	camera.current=true
	var positions := {1:Vector3(13,10,18),2:Vector3(2,4.9,10),4:Vector3(-.5,4.3,7),5:Vector3(6,6,7),6:Vector3(2,4.3,11)}
	camera.position=positions.get(shot,Vector3(12,8,15))
	camera.look_at(Vector3(-3,3.6,3) if shot!=5 else Vector3(.5,4.4,0))
	camera.fov=48
	root.remove_child(stage)
	return stage
