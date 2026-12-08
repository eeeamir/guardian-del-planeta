extends CanvasLayer
## HUD y menús del nivel (GDD 8.2 a 8.3.5).
## Los nodos se editan en Scenes/Interfaz/hud_nivel.tscn; aquí solo va la lógica.
## Se ubican con nombres únicos (%Nombre) para poder moverlos en el editor.

signal pausa_cambiada(pausado: bool)
signal reiniciar_baliza
signal volver_mapa
signal repetir_nivel
signal siguiente_nivel
signal reaparecer
signal residuo_clasificado(item: Dictionary, correcto: bool)
signal clasificacion_cerrada
signal mision_cerrada

const CORAZON_LLENO: Texture2D = preload("res://Assets/UI/Vida/corazon_lleno.png")
const CORAZON_VACIO: Texture2D = preload("res://Assets/UI/Vida/corazon_vacio.png")
const EMOJIS_RESIDUOS: Dictionary = {
	"botella_plastico": preload("res://Assets/UI/Reciclaje/Mini/botella_plastico.png"),
	"bolsa_plastico": preload("res://Assets/UI/Reciclaje/Mini/bolsa_plastico.png"),
	"caja_carton": preload("res://Assets/UI/Reciclaje/Mini/caja_carton.png"),
	"periodico": preload("res://Assets/UI/Reciclaje/Mini/periodico.png"),
	"cascara_banana": preload("res://Assets/UI/Reciclaje/Mini/cascara_banana.png"),
	"resto_manzana": preload("res://Assets/UI/Reciclaje/Mini/resto_manzana.png"),
	"lata": preload("res://Assets/UI/Reciclaje/Mini/lata.png"),
	"tapa_metal": preload("res://Assets/UI/Reciclaje/Mini/tapa_metal.png"),
	"botella_vidrio": preload("res://Assets/UI/Reciclaje/Mini/botella_vidrio.png"),
	"frasco_vidrio": preload("res://Assets/UI/Reciclaje/Mini/frasco_vidrio.png"),
}

var en_pausa: bool = false
var menu_final_abierto: bool = false
var _jugador: Node = null
var _estacion: Node = null
var _seleccion: int = 0
var _fallos: Dictionary = {}          # id_residuo -> intentos fallidos
var _ayuda_activa: bool = false
var _tiempo_mensaje: float = 0.0
var _tiempo_ecodato: float = 0.0
var _mision_desde_pausa: bool = false
var _datos_mision: Dictionary = {}
var _pausa_clasificacion_previa: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	configurar_herramientas(["Limpieza"])
	%MenuPausa.visible = false
	%Clasificacion.visible = false
	%PantallaVictoria.visible = false
	%PantallaDerrota.visible = false
	%TarjetaEcoDato.visible = false
	%Mensaje.visible = false
	%GrupoResistencia.visible = false
	%PanelMision.visible = false
	%PanelIndicaciones.visible = false
	%IndicadorBorde.visible = false
	%PanelJefe.visible = false
	%EmpezarMision.pressed.connect(cerrar_mision)
	%VerMision.hide()
	%BotonPausa.pressed.connect(alternar_pausa)
	%Continuar.pressed.connect(alternar_pausa)
	%VerObjetivos.pressed.connect(_mostrar_subpanel.bind("Objetivos"))
	%VerAyuda.pressed.connect(NavegacionGuardian.manual_guardian)
	%VerOpciones.pressed.connect(_mostrar_subpanel.bind("Opciones"))
	%ReiniciarBaliza.pressed.connect(_al_reiniciar_baliza)
	%VolverMapaPausa.pressed.connect(_al_volver_mapa)
	%Repetir.pressed.connect(repetir_nivel.emit)
	%MapaVictoria.pressed.connect(volver_mapa.emit)
	%Siguiente.pressed.connect(func():
		if NavegacionGuardian.nivel_actual == "5-3": CinematicasReservadas.victoria_nivel("5-3")
		else: siguiente_nivel.emit())
	%Reaparecer.pressed.connect(_al_reaparecer)
	%MapaDerrota.pressed.connect(volver_mapa.emit)
	%CerrarClasificacion.pressed.connect(cerrar_clasificacion)
	%PedirAyuda.pressed.connect(_pedir_ayuda_clasificacion)
	for cat in CatalogoResiduos.ORDEN:
		var boton: Button = get_node("%Compartimiento_" + cat)
		boton.pressed.connect(_clasificar.bind(cat))
	for nombre in ["General", "Musica", "Efectos"]:
		var s: HSlider = get_node("%Volumen" + nombre)
		s.value_changed.connect(_cambiar_volumen.bind(nombre))
	_cargar_volumenes()
	%PantallaCompletaPausa.set_pressed_no_signal(Configuracion.esta_en_pantalla_completa())
	%PantallaCompletaPausa.toggled.connect(Configuracion.cambiar_pantalla_completa)
	Configuracion.pantalla_cambiada.connect(%PantallaCompletaPausa.set_pressed_no_signal)
	_mostrar_subpanel("Objetivos")
	Configuracion.aplicar_texto.call_deferred($Raiz)
	var accesibilidad := Button.new()
	accesibilidad.text = "Accesibilidad y calidad"
	%SubOpciones.add_child(accesibilidad)
	accesibilidad.pressed.connect(NavegacionGuardian.opciones_accesibles)


