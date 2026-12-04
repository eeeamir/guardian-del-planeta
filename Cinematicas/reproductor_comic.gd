extends Control
## Data-driven motion comic viewer. Uses ONLY captured official game images.
signal finished(id: String)
const MANIFEST := "res://Cinematicas/manifest.json"
@export var sequence_id: String = "C01"
@export var catalog_mode: bool = true
var closed := false
var audio_started := false
var effects_started := false
var entries: Array = []
var entry: Dictionary = {}
var index := 0
var elapsed := 0.0
var playing := false
var texture: TextureRect
var caption: Label
var title_label: Label
var status: Label
var picker: OptionButton
var pause_button: Button
var voice: AudioStreamPlayer
var music: AudioStreamPlayer
var effects: AudioStreamPlayer

func _ready() -> void:
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(MANIFEST))
	if raw is Dictionary:
		entries = raw.get("entries", [])
	var background := ColorRect.new()
	background.color = Color("#101c32")
	add_child(background)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	texture = TextureRect.new()
	texture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	texture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	texture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(texture)
	texture.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var layout := VBoxContainer.new()
	add_child(layout)
	layout.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bar := HBoxContainer.new()
	layout.add_child(bar)
	picker = OptionButton.new()
	picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.add_child(picker)
	for e in entries:
		picker.add_item(str(e["id"]) + " — " + str(e["title"]))
	picker.item_selected.connect(_select)
	picker.visible = catalog_mode
	_button(bar, "Anterior", _previous)
	pause_button = _button(bar, "Pausa", _pause)
	_button(bar, "Siguiente", _next)
	_button(bar, "Reiniciar", _restart)
	_button(bar, "Omitir", _finish)
	title_label = Label.new()
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.add_theme_font_size_override("font_size", 30)
	title_label.add_theme_color_override("font_shadow_color", Color.BLACK)
	title_label.add_theme_constant_override("shadow_offset_y", 2)
	layout.add_child(title_label)
	var space := Control.new()
	space.mouse_filter = Control.MOUSE_FILTER_IGNORE
	space.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_child(space)
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#101c32ee")
	panel.add_theme_stylebox_override("panel", style)
	layout.add_child(panel)
	var bottom := VBoxContainer.new()
	panel.add_child(bottom)
	caption = Label.new()
	caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.custom_minimum_size.y = 85
	caption.add_theme_font_size_override("font_size", 30)
	bottom.add_child(caption)
	status = Label.new()
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bottom.add_child(status)
	voice = AudioStreamPlayer.new()
	effects = AudioStreamPlayer.new()
	music = AudioStreamPlayer.new()
	add_child(voice)
	add_child(effects)
	add_child(music)
	voice.bus = &"Efectos"
	effects.bus = &"Efectos"
	music.bus = &"Musica"
	music.volume_db = -28
	effects.volume_db = -12
	if ResourceLoader.exists("res://Audio/musica_menu.wav"):
		music.stream = (load("res://Audio/musica_menu.wav") as AudioStream).duplicate()
		if music.stream is AudioStreamWAV:
			music.stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	if entries.is_empty():
		status.text = "No se pudo cargar el catálogo."
		return
	for i in range(entries.size()):
		if entries[i]["id"] == sequence_id:
			picker.select(i)
			_select(i)
			return
	_select(0)

func _button(parent: HBoxContainer, label: String, callback: Callable) -> Button:
	var b := Button.new()
	b.text = label
	b.pressed.connect(callback)
	parent.add_child(b)
	return b

func _select(i: int) -> void:
	closed = false
	entry = entries[i]
	sequence_id = str(entry["id"])
	index = 0
	_restart()

func _restart() -> void:
	if entry.is_empty():
		return
	closed = false
	index = 0
	if music.stream != null:
		music.play()
	_show()

