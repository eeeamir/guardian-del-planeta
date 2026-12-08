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
var manual_categoria: String = "General"
var video_ultimo_tiempo: float = 0.0
var video_sin_avance: float = 0.0
var audio_suspendido: Array[WeakRef] = []
var reproductor: VideoStreamPlayer
var subtitulo_video: Label
var c01_logo_fondo: TextureRect
var c01_logo_oficial: TextureRect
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
func abrir(titulo: String, imagen: String = "", lamina: String = "", aclaracion: String = "") -> Control:
	if not is_instance_valid(pantalla):
		pausa_anterior = get_tree().paused
		var foco: Control = get_viewport().gui_get_focus_owner()
		foco_anterior = weakref(foco) if foco != null else null
	else:
		if is_instance_valid(reproductor): _restaurar_musica()
		remove_child(pantalla)
		pantalla.queue_free()
	get_tree().paused = true
	pantalla = PANTALLA.new()
	add_child(pantalla)
	if lamina.is_empty(): pantalla.construir(titulo,imagen)
	else: pantalla.construir_lamina(lamina,aclaracion)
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
	p.seccion(String(info.get("titulo","Cambiando de pantalla")))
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
func _process(delta: float) -> void:
	if is_instance_valid(reproductor) and is_instance_valid(subtitulo_video):
		subtitulo_video.visible = Configuracion.subtitulos
		subtitulo_video.text = ""
		for cue in subtitulos_video:
			if reproductor.stream_position >= float(cue.get("inicio",0)) and reproductor.stream_position < float(cue.get("fin",0)): subtitulo_video.text = String(cue.get("texto",""))
	if is_instance_valid(reproductor):
		_actualizar_logo_c01()
		if reproductor.stream_position > video_ultimo_tiempo:
			video_ultimo_tiempo = reproductor.stream_position
			video_sin_avance = 0.0
		else: video_sin_avance += delta
		if video_sin_avance > 8.0: _error_video()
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
func mostrar_contenido(id: String, fin: Callable = Callable(), manual: bool = false, texto_nativo: bool = false) -> void:
	if not catalogo.contenidos.has(id) or not disponible(id): return
	contenido_actual = id
	al_terminar = fin
	desde_manual = manual
	var d: Dictionary = catalogo.contenidos[id]
	if id.begins_with("T"):
		_mostrar_tutorial(id,d,fin,manual,texto_nativo)
		return
	var p = abrir(String(d.categoria),String(d.imagen))
	p.set_meta("contenido_id",id)
	p.seccion(String(d.titulo))
	if d.has("icono"):
		var icono := TextureRect.new()
		icono.texture = load(d.icono)
		icono.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icono.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icono.custom_minimum_size = Vector2(96,96)
		p.columna.add_child(icono)
	p.texto(String(d.texto))
	if not String(d.acciones).is_empty(): p.texto(_controles(String(d.acciones)))
	if id == "C01": _reproducir_c01(p)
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
		p.boton("Continuar" if id.begins_with("C") else "Entendido",func(): _terminar_contenido("visto"))
		p.boton("Omitir",func(): _terminar_contenido("omitido"))
		if manual: p.boton("Regresar",func(): _terminar_contenido("visto"))
		elif id != "C01": p.boton("Volver al mapa",func(): registrar(id,"visto"); cerrar(); ir(MAPA,false))
	p.cerrar = func(): _terminar_contenido("omitido")
func _terminar_contenido(estado: String) -> void:
	registrar(contenido_actual,estado)
	var fin: Callable = al_terminar
	var manual: bool = desde_manual
	cerrar()
	if fin.is_valid(): fin.call()
	elif manual: manual_guardian(manual_categoria)