func configurar_herramientas(disponibles: Array[String]) -> void:
	var nombres: Array[String] = ["Limpieza","Sembrador","Purificador","Red","Estabilizador"]
	var botones: Array = get_node("%Herramientas").get_children()
	for i in range(botones.size()):
		var boton := botones[i] as Button
		if boton == null: continue
		boton.visible = i < nombres.size() and nombres[i] in disponibles
		if not boton.visible: boton.disabled = true
		boton.custom_minimum_size = Vector2(112,112)
		var icono := boton.get_node_or_null("Ilustracion") as TextureRect
		if icono != null:
			icono.offset_left = -54
			icono.offset_right = 54
			icono.offset_top = -54
			icono.offset_bottom = 54
	var panel := get_node("Raiz/PanelHerramientas") as Control
	panel.offset_bottom = panel.offset_top + 44 + disponibles.size()*117

func _process(delta: float) -> void:
	if _tiempo_mensaje > 0.0:
		_tiempo_mensaje -= delta
		if _tiempo_mensaje <= 0.0:
			%Mensaje.visible = false
	if _tiempo_ecodato > 0.0:
		_tiempo_ecodato -= delta
		if _tiempo_ecodato <= 0.0:
			%TarjetaEcoDato.visible = false


func _unhandled_input(event: InputEvent) -> void:
	if %PanelMision.visible:
		if event.is_action_pressed("pausa") or event.is_action_pressed("ui_accept") or event.is_action_pressed("interactuar"):
			cerrar_mision()
			get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("pausa"):
		if %Clasificacion.visible:
			cerrar_clasificacion()
		elif not menu_final_abierto:
			alternar_pausa()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ayuda") and not menu_final_abierto and not %Clasificacion.visible:
		if not en_pausa:
			alternar_pausa()
		NavegacionGuardian.manual_guardian()
		get_viewport().set_input_as_handled()
	elif %Clasificacion.visible and event is InputEventKey and event.pressed and not event.echo:
		# Atajos 1 a 5 para los compartimientos.
		var n: int = (event as InputEventKey).physical_keycode - KEY_1
		if n >= 0 and n < CatalogoResiduos.ORDEN.size():
			_clasificar(CatalogoResiduos.ORDEN[n])
			get_viewport().set_input_as_handled()


# ------------------------------------------------------------------ Indicadores

func set_vida(vida: int, maxima: int) -> void:
	var cont: Node = %SegmentosVida
	for i in range(cont.get_child_count()):
		var seg: TextureRect = cont.get_child(i) as TextureRect
		seg.visible = i < maxima
		seg.texture = CORAZON_LLENO if i < vida else CORAZON_VACIO


func set_energia(valor: float, maxima: float) -> void:
	%BarraEnergia.max_value = maxima
	%BarraEnergia.value = valor


func set_resistencia(valor: float, maxima: float, mostrar: bool) -> void:
	# Solo aparece durante la carrera o mientras se recupera (GDD 8.2).
	%GrupoResistencia.visible = mostrar
	%BarraResistencia.max_value = maxima
	%BarraResistencia.value = valor


func set_carga(valor: float, maxima: float) -> void:
	%BarraCarga.max_value = maxima
	%BarraCarga.value = valor
	%TextoCarga.text = "%d %%" % int(round(valor / maxima * 100.0))


