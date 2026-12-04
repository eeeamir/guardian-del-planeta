extends SceneTree
## Integration regression. Only writes a temporary audiovisual test config.
var results: Array = []
var failures := 0

func _initialize() -> void:call_deferred("run")

func check(condition: bool, label: String) -> void:
	results.append({"test":label,"passed":condition})
	if not condition:
		failures += 1
		push_error(label)

func run() -> void:
	var manager = root.get_node("Cinematicas")
	var progress = root.get_node("Progreso")
	var before := JSON.stringify(progress.get("datos"))
	var save_before := FileAccess.get_file_as_bytes("user://progreso_guardian.json")
	manager.history_path = "user://audiovisual_test_tmp.cfg"
	manager.viewed = ConfigFile.new()
	manager.tutorials_enabled = false
	await process_frame
	check(manager.catalog.size() == 37,"Catálogo de 37 IDs")
	check(not manager.play("NO_EXISTE"),"ID ausente no bloquea el juego")
	check(not paused,"Entrada ausente conserva pausa")
	if manager.available("C01"):
		check(manager.play("C01",true),"Abre introducción PNG/WAV")
		check(paused,"La campaña se pausa durante la reproducción")
		var p = manager.player
		check(p.texture.texture != null,"Primera viñeta importada")
		check(p.voice.stream != null,"Voz importada")
		p.call("_pause")
		check(not p.playing,"Pausa del reproductor")
		p.call("_next")
		check(p.index == 1 and p.playing and not p.voice.stream_paused,"Avanzar desde pausa reanuda imagen y voz")
		p.call("_previous")
		check(p.index == 0,"Viñeta anterior")
		p.call("_restart")
		check(p.index == 0 and p.playing,"Reiniciar")
		p.call("_finish")
		check(not paused,"Omitir devuelve el estado de pausa previo")
		await process_frame
		check(manager.was_viewed("C01"),"Registra vista u omitida")
		check(not manager.play("C01",true),"Evita repetición automática")
		paused = true
		check(manager.play("C01",false),"Permite volver a reproducir")
		manager.player.call("_finish")
		check(paused,"Ayuda conserva una pausa preexistente")
		paused = false
		await process_frame
		manager.viewed.set_value("viewed","C01",false)
		var menu: Control=load("res://Scenes/menu_principal.tscn").instantiate()
		root.add_child(menu)
		current_scene=menu
		menu.call("_jugar")
		check(manager.is_playing(),"Jugar abre C01 antes del mapa")
		manager.player.call("_finish")
		for i in range(4):await process_frame
		check(current_scene!=null and current_scene.scene_file_path=="res://Scenes/seleccion_mundos.tscn","Omitir C01 continúa al mapa una sola vez")
		if manager.available("TG10"):
			manager.tutorials_enabled=true
			manager.viewed.set_value("viewed","TG10",false)
			var hud: CanvasLayer=load("res://Scenes/Interfaz/hud_nivel.tscn").instantiate()
			root.add_child(hud)
			hud.call("alternar_pausa")
			check(manager.is_playing(),"La primera pausa introduce TG10")
			if manager.is_playing():manager.player.call("_finish")
			check(paused and bool(hud.get("en_pausa")),"Cerrar TG10 conserva el menú de pausa")
			hud.call("alternar_pausa")
			check(not paused,"Continuar devuelve el control al juego")
			hud.queue_free()
			await process_frame
		else:check(false,"TG10 importado para probar la ayuda y pausa")
	else:
		check(false,"C01 debe tener los recursos importados para probar la reproducción")
	check(JSON.stringify(progress.get("datos")) == before,"XP, desbloqueos y balizas en memoria intactos")
	check(FileAccess.get_file_as_bytes("user://progreso_guardian.json") == save_before,"Archivo de progreso intacto")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(manager.history_path))
	FileAccess.open("res://Cinematicas/Evidencias/pruebas_reproductor.json",FileAccess.WRITE).store_string(JSON.stringify({"failures":failures,"results":results},"\t"))
	print("PRUEBAS AUDIOVISUALES ",results.size()," FALLAS ",failures)
	quit(1 if failures else 0)
