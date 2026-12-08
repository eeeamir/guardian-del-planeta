extends CanvasLayer
## Navegación, carga bajo demanda y pantallas modales sin destruir la partida.
const PANTALLA = preload("res://Scripts/Interfaz/pantalla_guardian.gd")
const MAPA: String = "res://Scenes/seleccion_mundos.tscn"
const MENU: String = "res://Scenes/menu_principal.tscn"
const C01_VIDEO: String = "res://Cinematicas/C01.ogv"
var catalogo: Dictionary
var pantalla
var pausa_anterior: bool = false
var foco_anterior: WeakRef
var ocupada: bool = false
var destino: String = ""
var cargando: bool = false
var contenido_actual: String = ""
var al_terminar: Callable
var desde_manual: bool = false
var nivel_actual: String = ""
var opciones_retorno: String = MENU
var audio_suspendido: Array[WeakRef] = []
var reproductor: VideoStreamPlayer
var subtitulo_video: Label
var subtitulos_video: Array = []
func _ready() -> void:
	layer = 110
	process_mode = Node.PROCESS_MODE_ALWAYS
	catalogo = JSON.parse_string(FileAccess.get_file_as_string("res://Cinematicas/contenido_guardian.json"))
	set_process(false)
func id_de_ruta(ruta: String) -> String:
	for id in catalogo.niveles:
		if catalogo.niveles[id].ruta == ruta: return id
	return ""
func abrir(titulo: String, imagen: String = "") -> Control:
	if not is_instance_valid(pantalla):
		pausa_anterior = get_tree().paused
		var foco: Control = get_viewport().gui_get_focus_owner()
		foco_anterior = weakref(foco) if foco != null else null
	else:
		remove_child(pantalla)
		pantalla.queue_free()
	get_tree().paused = true
	pantalla = PANTALLA.new()
	add_child(pantalla)
	pantalla.construir(titulo,imagen)
	pantalla.cerrar = cerrar
	return pantalla
func cerrar() -> void:
	if cargando: return
	_restaurar_musica()
	if is_instance_valid(pantalla):
		remove_child(pantalla)
		pantalla.queue_free()
	pantalla = null
	get_tree().paused = pausa_anterior
	if foco_anterior != null:
		var f: Control = foco_anterior.get_ref()
		if is_instance_valid(f) and f.is_inside_tree(): f.grab_focus()
func ir(ruta: String, narrar: bool = true) -> void:
	if ocupada: return
	var id: String = id_de_ruta(ruta)
	if not id.is_empty() and not Progreso.nivel_desbloqueado(id):
		var p = abrir("Nivel bloqueado")
		p.texto("Completa primero el nivel anterior.")
		p.boton("Volver",cerrar)
		return
	if String(ProjectSettings.get_setting("application/config/custom_user_dir","")).begins_with("GuardianCodexQA/") and OS.get_environment("QA_UI") != "1": narrar = false
	if narrar and id.ends_with("-1") and not id.begins_with("1-"):
		var cap: String = "C%02d" % int(id.get_slice("-",0))
		if not Progreso.datos.get("contenidos",{}).has(cap):
			mostrar_contenido(cap,func(): ir(ruta,false))
			return
	ocupada = true
	destino = ruta
	var info: Dictionary = catalogo.niveles.get(id,{})
	var p = abrir("Preparando tu aventura",info.get("imagen","L01"))
	p.cerrar = Callable()
	p.texto("Mundo: " + String(info.get("mundo","Guardián del Planeta")))
	p.texto(String(info.get("titulo","Cambiando de pantalla")))
	p.texto("EcoDato · " + String(info.get("ecodato","Cada acción ayuda a cuidar el planeta.")))
	p.progreso = ProgressBar.new()
	p.columna.add_child(p.progreso)
	p.estado = p.texto("Cargando recursos…")
	if not ResourceLoader.exists(ruta):
		_error_carga(ERR_FILE_NOT_FOUND)
		return
	var error: Error = ResourceLoader.load_threaded_request(ruta,"PackedScene")
	if error != OK:
		_error_carga(error)
		return
	cargando = true
	set_process(true)