func set_semillas(valor: int, maxima: int) -> void:
	%FilaSemillas.show()
	%BarraSemillas.max_value = maxima
	%BarraSemillas.value = valor
	%TextoSemillas.text = "%d/%d" % [valor, maxima]


func set_xp(total: int, ganada: int) -> void:
	%TextoXP.text = "XP %d" % total
	%TextoXPNivel.text = "+%d en este nivel" % ganada


func set_monedas(cantidad: int) -> void:
	%TextoMonedas.text = "Nitrógeno %d" % cantidad


## Una sola tarjeta lateral mantiene el paso actual visible hasta completarlo.
func set_paso(numero: int, total: int, objetivo: String, indicacion: String) -> void:
	var etiqueta: String = "PASO %d/%d" % [numero, total] if numero <= total else "MISIÓN COMPLETADA"
	if %NumeroPaso.text==etiqueta and %TextoObjetivo.text==objetivo and %TextoIndicaciones.text==indicacion:return
	if %NumeroPaso.text != etiqueta:
		%NumeroPaso.text = etiqueta
	%TextoObjetivo.text = objetivo
	%TextoIndicaciones.text = indicacion
	%TextoIndicaciones.visible = not indicacion.is_empty() and Configuracion.pistas
	_ajustar_panel_paso()


func set_progreso(texto: String) -> void:
	var nuevo: String=texto.replace("   ", "  ·  ")
	var mostrar: bool=not texto.is_empty() and not %PanelJefe.visible
	var cambio: bool=%TextoProgreso.text!=nuevo or %TextoProgreso.visible!=mostrar
	%TextoProgreso.text = nuevo
	%TextoProgreso.visible = mostrar
	if cambio:_ajustar_panel_paso()


func _ajustar_panel_paso() -> void:
	# El contenedor crece con el texto y vuelve a encogerse al cambiar de paso.
	var panel: Control = %PanelObjetivo
	panel.set_deferred("size", Vector2(panel.size.x, 0.0))


func set_objetivos_lista(lineas: Array) -> void:
	var texto: String = ""
	for linea in lineas:
		texto += ("[x]  " if linea[1] else "[  ]  ") + String(linea[0]) + "\n"
	%ListaObjetivos.text = texto


func set_interaccion(texto: String) -> void:
	if not texto.is_empty() and NavegacionGuardian.nivel_actual == "1-1": CinematicasReservadas.solicitar("TG05")
	%PanelIndicaciones.visible = texto != ""
	%TextoInteraccion.visible = texto != ""
	%TextoInteraccion.text = "E   " + texto


func set_inventario(inventario: Array, capacidad: int = 6) -> void:
	var cont: Node = %Ranuras
	for i in range(cont.get_child_count()):
		var icono: IconoMaterial = cont.get_child(i).get_node("Icono") as IconoMaterial
		if i < inventario.size():
			icono.categoria = CatalogoResiduos.categoria_de(String(inventario[i]["tipo"]))
		else:
			icono.categoria = "vacio"
	%TextoInventario.text = "Residuos %d/%d" % [inventario.size(), capacidad]
	%TextoInventario.modulate = Color(1, 0.6, 0.5) if inventario.size() >= capacidad else Color.WHITE


func mostrar_mensaje(texto: String, segundos: float = 3.5) -> void:
	%Mensaje.text = texto
	%Mensaje.visible = true
	_tiempo_mensaje = segundos


func mostrar_ecodato(titulo: String, texto: String) -> void:
	%TituloEcoDato.text = "EcoDato: " + titulo
	%TextoEcoDato.text = texto
	%TarjetaEcoDato.visible = true
	_tiempo_ecodato = 9.0


func titulo_inicio(titulo: String, subtitulo: String) -> void:
	%TituloInicio.text = titulo
	%SubtituloInicio.text = subtitulo
	var c: Control = %CartelInicio
	c.visible = true
	c.modulate.a = 0.0
	var t: Tween = create_tween()
	t.tween_property(c, "modulate:a", 1.0, 0.5)
	t.tween_interval(2.6)
	t.tween_property(c, "modulate:a", 0.0, 0.8)
	t.tween_callback(c.hide)


# ------------------------------------------------------------------ Misión, carteles y guía

