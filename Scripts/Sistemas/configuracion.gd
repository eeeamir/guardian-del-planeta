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
signal accesibilidad_cambiada
var subtitulos: bool = true
var texto_grande: int = 0
var calidad: int = 2
var pistas: bool = true
var indicadores: bool = true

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
	subtitulos = bool(cfg.get_value("accesibilidad","subtitulos",true))
	texto_grande = clampi(int(cfg.get_value("accesibilidad","texto",0)),0,2)
	calidad = clampi(int(cfg.get_value("video","calidad",2)),0,2)
	pistas = bool(cfg.get_value("accesibilidad","pistas",true))
	indicadores = bool(cfg.get_value("accesibilidad","indicadores",true))


func guardar() -> void:
	var cfg: ConfigFile = ConfigFile.new()
	cfg.load(ARCHIVO)
	cfg.set_value("sonido", "general", volumenes["general"])
	cfg.set_value("sonido", "musica", volumenes["musica"])
	cfg.set_value("sonido", "efectos", volumenes["efectos"])
	cfg.set_value("video", "resolucion", resolucion)
	cfg.set_value("video", "pantalla_completa", pantalla_completa)
	cfg.set_value("accesibilidad","subtitulos",subtitulos)
	cfg.set_value("accesibilidad","texto",texto_grande)
	cfg.set_value("accesibilidad","pistas",pistas)
	cfg.set_value("accesibilidad","indicadores",indicadores)
	cfg.set_value("video","calidad",calidad)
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

func aplicar_texto(raiz: Node) -> void:
	var escala: float = [1.0,1.2,1.4][texto_grande]
	if raiz is Control:
		var tema := Theme.new()
		tema.default_font = preload("res://Assets/Fonts/Fredoka/Fredoka-Regular.ttf")
		tema.default_font_size = int(25*escala)
		var estilo := StyleBoxFlat.new()
		estilo.bg_color = Color("12566b")
		estilo.border_color = Color("70cdd6")
		estilo.set_border_width_all(2)
		estilo.set_corner_radius_all(12)
		estilo.content_margin_left = 18
		estilo.content_margin_right = 18
		tema.set_stylebox("normal","Button",estilo)
		var foco: StyleBoxFlat = estilo.duplicate()
		foco.border_color = Color("eac66d")
		foco.set_border_width_all(4)
		tema.set_stylebox("focus","Button",foco)
		tema.set_stylebox("hover","Button",foco)
		var pulsado: StyleBoxFlat = estilo.duplicate()
		pulsado.bg_color = Color("244c35")
		tema.set_stylebox("pressed","Button",pulsado)
		tema.set_color("font_color","Button",Color("f1e8c9"))
		tema.set_color("font_disabled_color","Button",Color("79939b"))
		raiz.theme = tema
	_escalar_textos(raiz,escala)
func _escalar_textos(nodo: Node, escala: float) -> void:
	if nodo is Control and nodo.has_theme_font_size_override("font_size"):
		if not nodo.has_meta("font_base_guardian"): nodo.set_meta("font_base_guardian",nodo.get_theme_font_size("font_size"))
		nodo.add_theme_font_size_override("font_size",int(float(nodo.get_meta("font_base_guardian"))*escala))
	for hijo in nodo.get_children(): _escalar_textos(hijo,escala)
func aplicar_calidad(raiz: Node) -> void:
	# Alto conserva la apariencia y las optimizaciones del escenario.
	for luz in raiz.find_children("*","DirectionalLight3D",true,false):
		if not luz.has_meta("distancia_base_guardian"): luz.set_meta("distancia_base_guardian",luz.directional_shadow_max_distance)
		luz.directional_shadow_max_distance = float(luz.get_meta("distancia_base_guardian"))*[0.6,0.8,1.0][calidad]
	var atlas: int = int(raiz.get("tamano_sombras")) if "tamano_sombras" in raiz else int(ProjectSettings.get_setting("rendering/lights_and_shadows/directional_shadow/size",4096))
	RenderingServer.directional_shadow_atlas_set_size(mini(atlas,[512,1024,atlas][calidad]),true)
func cambiar_accesibilidad() -> void:
	guardar()
	var escena: Node = get_tree().current_scene
	if escena != null:
		if escena is Control: aplicar_texto(escena)
		else:
			for control in escena.find_children("Raiz","Control",true,false): aplicar_texto(control)
		aplicar_calidad(escena)
	accesibilidad_cambiada.emit()