func _process(_delta: float) -> void:
	if is_instance_valid(reproductor) and is_instance_valid(subtitulo_video):
		subtitulo_video.visible = Configuracion.subtitulos
		subtitulo_video.text = ""
		for cue in subtitulos_video:
			if reproductor.stream_position >= float(cue.get("inicio",0)) and reproductor.stream_position < float(cue.get("fin",0)): subtitulo_video.text = String(cue.get("texto",""))
	if not cargando: return
	var avance: Array = []
	var estado: int = ResourceLoader.load_threaded_get_status(destino,avance)
	if not avance.is_empty(): pantalla.progreso.value = float(avance[0])*100.0
	if estado == ResourceLoader.THREAD_LOAD_FAILED or estado == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
		_error_carga(ERR_CANT_OPEN)
	elif estado == ResourceLoader.THREAD_LOAD_LOADED:
		var escena := ResourceLoader.load_threaded_get(destino) as PackedScene
		cargando = false
		set_process(false)
		if escena == null:
			_error_carga(ERR_INVALID_DATA)
			return
		pantalla.estado.text = "Preparando el escenario…"
		await get_tree().process_frame
		pausa_anterior = false
		cerrar()
		var error: Error = get_tree().change_scene_to_packed(escena)
		ocupada = false
		if error != OK: _error_carga(error)
func _error_carga(error: int) -> void:
	cargando = false
	ocupada = false
	set_process(false)
	var p = abrir("No pudimos cargar esta zona")
	p.texto("Puedes regresar al mapa e intentarlo de nuevo. Código: %d" % error)
	p.cerrar = func(): ir(MENU,false)
	p.boton("Menú principal",func(): ir(MENU,false))
	p.boton("Mapa",func(): ir(MAPA,false))
func disponible(id: String) -> bool:
	if id.begins_with("TG") or id == "C01": return true
	if id == "C06": return bool(Progreso.info_nivel("5-3").get("completado",false))
	return Progreso.nivel_desbloqueado(String(catalogo.contenidos[id].nivel))
func registrar(id: String, estado: String) -> void:
	var vistos: Dictionary = Progreso.datos.get("contenidos",{})
	vistos[id] = estado
	Progreso.datos["contenidos"] = vistos
	Progreso.guardar()
func mostrar_contenido(id: String, fin: Callable = Callable(), manual: bool = false) -> void:
	if not catalogo.contenidos.has(id) or not disponible(id): return
	contenido_actual = id
	al_terminar = fin
	desde_manual = manual
	var d: Dictionary = catalogo.contenidos[id]
	var p = abrir(id+" · "+String(d.categoria),String(d.imagen))
	p.set_meta("contenido_id",id)
	p.texto(String(d.titulo))
	if d.has("icono"):
		var icono := TextureRect.new()
		icono.texture = load(d.icono)
		icono.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icono.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icono.custom_minimum_size = Vector2(96,96)
		p.columna.add_child(icono)
	if id.begins_with("T"):
		for imagen in d.get("imagenes",[d.imagen]): p.foto(String(imagen))
	p.texto(String(d.texto))
	var controles: Array[String] = []
	for accion in String(d.acciones).split(",",false):
		if InputMap.has_action(accion):
			var teclas: Array[String] = []
			for e in InputMap.action_get_events(accion):
				var nombre: String = e.as_text()
				if e is InputEventKey: nombre = OS.get_keycode_string(e.physical_keycode if e.physical_keycode != 0 else e.keycode)
				elif e is InputEventMouseButton: nombre = "Clic izquierdo" if e.button_index == MOUSE_BUTTON_LEFT else e.as_text()
				teclas.append(nombre.replace("Space","Espacio").replace("Shift","Mayús"))
			controles.append(accion.replace("_"," ")+": "+" / ".join(teclas))
	if not controles.is_empty(): p.texto("Controles · "+"  ·  ".join(controles))
	if id == "C01" and ResourceLoader.exists(C01_VIDEO):
		_suspender_musica()
		var video := VideoStreamPlayer.new()
		reproductor = video
		video.stream = load(C01_VIDEO)
		video.bus = "Musica"
		video.expand = true
		video.custom_minimum_size = Vector2(0,360)
		p.columna.add_child(video)
		subtitulo_video = p.texto("")
		var ruta_subtitulos: String = "res://Cinematicas/C01_subtitulos.json"
		if FileAccess.file_exists(ruta_subtitulos): subtitulos_video = JSON.parse_string(FileAccess.get_file_as_string(ruta_subtitulos))
		video.finished.connect(func(): _terminar_contenido("visto"))
		video.play()
		set_process(true)
	if id == "C06":
		p.texto(resumen())
		var foto_final := TextureRect.new()
		foto_final.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		foto_final.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		foto_final.custom_minimum_size = Vector2(0,280)
		p.columna.add_child(foto_final)
		foto_final.texture = load("res://Assets/UI/Integracion/FIN01.webp")
		var mundos := HFlowContainer.new()
		p.columna.add_child(mundos)
		for i in range(1,6):
			var b := Button.new()
			b.text = "Mundo %d" % i
			b.custom_minimum_size.y = 48
			mundos.add_child(b)
			b.pressed.connect(func(): foto_final.texture = load("res://Assets/UI/Integracion/FIN%02d.webp" % i))
		p.boton("Créditos",creditos)
		p.boton("Continuar explorando",func(): _terminar_contenido("visto"); ir(MAPA,false))
		p.boton("Mapa de mundos",func(): _terminar_contenido("visto"); ir(MAPA,false))
	else:
		if manual and id.begins_with("T"):
			var ids: Array = catalogo.contenidos.keys().filter(func(k): return k.begins_with(id.left(2)) and disponible(k))
			var indice: int = ids.find(id)
			if indice > 0: p.boton("Anterior",func(): registrar(id,"visto"); mostrar_contenido(ids[indice-1],Callable(),true))
			if indice < ids.size()-1: p.boton("Siguiente",func(): registrar(id,"visto"); mostrar_contenido(ids[indice+1],Callable(),true))
		p.boton("Continuar" if id.begins_with("C") else "Entendido",func(): _terminar_contenido("visto"))
		p.boton("Omitir",func(): _terminar_contenido("omitido"))
	p.cerrar = func(): _terminar_contenido("omitido")