## Pantalla de misión al empezar: qué pasó, qué hay que hacer y cómo (GDD 4.2).
func mostrar_mision(datos: Dictionary) -> void:
	_datos_mision = datos
	%TituloMision.text = String(datos.get("titulo", ""))
	%SubtituloMision.text = String(datos.get("subtitulo", ""))
	%HistoriaMision.text = String(datos.get("historia", ""))
	var lineas: String = ""
	var n: int = 1
	for o in datos.get("objetivos", []):
		lineas += "%d.  %s\n" % [n, String(o)]
		n += 1
	%ObjetivosMision.text = lineas.strip_edges()
	%ConsejoMision.text = String(datos.get("consejo", ""))
	%PanelMision.visible = true
	%MenuPausa.visible = false
	get_tree().paused = true
	%EmpezarMision.text = "Volver a la pausa" if _mision_desde_pausa else "Cerrar"
	%EmpezarMision.grab_focus()


func cerrar_mision() -> void:
	if not %PanelMision.visible:
		return
	%PanelMision.visible = false
	if _mision_desde_pausa:
		_mision_desde_pausa = false
		%MenuPausa.visible = true
		return
	get_tree().paused = false
	mision_cerrada.emit()


func _ver_mision_desde_pausa() -> void:
	if _datos_mision.is_empty():
		return
	_mision_desde_pausa = true
	mostrar_mision(_datos_mision)


func set_indicador_borde(visible_flecha: bool, posicion: Vector2 = Vector2.ZERO, angulo: float = 0.0, distancia: float = 0.0) -> void:
	var f: Control = %IndicadorBorde
	f.visible = visible_flecha and Configuracion.indicadores
	if not visible_flecha:
		return
	f.position = posicion - f.size * 0.5
	f.set("angulo", angulo)
	%Distancia.text = "%d m" % int(round(distancia))


func set_distancia_objetivo(distancia: float) -> void:
	var texto: String = "%d m" % int(round(distancia)) if distancia > 4.0 else ""
	if %DistanciaPaso.text != texto:
		%DistanciaPaso.text = texto
	%DistanciaPaso.visible = not texto.is_empty()


func mostrar_barra_jefe(titulo: String, valor: float, maximo: float, estado: String) -> void:
	%PanelJefe.visible = true
	%TextoProgreso.visible = false
	_ajustar_panel_paso()
	%TituloJefe.text = titulo
	%BarraJefe.max_value = maximo
	create_tween().tween_property(%BarraJefe, "value", valor, 0.4)
	%EstadoJefe.text = estado


func ocultar_barra_jefe() -> void:
	%PanelJefe.visible = false
	%TextoProgreso.visible = not %TextoProgreso.text.is_empty()
	_ajustar_panel_paso()


# ------------------------------------------------------------------ Pausa

func alternar_pausa() -> void:
	if menu_final_abierto or %PanelMision.visible:
		return
	en_pausa = not en_pausa
	%MenuPausa.visible = en_pausa
	get_tree().paused = en_pausa
	if en_pausa:
		_mostrar_subpanel("Objetivos")
		%Continuar.grab_focus()
	pausa_cambiada.emit(en_pausa)


func _al_reiniciar_baliza() -> void:
	_cerrar_pausa()
	reiniciar_baliza.emit()


func _al_volver_mapa() -> void:
	_cerrar_pausa()
	volver_mapa.emit()


func _al_reaparecer() -> void:
	%PantallaDerrota.visible = false
	reaparecer.emit()


func _cerrar_pausa() -> void:
	if en_pausa:
		en_pausa = false
		%MenuPausa.hide()
		get_tree().paused = false
		pausa_cambiada.emit(false)


func _mostrar_subpanel(nombre: String) -> void:
	for sub in ["Objetivos", "Ayuda", "Opciones"]:
		get_node("%Sub" + sub).visible = sub == nombre


func _cargar_volumenes() -> void:
	var valores: Dictionary = {"General": "general", "Musica": "musica", "Efectos": "efectos"}
	for nombre in valores:
		var s: HSlider = get_node("%Volumen" + nombre)
		s.set_value_no_signal(float(Configuracion.volumenes[valores[nombre]]))
		get_node("%ValorVolumen" + nombre).text = "%d %%" % int(s.value)


func _cambiar_volumen(valor: float, nombre: String) -> void:
	Configuracion.cambiar_volumen({"General": "general", "Musica": "musica", "Efectos": "efectos"}[nombre], valor)
	Configuracion.guardar()
	get_node("%ValorVolumen" + nombre).text = "%d %%" % int(valor)


# ------------------------------------------------------------------ Clasificación

