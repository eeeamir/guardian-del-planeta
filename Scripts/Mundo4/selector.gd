extends Control
const TITULOS: Array[String] = ["Costa contaminada","Amenazas bajo el agua","Kraken Plástico"]
const RUTAS: Array[String] = ["res://Scenes/Mundo4/nivel_1_costa.tscn","res://Scenes/Mundo4/nivel_2_amenazas.tscn","res://Scenes/Mundo4/nivel_3_kraken.tscn"]
func _ready() -> void:
	var fondo := ColorRect.new()
	fondo.color = Color(0.06,0.14,0.24)
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(fondo)
	var centro := CenterContainer.new()
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(centro)
	var lista := VBoxContainer.new()
	lista.custom_minimum_size = Vector2(680,0)
	lista.add_theme_constant_override("separation",12)
	centro.add_child(lista)
	var t := Label.new()
	t.add_theme_font_override("font", preload("res://Assets/Fonts/Fredoka/Fredoka-Bold.ttf"))
	t.text = "GUARDIÁN DEL PLANETA · MUNDO 4\nSelector de pruebas"
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_font_size_override("font_size",32)
	lista.add_child(t)
	for i in range(3):
		var b := Button.new()
		b.add_theme_font_override("font", preload("res://Assets/Fonts/Fredoka/Fredoka-SemiBold.ttf"))
		b.text = "%d · %s" % [i+1,TITULOS[i]]
		b.custom_minimum_size = Vector2(0,52)
		b.pressed.connect(_entrar.bind(i,true))
		lista.add_child(b)
		var reinicio := Button.new()
		reinicio.add_theme_font_override("font", preload("res://Assets/Fonts/Fredoka/Fredoka-SemiBold.ttf"))
		reinicio.text = "Iniciar desde cero"
		reinicio.pressed.connect(_entrar.bind(i,false))
		lista.add_child(reinicio)
	var salir := Button.new()
	salir.add_theme_font_override("font", preload("res://Assets/Fonts/Fredoka/Fredoka-SemiBold.ttf"))
	salir.text = "Menú principal"
	salir.pressed.connect(func():get_tree().change_scene_to_file("res://Scenes/menu_principal.tscn"))
	lista.add_child(salir)
func _entrar(i: int, continuar: bool) -> void:
	var id: String = "4-%d" % (i+1)
	if not continuar:
		Progreso.borrar_checkpoint(id)
		Progreso.guardar()
	Progreso.reanudar_desde_baliza = continuar and not Progreso.checkpoint_de(id).is_empty()
	get_tree().change_scene_to_file(RUTAS[i])
