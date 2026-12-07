extends "res://Scripts/Nivel/nivel_base.gd"
var MUNDO: int = 4
var TITULOS: Array[String] = ["Costa contaminada","Amenazas bajo el agua","Kraken Plástico"]
var RUTAS: Array[String] = ["res://Scenes/Mundo4/nivel_1_costa.tscn","res://Scenes/Mundo4/nivel_2_amenazas.tscn","res://Scenes/Mundo4/nivel_3_kraken.tscn"]
var MODOS_LOCAL: Array[String] = ["Limpieza","Sembrador","Riego","Desarmador","Purificador","Red","Hielo"]
@export_range(1, 3) var numero: int = 1
@export var fase_final: int = 2
@export var distancia_camara: float = 1.0
var ataque_reservado_hasta: float = 0.0
var color_ambiente: Tween
var derrota_por_vacio: bool = false
@export_range(512,4096,512) var tamano_sombras: int = 1024
var _sombras_previas: int = 4096
var _sombras_16_previas: bool = true
var fase: int = 1
var objetivos: Array[Node3D] = []
var por_id: Dictionary = {}
var botones: Array[Button] = []
var panel_modos: Control
var recursos: Label
var pendiente: bool = false
var jefe: Node3D
var cp_arena: Node3D
var etiqueta_guia: String = ""
var pausa_guia: float = 0.0
var estacion_actual: Node3D
var cp_final: Node3D

func id_nivel() -> String:
	return "%d-%d" % [MUNDO, numero]
func titulo_nivel() -> String:
	return TITULOS[numero - 1]
func subtitulo_nivel() -> String:
	return "Mundo %d · Nivel %d" % [MUNDO, numero]
func siguiente_nivel() -> String:
	return RUTAS[numero] if numero < 3 else ""
func frase_final() -> String:
	return "Protege el océano: reduce residuos y respeta la fauna." if MUNDO == 4 else "La capa de ozono protege de radiación UV; el calentamiento global se relaciona principalmente con gases de efecto invernadero. El Sol no es el enemigo."

func puede_congelar_agua(punto: Vector3) -> bool:
	if MUNDO != 4 or absf(punto.x) > 13.2 or punto.z < -35.4 or punto.z > 4.6:
		return false
	if numero == 3 and punto.z < -12.0 and por_id.has("ACCESO") and (not bool(por_id["ACCESO"].call("completo")) or por_id.has("AX01") and not bool(por_id["AX01"].call("completo")) or por_id.has("AX02") and not bool(por_id["AX02"].call("completo"))):
		return false
	return true

func _ready() -> void:
	_sombras_previas = int(ProjectSettings.get_setting("rendering/lights_and_shadows/directional_shadow/size",4096))
	_sombras_16_previas = bool(ProjectSettings.get_setting("rendering/lights_and_shadows/directional_shadow/16_bits",true))
	RenderingServer.directional_shadow_atlas_set_size(tamano_sombras,true)
	jefe = get_node_or_null("07_Juego/Jefe")
	cp_arena = get_node_or_null("07_Juego/BalizaArena")
	cp_final = get_node_or_null("07_Juego/BalizaFinal")
	for n in $"07_Juego/Objetivos".get_children():
		var obj := n as Node3D
		if obj == null:
			continue
		var codigo: String = String(obj.get("codigo"))
		assert(not codigo.is_empty() and not por_id.has(codigo), "ID duplicado")
		por_id[codigo] = obj
		objetivos.append(obj)
		obj.set("jugador", jugador)
		obj.set("permiso", _dependencias)
		obj.connect("cambiado", _cambio)
	# La fase se aplica antes de restaurar los datos; el HUD ya existe.
	_aplicar_fase()
	super._ready()
	if distancia_camara != 1.0:
		camara.position = Vector3.UP * 1.4 + (camara.position - Vector3.UP * 1.4) * distancia_camara
		camara.look_at(jugador.global_position + Vector3.UP * 1.4)
	_crear_panel()
	_ajustar_rotulos(self)
	var decoracion := get_node_or_null("Decoracion") as Node3D
	if decoracion != null:
		preload("res://Scripts/Sistemas/Avanzados/decoracion_agrupada.gd").aplicar(decoracion)
	_actualizar_jefe()
	_actualizar_ambiente()

