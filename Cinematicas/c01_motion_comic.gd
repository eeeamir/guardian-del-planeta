extends Control
## C01 prototype: 2D comic panels, procedural temp art, no Blender dependency.
signal finished

const BASE := Vector2(1600, 900)
const PANELS := [
	{"duration": 8.0, "title": "Un sueño entre las estrellas", "lines": ["Desde pequeño, soñaba con explorar el espacio.", "Ahora, como universitario, diseñaba tecnología para viajar a otros mundos."]},
	{"duration": 8.0, "title": "Una noche de descubrimiento", "lines": ["Aquella noche, desde la azotea de su casa,", "observaba las estrellas con su telescopio."]},
	{"duration": 9.0, "title": "El planeta olvidado", "lines": ["Pero al mirar hacia la ciudad, descubrió basura en las calles,", "humo en el aire y árboles dañados."]},
	{"duration": 8.0, "title": "Una nueva pregunta", "lines": ["¿De qué serviría explorar otros mundos", "si no aprendemos a cuidar el nuestro?"]},
	{"duration": 9.0, "title": "Tecnología para restaurar", "lines": ["Adaptó sus inventos: un traje protector, botas propulsoras", "y una herramienta de limpieza llamada EcoBláster."]},
	{"duration": 8.0, "title": "Nace el Guardián", "lines": ["No necesitaba destruir a nadie.", "Su ingenio y la tecnología ayudarían a recuperar el planeta."]},
	{"duration": 10.0, "title": "Cinco mundos, una misión", "lines": ["Residuos, bosque, aire, agua y atmósfera.", "La aventura comienza en su propia comunidad."]}
]
const INK := Color("#101c32")
const LIGHT := Color("#f0f6f4")
const MINT := Color("#71e2a6")
var panel := 0
var elapsed := 0.0
var paused := false
var done := false
var font: Font
var ambience: AudioStreamPlayer
var voice: AudioStreamPlayer
var controls: HBoxContainer
var pause_button: Button
var status: Label
var sound_button: Button
var sound_enabled := true

func _ready() -> void:
	font = ThemeDB.fallback_font
	ambience = AudioStreamPlayer.new()
	add_child(ambience)
	ambience.stream = _ambient_stream()
	ambience.volume_db = -25.0
	ambience.play()
	voice = AudioStreamPlayer.new()
	add_child(voice)
	controls = HBoxContainer.new()
	controls.add_theme_constant_override("separation", 10)
	add_child(controls)
	_button("Anterior", _previous)
	pause_button = _button("Pausar", _toggle_pause)
	_button("Siguiente", _next)
	_button("Reiniciar", _restart)
	sound_button = _button("Silenciar", _toggle_sound)
	_button("Omitir", _finish)
	status = Label.new()
	controls.add_child(status)
	controls.position = Vector2(18, 16)
	resized.connect(queue_redraw)
	_show_panel()

func _button(label: String, action: Callable) -> Button:
	var b := Button.new()
	b.text = label
	b.focus_mode = Control.FOCUS_ALL
	b.pressed.connect(action)
	controls.add_child(b)
	return b

func _process(delta: float) -> void:
	if not paused and not done:
		elapsed += delta
		if elapsed >= float(PANELS[panel]["duration"]):
			_next()
	queue_redraw()

func _show_panel() -> void:
	elapsed = 0.0
	status.text = "%d / %d" % [panel + 1, PANELS.size()]
	voice.stop()
	# Optional recorded narration, one file per panel. Missing files are safe.
	var path := "res://Cinematicas/Audio/C01_%02d.ogg" % (panel + 1)
	if ResourceLoader.exists(path, "AudioStream"):
		voice.stream = load(path) as AudioStream
		if voice.stream != null and sound_enabled:
			voice.play()
			voice.stream_paused = paused
	queue_redraw()

func _previous() -> void:
	if not done:
		panel = maxi(0, panel - 1)
		_show_panel()

func _next() -> void:
	if done:
		return
	if panel == PANELS.size() - 1:
		_finish()
	else:
		panel += 1
		_show_panel()

func _toggle_pause() -> void:
	if done:
		return
	paused = not paused
	pause_button.text = "Continuar" if paused else "Pausar"
	ambience.stream_paused = paused
	voice.stream_paused = paused

func _toggle_sound() -> void:
	sound_enabled = not sound_enabled
	sound_button.text = "Silenciar" if sound_enabled else "Activar sonido"
	ambience.volume_db = -25.0 if sound_enabled else -80.0
	voice.volume_db = 0.0 if sound_enabled else -80.0
	if sound_enabled and voice.stream != null and not voice.playing and not done:
		var path := "res://Cinematicas/Audio/C01_%02d.ogg" % (panel + 1)
		if ResourceLoader.exists(path, "AudioStream"):
			voice.play(elapsed)
			voice.stream_paused = paused

