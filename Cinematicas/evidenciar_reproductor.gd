extends SceneTree
## Read-only visual evidence of the real Windows PNG/WAV player.
func _initialize() -> void:call_deferred("run")
func run() -> void:
	var player = load("res://Cinematicas/reproductor_comic.tscn").instantiate()
	player.sequence_id="C01"
	root.add_child(player)
	current_scene=player
	await create_timer(1.0).timeout
	player.call("_pause")
	RenderingServer.force_draw(false,0.0)
	var picture := root.get_texture().get_image()
	var error := picture.save_png("res://Cinematicas/Evidencias/reproductor_windows.png")
	print("EVIDENCIA REPRODUCTOR ",picture.get_size()," error=",error)
	quit(0 if error==OK else 1)