func datos_mision() -> Dictionary:
	var descripcion: Array = []
	if MUNDO == 4:
		descripcion = ["Usa Red para recoger residuos y liberar fauna.", "Las botas crean hielo al caminar sobre agua. Recarga en tierra; E renueva los cruces señalizados.", "Enfría el problema ambiental: recoge, desarma y clasifica."] if numero < 3 else ["Fase 1: retira residuos de brazos y esquiva.", "Fase 2: libera fauna atrapada.", "Fase 3: captura el núcleo y clasifícalo cruzando el hielo hacia la estación flotante."]
	else:
		descripcion = ["Pulsa E en la plataforma de vuelo y estabiliza nodos.", "Recarga energía al aterrizar y evita alertas de peligro.", "Usa las herramientas adecuadas sobre cada objetivo."] if numero < 3 else ["Fase 1: limpia, recoge y clasifica residuos del escudo.", "Fase 2: siembra, riega y estabiliza.", "Fase 3: purifica aire y recoge residuos del agua.", "Fase 4: vuela, evita pulsos y estabiliza los últimos nodos."]
	return {"titulo":titulo_nivel(), "subtitulo":subtitulo_nivel(), "historia":"Recupera el equilibrio ambiental.", "objetivos":descripcion, "consejo":"Q cambia modo; clic/J aplica herramienta; E interactúa. WASD, Espacio y Mayús conservan los controles previos."}

func _crear_panel() -> void:
	panel_modos = hud.get_node("Raiz/PanelHerramientas") as Control
	panel_modos.offset_left = -235.0
	panel_modos.offset_right = -45.0
	var contenedor := hud.get_node("%Herramientas") as VBoxContainer
	var originales: Array = contenedor.get_children()
	var orden: Array[int] = [0, 1, 4, 5, 7]
	var disponibles: Array[int] = []
	for obj in objetivos:
		for modo in obj.call("secuencia"):
			var indice: int = MODOS_LOCAL.find(String(modo))
			if indice >= 0 and not indice in disponibles:
				disponibles.append(indice)
	jugador.set("modos_disponibles", disponibles)
	botones.resize(MODOS_LOCAL.size())
	for i in range(originales.size()):
		var b := originales[i] as Button
		if b == null or i >= orden.size():
			continue
		var indice: int = orden[i]
		b.custom_minimum_size = Vector2(148, 69)
		var ilustracion := b.get_node("Ilustracion") as TextureRect
		ilustracion.offset_top = -32
		ilustracion.offset_bottom = 32
		ilustracion.offset_left = -36
		ilustracion.offset_right = 36
		if indice >= MODOS_LOCAL.size() or not indice in disponibles:
			b.hide()
			b.disabled = true
			continue
		botones[indice] = b
		b.disabled = false
	for indice in [2, 3, 6]:
		if not indice in disponibles:
			continue
		var b := Button.new()
		b.text = MODOS_LOCAL[indice]
		if indice == 2: b.icon = preload("res://Assets/UI/Mundo2/riego.svg")
		if indice == 3: b.icon = preload("res://Assets/UI/Mundo2/desarmador.svg")
		if indice == 6: b.icon = preload("res://Assets/UI/Herramientas/hielo.svg")
		b.expand_icon = true
		b.custom_minimum_size = Vector2(148, 42)
		b.add_theme_font_size_override("font_size", 18)
		b.add_theme_constant_override("icon_max_width", 22)
		b.add_theme_font_override("font", preload("res://Assets/Fonts/Fredoka/Fredoka-SemiBold.ttf"))
		b.add_theme_stylebox_override("pressed", (originales[0] as Button).get_theme_stylebox("pressed"))
		contenedor.add_child(b)
		botones[indice] = b
	for i in range(botones.size()):
		var b: Button = botones[i]
		if b == null:
			continue
		b.disabled = false
		b.toggle_mode = true
		b.focus_mode = Control.FOCUS_NONE
		b.tooltip_text = MODOS_LOCAL[i] + " · Q o clic"
		b.pressed.connect(_seleccionar.bind(i))
	var alto_panel: float = 44.0
	for b in botones:
		if b != null:
			alto_panel += b.custom_minimum_size.y + 5.0
	panel_modos.offset_bottom = panel_modos.offset_top + alto_panel
	recursos = Label.new()
	recursos.add_theme_font_override("font", preload("res://Assets/Fonts/Fredoka/Fredoka-Medium.ttf"))
	recursos.add_theme_font_size_override("font_size", 15)
	var estado := hud.get_node("Raiz/PanelEstado/Columna") as VBoxContainer
	estado.add_child(recursos)
	jugador.connect("modo_local_cambiado", _mostrar_modo)
	if not disponibles.is_empty() and not int(jugador.get("modo_local")) in disponibles:
		jugador.set("modo_local", disponibles[0])
	_mostrar_modo(MODOS_LOCAL[int(jugador.get("modo_local"))])
	panel_modos.show()
	hud.pausa_cambiada.connect(func(p: bool): panel_modos.visible = not p and _empezo and not terminado)