func abrir_clasificacion(jugador: Node, estacion: Node) -> void:
	if %Clasificacion.visible: return
	_pausa_clasificacion_previa = get_tree().paused
	get_tree().paused = true
	_jugador = jugador
	_estacion = estacion
	_seleccion = 0
	_ayuda_activa = false
	jugador.set("bloqueado", true)
	%Clasificacion.visible = true
	%MensajeClasificacion.text = "Elige un residuo y luego el recipiente correcto (o pulsa 1 a 5)."
	%MensajeClasificacion.modulate = Color.WHITE
	_refrescar_clasificacion()


func cerrar_clasificacion() -> void:
	if not %Clasificacion.visible:
		return
	%Clasificacion.visible = false
	get_tree().paused = _pausa_clasificacion_previa
	if _jugador != null and is_instance_valid(_jugador):
		_jugador.set("bloqueado", false)
	clasificacion_cerrada.emit()


func _refrescar_clasificacion() -> void:
	var inventario: Array = _jugador.get("inventario")
	var lista: Node = %ListaResiduos
	for hijo in lista.get_children():
		lista.remove_child(hijo)
		hijo.queue_free()
	if inventario.is_empty():
		%MensajeClasificacion.text = "¡Inventario vacío! Ya puedes seguir recogiendo."
		get_tree().create_timer(1.2).timeout.connect(cerrar_clasificacion)
	_seleccion = clampi(_seleccion, 0, maxi(0, inventario.size() - 1))
	for i in range(inventario.size()):
		var tipo: String = String(inventario[i]["tipo"])
		var b: Button = _crear_chip_residuo(tipo, i == _seleccion, i)
		lista.add_child(b)
	_actualizar_ayuda_visible()
	for cat in CatalogoResiduos.ORDEN:
		(get_node("%Compartimiento_" + cat) as Button).modulate = Color.WHITE


func _seleccionar(indice: int) -> void:
	_seleccion = indice
	_ayuda_activa = false
	_refrescar_clasificacion()


func _item_actual() -> Dictionary:
	var inventario: Array = _jugador.get("inventario")
	if _seleccion < 0 or _seleccion >= inventario.size():
		return {}
	return inventario[_seleccion]


func _crear_chip_residuo(tipo: String, seleccionado: bool, indice: int) -> Button:
	var b: Button = Button.new()
	b.add_theme_font_override("font", preload("res://Assets/Fonts/Fredoka/Fredoka-SemiBold.ttf"))
	b.text = CatalogoResiduos.nombre_de(tipo)
	b.icon = EMOJIS_RESIDUOS.get(tipo, null) as Texture2D
	b.icon_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.expand_icon = false
	b.add_theme_constant_override("h_separation", 8)
	b.add_theme_font_size_override("font_size", 20)
	b.toggle_mode = true
	b.button_pressed = seleccionado
	b.custom_minimum_size = Vector2(0, 50)
	# Button calcula su ancho mínimo con el texto y la textura. HFlowContainer
	# mueve el botón entero a otra fila si no cabe, sin recortar el nombre.
	if seleccionado:
		b.modulate = Color(1.35, 1.3, 0.7)
	b.pressed.connect(_seleccionar.bind(indice))
	return b


func _clasificar(categoria: String) -> void:
	if _jugador == null:
		return
	var item: Dictionary = _item_actual()
	if item.is_empty():
		return
	var correcta: String = CatalogoResiduos.categoria_de(String(item["tipo"]))
	var id: String = String(item["id"])
	if categoria == correcta:
		_jugador.call("quitar_residuo", _seleccion)
		Sonidos.reproducir("clasificar_bien")
		if _estacion != null:
			_estacion.call("confirmar", categoria)
		%MensajeClasificacion.text = "¡Correcto! " + String(CatalogoResiduos.CATEGORIAS[categoria]["consejo"])
		%MensajeClasificacion.modulate = Color(0.6, 1.0, 0.65)
		_fallos.erase(id)
		_ayuda_activa = false
		residuo_clasificado.emit(item, true)
		_refrescar_clasificacion()
	else:
		# Respuesta tranquila: el objeto se queda en el inventario y se ilumina
		# el recipiente correcto (GDD 4.3). No se pierde vida ni XP.
		Sonidos.reproducir("clasificar_neutral")
		_fallos[id] = int(_fallos.get(id, 0)) + 1
		%MensajeClasificacion.text = "Ese material va en otro recipiente. Intenta de nuevo."
		%MensajeClasificacion.modulate = Color(1.0, 0.9, 0.55)
		if _estacion != null:
			_estacion.call("iluminar", correcta)
		_destellar(correcta)
		residuo_clasificado.emit(item, false)
		_actualizar_ayuda_visible()


