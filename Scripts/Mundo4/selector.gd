extends Control
const TITULOS: Array[String] = ["Costa contaminada","Amenazas bajo el agua","Kraken Plástico"]
const RUTAS: Array[String] = ["res://Scenes/Mundo4/nivel_1_costa.tscn","res://Scenes/Mundo4/nivel_2_amenazas.tscn","res://Scenes/Mundo4/nivel_3_kraken.tscn"]
const BOLD = preload("res://Assets/Fonts/Fredoka/Fredoka-Bold.ttf")
const MEDIUM = preload("res://Assets/Fonts/Fredoka/Fredoka-Medium.ttf")
const IMAGENES: Array[Texture2D] = [preload("res://Img/Niveles/Mundo 4/Nivel 1.png"), preload("res://Img/Niveles/Mundo 4/Nivel 2.png"), preload("res://Img/Niveles/Mundo 4/Nivel 3.png")]

func _ready() -> void:
	var fondo := TextureRect.new()
	fondo.texture = preload("res://Img/Backgrounds/menu background.png")
	fondo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fondo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(fondo)
	var tinta := ColorRect.new()
	tinta.color = Color(0.025, 0.09, 0.16, 0.72)
	tinta.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(tinta)
	var margen := MarginContainer.new()
	margen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for lado in ["left", "right", "top", "bottom"]:
		margen.add_theme_constant_override("margin_" + lado, 42)
	add_child(margen)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 18)
	margen.add_child(col)
	var encabezado := HBoxContainer.new()
	encabezado.custom_minimum_size = Vector2(0, 140)
	col.add_child(encabezado)
	var portada := TextureRect.new()
	portada.texture = preload("res://Img/World Selection/Mundo 4.png")
	portada.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portada.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portada.custom_minimum_size = Vector2(210, 140)
	encabezado.add_child(portada)
	var titulo := Label.new()
	titulo.text = "MUNDO 4 · OCÉANO"
	titulo.add_theme_font_override("font", BOLD)
	titulo.add_theme_font_size_override("font_size", 43)
	titulo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	encabezado.add_child(titulo)
	var fila := HBoxContainer.new()
	fila.size_flags_vertical = Control.SIZE_EXPAND_FILL
	fila.add_theme_constant_override("separation", 22)
	col.add_child(fila)
	for i in range(3):
		var tarjeta := PanelContainer.new()
		tarjeta.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var estilo := StyleBoxFlat.new()
		estilo.bg_color = Color(0.04, 0.32, 0.43)
		estilo.set_corner_radius_all(22)
		estilo.set_border_width_all(2)
		estilo.border_color = Color(0.5, 0.83, 0.94)
		estilo.content_margin_left = 16
		estilo.content_margin_right = 16
		estilo.content_margin_top = 16
		estilo.content_margin_bottom = 16
		tarjeta.add_theme_stylebox_override("panel", estilo)
		fila.add_child(tarjeta)
		var contenido := VBoxContainer.new()
		contenido.add_theme_constant_override("separation", 10)
		tarjeta.add_child(contenido)
		var imagen := TextureRect.new()
		imagen.texture = IMAGENES[i]
		imagen.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		imagen.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		imagen.custom_minimum_size = Vector2(0, 190)
		imagen.size_flags_vertical = Control.SIZE_EXPAND_FILL
		contenido.add_child(imagen)
		var nombre := Label.new()
		nombre.text = "NIVEL %d · %s" % [i + 1, TITULOS[i]]
		nombre.add_theme_font_override("font", BOLD)
		nombre.add_theme_font_size_override("font_size", 25)
		nombre.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		nombre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		contenido.add_child(nombre)
		var id: String = "4-%d" % (i + 1)
		var tiene_cp: bool = not Progreso.checkpoint_de(id).is_empty()
		var info: Dictionary = Progreso.info_nivel(id)
		var estado := Label.new()
		var medallas: int = 0
		for m in info.get("medallas", []):
			if bool(m): medallas += 1
		estado.text = "EcoMedallas %d/3 · Restauración %d%%" % [medallas, int(info.get("restauracion", 0))] if bool(info.get("completado", false)) else ("Punto guardado" if tiene_cp else "Por explorar")
		estado.add_theme_font_override("font", MEDIUM)
		estado.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		contenido.add_child(estado)
		var jugar := Button.new()
		jugar.disabled = not Progreso.nivel_desbloqueado(id)
		jugar.text = "Bloqueado: completa el nivel anterior" if jugar.disabled else ("Continuar" if tiene_cp else "Jugar")
		jugar.custom_minimum_size = Vector2(0, 50)
		jugar.add_theme_font_override("font", MEDIUM)
		jugar.pressed.connect(_entrar.bind(i, true))
		contenido.add_child(jugar)
		var reinicio := Button.new()
		reinicio.text = "Iniciar desde cero"
		reinicio.custom_minimum_size = Vector2(0, 44)
		reinicio.add_theme_font_override("font", MEDIUM)
		reinicio.visible = tiene_cp or bool(info.get("completado", false))
		reinicio.pressed.connect(_entrar.bind(i, false))
		contenido.add_child(reinicio)
	var salir := Button.new()
	salir.text = "Volver a los mundos"
	salir.custom_minimum_size = Vector2(0, 52)
	salir.add_theme_font_override("font", MEDIUM)
	salir.pressed.connect(func(): get_tree().change_scene_to_file("res://Scenes/seleccion_mundos.tscn"))
	col.add_child(salir)

func _entrar(i: int, continuar: bool) -> void:
	var id: String = "4-%d" % (i+1)
	if not Progreso.nivel_desbloqueado(id): return
	if not continuar:
		Progreso.borrar_checkpoint(id)
		Progreso.guardar()
	Progreso.reanudar_desde_baliza = continuar and not Progreso.checkpoint_de(id).is_empty()
	get_tree().change_scene_to_file(RUTAS[i])

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		get_tree().change_scene_to_file("res://Scenes/seleccion_mundos.tscn")