func _ajustar_rotulos(nodo: Node) -> void:
	# Ajuste local: los rótulos compartidos conservan su tamaño en los mundos 1–3.
	if nodo is Label3D:
		var rotulo := nodo as Label3D
		rotulo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		rotulo.font_size = mini(rotulo.font_size, 36)
		rotulo.pixel_size = minf(rotulo.pixel_size, 0.004)
		rotulo.outline_size = mini(rotulo.outline_size, 8)
		if nodo.name == "Inicio":
			# El HUD y la señal de sector ya comunican esta misma instrucción.
			rotulo.hide()
	if nodo is MeshInstance3D:
		var malla := nodo as MeshInstance3D
		if malla.mesh != null and malla.mesh.get_surface_count() == 1:
			var mat := malla.get_active_material(0) as StandardMaterial3D
			if mat != null and mat.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED:
				malla.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for hijo in nodo.get_children():
		_ajustar_rotulos(hijo)

func _actualizar_color_mundo() -> void:
	if _entorno == null: return
	# Colores del arte constantes: la recuperación cambia objetos y agua.
	_entorno.adjustment_enabled = false
	_entorno.fog_enabled = false

func _seleccionar(i: int) -> void:
	if not get_tree().paused and not terminado:
		jugador.call("seleccionar_modo", i)
	_mostrar_modo(MODOS_LOCAL[int(jugador.get("modo_local"))])

func _mostrar_modo(m: String) -> void:
	for i in range(botones.size()):
		if botones[i] != null:
			botones[i].set_pressed_no_signal(MODOS_LOCAL[i] == m)
			var imagen := botones[i].get_node_or_null("Ilustracion") as TextureRect
			if imagen != null:
				imagen.self_modulate = Color.WHITE if MODOS_LOCAL[i] == m else Color(0.72, 0.76, 0.8)

func _process(delta: float) -> void:
	if jefe != null and bool(jefe.get("en_cinematica")):
		return
	if not terminado and jefe != null and _obligatorios_cumplidos() and not bool(jefe.get("cierre")) and not bool(jugador.get("bloqueado")) and not bool(jugador.get("muerto")):
		jefe.call("iniciar_derrota")
		if bool(jefe.get("en_cinematica")):
			return
	ataque_reservado_hasta = maxf(0.0, ataque_reservado_hasta - delta)
	super._process(delta)
	if panel_modos != null:
		panel_modos.visible = _empezo and not terminado and not get_tree().paused and not bool(jugador.get("muerto")) and not bool(jugador.get("bloqueado"))
		recursos.visible = panel_modos.visible
		var lineas: Array[String] = []
		var disponibles: Array = jugador.get("modos_disponibles")
		if 1 in disponibles: lineas.append("Semillas: %d" % int(jugador.get("semillas")))
		if 4 in disponibles: lineas.append("Filtro: %d%% · O₂: %d" % [int(jugador.get("filtro")), Progreso.monedas("oxigeno")])
		if 5 in disponibles: lineas.append("Red: %d%%" % int(jugador.get("red")))
		if MUNDO == 4: lineas.append("Criogenia: %d%% · Calor: %d" % [int(jugador.get("criogenia")), Progreso.monedas("calor")])
		if 7 in disponibles: lineas.append("Estabilizador: %d%%" % int(jugador.get("estabilizacion")))
		recursos.text = "\n".join(lineas)
	if not terminado and not bool(jugador.get("muerto")) and not bool(jugador.get("bloqueado")):
		if jugador.global_position.y < -4.5 and MUNDO == 5:
			derrota_por_vacio = true
			Progreso.borrar_checkpoint(id_nivel())
			Progreso.guardar()
			jugador.set("invulnerable",0.0)
			jugador.call("cancelar_vuelo")
			jugador.call("recibir_danio",int(jugador.get("vida_maxima")),jugador.global_position,"Caíste al vacío. Debes reiniciar el intento.")
		elif jugador.global_position.y < -3.0 and MUNDO == 4:
			jugador.call("recibir_danio",1,jugador.global_position,"Recarga las botas y vuelve al agua desde la costa.")
			if not bool(jugador.get("muerto")):
				jugador.global_position=punto_reaparicion()
				jugador.call("cancelar_vuelo")

		pausa_guia += delta
		if pausa_guia > 0.3:
			pausa_guia = 0.0
			_indicar()