func _show() -> void:
	var shots: Array = entry.get("shots", [])
	if shots.is_empty():
		return
	var shot: Dictionary = shots[index]
	elapsed = 0
	audio_started = false
	effects_started = false
	voice.stop()
	effects.stop()
	voice.stream_paused = false
	effects.stream_paused = false
	voice.stream = null
	effects.stream = null
	texture.texture = null
	texture.scale = Vector2.ONE
	texture.position = Vector2.ZERO
	title_label.text = sequence_id + " — " + str(entry["title"])
	if entry.get("art_status", "official") == "provisional":
		title_label.text += " — Vista de desarrollo"
	caption.text = str(shot["narration"])
	var image_path := "res://Cinematicas/" + str(shot["image"])
	var voice_path := "res://Cinematicas/" + str(shot["voice"])
	var effects_path := "res://Cinematicas/" + str(shot["effects"])
	if not ResourceLoader.exists(image_path, "Texture2D"):
		playing = false
		music.stop()
		status.text = "Captura oficial pendiente: " + str(shot["image"])
		pause_button.text = "Pausa"
		return
	texture.texture = load(image_path) as Texture2D
	if ResourceLoader.exists(voice_path, "AudioStream"):
		voice.stream = load(voice_path) as AudioStream
	if ResourceLoader.exists(effects_path, "AudioStream"):
		effects.stream = load(effects_path) as AudioStream
	if music.stream != null and not music.playing:
		music.play()
	music.stream_paused = false
	playing = true
	pause_button.text = "Pausa"
	status.text = "%d / %d" % [index + 1, shots.size()]
	if not ResourceLoader.exists(voice_path) or not ResourceLoader.exists(effects_path):
		status.text += " — audio pendiente"

func _process(delta: float) -> void:
	if not playing or entry.is_empty():
		return
	var shot: Dictionary = entry["shots"][index]
	elapsed += delta
	if not audio_started and elapsed >= 0.3:
		audio_started = true
		if voice.stream != null:voice.play()
	if not effects_started and elapsed >= 0.5:
		effects_started = true
		if effects.stream != null:effects.play()
	var duration := float(shot["seconds"])
	var p := clampf(elapsed / duration, 0, 1)
	var z := 1.0 + 0.08 * p
	if shot["camera"] == "pull_out":
		z = 1.08 - 0.08 * p
	elif shot["camera"] in ["pan_right", "pan_up"]:
		z = 1.08
	if str(entry.get("kind", "")).begins_with("tutorial"):
		z = 1.0
	texture.pivot_offset = texture.size / 2.0
	texture.scale = Vector2.ONE * z
	texture.position.x = (0.5 - p) * texture.size.x * 0.08 if shot["camera"] == "pan_right" and z > 1.0 else 0.0
	texture.position.y = (p - 0.5) * texture.size.y * 0.08 if shot["camera"] == "pan_up" and z > 1.0 else 0.0
	var fade := minf(clampf(elapsed / 0.3, 0, 1), clampf((duration - elapsed) / 0.3, 0, 1))
	var impact := false
	for action in shot.get("capture_source", {}).get("actions", []):
		if str(action) in ["shot", "clean"] or str(action).begins_with("tool:"):impact = true
	var light := 1.12 if impact and elapsed >= 0.5 and elapsed < 0.57 else 1.0
	texture.modulate = Color(fade * light, fade * light, fade * light, 1)
	if elapsed >= duration:
		_next()

func _pause() -> void:
	if texture.texture == null:
		return
	playing = not playing
	voice.stream_paused = not playing
	effects.stream_paused = not playing
	music.stream_paused = not playing
	pause_button.text = "Pausa" if playing else "Continuar"

func _previous() -> void:
	if not entry.is_empty():
		index = maxi(0, index - 1)
		_show()

func _next() -> void:
	if entry.is_empty():
		return
	if index + 1 >= entry["shots"].size():
		_finish()
	else:
		index += 1
		_show()

func _finish() -> void:
	if closed:return
	closed = true
	playing = false
	voice.stop()
	effects.stop()
	music.stop()
	status.text = "Secuencia finalizada."
	finished.emit(sequence_id)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pausa"):
		_pause()
		get_viewport().set_input_as_handled()
