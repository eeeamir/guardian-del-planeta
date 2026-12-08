extends Control
## Una composición compartida: fondo real, contraste, contenido desplazable y acciones.
var columna: VBoxContainer
var acciones: HFlowContainer
var fondo: TextureRect
var progreso: ProgressBar
var estado: Label
var cerrar: Callable
func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
func construir(titulo: String, imagen: String = "") -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fondo = TextureRect.new()
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fondo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fondo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	fondo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fondo)
	cambiar_imagen("L01" if imagen.is_empty() else imagen)
	var velo := ColorRect.new()
	velo.color = Color(0.015,0.055,0.07,0.76)
	velo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	velo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(velo)
	var margen := MarginContainer.new()
	margen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for lado in ["left","right","top","bottom"]: margen.add_theme_constant_override("margin_"+lado,36)
	add_child(margen)
	var base := VBoxContainer.new()
	base.add_theme_constant_override("separation",14)
	margen.add_child(base)
	var cabecera := HBoxContainer.new()
	base.add_child(cabecera)
	var logo := TextureRect.new()
	logo.texture = preload("res://Img/Logo/Guardian del Planeta Logo.png")
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.custom_minimum_size = Vector2(96,64)
	cabecera.add_child(logo)
	var marca := Label.new()
	marca.text = "GUARDIÁN DEL PLANETA · " + titulo
	marca.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	marca.add_theme_color_override("font_color",Color("a7cf70"))
	marca.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cabecera.add_child(marca)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	base.add_child(scroll)
	columna = VBoxContainer.new()
	columna.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columna.add_theme_constant_override("separation",16)
	scroll.add_child(columna)
	acciones = HFlowContainer.new()
	acciones.add_theme_constant_override("h_separation",12)
	acciones.add_theme_constant_override("v_separation",8)
	base.add_child(acciones)
	Configuracion.aplicar_texto(self)
	modulate.a = 0.0
	create_tween().tween_property(self,"modulate:a",1.0,0.12)
func cambiar_imagen(id: String) -> void:
	var ruta: String = "res://Assets/UI/Integracion/"+id+".webp"
	fondo.texture = load(ruta) as Texture2D if not id.is_empty() and ResourceLoader.exists(ruta) else null
func texto(contenido: String) -> Label:
	var l := Label.new()
	l.text = contenido
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	columna.add_child(l)
	return l
func foto(id: String) -> void:
	var ruta: String = "res://Assets/UI/Integracion/"+id+".webp"
	if not ResourceLoader.exists(ruta): return
	var img := TextureRect.new()
	img.texture = load(ruta)
	img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	img.custom_minimum_size = Vector2(0,280)
	columna.add_child(img)
func boton(titulo: String, callback: Callable, habilitado: bool = true) -> Button:
	var b := Button.new()
	b.text = titulo
	b.custom_minimum_size = Vector2(170,52)
	b.disabled = not habilitado
	b.pressed.connect(callback)
	acciones.add_child(b)
	if acciones.get_child_count() == 1 and habilitado:
		_foco_seguro.call_deferred(weakref(b))
	return b
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pausa"):
		get_viewport().set_input_as_handled()
		if cerrar.is_valid(): cerrar.call()

func _foco_seguro(referencia: WeakRef) -> void:
	var b: Control = referencia.get_ref()
	if b != null and b.is_inside_tree(): b.grab_focus()