func _dependencias(obj: Node3D) -> bool:
	for id in obj.get("dependencias"):
		if not por_id.has(id) or not bool(por_id[id].call("completo")):
			return false
	return true

func _aplicar_fase() -> void:
	for obj in objetivos:
		var f: int = int(obj.get("fase"))
		obj.call("establecer_fase", f == fase or bool(obj.get("opcional")) and f <= fase or bool(obj.get("transito")))
	_actualizar_jefe()

func _fase_lista() -> bool:
	for obj in objetivos:
		if int(obj.get("fase")) == fase and not bool(obj.get("opcional")) and not bool(obj.get("transito")) and not bool(obj.call("completo")):
			return false
	return true

func _cambio(obj: Node3D) -> void:
	if jefe != null and not bool(obj.get("transito")):
		jefe.call("reaccion")
	if bool(obj.call("completo")) and not bool(obj.get("transito")):
		if MUNDO == 5 and numero == 3 and String(obj.get("codigo")) == "V02" and cp_final != null:
			baliza_actual = cp_final
			cp_final.call("encender",false)
			jugador.call("recargar_todo")
		dar_xp("objetivo/" + String(obj.get("codigo")), 10 if bool(obj.get("opcional")) else 15)
	if not pendiente:
		pendiente = true
		call_deferred("_avanzar_fase_local")

func _avanzar_fase_local() -> void:
	pendiente = false
	if terminado:
		return
	if fase < fase_final and _fase_lista():
		fase += 1
		_aplicar_fase()
		if numero == 3 and cp_arena != null:
			baliza_actual = cp_arena
			if MUNDO == 5 and fase == 4 and cp_final != null and por_id.has("V02") and bool(por_id["V02"].call("completo")):
				baliza_actual = cp_final
			baliza_actual.call("encender", false)
			jugador.call("recargar_todo")
			guardar_checkpoint()
		hud.mostrar_mensaje("Fase %d: continúa con los nuevos objetivos." % fase)
	_actualizar_todo()
	if numero == 3 and baliza_actual != null and not bool(jugador.get("muerto")):
		guardar_checkpoint()

func _obligatorios_cumplidos() -> bool:
	for obj in objetivos:
		if not bool(obj.get("opcional")) and not bool(obj.get("transito")) and not bool(obj.call("completo")):
			return false
	return not objetivos.is_empty()

func _secundarios_cumplidos() -> bool:
	for obj in objetivos:
		if bool(obj.get("opcional")) and not bool(obj.get("transito")) and not bool(obj.call("completo")):
			return false
	return super._secundarios_cumplidos() and clasificados >= _residuos_extra_totales()

func _tareas_extra() -> Array:
	var hechas: int = 0
	var total: int = 0
	for obj in objetivos:
		if bool(obj.get("transito")):
			continue
		total += 1
		if bool(obj.call("completo")):
			hechas += 1
	return [hechas, total]

func _residuos_extra_totales() -> int:
	var total: int = 0
	for obj in objetivos:
		if not String(obj.get("residuo_tipo")).is_empty():
			total += 1
	return total

func _abrir_clasificacion(est: Node3D) -> void:
	estacion_actual = est
	# El núcleo de Kraken debe llegar a la estación flotante, no a la playa.
	if MUNDO == 4 and numero == 3 and String(est.name) != "ReciclajeFlotante":
		for item in jugador.get("inventario"):
			if String(item.get("id","")) == id_nivel() + "/material/N01":
				hud.mostrar_mensaje("Lleva el núcleo a la estación flotante mediante el camino de hielo.")
				return
	super._abrir_clasificacion(est)

func _al_clasificar_nivel(item: Dictionary) -> void:
	for obj in objetivos:
		obj.call("clasificar_material", String(item.get("id", "")))

func _texto_progreso() -> String:
	var t: Array = _tareas_extra()
	return "Objetivos %d/%d · Fase %d/%d" % [t[0], t[1], fase, fase_final]

func _lista_objetivos() -> Array:
	var lista: Array = []
	for obj in objetivos:
		if bool(obj.get("transito")) or int(obj.get("fase")) > fase:
			continue
		lista.append([String(obj.call("nombre_jugable")) + " · " + ("Restaurado" if bool(obj.call("completo")) else String(obj.call("modo_requerido"))) + (" (opcional)" if bool(obj.get("opcional")) else ""), bool(obj.call("completo"))])
	return lista