func _destellar(categoria: String) -> void:
	var b: Button = get_node("%Compartimiento_" + categoria)
	var t: Tween = create_tween()
	for i in range(2):
		t.tween_property(b, "modulate", Color(1.6, 1.6, 1.2), 0.15)
		t.tween_property(b, "modulate", Color.WHITE, 0.15)


func _actualizar_ayuda_visible() -> void:
	# Tras dos intentos fallidos se ofrece ayuda; usarla no resta nada.
	var item: Dictionary = _item_actual()
	var id: String = String(item.get("id", ""))
	%PedirAyuda.visible = int(_fallos.get(id, 0)) >= 2 and not _ayuda_activa


func _pedir_ayuda_clasificacion() -> void:
	var item: Dictionary = _item_actual()
	if item.is_empty():
		return
	_ayuda_activa = true
	var correcta: String = CatalogoResiduos.categoria_de(String(item["tipo"]))
	%MensajeClasificacion.text = "Pista: %s va en %s. Busca la imagen y el color del recipiente." % [
		CatalogoResiduos.nombre_de(String(item["tipo"])), String(CatalogoResiduos.CATEGORIAS[correcta]["nombre"])]
	(get_node("%Compartimiento_" + correcta) as Button).modulate = Color(1.5, 1.5, 1.1)
	_actualizar_ayuda_visible()


# ------------------------------------------------------------------ Victoria y derrota

func mostrar_victoria(datos: Dictionary) -> void:
	menu_final_abierto = true
	cerrar_clasificacion()
	_cerrar_pausa()
	%PantallaVictoria.visible = true
	%XPVictoria.text = "XP recibida: +%d   (total %d)" % [int(datos["xp_ganada"]), int(datos["xp_total"])]
	%RestauracionVictoria.text = "Restauración: %d %%" % int(datos["restauracion"])
	var textos_medallas: Array = ["Objetivos obligatorios", "Restauración de 75 % o más", "Objetivos secundarios"]
	for i in range(3):
		var m: Label = get_node("%" + "Medalla%d" % (i + 1))
		var ganada: bool = bool(datos["medallas"][i])
		m.text = ("EcoMedalla: " if ganada else "Pendiente: ") + textos_medallas[i]
		m.modulate = Color(1.0, 0.85, 0.3) if ganada else Color(0.6, 0.65, 0.7)
	var materiales: Dictionary = datos["materiales"]
	var linea: String = ""
	for cat in CatalogoResiduos.ORDEN:
		if int(materiales.get(cat, 0)) > 0:
			if linea != "":
				linea += "   "
			linea += "%s %d" % [String(CatalogoResiduos.CATEGORIAS[cat]["nombre"]), int(materiales[cat])]
	%MaterialesVictoria.text = "Materiales recuperados: " + (linea if linea != "" else "ninguno")
	%FraseVictoria.text = String(datos["frase"])
	%Siguiente.show()
	%Siguiente.disabled = not bool(datos["siguiente_disponible"])
	if not bool(datos.get("hay_siguiente", true)):
		%Siguiente.hide()
	elif %Siguiente.disabled:
		%Siguiente.text = "Siguiente nivel (faltan %d XP)" % int(datos["xp_faltante"])
	else:
		%Siguiente.text = String(datos.get("texto_siguiente", "Siguiente nivel"))
	if NavegacionGuardian.nivel_actual == "5-3":
		%Siguiente.show()
		%Siguiente.disabled = false
		%Siguiente.text = "Ver final de la historia"
	var panel: Control = %PantallaVictoria
	panel.modulate.a = 0.0
	create_tween().tween_property(panel, "modulate:a", 1.0, 0.6)
	if %Siguiente.visible and not %Siguiente.disabled:
		%Siguiente.grab_focus()
	else:
		%MapaVictoria.grab_focus()


func mostrar_derrota(hay_baliza: bool) -> void:
	cerrar_clasificacion()
	%PantallaDerrota.visible = true
	%Reaparecer.text = "Reaparecer desde la baliza" if hay_baliza else "Reaparecer desde el inicio"
	%Reaparecer.grab_focus()
