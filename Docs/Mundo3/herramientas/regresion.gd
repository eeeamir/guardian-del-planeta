extends Node
## Regresión rápida: compila scripts y abre cada escena principal unos segundos.
func _ready() -> void:
	var malos := 0
	for d in ["res://Scripts/", "res://Scripts/Nivel/", "res://Scripts/Sistemas/", "res://Scripts/Interfaz/", "res://Scripts/Mundo3/", "res://Scripts/Mundo3/Desarrollo/"]:
		for f in DirAccess.get_files_at(d):
			if f.ends_with(".gd"):
				var s: GDScript = load(d + f)
				if s == null or not s.can_instantiate():
					print("NO COMPILA ", d + f)
					malos += 1
	print("scripts con error: ", malos)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Progreso.RUTA_GUARDADO))
	Progreso.nueva_partida()
	var escenas := ["res://Scenes/menu_principal.tscn", "res://Scenes/seleccion_mundos.tscn", "res://Scenes/niveles_mundo_1.tscn",
		"res://Scenes/Mundo1/nivel_1_comunidad.tscn", "res://Scenes/Mundo1/nivel_2_aire.tscn", "res://Scenes/Mundo1/nivel_3_rey_basuron.tscn",
		"res://Scenes/Mundo3/niveles_mundo_3.tscn", "res://Scenes/Mundo3/Desarrollo/prueba_mundo3.tscn"]
	for e in escenas:
		print("== abre ", e)
		await abrir(e)
		await get_tree().create_timer(2.5).timeout
		get_tree().paused = false
		print("   actual: ", get_tree().current_scene.name if get_tree().current_scene else "null")
	# Mapa del Mundo 3 con 1-3 completado: 3-1 abierto, 3-2 cerrado.
	Progreso.registrar_resultado("1-3", [true, true, true], 100, {})
	await abrir("res://Scenes/Mundo3/niveles_mundo_3.tscn")
	await get_tree().create_timer(1.5).timeout
	var m: Node = get_tree().current_scene
	print("3-1 boton deshabilitado: ", m.get_node("ContenedorNiveles/Nivel1/Margen/VBoxContainer/Seleccionar").disabled)
	print("3-2 boton deshabilitado: ", m.get_node("ContenedorNiveles/Nivel2/Margen/VBoxContainer/Seleccionar").disabled, " texto ", m.get_node("ContenedorNiveles/Nivel2/Margen/VBoxContainer/Estado").text.replace("\n", " "))
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/mapa_m3.png")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Progreso.RUTA_GUARDADO))
	get_tree().quit()


var _actual: Node

func abrir(ruta: String) -> void:
	if _actual != null and is_instance_valid(_actual):
		_actual.queue_free()
		await get_tree().process_frame
	_actual = (load(ruta) as PackedScene).instantiate()
	get_tree().root.add_child(_actual)
	get_tree().current_scene = _actual
	await get_tree().process_frame