func _definir_pasos() -> Array:
	return [{"id":"recuperar","objetivo":"Restaura la zona","indicacion":"Q: modo · clic: herramienta · E: interacción","cumplido":_obligatorios_cumplidos,"guia":_guia_local},{"id":"salir","objetivo":"Alcanza la salida","indicacion":"Sigue la bandera verde","cumplido":func(): return terminado,"guia":func(): return salida}]

func _sector(p: Vector3) -> int:
	if MUNDO == 4:
		if numero == 1: return 0
		return 0 if p.z > -10.6 else (1 if p.z > -24.0 else 2)
	return 0 if p.z > -9.0 else (1 if p.z > -22.0 else 2)

func _recarga_local(modo: String) -> Node3D:
	var opciones: Array = []
	for b in balizas:
		if not bool(b.get("activa")) and _sector(b.global_position) == _sector(jugador.global_position):
			opciones.append(b)
	if modo in ["Limpieza", "Riego", "Desarmador"]:
		for e in estaciones:
			if bool(e.get("recarga_habilitada")) and _sector(e.global_position) == _sector(jugador.global_position):
				opciones.append(e)
	else:
		for e in get_tree().get_nodes_in_group("recarga_avanzada"):
			if is_ancestor_of(e) and _sector(e.global_position) == _sector(jugador.global_position) and bool(e.call("_entrega", {"Hielo":"criogenia", "Red":"red", "Purificador":"filtro", "Sembrador":"semillas", "Estabilizador":"estabilizacion"}.get(modo, "energia"))):
				opciones.append(e)
	return mas_cercano(opciones)

func _ruta_hacia(elegido: Node3D) -> Node3D:
	if elegido == null:
		return null
	# La costa del primer nivel es un solo sector, pero también requiere botas.
	# No guiar hacia un residuo flotante sin reserva para llegar y regresar.
	if MUNDO==4 and elegido.has_method("modo_requerido") and String(elegido.call("modo_requerido"))!="Hielo" and float(jugador.get("criogenia"))<15.0:
		var q:=PhysicsRayQueryParameters3D.create(elegido.global_position+Vector3.UP*2,elegido.global_position+Vector3.DOWN,1)
		q.exclude=[jugador.get_rid()]
		var apoyo:=get_world_3d().direct_space_state.intersect_ray(q)
		if apoyo.is_empty() or (apoyo.get("collider") as Node).is_in_group("hielo_botas"):
			var reserva: Node3D=_recarga_local("Hielo")
			if reserva!=null:return reserva
	var desde: int = _sector(jugador.global_position)
	var hasta: int = _sector(elegido.global_position)
	if desde == hasta:
		return elegido
	if MUNDO == 4 and absi(hasta - desde) == 1 and puede_congelar_agua(elegido.global_position):
		var d: Vector3 = elegido.global_position - jugador.global_position
		var costo_estimado: float = ceilf(Vector2(d.x, d.z).length() / 1.6) * 3.0 + 6.0
		if float(jugador.get("criogenia")) >= costo_estimado:
			# Con suministros suficientes, las botas permiten navegar el agua libre.
			return elegido
	var prefijo: String = "H" if MUNDO == 4 else "V"
	var ruta: String = prefijo + ("01" if desde == 0 or (desde == 1 and hasta == 0) else "02") + ("R" if hasta < desde else "")
	var cruce: Node3D = por_id.get(ruta) as Node3D
	if cruce == null:
		return elegido
	if MUNDO == 4:
		var inverso: String = ruta.trim_suffix("R") if ruta.ends_with("R") else ruta + "R"
		var regreso: Node3D = por_id.get(inverso) as Node3D
		if float(cruce.get("hielo_t")) > 0.0 or (regreso != null and float(regreso.get("hielo_t")) > 0.0):
			# Si se busca una isla más allá de la inmediata, no saltar un cruce.
			if absi(hasta - desde) > 1:
				return cruce
			return elegido
		if not bool(jugador.call("tiene_municion_para", "Hielo")):
			return _recarga_local("Hielo")
	if MUNDO == 5 and float(jugador.get("energia")) < 30.0:
		return cruce
	if not bool(cruce.get("habilitado")) and not bool(cruce.call("completo")):
		return null
	if not _dependencias(cruce):
		return null
	return cruce

func _estacion_material() -> Node3D:
	if MUNDO == 4 and numero == 3:
		for item in jugador.get("inventario"):
			if String(item.get("id", "")) == id_nivel() + "/material/N01":
				return get_node("07_Juego/ReciclajeFlotante")
	var locales: Array = []
	for e in estaciones:
		if _sector(e.global_position) == _sector(jugador.global_position):
			locales.append(e)
	return mas_cercano(locales) if not locales.is_empty() else estacion_cercana()