func _restart() -> void:
	panel = 0
	done = false
	paused = false
	pause_button.text = "Pausar"
	ambience.stream_paused = false
	if not ambience.playing:
		ambience.play()
	_show_panel()

func _finish() -> void:
	if done:
		return
	done = true
	voice.stop()
	ambience.stop()
	status.text = "Fin de C01"
	finished.emit()
	queue_redraw()

func _ambient_stream() -> AudioStreamWAV:
	# Original quiet synthesized bed; temporary, seamless two-second loop.
	var rate := 22050
	var samples := rate * 2
	var bytes := PackedByteArray()
	bytes.resize(samples * 2)
	for i in range(samples):
		var t := float(i) / rate
		var v := sin(TAU * 55.0 * t) * 0.23 + sin(TAU * 82.5 * t) * 0.10 + sin(TAU * 110.0 * t) * 0.06
		bytes.encode_s16(i * 2, int(v * 32767.0))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.stereo = false
	wav.data = bytes
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_begin = 0
	wav.loop_end = samples
	return wav

func _rect(x: float, y: float, w: float, h: float, color: Color) -> void:
	draw_rect(Rect2(x, y, w, h), color)

func _poly(points: Array[Vector2], color: Color) -> void:
	draw_colored_polygon(PackedVector2Array(points), color)

func _text_center(text: String, y: float, fs: int, color: Color) -> void:
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string(font, Vector2((BASE.x - width) / 2.0, y), text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, color)

func _sky() -> void:
	_rect(-200, -200, 2000, 1200, Color("#142947"))
	for i in range(72):
		var x := float((i * 211 + 33) % 1600)
		var y := float((i * 83 + 21) % 450)
		draw_circle(Vector2(x, y), 1.5 + float(i % 3), Color("#e0e6df"))
	draw_circle(Vector2(1250, 180), 77, Color("#e4e9cb"))
	draw_circle(Vector2(1279, 158), 72, Color("#142947"))

func _city(polluted: bool) -> void:
	var colors := [Color("#263c50"), Color("#31475b"), Color("#385568")]
	for i in range(12):
		var x := float(i * 145 - 60)
		var h := float(120 + (i * 71) % 260)
		_rect(x, 690 - h, 125, h, colors[i % 3])
		for j in range(3):
			for k in range(4):
				if k * 34 + 40 < h:
					_rect(x + 13 + j * 34, 710 - h + k * 34, 15, 17, Color("#c7bc81"))
	if polluted:
		for i in range(7):
			draw_circle(Vector2(930 + i * 48, 300 - i * 18), 40 + i * 5, Color("#70717d80"))
		_rect(0, 680, 1600, 120, Color("#3f4845"))
		for i in range(15):
			var x := float((i * 149 + 20) % 1500)
			_rect(x, 695 + float(i % 3) * 19, 38, 15, Color("#8a7651"))

func _person(at: Vector2, suited: bool) -> void:
	var x := at.x
	var y := at.y
	var coat := Color("#237b67") if suited else Color("#5073a4")
	_rect(x - 82, y - 145, 164, 200, INK)
	_rect(x - 70, y - 133, 140, 180, coat)
	_rect(x - 64, y - 230, 128, 91, INK)
	_rect(x - 55, y - 219, 110, 75, Color("#dbac83"))
	_rect(x - 55, y - 219, 110, 21, Color("#44372f"))
	_rect(x - 31, y - 184, 12, 13, INK)
	_rect(x + 20, y - 184, 12, 13, INK)
	_rect(x - 70, y + 46, 58, 104, INK)
	_rect(x + 12, y + 46, 58, 104, INK)
	_rect(x - 107, y - 120, 28, 127, coat)
	_rect(x + 79, y - 120, 28, 127, coat)
	if suited:
		_rect(x - 60, y - 135, 120, 18, MINT)
		_rect(x - 15, y - 91, 30, 36, MINT)
		_rect(x - 72, y + 122, 63, 23, MINT)
		_rect(x + 9, y + 122, 63, 23, MINT)
		_rect(x + 85, y - 45, 124, 44, INK)
		_rect(x + 90, y - 38, 109, 30, Color("#67b8cf"))
		_rect(x + 185, y - 34, 19, 22, MINT)

