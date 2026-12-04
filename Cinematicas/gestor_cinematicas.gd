extends Node
## Modal PNG/WAV playback. Does not write XP, checkpoints or unlocks.
const PLAYER = preload("res://Cinematicas/reproductor_comic.tscn")
const MANIFEST = "res://Cinematicas/manifest.json"
const SAVE = "user://audiovisual_guardian.cfg"
const LEVELS = {
	"1-1": ["", ""], "1-2": ["", ""], "1-3": ["J01", "C02"],
	"2-1": ["C02", ""], "2-3": ["J02", "C03"],
	"3-1": ["C03", ""], "3-3": ["J03", "C04"],
	"4-1": ["C04", ""], "4-3": ["J04", "C05"],
	"5-1": ["C05", ""], "5-3": ["J05", "C06"]
}
const STEPS = {"mover":"TG01", "saltar":"TG03", "doble_salto":"TG03", "acceso":"TG04", "contenedor":"TG04", "recoger":"TG05", "estacion":"TG06", "baliza":"TG08", "mugrin":"TE01", "ala":"TE02", "purificador":"TE08", "nube":"TE08", "filtro":"TE08", "emisor":"TE09", "robot":"TE09"}
const LEVEL_TUTORIALS = {"1-3":"TE03", "2-1":"TE04", "2-2":"TE06", "2-3":"TE07", "3-3":"TE10", "4-1":"TE11", "4-2":"TE12", "4-3":"TE13", "5-1":"TE14", "5-2":"TE15", "5-3":"TE16"}
var catalog: Dictionary = {}
var viewed := ConfigFile.new()
var layer: CanvasLayer
var player: Control
var paused_before := false
var callback := Callable()
var watching: Node
var step_seen := ""
var tutorials_enabled := true
var history_path: String = SAVE
var pending: Array[String] = []
var mechanics_timer := 0.0
var previous_life := 5

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	viewed.load(history_path)
	tutorials_enabled = bool(viewed.get_value("settings", "automatic_tutorials", true))
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(MANIFEST))
	if data is Dictionary:
		for entry in data.get("entries", []):catalog[str(entry["id"])] = entry
	Progreso.xp_cambiada.connect(func(_total: int): queue_tutorial("TG09"))

func is_playing() -> bool:
	return is_instance_valid(player)

func queue_tutorial(id: String) -> void:
	if tutorials_enabled and not was_viewed(id) and id not in pending and available(id):pending.append(id)

func available(id: String) -> bool:
	if not catalog.has(id):return false
	var shots: Array = catalog[id].get("shots", [])
	if shots.is_empty():return false
	for shot in shots:
		for key in ["image", "voice", "effects"]:
			if not ResourceLoader.exists("res://Cinematicas/" + str(shot[key])):return false
	return true

func was_viewed(id: String) -> bool:
	return bool(viewed.get_value("viewed", id, false))

func play(id: String, once: bool = true, on_closed: Callable = Callable(), browse: bool = false) -> bool:
	if is_instance_valid(player) or once and was_viewed(id) or not available(id):return false
	paused_before = get_tree().paused
	callback = on_closed
	layer = CanvasLayer.new()
	layer.layer = 100
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(layer)
	player = PLAYER.instantiate()
	player.sequence_id = id
	player.catalog_mode = browse
	player.process_mode = Node.PROCESS_MODE_ALWAYS
	player.finished.connect(_closed, CONNECT_ONE_SHOT)
	get_tree().paused = true
	layer.add_child(player)
	return true

func _closed(id: String) -> void:
	viewed.set_value("viewed", id, true)
	viewed.save(history_path)
	var continuation := callback
	callback = Callable()
	player = null
	layer.queue_free()
	get_tree().paused = paused_before
	if continuation.is_valid():continuation.call_deferred()

func open_help() -> bool:
	for id in ["TG01", "C01"]:
		if available(id):return play(id, false, Callable(), true)
	return false

func set_automatic_tutorials(enabled: bool) -> void:
	tutorials_enabled = enabled
	if not enabled:pending.clear()
	viewed.set_value("settings", "automatic_tutorials", enabled)
	viewed.save(history_path)

func _process(delta: float) -> void:
	var current := get_tree().current_scene
	if current == null or is_instance_valid(player):return
	if watching != current:
		watching = current
		step_seen = ""
		pending.clear()
		if current.has_method("id_nivel"):
			var level: String = current.call("id_nivel")
			if LEVEL_TUTORIALS.has(level):queue_tutorial(LEVEL_TUTORIALS[level])
			var actor := current.get_node_or_null("JugadorGuia")
			if actor != null:
				previous_life = int(actor.get("vida"))
				if actor.has_signal("accion_tutorial"):
					actor.connect("accion_tutorial",func(action: String):
						if action == "correr":queue_tutorial("TG02")
					)
				if actor.has_signal("vida_cambiada"):
					actor.connect("vida_cambiada",func(life: int, _maximum: int):
						if life < previous_life:queue_tutorial("TG07")
						previous_life = life
					)
			if LEVELS.has(level) and not str(LEVELS[level][0]).is_empty():play(LEVELS[level][0])
		return
	if not current.has_method("id_nivel"):return
	var level: String = current.call("id_nivel")
	var hud := current.get_node_or_null("HUD")
	if LEVELS.has(level) and not str(LEVELS[level][1]).is_empty() and "terminado" in current and bool(current.get("terminado")):
		# The victory must already have been persisted and shown by the real level.
		if hud != null and bool(hud.get("menu_final_abierto")) and bool(Progreso.info_nivel(level).get("completado", false)):
			if play(LEVELS[level][1]):return
	if not tutorials_enabled or get_tree().paused or not current.has_method("paso_id"):return
	if "_empezo" in current and not bool(current.get("_empezo")):return
	if not pending.is_empty():
		var next: String = pending.pop_front()
		if play(next):return
	var step: String = current.call("paso_id")
	if step != step_seen:
		step_seen = step
		if STEPS.has(step):play(STEPS[step])
	mechanics_timer += delta
	if mechanics_timer < 0.5:return
	mechanics_timer = 0.0
	var actor := current.get_node_or_null("JugadorGuia") as Node3D
	if actor == null:return
	for group in ["m2_objetivo", "mundo4_objetivo", "mundo5_objetivo"]:
		for target in get_tree().get_nodes_in_group(group):
			if actor.global_position.distance_to(target.global_position) > 8.0:continue
			if "habilitado" in target and not bool(target.get("habilitado")):continue
			var type: String = str(target.get("tipo"))
			if group == "m2_objetivo" and type == "cortadora":queue_tutorial("TE05")
			elif group == "mundo4_objetivo" and type == "hielo":queue_tutorial("TE12")
			elif group == "mundo5_objetivo" and type in ["nodo", "escudo"]:queue_tutorial("TE15")
