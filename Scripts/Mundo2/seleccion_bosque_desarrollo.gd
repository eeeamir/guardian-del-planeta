extends Control
const RUTAS = ["res://Scenes/Mundo2/nivel_1_raices.tscn", "res://Scenes/Mundo2/nivel_2_incendios.tscn", "res://Scenes/Mundo2/nivel_3_tronchador.tscn"]
const NOMBRES = ["Raíces en peligro", "Incendios en la arboleda", "Tronchador"]

func _ready() -> void:
	var fondo := ColorRect.new()
	fondo.color = Color(0.07, 0.18, 0.12)
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(fondo)
	var centro := CenterContainer.new()
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(centro)
	var columna := VBoxContainer.new()
	columna.custom_minimum_size = Vector2(620, 0)
	columna.add_theme_constant_override("separation", 16)
	centro.add_child(columna)
	var titulo := Label.new()
	titulo.text = "GUARDIÁN DEL PLANETA\nMundo 2 · El bosque en peligro"
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.add_theme_font_size_override("font_size", 34)
	columna.add_child(titulo)
	var nota := Label.new()
	nota.text = "Acceso de revisión: utiliza una copia de prueba aislada."
	nota.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	columna.add_child(nota)
	for i in range(3):
		var b := Button.new()
		var id: String = "2-%d" % (i+1)
		b.text = "%d · %s%s" % [i+1, NOMBRES[i], " · Continuar baliza" if not Progreso.checkpoint_de(id).is_empty() else ""]
		b.custom_minimum_size = Vector2(0, 54)
		b.pressed.connect(_entrar.bind(i, true))
		columna.add_child(b)
		var nuevo := Button.new()
		nuevo.text = "Iniciar nivel %d desde el comienzo" % (i+1)
		nuevo.pressed.connect(_entrar.bind(i, false))
		columna.add_child(nuevo)
	var volver := Button.new()
	volver.text = "Volver al menú principal"
	volver.pressed.connect(func(): get_tree().change_scene_to_file("res://Scenes/menu_principal.tscn"))
	columna.add_child(volver)

func _entrar(i: int, continuar: bool) -> void:
	var id: String = "2-%d" % (i+1)
	if not continuar:
		Progreso.borrar_checkpoint(id)
		Progreso.guardar()
	Progreso.reanudar_desde_baliza = continuar and not Progreso.checkpoint_de(id).is_empty()
	get_tree().change_scene_to_file(RUTAS[i])