func _guia_local() -> Node3D:
	var pendientes: Array = []
	var opcionales: Array = []
	for obj in objetivos:
		if not bool(obj.get("habilitado")) or bool(obj.get("transito")) or bool(obj.call("completo")):
			continue
		var lista: Array = opcionales if bool(obj.get("opcional")) else pendientes
		if not _dependencias(obj):
			# Un aterrizaje pendiente es parte del recorrido, no un objetivo sin guía.
			for id in obj.get("dependencias"):
				var cruce: Node3D=por_id.get(id)
				if cruce!=null and String(cruce.get("tipo"))=="vuelo" and not bool(cruce.call("completo")) and _dependencias(cruce):lista.append(cruce)
			continue
		if String(obj.call("modo_requerido")) == "Clasificar":
			var estacion: Node3D = _estacion_material()
			if estacion != null: lista.append(estacion)
		else:
			lista.append(obj)
	var inventario: Array = jugador.get("inventario")
	if bool(jugador.call("inventario_lleno")) or (pendientes.is_empty() and not inventario.is_empty()):
		return _ruta_hacia(_estacion_material())
	if pendientes.is_empty():
		pendientes = opcionales
	var locales: Array = pendientes.filter(func(n): return _sector(n.global_position) == _sector(jugador.global_position))
	var elegido: Node3D = mas_cercano(locales if not locales.is_empty() else pendientes)
	if elegido == null:
		return null
	var ruta: Node3D = _ruta_hacia(elegido)
	if ruta != elegido:
		return ruta
	if elegido.has_method("modo_requerido"):
		var modo: String = elegido.call("modo_requerido")
		if modo not in ["Vuelo", "Clasificar", ""] and not bool(jugador.call("tiene_municion_para", modo)):
			return _recarga_local(modo)
	return elegido

func _objetivo_guia() -> Node3D:
	if terminado:
		return null
	var pendiente_actual: Node3D = _guia_local()
	if pendiente_actual != null:
		return pendiente_actual
	if _obligatorios_cumplidos():
		for e in ecodatos:
			if is_instance_valid(e) and e.is_visible_in_tree() and not Progreso.tiene_ecodato(String(e.get("id_objeto"))):
				var ruta: Node3D = _ruta_hacia(e)
				if ruta != null: return ruta
		return _ruta_hacia(salida)
	return null

func _indicar() -> void:
	if terminado:
		return
	var obj: Node3D = _objetivo_guia()
	if obj == null:
		return
	var texto: String = "Pulsa E para recargar o clasificar."
	var nombre: String = "Punto de suministros"
	if obj.has_method("nombre_jugable"): nombre = obj.call("nombre_jugable")
	elif obj == salida:
		nombre = "Salida del nivel"
		texto = "Puedes seguir explorando antes de salir."
	elif obj.is_in_group("ecodato"):
		nombre = "EcoDato pendiente"
		texto = "Acércate para recogerlo."
	elif obj.is_in_group("estacion"): nombre = "Estación de reciclaje"
	elif obj.is_in_group("baliza"): nombre = "Baliza de recuperación"
	var clave: String = String(obj.name)
	if obj.has_method("modo_requerido"):
		var modo: String = obj.call("modo_requerido")
		clave += modo
		texto = "E para iniciar el vuelo (30 energía)" if modo == "Vuelo" else ("Hielo: pulsa E o usa el modo Hielo; cruza antes de que se derrita." if modo == "Hielo" else "Selecciona " + modo + " con Q y apunta con clic.")
		if MUNDO == 4 and _sector(obj.global_position) != _sector(jugador.global_position) and modo != "Hielo":
			texto = "Cruza con botas criogénicas y usa " + modo + "."
	if clave != etiqueta_guia:
		etiqueta_guia = clave
		hud.set_paso(fase, fase_final, "Fase %d · %s" % [fase, nombre], texto)

func _actualizar_todo() -> void:
	super._actualizar_todo()
	_actualizar_acceso()
	etiqueta_guia = ""
	_indicar()
	_actualizar_jefe()
	_actualizar_ambiente()

