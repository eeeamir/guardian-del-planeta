extends Node
## Singleton "Configuracion": aplica al arrancar el juego las opciones guardadas
## (volúmenes, resolución y pantalla completa) y ofrece F11 / Alt+Enter para
## alternar la pantalla completa desde cualquier escena.

const ARCHIVO: String = "user://opciones_guardian.cfg"
const RESOLUCIONES: Array[Vector2i] = [
	Vector2i(1280, 720), Vector2i(1366, 768), Vector2i(1600, 900),
	Vector2i(1920, 1080), Vector2i(2560, 1440)
]

signal pantalla_cambiada(completa: bool)

var pantalla_completa: bool = false
var resolucion: int = 0
var volumenes: Dictionary = {"general": 80.0, "musica": 60.0, "efectos": 90.0}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	cargar()
	aplicar_audio()
	# En navegador la pantalla completa solo se puede pedir tras un clic o tecla,
	# así que al arrancar en web se deja la ventana del navegador como está.
	if not OS.has_feature("web"):
		aplicar_pantalla.call_deferred()


func cargar() -> void:
	var cfg: ConfigFile = ConfigFile.new()
	if cfg.load(ARCHIVO) != OK:
		return
	volumenes["general"] = clampf(float(cfg.get_value("sonido", "general", 80.0)), 0.0, 100.0)
	volumenes["musica"] = clampf(float(cfg.get_value("sonido", "musica", 60.0)), 0.0, 100.0)
	volumenes["efectos"] = clampf(float(cfg.get_value("sonido", "efectos", 90.0)), 0.0, 100.0)
	resolucion = clampi(int(cfg.get_value("video", "resolucion", 0)), 0, RESOLUCIONES.size() - 1)
	pantalla_completa = bool(cfg.get_value("video", "pantalla_completa", false))


func guardar() -> void:
	var cfg: ConfigFile = ConfigFile.new()
	cfg.load(ARCHIVO)
	cfg.set_value("sonido", "general", volumenes["general"])
	cfg.set_value("sonido", "musica", volumenes["musica"])
	cfg.set_value("sonido", "efectos", volumenes["efectos"])
	cfg.set_value("video", "resolucion", resolucion)
	cfg.set_value("video", "pantalla_completa", pantalla_completa)
	var resultado: int = cfg.save(ARCHIVO)
	if resultado != OK:
		push_warning("No se pudieron guardar las opciones (error %d)." % resultado)


func aplicar_audio() -> void:
	var buses: Dictionary = {"general": "Master", "musica": "Musica", "efectos": "Efectos"}
	for clave in buses:
		var indice: int = AudioServer.get_bus_index(buses[clave])
		if indice < 0:
			continue
		var valor: float = float(volumenes[clave])
		AudioServer.set_bus_mute(indice, valor <= 0.0)
		AudioServer.set_bus_volume_db(indice, linear_to_db(maxf(valor / 100.0, 0.001)))


func cambiar_volumen(clave: String, valor: float) -> void:
	volumenes[clave] = clampf(valor, 0.0, 100.0)
	aplicar_audio()


func cambiar_pantalla_completa(activa: bool) -> void:
	pantalla_completa = activa
	aplicar_pantalla()
	guardar()


func cambiar_resolucion(indice: int) -> void:
	resolucion = clampi(indice, 0, RESOLUCIONES.size() - 1)
	aplicar_pantalla()
	guardar()


func aplicar_pantalla() -> void:
	var ventana: Window = get_window()
	if pantalla_completa:
		ventana.mode = Window.MODE_FULLSCREEN
	else:
		if ventana.mode != Window.MODE_WINDOWED:
			ventana.mode = Window.MODE_WINDOWED
			# El sistema termina de salir de pantalla completa en el siguiente cuadro.
			await get_tree().process_frame
		if OS.has_feature("web"):
			pantalla_cambiada.emit(false)
			return
		ventana.size = RESOLUCIONES[resolucion]
		var pantalla: int = ventana.current_screen
		var origen: Vector2i = DisplayServer.screen_get_position(pantalla)
		var tamano: Vector2i = DisplayServer.screen_get_size(pantalla)
		ventana.position = origen + Vector2i(
			maxi(0, int((tamano.x - ventana.size.x) / 2.0)),
			maxi(0, int((tamano.y - ventana.size.y) / 2.0)))
	pantalla_cambiada.emit(pantalla_completa)


func esta_en_pantalla_completa() -> bool:
	var modo: Window.Mode = get_window().mode
	return modo == Window.MODE_FULLSCREEN or modo == Window.MODE_EXCLUSIVE_FULLSCREEN


func _unhandled_input(event: InputEvent) -> void:
	var tecla: InputEventKey = event as InputEventKey
	if tecla == null or not tecla.pressed or tecla.echo:
		return
	if tecla.keycode == KEY_F11 or (tecla.keycode == KEY_ENTER and tecla.alt_pressed):
		cambiar_pantalla_completa(not esta_en_pantalla_completa())
		get_viewport().set_input_as_handled()
