extends Control
## Conserva fondo, logotipo y estilos aprobados; navegación completa con foco.
func _ready() -> void:
	var caja: VBoxContainer = $VBoxContainer
	# El menú completo se mantiene en la mitad derecha, con margen inferior.
	_colocar(caja, Vector4(0.535,0.285,0.92,0.935))
	caja.add_theme_constant_override("separation",8)
	_colocar($PanelBotones, Vector4(0.515,0.265,0.94,0.955))
	_colocar($"Sombra Logo", Vector4(0.59,0.025,0.865,0.245))
	_colocar($"Sombra Logo/LogoGuardian", Vector4(0.0,0.0,1.0,1.0))
	$VBoxContainer/Jugar.text = "Nueva partida"
	$VBoxContainer/Jugar.pressed.connect(NavegacionGuardian.nueva_partida)
	var lista: Array = [["Continuar",NavegacionGuardian.continuar],["Mapa de mundos",func(): NavegacionGuardian.ir(NavegacionGuardian.MAPA)],["Manual del Guardián",NavegacionGuardian.manual_guardian],["Créditos",NavegacionGuardian.creditos]]
	for i in range(lista.size()):
		var b: Button = $VBoxContainer/Opciones.duplicate()
		b.name = "Acceso"+str(i)
		b.text = lista[i][0]
		b.pressed.connect(lista[i][1])
		if i == 0: b.disabled = not Progreso.existe_partida()
		caja.add_child(b)
		caja.move_child(b,i+1 if i<3 else caja.get_child_count()-2)
	$VBoxContainer/Opciones.pressed.connect(func(): NavegacionGuardian.ir("res://Scenes/opciones.tscn"))
	$VBoxContainer/Salir.pressed.connect(func(): get_tree().quit())
	$VBoxContainer/Opciones.text = "Opciones"
	$VBoxContainer/Salir.text = "Salir"
	for b in caja.get_children():
		b.custom_minimum_size = Vector2(0,46)
		b.size_flags_vertical = Control.SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size",26)
		b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	$VBoxContainer/Jugar.theme_type_variation = &"AccionPrincipal"
	$VBoxContainer/Salir.theme_type_variation = &"AccionPeligro"
	$VBoxContainer/Salir.visible = not OS.has_feature("web")
	if $MusicaMenu.stream is AudioStreamWAV:
		var pista := $MusicaMenu.stream as AudioStreamWAV
		pista.loop_begin = 0
		pista.loop_end = int(pista.get_length()*pista.mix_rate)
		pista.loop_mode = AudioStreamWAV.LOOP_FORWARD
	Configuracion.aplicar_audio()
	Configuracion.aplicar_texto(self)
	$VBoxContainer/Jugar.grab_focus()

## Anclajes relativos al área visible, sin desplazamientos de la escena antigua.
func _colocar(control: Control, rect: Vector4) -> void:
	control.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	control.anchor_left = rect.x
	control.anchor_top = rect.y
	control.anchor_right = rect.z
	control.anchor_bottom = rect.w
	control.offset_left = 0
	control.offset_right = 0
	control.offset_top = 0
	control.offset_bottom = 0