func _actualizar_ambiente() -> void:
	var agua := get_node_or_null("AmbienteVisual") as MeshInstance3D
	if agua != null:
		var mat := agua.material_override as StandardMaterial3D
		if mat != null:
			mat.albedo_color = Color(0.19, 0.40, 0.41).lerp(Color(0.12, 0.68, 0.86), float(_porcentaje_restauracion()) / 100.0)
		elif agua.material_override is ShaderMaterial:
			(agua.material_override as ShaderMaterial).set_shader_parameter("restauracion", float(_porcentaje_restauracion()) / 100.0)
	var cambios := get_node_or_null("Decoracion/Restaurado") as Node3D
	if cambios != null:
		cambios.visible = _obligatorios_cumplidos()
	var deco := get_node_or_null("Decoracion") as Node3D
	if MUNDO == 4 and deco != null and cambios != null:
		for i in range(7):
			var coral := deco.get_node_or_null("Coral%d" % i) as Node3D
			var sano := cambios.get_node_or_null("CoralSano%d" % i) as Node3D
			if coral != null and sano != null:
				var verde: bool = _porcentaje_restauracion() >= (i+1)*10 or _obligatorios_cumplidos()
				coral.visible = not verde
				sano.visible = verde
		cambios.show()
		var hito := cambios.get_node_or_null("RecuperacionMarina") as Node3D
		if hito != null: hito.visible = _porcentaje_restauracion() >= 75
	if deco != null:
		for zona in deco.get_children():
			if not zona.has_meta("objetivos"): continue
			var recuperada: bool = true
			for id in zona.get_meta("objetivos"):
				recuperada = recuperada and por_id.has(id) and bool(por_id[id].call("completo"))
			zona.visible = not recuperada
	if MUNDO == 5 and _entorno != null:
		_entorno.background_color = Color(0.12,0.38,0.75).lerp(Color(0.18,0.53,0.88), float(_porcentaje_restauracion())/100.0)

func _actualizar_acceso() -> void:
	for puerta in get_tree().get_nodes_in_group("compuerta_avanzada"):
		if is_ancestor_of(puerta):
			puerta.call("actualizar", fase, por_id)
	if numero != 3:
		return
	var acceso := get_node_or_null("07_Juego/BarreraAcceso") as Node3D
	if acceso != null and not acceso.has_method("actualizar"):
		var id: String = "ACCESO" if MUNDO == 4 else "R01"
		var obj: Node = por_id.get(id)
		var abierto: bool = obj != null and bool(obj.call("completo"))
		acceso.visible = not abierto
		(acceso.get_node("Colision") as CollisionShape3D).set_deferred("disabled", abierto)
	var final := get_node_or_null("07_Juego/BarreraFinal") as Node3D
	if final != null and not final.has_method("actualizar"):
		final.visible = fase < 4
		(final.get_node("Colision") as CollisionShape3D).set_deferred("disabled", fase >= 4)

## Una anticipación a la vez y una pausa real entre impactos ambientales.
func reservar_ataque(segundos: float) -> bool:
	if ataque_reservado_hasta > 0.0:
		return false
	ataque_reservado_hasta = segundos
	return true

func _actualizar_jefe() -> void:
	if jefe != null:
		jefe.call("actualizar", fase, _obligatorios_cumplidos(), por_id)
	if numero == 3 and not terminado:
		var total: int = 0
		var faltan: int = 0
		for obj in objetivos:
			if not bool(obj.get("transito")) and not bool(obj.get("opcional")):
				var pasos_obj: int = (obj.call("secuencia") as Array).size()
				total += pasos_obj
				faltan += maxi(0, pasos_obj - int(obj.get("estado")))
		hud.mostrar_barra_jefe("Contaminación marina" if MUNDO == 4 else "Desequilibrio atmosférico", float(faltan), float(maxi(1,total)), "Fase %d/%d" % [fase, fase_final])
	elif terminado:
		hud.ocultar_barra_jefe()

func _estado_extra() -> Dictionary:
	var estados: Dictionary = {}
	for obj in objetivos:
		estados[String(obj.get("codigo"))] = int(obj.get("estado"))
	return {"fase":fase, "objetivos":estados, "modo":int(jugador.get("modo_local")), "jefe_presentado":jefe != null and bool(jefe.get("presentado")), "jefe_cierre":jefe != null and bool(jefe.get("cierre")) and not bool(jefe.get("en_cinematica"))}

func _restaurar_extra(datos: Dictionary) -> void:
	if jefe != null:
		jefe.set("presentado", bool(datos.get("jefe_presentado", false)))
		jefe.set("cierre", bool(datos.get("jefe_cierre", false)))
	fase = clampi(int(datos.get("fase",1)),1,fase_final)
	var estados: Dictionary = datos.get("objetivos", {})
	for obj in objetivos:
		obj.call("restaurar", int(estados.get(String(obj.get("codigo")),0)))
	_aplicar_fase()
	jugador.set("modo_local", clampi(int(datos.get("modo",0)),0,MODOS_LOCAL.size()-1))

