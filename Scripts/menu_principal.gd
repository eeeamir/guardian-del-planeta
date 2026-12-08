extends Control
## Conserva fondo, logotipo y estilos aprobados; navegación completa con foco.
func _ready() -> void:
	var caja: VBoxContainer = $VBoxContainer
	caja.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	caja.anchor_left = 0.52
	caja.anchor_top = 0.28
	caja.anchor_right = 0.92
	caja.anchor_bottom = 0.95
	caja.offset_left = 0
	caja.offset_right = 0
	caja.offset_top = 0
	caja.offset_bottom = 0
	caja.add_theme_constant_override("separation",9)
	$PanelBotones.anchor_left = 0.50
	$PanelBotones.anchor_right = 0.94
	$PanelBotones.anchor_top = 0.26
	$PanelBotones.anchor_bottom = 0.97
	$PanelBotones.offset_left = 0
	$PanelBotones.offset_right = 0
	$PanelBotones.offset_top = 0
	$PanelBotones.offset_bottom = 0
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
	for b in caja.get_children():
		b.custom_minimum_size = Vector2(0,58)
		b.size_flags_vertical = Control.SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size",26)
	$VBoxContainer/Salir.visible = not OS.has_feature("web")
	if $MusicaMenu.stream is AudioStreamWAV:
		var pista := $MusicaMenu.stream as AudioStreamWAV
		pista.loop_begin = 0
		pista.loop_end = int(pista.get_length()*pista.mix_rate)
		pista.loop_mode = AudioStreamWAV.LOOP_FORWARD
	Configuracion.aplicar_audio()
	Configuracion.aplicar_texto(self)
	$VBoxContainer/Jugar.grab_focus()
