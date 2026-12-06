extends Node
## Carga de escenas y compilación. No certifica una partida completa de M1–M3.
var fallos: int = 0
var scripts: int = 0

func _ready() -> void:
	if not String(ProjectSettings.get_setting("application/config/custom_user_dir", "")).begins_with("GuardianCodexQA/"):
		get_tree().quit(2)
		return
	call_deferred("ejecutar")

func compilar(carpeta: String) -> void:
	for nombre in DirAccess.get_files_at(carpeta):
		if nombre.ends_with(".gd"):
			var script: GDScript = load(carpeta.path_join(nombre))
			scripts += 1
			if script == null or not script.can_instantiate():
				fallos += 1
				print("FAIL script ", carpeta.path_join(nombre))
	for subcarpeta in DirAccess.get_directories_at(carpeta):
		compilar(carpeta.path_join(subcarpeta))

func ejecutar() -> void:
	Progreso.nueva_partida()
	compilar("res://Scripts")
	var rutas: Array[String] = ["res://Scenes/menu_principal.tscn", "res://Scenes/opciones.tscn", "res://Scenes/seleccion_mundos.tscn", "res://Scenes/niveles_mundo_1.tscn", "res://Scenes/Mundo1/nivel_1_comunidad.tscn", "res://Scenes/Mundo1/nivel_2_aire.tscn", "res://Scenes/Mundo1/nivel_3_rey_basuron.tscn", "res://Scenes/Mundo2/nivel_1_raices.tscn", "res://Scenes/Mundo2/nivel_2_incendios.tscn", "res://Scenes/Mundo2/nivel_3_tronchador.tscn", "res://Scenes/Mundo3/nivel_3_1_ciudad_humo.tscn", "res://Scenes/Mundo3/nivel_3_2_filtros.tscn", "res://Scenes/Mundo3/nivel_3_3_senor_smog.tscn", "res://Scenes/Mundo4/seleccion_desarrollo.tscn", "res://Scenes/Mundo5/seleccion_desarrollo.tscn"]
	for ruta in rutas:
		var recurso := load(ruta) as PackedScene
		if recurso == null:
			fallos += 1
			print("FAIL carga ", ruta)
			continue
		var escena: Node = recurso.instantiate()
		get_tree().root.add_child(escena)
		get_tree().current_scene = escena
		await get_tree().create_timer(0.4).timeout
		print("PASS carga ", ruta)
		get_tree().paused = false
		get_tree().current_scene = self
		escena.queue_free()
		await get_tree().process_frame
	print("RESULTADO REGRESION: scripts=%d escenas=%d fallos=%d" % [scripts, rutas.size(), fallos])
	get_tree().quit(0 if fallos == 0 else 1)
