extends Control
## Una composición compartida: fondo real, contraste, contenido desplazable y acciones.
var columna: VBoxContainer
var acciones: HFlowContainer
var fondo: TextureRect
var progreso: ProgressBar
var estado: Label
var cerrar: Callable
var lamina: Control
var foco_pedido: bool = false
const ACENTOS = ["70cdd6","a7cf70","a2bd65","a3c9d7","70cdd6","eac66d"]
func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	resized.connect(_ajustar_lamina)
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
	velo.color = Color(0.035,0.09,0.15,0.82)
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
	marca.text = titulo
	marca.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var mundo: int = clampi((int(imagen.trim_prefix("L"))-1)/3+1,1,5) if imagen.begins_with("L") else 0
	marca.add_theme_color_override("font_color",Color(ACENTOS[mundo]))
	marca.add_theme_font_override("font",preload("res://Assets/Fonts/Fredoka/Fredoka-SemiBold.ttf"))
	marca.add_theme_font_size_override("font_size",30)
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
	l.add_theme_color_override("font_color",Color("eff6fb"))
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
	b.custom_minimum_size = Vector2(170,56)
	if is_instance_valid(lamina):
		b.custom_minimum_size = Vector2(190,68)
		b.add_theme_font_size_override("font_size",int(26*[1.0,1.2,1.4][Configuracion.texto_grande]))
	if titulo in ["Continuar","Siguiente","Entendido","Continuar explorando","Reproducir"]:
		b.theme_type_variation = &"AccionPrincipal"
	elif titulo == "Reiniciar aventura":
		b.theme_type_variation = &"AccionPeligro"
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.disabled = not habilitado
	b.pressed.connect(callback)
	acciones.add_child(b)
	if habilitado and not foco_pedido:
		foco_pedido = true
		_foco_seguro.call_deferred(weakref(b))
	return b
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pausa"):
		get_viewport().set_input_as_handled()
		if cerrar.is_valid(): cerrar.call()

func _foco_seguro(referencia: WeakRef) -> void:
	var b: Control = referencia.get_ref()
	if b != null and b.is_inside_tree(): b.grab_focus()

func construir_lamina(ruta: String, aclaracion: String = "") -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var negro := ColorRect.new()
	negro.color = Color("071e2b")
	negro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(negro)
	lamina = Control.new()
	lamina.size = Vector2(1920,1080)
	add_child(lamina)
	var imagen := TextureRect.new()
	imagen.texture = load(ruta)
	imagen.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	imagen.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	imagen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	imagen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lamina.add_child(imagen)
	var pie := VBoxContainer.new()
	pie.position = Vector2(32,944)
	pie.size = Vector2(1856,120)
	pie.add_theme_constant_override("separation",4)
	lamina.add_child(pie)
	if not aclaracion.is_empty():
		var nota := Label.new()
		nota.text = aclaracion
		nota.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nota.add_theme_font_size_override("font_size",26)
		nota.add_theme_color_override("font_color",Color("eac66d"))
		pie.add_child(nota)
	acciones = HFlowContainer.new()
	acciones.alignment = FlowContainer.ALIGNMENT_CENTER
	acciones.size_flags_vertical = Control.SIZE_EXPAND_FILL
	acciones.add_theme_constant_override("h_separation",14)
	pie.add_child(acciones)
	Configuracion.aplicar_texto(self)
	_ajustar_lamina()
func _ajustar_lamina() -> void:
	if not is_instance_valid(lamina): return
	var factor: float = minf(size.x/1920.0,size.y/1080.0)
	lamina.scale = Vector2.ONE*factor
	lamina.position = (size-Vector2(1920,1080)*factor)*0.5
func seccion(titulo: String) -> Label:
	var l: Label = texto(titulo)
	l.add_theme_font_override("font",preload("res://Assets/Fonts/Fredoka/Fredoka-SemiBold.ttf"))
	l.add_theme_font_size_override("font_size",int(34*[1.0,1.2,1.4][Configuracion.texto_grande]))
	return l