func _terminar_contenido(estado: String) -> void:
	registrar(contenido_actual,estado)
	var fin: Callable = al_terminar
	var manual: bool = desde_manual
	cerrar()
	if fin.is_valid(): fin.call()
	elif manual: manual_guardian()
func manual_guardian(categoria: String = "General") -> void:
	var p = abrir("Manual del Guardián")
	for cat in ["General","Mundos","Historia"]: p.boton(cat,manual_guardian.bind(cat))
	for id in catalogo.contenidos:
		var d: Dictionary = catalogo.contenidos[id]
		if d.categoria != categoria: continue
		var fila := HBoxContainer.new()
		p.columna.add_child(fila)
		var libre: bool = disponible(id)
		var mini := TextureRect.new()
		var ruta: String = "res://Assets/UI/Integracion/mini/"+String(d.imagen)+".webp"
		if libre and ResourceLoader.exists(ruta): mini.texture = load(ruta)
		mini.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		mini.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		mini.custom_minimum_size = Vector2(128,72)
		fila.add_child(mini)
		var b := Button.new()
		b.text = id+" · "+String(d.titulo) if libre else id+" · Pendiente de descubrir"
		b.custom_minimum_size.y = 64
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.disabled = not libre
		b.pressed.connect(mostrar_contenido.bind(id,Callable(),true))
		fila.add_child(b)
	p.boton("Volver",cerrar)
func creditos() -> void:
	var desde_final: bool = is_instance_valid(pantalla) and pantalla.get_meta("contenido_id","") == "C06"
	var p = abrir("Créditos","FIN01")
	p.texto("GUARDIÁN DEL PLANETA 3D")
	p.texto("Diseñador del juego · Daniel Dominguez\nProgramador · Ismael Ramos\nArtista · Edgar Lorenzo\nSonidista · Abdiel Badillo\nProductora · Madeleine Velásquez")
	p.texto("Universidad Tecnológica de Panamá\nFacultad de Ingeniería de Sistemas Computacionales\nAsignatura: Animación y Producción Digital\nProfesor: Samuel Jiménez\nSegundo semestre de 2026")
	p.texto("Tipografía Fredoka · SIL Open Font License 1.1. Licencia disponible en Assets/Fonts/Fredoka/OFL.txt.")
	p.boton("Volver",func():
		if desde_final: mostrar_contenido("C06")
		else: cerrar())
