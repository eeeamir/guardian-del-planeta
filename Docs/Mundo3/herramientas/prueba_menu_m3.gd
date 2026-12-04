extends Node
var _actual: Node
func abrir(ruta: String) -> void:
	if _actual != null and is_instance_valid(_actual):
		_actual.queue_free()
		await get_tree().process_frame
	_actual = (load(ruta) as PackedScene).instantiate()
	get_tree().root.add_child(_actual)
	get_tree().current_scene = _actual
	await get_tree().process_frame

func _ready() -> void:
	await get_tree().process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Progreso.RUTA_GUARDADO))
	Progreso.nueva_partida()
	await abrir("res://Scenes/seleccion_mundos.tscn")
	var b: Button = _actual.get_node("ContenedorMundos/Mundo3/Margen/VBoxContainer/Jugar")
	b.pressed.emit()
	await get_tree().create_timer(1.0).timeout
	print("TRAS JUGAR MUNDO 3: ", get_tree().current_scene.name)
	_actual = get_tree().current_scene
	_actual.get_node("Volver").pressed.emit()
	await get_tree().create_timer(1.0).timeout
	print("VOLVER: ", get_tree().current_scene.name)
	_actual = get_tree().current_scene
	_actual.get_node("ContenedorMundos/Mundo2/Margen/VBoxContainer/Jugar").pressed.emit()
	await get_tree().create_timer(0.5).timeout
	print("AVISO M2: ", _actual.get_node("AvisoProximamente").dialog_text.replace("\n", " "))
	await abrir("res://Scenes/Mundo3/nivel_3_3_senor_smog.tscn")
	await get_tree().create_timer(1.0).timeout
	get_tree().paused = false
	print("antes de terminar")
	_actual.terminar_nivel(10)
	await get_tree().create_timer(4.0).timeout
	print("BOTON VICTORIA 3-3: ", _actual.hud.get_node("%Siguiente").text)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Progreso.RUTA_GUARDADO))
	get_tree().quit()