func manual_guardian(categoria: String = "General") -> void:
	manual_categoria = categoria
	var p = abrir("Manual del Guardián")
	p.seccion("Aprende, explora y vuelve a intentarlo")
	p.texto("Elige una tarjeta. Puedes consultar la ayuda sin perder tu avance.")
	var categorias := HFlowContainer.new()
	categorias.add_theme_constant_override("h_separation",12)
	p.columna.add_child(categorias)
	for cat in ["General","Mundos","Historia"]:
		var tab := Button.new()
		tab.text = cat
		tab.custom_minimum_size = Vector2(190,56)
		tab.toggle_mode = true
		tab.button_pressed = cat == categoria
		if cat == categoria: tab.theme_type_variation = &"AccionPrincipal"
		tab.pressed.connect(manual_guardian.bind(cat))
		categorias.add_child(tab)
	var tarjetas := HFlowContainer.new()
	tarjetas.add_theme_constant_override("h_separation",18)
	tarjetas.add_theme_constant_override("v_separation",18)
	p.columna.add_child(tarjetas)
	for id in catalogo.contenidos:
		var d: Dictionary = catalogo.contenidos[id]
		if d.categoria != categoria: continue
		var libre: bool = disponible(id)
		var tarjeta := PanelContainer.new()
		tarjeta.custom_minimum_size = Vector2(360,0)
		# La tarjeta hereda el tema común de menús.
		tarjetas.add_child(tarjeta)
		var caja := VBoxContainer.new()
		caja.add_theme_constant_override("separation",12)
		tarjeta.add_child(caja)
		if categoria == "Mundos" and libre:
			var mundo := Label.new()
			mundo.text = String(catalogo.niveles[d.nivel].mundo)+" · "+String(d.nivel).replace("-",".")
			mundo.add_theme_color_override("font_color",Color("a7cf70"))
			caja.add_child(mundo)
		var mini := TextureRect.new()
		var ruta: String = String(d.get("miniatura","res://Assets/UI/Integracion/mini/"+String(d.imagen)+".webp"))
		if libre and ResourceLoader.exists(ruta): mini.texture = load(ruta)
		mini.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		mini.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		mini.custom_minimum_size = Vector2(320,180)
		caja.add_child(mini)
		var titulo := Label.new()
		titulo.text = String(d.titulo) if libre else "Pendiente de descubrir"
		titulo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		titulo.custom_minimum_size = Vector2(300,70)
		titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		caja.add_child(titulo)
		var b := Button.new()
		b.text = "Abrir" if libre else "Bloqueado"
		b.tooltip_text = "" if libre else "Completa el capítulo anterior"
		b.theme_type_variation = &"AccionPrincipal"
		b.custom_minimum_size.y = 56
		b.disabled = not libre
		b.pressed.connect(mostrar_contenido.bind(id,Callable(),true))
		caja.add_child(b)
	p.boton("Regresar",cerrar)

func creditos() -> void:
	var desde_final: bool = is_instance_valid(pantalla) and pantalla.get_meta("contenido_id","") == "C06"
	var p = abrir("Créditos","FIN01")
	p.seccion("GUARDIÁN DEL PLANETA 3D")
	p.seccion("Equipo de desarrollo")
	for integrante in ["Diseñador del juego · Daniel Dominguez","Programador · Ismael Ramos","Artista · Edgar Lorenzo","Sonidista · Abdiel Badillo","Productora · Madeleine Velásquez"]:
		var linea = p.texto(integrante)
		linea.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	p.texto("Universidad Tecnológica de Panamá\nFacultad de Ingeniería de Sistemas Computacionales\nAsignatura: Animación y Producción Digital\nProfesor: Samuel Jiménez\nSegundo semestre de 2026")
	p.texto("Tipografía Fredoka · SIL Open Font License 1.1.")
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
		if audio.bus == &"Musica" and audio.stream != null and not audio.stream_paused:
			audio_suspendido.append(weakref(audio))
			audio.stream_paused = true
func _restaurar_musica() -> void:
	for referencia in audio_suspendido:
		var audio: AudioStreamPlayer = referencia.get_ref()
		if is_instance_valid(audio): audio.stream_paused = false
	audio_suspendido.clear()
	if is_instance_valid(reproductor): reproductor.stop()
	reproductor = null
	c01_logo_fondo = null
	c01_logo_oficial = null
	subtitulo_video = null
	subtitulos_video.clear()
	if not cargando: set_process(false)