func resumen() -> String:
	var niveles: int = 0
	var mundos: int = 0
	var jefes: int = 0
	var medallas: int = 0
	var lineas: Array[String] = []
	for mundo in range(1,6):
		var completos: int = 0
		for n in range(1,4):
			var id: String = "%d-%d" % [mundo,n]
			var info: Dictionary = Progreso.info_nivel(id)
			if bool(info.get("completado",false)):
				niveles += 1
				completos += 1
				if n == 3: jefes += 1
				for m in info.get("medallas",[]):
					if m: medallas += 1
				lineas.append(id+" · Restauración: %d %%" % int(info.get("restauracion",0)))
		if completos == 3: mundos += 1
	return "Mundos: %d/5 · Niveles: %d/15 · Jefes: %d/5\nEcoMedallas: %d/45 · EcoDatos: %d\n%s" % [mundos,niveles,jefes,medallas,Progreso.datos.get("ecodatos",[]).size(),"\n".join(lineas)]
func continuar() -> void:
	var cp: Dictionary = Progreso.datos.get("checkpoint",{})
	var id: String = String(cp.get("nivel",""))
	if catalogo.niveles.has(id) and Progreso.nivel_desbloqueado(id) and cp.get("estado") is Dictionary:
		Progreso.reanudar_desde_baliza = true
	else:
		Progreso.reanudar_desde_baliza = false
		id = "1-1"
		for candidato in catalogo.niveles:
			if Progreso.nivel_desbloqueado(candidato) and not bool(Progreso.info_nivel(candidato).get("completado",false)):
				id = candidato
				break
	ir(catalogo.niveles[id].ruta)
func nueva_partida() -> void:
	if Progreso.existe_partida():
		var p = abrir("¿Comenzar una nueva aventura?")
		p.texto("Se reiniciarán niveles, EcoDatos, EcoMedallas y baliza. Tus opciones de accesibilidad y sonido se conservan.")
		p.boton("Cancelar",cerrar)
		p.boton("Reiniciar aventura",_iniciar)
	else: _iniciar()
func _iniciar() -> void:
	Progreso.nueva_partida()
	mostrar_contenido("C01",func(): ir(catalogo.niveles["1-1"].ruta,false))

func opciones_accesibles() -> void:
	var p = abrir("Accesibilidad y calidad")
	p.texto("Elige el tamaño de lectura y la calidad. Las mecánicas y los objetivos se conservan.")
	var tamano := OptionButton.new()
	for nombre in ["Texto normal","Texto grande","Texto muy grande"]: tamano.add_item(nombre)
	tamano.select(Configuracion.texto_grande)
	p.columna.add_child(tamano)
	tamano.item_selected.connect(func(i: int): Configuracion.texto_grande=i; Configuracion.cambiar_accesibilidad(); opciones_accesibles())
	var calidad := OptionButton.new()
	for nombre in ["Calidad baja","Calidad media","Calidad alta"]: calidad.add_item(nombre)
	calidad.select(Configuracion.calidad)
	p.columna.add_child(calidad)
	calidad.item_selected.connect(func(i: int): Configuracion.calidad=i; Configuracion.cambiar_accesibilidad())
	for clave in ["subtitulos","pistas","indicadores"]:
		var check := CheckButton.new()
		check.text = {"subtitulos":"Subtítulos de la introducción","pistas":"Pistas de los objetivos","indicadores":"Indicadores visuales de distancia"}[clave]
		check.button_pressed = bool(Configuracion.get(clave))
		p.columna.add_child(check)
		check.toggled.connect(func(valor: bool): Configuracion.set(clave,valor); Configuracion.cambiar_accesibilidad())
	p.boton("Volver",cerrar)

func _suspender_musica() -> void:
	var escena: Node = get_tree().current_scene
	if escena == null: return
	for audio in escena.find_children("*","AudioStreamPlayer",true,false):
		if audio.playing and audio.bus == &"Musica" and not audio.stream_paused:
			audio_suspendido.append(weakref(audio))
			audio.stream_paused = true
func _restaurar_musica() -> void:
	for referencia in audio_suspendido:
		var audio: AudioStreamPlayer = referencia.get_ref()
		if is_instance_valid(audio): audio.stream_paused = false
	audio_suspendido.clear()
	if is_instance_valid(reproductor): reproductor.stop()
	reproductor = null
	subtitulo_video = null
	subtitulos_video.clear()
	if not cargando: set_process(false)