func _preparar_ecodatos() -> void:
	super._preparar_ecodatos()
	for n in get_tree().get_nodes_in_group("moneda"):
		if is_ancestor_of(n) and String(n.get("id_objeto")) in Progreso.datos.get("monedas_mundos_avanzados", []):
			n.call("retirar", false)

func _al_recolectar(objeto: Node3D) -> void:
	if String(objeto.get("clase")) == "moneda":
		var id: String = String(objeto.get("id_objeto"))
		var previas: Array = Progreso.datos.get("monedas_mundos_avanzados", [])
		if id in previas:
			Progreso.sumar_monedas(String(objeto.get("tipo_moneda")), -1)
		else:
			previas.append(id)
			Progreso.datos["monedas_mundos_avanzados"] = previas
		Progreso.guardar()
	super._al_recolectar(objeto)
	if baliza_actual != null and numero == 3:
		guardar_checkpoint()

func _al_activar_baliza(b: Node3D) -> void:
	# Conserva progreso de fase, incluso si el jugador regresa a la estación inicial.
	if numero == 3 and fase > 1 and baliza_actual != null and b != cp_arena and b != cp_final:
		guardar_checkpoint()
		hud.mostrar_mensaje("Recarga completa. Se conserva la baliza de la fase.")
		return
	super._al_activar_baliza(b)

func _reaparecer() -> void:
	Progreso.reanudar_desde_baliza = not derrota_por_vacio and not Progreso.checkpoint_de(id_nivel()).is_empty()
	get_tree().paused = false
	get_tree().reload_current_scene()

func _repetir() -> void:
	Progreso.borrar_checkpoint(id_nivel())
	Progreso.guardar()
	super._repetir()

func terminar_nivel(_xp_cierre: int = -1) -> void:
	if terminado or not _obligatorios_cumplidos():
		return
	if jefe != null and (not bool(jefe.get("cierre")) or bool(jefe.get("en_cinematica"))):
		return
	terminado = true
	paso = pasos.size()
	_actualizar_todo()
	flecha.hide()
	marcador.hide()
	faro.hide()
	hud.set_indicador_borde(false)
	hud.set_distancia_objetivo(-1.0)
	hud.ocultar_barra_jefe()
	Sonidos.reproducir("victoria")
	dar_xp("completar", Progreso.XP["nivel_jefe"] if numero == 3 else Progreso.XP["nivel"])
	var restauracion: int = _porcentaje_restauracion()
	var medallas: Array = [true, restauracion >= 75, _secundarios_cumplidos()]
	Progreso.registrar_resultado(id_nivel(), medallas, restauracion, materiales)
	jugador.call("celebrar")
	await get_tree().create_timer(2.8).timeout
	hud.mostrar_victoria({"xp_ganada":xp_nivel,"xp_total":Progreso.xp_total(),"medallas":medallas,"restauracion":restauracion,"materiales":materiales,"frase":frase_final(),"siguiente_disponible":numero < 3 or MUNDO == 4,"xp_faltante":0,"hay_siguiente":numero < 3 or MUNDO == 4})

func _ir_siguiente() -> void:
	get_tree().paused = false
	if numero < 3 and bool(Progreso.info_nivel(id_nivel()).get("completado",false)):
		Progreso.reanudar_desde_baliza = false
		get_tree().change_scene_to_file(siguiente_nivel())
	elif MUNDO == 4 and numero == 3 and bool(Progreso.info_nivel(id_nivel()).get("completado", false)):
		get_tree().change_scene_to_file("res://Scenes/Mundo5/seleccion_desarrollo.tscn")
	else:
		_volver_niveles()

func _volver_niveles() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://Scenes/Mundo%d/seleccion_desarrollo.tscn" % MUNDO)

func _exit_tree() -> void:
	# La calidad local no se filtra a la campaña ni modifica project.godot.
	RenderingServer.directional_shadow_atlas_set_size(_sombras_previas,_sombras_16_previas)

func _al_ser_derrotado() -> void:
	if not derrota_por_vacio:
		super._al_ser_derrotado()
		return
	Sonidos.reproducir("derrota")
	await get_tree().create_timer(0.8).timeout
	hud.mostrar_derrota(false)

func _reiniciar_desde_baliza() -> void:
	if derrota_por_vacio:
		Progreso.reanudar_desde_baliza=false
		get_tree().paused=false
		get_tree().reload_current_scene()
	else: super._reiniciar_desde_baliza()