func _mostrar_tutorial(id: String, d: Dictionary, fin: Callable, manual: bool, texto_nativo: bool) -> void:
	var ruta: String = String(d.get("lamina",""))
	var ilustrado: bool = not texto_nativo and ResourceLoader.exists(ruta)
	var p = abrir("Manual del Guardián", "", ruta if ilustrado else "",String(d.get("aclaracion","")))
	p.set_meta("contenido_id",id)
	if not ilustrado:
		p.seccion(String(d.titulo))
		p.texto(String(d.texto))
		p.texto(_controles(String(d.acciones)))
	var ids: Array = catalogo.contenidos.keys().filter(func(k): return k.begins_with(id.left(2)) and disponible(k))
	var indice: int = ids.find(id)
	p.boton("Anterior",func(): registrar(id,"visto"); mostrar_contenido(ids[indice-1],fin,manual,texto_nativo),indice>0)
	p.boton("Siguiente",func(): registrar(id,"visto"); mostrar_contenido(ids[indice+1],fin,manual,texto_nativo),indice<ids.size()-1)
	p.boton("Instrucciones" if ilustrado else "Ver lámina",mostrar_contenido.bind(id,fin,manual,ilustrado))
	p.boton("Entendido",func(): _terminar_contenido("visto"))
	p.boton("Omitir",func(): _terminar_contenido("omitido"))
	p.boton("Volver" if manual else "Cerrar",func(): _terminar_contenido("visto"))
	p.cerrar = func(): _terminar_contenido("omitido")
func _controles(acciones: String) -> String:
	var lineas: Array[String] = []
	for accion in acciones.split(",",false):
		if not InputMap.has_action(accion): continue
		var teclas: Array[String] = []
		for e in InputMap.action_get_events(accion):
			var nombre: String = e.as_text()
			if e is InputEventKey: nombre = OS.get_keycode_string(e.physical_keycode if e.physical_keycode != 0 else e.keycode)
			elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT: nombre = "Clic izquierdo"
			teclas.append(nombre.replace("Space","Espacio").replace("Shift","Mayús").replace("Up","↑").replace("Down","↓").replace("Left","←").replace("Right","→"))
		lineas.append(accion.replace("_"," ")+": "+" / ".join(teclas))
	return "Controles · "+"  ·  ".join(lineas)
func _reproducir_c01(p) -> void:
	if not ResourceLoader.exists(C01_VIDEO):
		p.texto("La introducción no está disponible. Puedes continuar con tu aventura.")
		return
	var stream := load(C01_VIDEO) as VideoStream
	if stream == null:
		p.texto("No se pudo abrir la introducción. Puedes continuar.")
		return
	_suspender_musica()
	reproductor = VideoStreamPlayer.new()
	reproductor.name = "VideoC01"
	reproductor.process_mode = Node.PROCESS_MODE_ALWAYS
	reproductor.stream = stream
	reproductor.bus = "Musica"
	reproductor.expand = true
	var marco := AspectRatioContainer.new()
	marco.ratio = 16.0/9.0
	marco.stretch_mode = AspectRatioContainer.STRETCH_FIT
	marco.custom_minimum_size = Vector2(0,480)
	p.columna.add_child(marco)
	# Priorizar el vídeo dentro del área desplazable.
	p.columna.move_child(marco,1)
	marco.add_child(reproductor)
	c01_logo_fondo = _capa_logo_c01("res://Cinematicas/C01_logo_fondo.png")
	c01_logo_oficial = _capa_logo_c01("res://Cinematicas/C01_logo_oficial.png")
	subtitulo_video = p.texto("")
	var leido: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://Cinematicas/C01_subtitulos.json"))
	subtitulos_video = leido if leido is Array else []
	video_sin_avance = 0.0
	video_ultimo_tiempo = 0.0
	reproductor.finished.connect(func(): _terminar_contenido("visto"),CONNECT_ONE_SHOT)
	reproductor.play()
	set_process(true)
func _capa_logo_c01(ruta: String) -> TextureRect:
	var capa := TextureRect.new()
	capa.texture = load(ruta) as Texture2D
	capa.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	capa.stretch_mode = TextureRect.STRETCH_SCALE
	capa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	capa.visible = false
	reproductor.add_child(capa)
	capa.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return capa

func _actualizar_logo_c01() -> void:
	if not is_instance_valid(c01_logo_fondo) or not is_instance_valid(c01_logo_oficial): return
	var tiempo: float = reproductor.stream_position
	c01_logo_fondo.visible = tiempo >= 58.4
	c01_logo_oficial.visible = tiempo >= 58.4
	c01_logo_fondo.modulate.a = clampf((tiempo - 58.4) / 0.10, 0.0, 1.0)
	c01_logo_oficial.modulate.a = clampf((tiempo - 58.4) / 1.0, 0.0, 1.0)

func _error_video() -> void:
	if is_instance_valid(reproductor):
		var marco: Node = reproductor.get_parent()
		if is_instance_valid(marco): marco.queue_free()
	_restaurar_musica()
	if is_instance_valid(pantalla): pantalla.texto("La reproducción se detuvo. Pulsa Continuar para comenzar la misión.")