func _telescope() -> void:
	draw_line(Vector2(1040, 490), Vector2(950, 680), INK, 16)
	draw_line(Vector2(1040, 490), Vector2(1140, 680), INK, 16)
	draw_line(Vector2(1040, 490), Vector2(1040, 680), INK, 12)
	draw_line(Vector2(960, 500), Vector2(1160, 335), Color("#a6c5d6"), 52)
	draw_line(Vector2(1120, 369), Vector2(1160, 335), Color("#50a6b4"), 62)

func _workbench() -> void:
	_rect(120, 450, 1360, 190, Color("#32485c"))
	_rect(120, 450, 1360, 20, Color("#b7c3bd"))
	_rect(220, 482, 340, 112, Color("#d8e8dc"))
	for i in range(5):
		draw_line(Vector2(235, 500 + i * 17), Vector2(510, 500 + i * 17), Color("#658c9e"), 2)
	_rect(990, 495, 320, 75, Color("#67b8cf"))
	_rect(1260, 510, 70, 40, MINT)
	_rect(1080, 560, 48, 60, INK)

func _map() -> void:
	var names := ["RESIDUOS", "BOSQUE", "AIRE", "AGUA", "ATMÓSFERA"]
	var colors := [Color("#c6a565"), Color("#69b985"), Color("#a8d3dd"), Color("#4f9fda"), Color("#9b9fdc")]
	for i in range(5):
		var p := Vector2(240 + 280 * i, 440 + (i % 2) * 75)
		if i < 4:
			var next := Vector2(240 + 280 * (i + 1), 440 + ((i + 1) % 2) * 75)
			draw_line(p, next, Color("#a9c6d5"), 7)
		draw_circle(p, 91, INK)
		draw_circle(p, 81, colors[i])
		draw_circle(p, 26, Color("#eff6e8"))
		var w := font.get_string_size(names[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x
		draw_string(font, p + Vector2(-w / 2.0, 128), names[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 24, LIGHT)

func _draw() -> void:
	if font == null:
		return
	var scale_factor := size / BASE
	var duration := float(PANELS[panel]["duration"])
	var progress := clampf(elapsed / duration, 0.0, 1.0)
	var zoom := 1.0 + 0.06 * progress
	var shift := Vector2(-BASE.x * (zoom - 1.0) / 2.0, -BASE.y * (zoom - 1.0) / 2.0)
	draw_set_transform(shift * scale_factor, 0.0, scale_factor * zoom)
	_sky()
	match panel:
		0:
			_city(false)
			_rect(0, 670, 1600, 250, Color("#42576b"))
			_person(Vector2(610, 535), false)
			_telescope()
		1:
			_city(false)
			_rect(0, 670, 1600, 250, Color("#42576b"))
			_person(Vector2(820, 530), false)
			_telescope()
		2:
			_city(true)
			draw_line(Vector2(440, 700), Vector2(440, 550), Color("#705a40"), 20)
			draw_line(Vector2(440, 610), Vector2(380, 560), Color("#705a40"), 13)
		3:
			_city(true)
			_rect(0, 670, 1600, 250, Color("#42576b"))
			_person(Vector2(800, 510), false)
		4:
			_rect(0, 0, 1600, 750, Color("#24374a"))
			_workbench()
			_person(Vector2(780, 420), false)
		5:
			_city(false)
			_rect(0, 670, 1600, 250, Color("#42576b"))
			_person(Vector2(800, 495), true)
		6:
			_map()
	draw_set_transform(Vector2.ZERO, 0.0, scale_factor)
	var fade := maxf(1.0 - elapsed / 0.55, 0.0)
	fade = maxf(fade, clampf((elapsed - duration + 0.5) / 0.5, 0.0, 1.0))
	if not done:
		_rect(0, 0, 1600, 900, Color(0.03, 0.06, 0.10, fade))
	_rect(0, 68, 1600, 75, Color("#101c32dd"))
	_text_center("C01   /   " + str(PANELS[panel]["title"]), 119, 39, LIGHT)
	_rect(0, 744, 1600, 156, Color("#101c32ee"))
	_text_center(str(PANELS[panel]["lines"][0]), 792, 31, LIGHT)
	_text_center(str(PANELS[panel]["lines"][1]), 834, 31, LIGHT)
	_rect(80, 866, 1440, 7, Color("#536675"))
	_rect(80, 866, 1440 * (float(panel) + progress) / PANELS.size(), 7, MINT)
	if done:
		_rect(0, 143, 1600, 601, Color("#101c32dd"))
		_text_center("FIN DE LA INTRODUCCIÓN", 430, 48, MINT)
		_text_center("Prototipo independiente · puedes reiniciar la secuencia", 490, 27, LIGHT)
