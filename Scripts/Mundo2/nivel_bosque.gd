extends "res://Scripts/Nivel/nivel_base.gd"
const REGLAS = preload("res://Scripts/Mundo2/reglas_bosque.gd")
const ICONOS_MODO: Array[Texture2D] = [
	preload("res://Assets/UI/Mundo2/limpieza.svg"),
	preload("res://Assets/UI/Mundo2/sembrador.svg"),
	preload("res://Assets/UI/Mundo2/riego.svg"),
	preload("res://Assets/UI/Mundo2/desarmador.svg"),
]
const RESIDUO = preload("res://Scenes/Objetos/residuo.tscn")
const RUTAS = ["res://Scenes/Mundo2/nivel_1_raices.tscn", "res://Scenes/Mundo2/nivel_2_incendios.tscn", "res://Scenes/Mundo2/nivel_3_tronchador.tscn"]
const TITULOS = ["Raíces en peligro", "Incendios en la arboleda", "Tronchador"]
@export_range(1, 3) var numero: int = 1
var fase: int = 1
var fase_maxima: int = 2
var objetivos_bosque: Array[Node3D] = []
var por_codigo: Dictionary = {}
var salvamento: Dictionary = {}
var botones_modo: Array[Button] = []
var arena: Node3D
var actualizacion_pendiente: bool = false
var clave_guia: String = ""
var tiempo_guia: float = 0.0

func id_nivel() -> String:
	return "2-%d" % numero
func titulo_nivel() -> String:
	return TITULOS[numero - 1]
func subtitulo_nivel() -> String:
	return "Mundo 2 · Nivel %d" % numero
func frase_final() -> String:
	return "Proteger los bosques requiere prevenir daños y recuperar la vegetación."
func siguiente_nivel() -> String:
	return RUTAS[numero] if numero < 3 else ""

func _ready() -> void:
	fase = 0 if numero == 3 else 1
	fase_maxima = 3 if numero == 3 else 2
	arena = get_node_or_null("07_Juego/BalizaArena") as Node3D
	for obj in $"07_Juego/Objetivos".get_children():
		if not obj.has_method("recibir_herramienta"):
			continue
		var n := obj as Node3D
		var codigo: String = String(n.get("codigo"))
		assert(not codigo.is_empty() and not por_codigo.has(codigo), "ID forestal duplicado")
		por_codigo[codigo] = n
		objetivos_bosque.append(n)
		n.set("jugador", jugador)
		n.set("permiso", _dependencias_cumplidas)
		n.connect("cambiado", _al_cambiar_bosque)
		n.connect("aviso_incendio", _al_incendiar)
		n.connect("aviso_corte", _al_cortar)
	_aplicar_fase()
	super._ready()
	_crear_selector_modos()
	_actualizar_barra()
	_actualizar_sectores()
	_actualizar_escudo()

func datos_mision() -> Dictionary:
	var objetivos: Array = []
	match numero:
		1: objetivos = ["Siembra y riega en la zona segura.", "Enfría y desarma las cortadoras.", "Recupera los árboles y alcanza la salida."]
		2: objetivos = ["Apaga incendios con riego.", "Enfría y desarma las máquinas.", "Reforesta y alcanza la salida."]
		3: objetivos = ["Protege árboles jóvenes e inutiliza brazos.", "Apaga incendios y desarma lanzadores.", "Planta y riega para exponer el núcleo."]
	return {"titulo": titulo_nivel(), "subtitulo": subtitulo_nivel(), "historia": "Detén las máquinas y devuelve vida al bosque.", "objetivos": objetivos, "consejo": "Q cambia el modo; clic usa la herramienta; E activa balizas y estaciones. Sigue la guía amarilla."}

func _crear_selector_modos() -> void:
	var panel := PanelContainer.new()
	panel.name = "ModosBosque"
	hud.add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	panel.offset_left = -350
	panel.offset_right = 350
	panel.offset_top = -66
	panel.offset_bottom = -16
	var fila := HBoxContainer.new()
	fila.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(fila)
	for i in range(REGLAS.MODOS.size()):
		var b := Button.new()
		b.text = REGLAS.MODOS[i]
		b.icon = ICONOS_MODO[i]
		b.expand_icon = false
		b.custom_minimum_size = Vector2(148, 44)
		b.focus_mode = Control.FOCUS_NONE
		b.toggle_mode = true
		b.pressed.connect(_seleccionar_modo.bind(i))
		fila.add_child(b)
		botones_modo.append(b)
	jugador.connect("modo_forestal_cambiado", _mostrar_modo)
	_mostrar_modo(REGLAS.MODOS[int(jugador.get("modo_forestal"))])
	panel.process_mode = Node.PROCESS_MODE_ALWAYS
	panel.visible = false
	hud.pausa_cambiada.connect(func(pausado: bool): panel.visible = not pausado and not terminado)
	hud.mision_cerrada.connect(func(): panel.show())

func _seleccionar_modo(indice: int) -> void:
	if not get_tree().paused:
		jugador.call("seleccionar_modo", indice)
	_mostrar_modo(REGLAS.MODOS[int(jugador.get("modo_forestal"))])

func _mostrar_modo(nombre: String) -> void:
	for i in range(botones_modo.size()):
		botones_modo[i].set_pressed_no_signal(REGLAS.MODOS[i] == nombre)

func _process(delta: float) -> void:
	super._process(delta)
	var panel := hud.get_node_or_null("ModosBosque") as Control
	if panel != null:
		panel.visible = not get_tree().paused and not terminado and not bool(jugador.get("muerto")) and not bool(jugador.get("bloqueado"))
	tiempo_guia += delta
	if tiempo_guia >= 0.25 and not terminado:
		tiempo_guia = 0.0
		_refrescar_indicacion()
	if not terminado and jugador.global_position.y < -8.0 and not bool(jugador.get("muerto")):
		jugador.call("recibir_danio", 5, jugador.global_position, "Regresa a la ruta segura.")
		if not bool(jugador.get("muerto")):
			jugador.global_position = punto_reaparicion()

func _dependencias_cumplidas(objetivo: Node3D) -> bool:
	for id in objetivo.get("dependencias"):
		if not por_codigo.has(id) or not bool(por_codigo[id].call("completo")):
			return false
	return true

func _aplicar_fase() -> void:
	for obj in objetivos_bosque:
		var f: int = int(obj.get("fase"))
		obj.call("establecer_fase", f == fase or (bool(obj.get("opcional")) and f <= fase))
	var cuerpo := get_node_or_null("07_Juego/CuerpoTronchador") as Node3D
	if cuerpo != null:
		cuerpo.visible = fase > 0
		var colision := cuerpo.get_node_or_null("CuerpoFisico/Forma") as CollisionShape3D
		if colision != null:
			colision.set_deferred("disabled", fase == 0)
		var etiqueta := cuerpo.get_node_or_null("Estado") as Label3D
		if etiqueta != null:
			etiqueta.text = "TRONCHADOR · FASE %d/3\nModelo provisional" % fase

func _fase_lista() -> bool:
	for obj in objetivos_bosque:
		if int(obj.get("fase")) == fase and not bool(obj.get("opcional")) and not bool(obj.call("completo")):
			return false
	return true

func _al_cambiar_bosque(obj: Node3D, completado: bool) -> void:
	if completado:
		var id: String = String(obj.get("codigo"))
		dar_xp("bosque/" + id, 10 if bool(obj.get("opcional")) else 15)
		if _da_material(obj):
			_generar_material(obj)
	if not actualizacion_pendiente:
		actualizacion_pendiente = true
		call_deferred("_actualizar_fase")

func _da_material(obj: Node3D) -> bool:
	return String(obj.get("tipo")) in ["cortadora", "incendiaria", "brazo", "lanzador", "nucleo"]

func _generar_material(obj: Node3D) -> void:
	var id: String = id_nivel() + "/material/" + String(obj.get("codigo"))
	if id in recogidos or salvamento.has(id):
		return
	var r := RESIDUO.instantiate() as Node3D
	r.set("id_residuo", id)
	r.set("tipo", "tapa_metal")
	r.position = juego.to_local(obj.global_position + Vector3(0.9, 0.15, 1.2))
	juego.add_child(r)
	salvamento[id] = r

func _al_incendiar(obj: Node3D) -> void:
	if int(obj.get("estado")) != 0 or not bool(obj.get("habilitado")):
		return
	for id in obj.get("dependencias"):
		var f: Node3D = por_codigo.get(id) as Node3D
		if f != null and String(f.get("tipo")) == "fuego":
			f.call("reencender")
			break

func _al_cortar(obj: Node3D) -> void:
	var cercano: Node3D
	var distancia: float = INF
	for arbol in objetivos_bosque:
		if String(arbol.get("tipo")) in ["joven", "plantar"] and bool(arbol.get("habilitado")) and not bool(arbol.call("completo")):
			var d: float = arbol.global_position.distance_to(obj.global_position)
			if d < distancia:
				cercano = arbol
				distancia = d
	if cercano != null and distancia <= 6.5:
		cercano.call("recibir_corte")

func _actualizar_fase() -> void:
	actualizacion_pendiente = false
	if terminado:
		return
	if fase < fase_maxima and _fase_lista():
		fase += 1
		_aplicar_fase()
		if numero == 3 and arena != null:
			Sonidos.reproducir("rugido_basuron", -10.0, 0.75)
			baliza_actual = arena
			arena.call("encender", false)
			jugador.call("recargar", 1000.0)
			guardar_checkpoint()
			hud.mostrar_mensaje("Fase %d: progreso guardado." % fase, 3.0)
		else:
			hud.mostrar_mensaje("¡Bien! Continúa al siguiente sector.", 3.0)
	_actualizar_todo()
	_actualizar_barra()
	_actualizar_sectores()
	_actualizar_escudo()

func _definir_pasos() -> Array:
	return [{"id":"bosque", "objetivo":"Restaura el bosque", "indicacion":"Q cambia de modo. Apunta y usa clic.", "cumplido":_obligatorios_cumplidos, "guia":_guia_bosque},
		{"id":"salida", "objetivo":"Alcanza la salida", "indicacion":"Sigue la bandera verde.", "cumplido":func(): return terminado, "guia":func(): return salida}]

func _guia_bosque() -> Node3D:
	if float(jugador.get("carga")) < float(jugador.get("costo_disparo")):
		var recargas: Array = estaciones.duplicate()
		recargas.append_array(balizas)
		return mas_cercano(recargas)
	var pendientes: Array = []
	for obj in objetivos_bosque:
		if bool(obj.get("habilitado")) and not bool(obj.get("opcional")) and not bool(obj.call("completo")) and _dependencias_cumplidas(obj):
			pendientes.append(obj)
	return mas_cercano(pendientes)

func _obligatorios_cumplidos() -> bool:
	for obj in objetivos_bosque:
		if not bool(obj.get("opcional")) and not bool(obj.call("completo")):
			return false
	return not objetivos_bosque.is_empty()

func _secundarios_cumplidos() -> bool:
	for obj in objetivos_bosque:
		if bool(obj.get("opcional")) and not bool(obj.call("completo")):
			return false
	for ed in ecodatos:
		if not Progreso.tiene_ecodato(String(ed.get("id_objeto"))):
			return false
	return clasificados >= _residuos_extra_totales()

func _texto_progreso() -> String:
	var hechos: int = 0
	var total: int = 0
	for obj in objetivos_bosque:
		if not bool(obj.get("opcional")):
			total += 1
			if bool(obj.call("completo")):
				hechos += 1
	return "Objetivos %d/%d · Sector %d/%d" % [hechos, total, maxi(1, fase), fase_maxima]

func _lista_objetivos() -> Array:
	var lista: Array = []
	for obj in objetivos_bosque:
		if int(obj.get("fase")) > fase:
			continue
		var tipo: String = String(obj.get("tipo"))
		var texto: String = {"plantar":"Sembrar y regar", "joven":"Proteger árbol", "fuego":"Apagar fuego", "cortadora":"Desarmar cortadora", "incendiaria":"Desarmar incendiaria", "brazo":"Inutilizar brazo", "lanzador":"Desarmar lanzador", "nucleo":"Desactivar núcleo"}.get(tipo, tipo)
		lista.append([texto + " · " + String(obj.get("codigo")) + (" (opcional)" if bool(obj.get("opcional")) else ""), bool(obj.call("completo"))])
	lista.append(["Clasificar materiales recuperados (opcional)", clasificados >= _residuos_extra_totales()])
	return lista

func _tareas_extra() -> Array:
	var hechas: int = 0
	for obj in objetivos_bosque:
		if bool(obj.call("completo")):
			hechas += 1
	return [hechas, objetivos_bosque.size()]

func _residuos_extra_totales() -> int:
	var total: int = 0
	for obj in objetivos_bosque:
		if _da_material(obj):
			total += 1
	return total

func _actualizar_todo() -> void:
	super._actualizar_todo()
	if not _obligatorios_cumplidos():
		var objetivo: String = "Restaura el sector %d" % maxi(1, fase)
		if numero == 3:
			objetivo = ["Prepárate para Tronchador", "Protege árboles y desarma brazos", "Apaga incendios y desarma lanzadores", "Reforesta para exponer el núcleo"][fase]
		hud.set_paso(maxi(1, fase), fase_maxima, objetivo, "Q: modo · Clic: herramienta · E: interacción")
	clave_guia = ""
	_refrescar_indicacion()
	_actualizar_sectores()
	_actualizar_escudo()

func _actualizar_barra() -> void:
	if numero != 3 or fase == 0 or terminado:
		hud.ocultar_barra_jefe()
		return
	var total: int = 0
	var pendientes: int = 0
	for obj in objetivos_bosque:
		if int(obj.get("fase")) > 0 and not bool(obj.get("opcional")):
			total += 1
			if not bool(obj.call("completo")):
				pendientes += 1
	hud.mostrar_barra_jefe("Tronchador · daño forestal", float(pendientes), float(maxi(1, total)), "Fase %d/3" % fase)

func _estado_extra() -> Dictionary:
	var estados: Dictionary = {}
	var danos: Dictionary = {}
	for obj in objetivos_bosque:
		estados[String(obj.get("codigo"))] = int(obj.get("estado"))
		danos[String(obj.get("codigo"))] = bool(obj.get("arbol_danado"))
	return {"fase_bosque": fase, "objetivos_bosque": estados, "danos_bosque": danos, "modo_forestal": int(jugador.get("modo_forestal"))}

func _restaurar_extra(estado: Dictionary) -> void:
	fase = clampi(int(estado.get("fase_bosque", 0 if numero == 3 else 1)), 0 if numero == 3 else 1, fase_maxima)
	var estados: Dictionary = estado.get("objetivos_bosque", {})
	var danos: Dictionary = estado.get("danos_bosque", {})
	for obj in objetivos_bosque:
		var codigo: String = String(obj.get("codigo"))
		obj.call("restaurar", int(estados.get(codigo, 0)), bool(danos.get(codigo, false)))
		if bool(obj.call("completo")) and _da_material(obj):
			_generar_material(obj)
	_aplicar_fase()
	jugador.set("modo_forestal", clampi(int(estado.get("modo_forestal", 0)), 0, 3))
	jugador.call("recargar", 1000.0)
	_actualizar_sectores()
	_actualizar_escudo()

func _preparar_ecodatos() -> void:
	super._preparar_ecodatos()
	var monedas_previas: Array = Progreso.datos.get("m2_monedas_recogidas", [])
	for r in get_tree().get_nodes_in_group("moneda"):
		if is_ancestor_of(r) and String(r.get("id_objeto")) in monedas_previas:
			r.call("retirar", false)

func _al_recolectar(obj: Node3D) -> void:
	if String(obj.get("clase")) == "moneda":
		var id: String = String(obj.get("id_objeto"))
		var previas: Array = Progreso.datos.get("m2_monedas_recogidas", [])
		if id in previas:
			Progreso.sumar_monedas(String(obj.get("tipo_moneda")), -1)
		else:
			previas.append(id)
			Progreso.datos["m2_monedas_recogidas"] = previas
		Progreso.guardar()
	super._al_recolectar(obj)

func _reaparecer() -> void:
	Progreso.reanudar_desde_baliza = baliza_actual != null and not Progreso.checkpoint_de(id_nivel()).is_empty()
	get_tree().paused = false
	get_tree().reload_current_scene()

func _repetir() -> void:
	Progreso.borrar_checkpoint(id_nivel())
	Progreso.guardar()
	super._repetir()

func _florecer() -> void:
	if _entorno != null:
		_entorno.adjustment_enabled = true
		_entorno.adjustment_saturation = 1.1
		_entorno.fog_density = 0.0
	var cuerpo := get_node_or_null("07_Juego/CuerpoTronchador") as Node3D
	if cuerpo != null:
		var etiqueta := cuerpo.get_node_or_null("Estado") as Label3D
		if etiqueta != null:
			etiqueta.text = "TRONCHADOR INACTIVO"

func terminar_nivel(_xp_cierre: int = -1) -> void:
	if terminado or not _obligatorios_cumplidos():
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
	_florecer()
	jugador.call("celebrar")
	await get_tree().create_timer(2.8).timeout
	hud.mostrar_victoria({"xp_ganada":xp_nivel, "xp_total":Progreso.xp_total(), "medallas":medallas, "restauracion":restauracion, "materiales":materiales, "frase":frase_final(), "siguiente_disponible":numero < 3, "xp_faltante":0, "hay_siguiente":numero < 3})

func _ir_siguiente() -> void:
	if numero < 3 and bool(Progreso.info_nivel(id_nivel()).get("completado", false)):
		get_tree().paused = false
		Progreso.reanudar_desde_baliza = not Progreso.checkpoint_de("2-%d" % (numero+1)).is_empty()
		get_tree().change_scene_to_file(siguiente_nivel())
	else:
		_volver_niveles()

func _volver_niveles() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://Scenes/Mundo2/seleccion_bosque_desarrollo.tscn")

# Instrucciones contextuales y transformación por sectores. Sin modificar el HUD común.
func _refrescar_indicacion() -> void:
	if terminado or _obligatorios_cumplidos():
		return
	var n: Node3D = _guia_bosque()
	if n == null:
		return
	var texto: String = ""
	var indicacion: String = ""
	var clave: String = ""
	if n.is_in_group("baliza") or n.is_in_group("estacion"):
		clave = "recarga/" + String(n.name)
		texto = "Recupera carga del EcoBláster"
		indicacion = "Acércate y pulsa E. No pierdes objetivos."
	else:
		var tipo: String = String(n.get("tipo"))
		var estado: int = int(n.get("estado"))
		var modo: String = REGLAS.herramienta(tipo, estado)
		clave = String(n.get("codigo")) + "/" + str(estado) + "/" + modo
		texto = "%s · %s" % [modo, String(n.get("codigo"))]
		match tipo:
			"plantar": indicacion = "Q: Sembrador. Clic sobre la parcela." if estado == 0 else "Q: Riego. Clic sobre el brote."
			"fuego": indicacion = "Q: Riego. Apunta al foco desde una zona segura."
			"joven": indicacion = "Q: Riego. Protege o recupera el árbol."
			"nucleo": indicacion = "Escudo abierto. Q: Desarmador y clic al núcleo."
			_: indicacion = "Q: Riego. Enfría antes de desarmar." if estado == 0 else "Q: Desarmador. Recupera las piezas."
	if clave == clave_guia:
		return
	clave_guia = clave
	hud.set_paso(maxi(1, fase), fase_maxima, texto, indicacion)

func _actualizar_sectores() -> void:
	for s in get_tree().get_nodes_in_group("m2_sector_visual"):
		if not is_ancestor_of(s):
			continue
		var completo: bool = true
		for id in s.get("objetivos"):
			if not por_codigo.has(id) or not bool(por_codigo[id].call("completo")):
				completo = false
				break
		s.call("set_restaurado", completo)

func _actualizar_escudo() -> void:
	var escudo := get_node_or_null("07_Juego/CuerpoTronchador/Escudo") as Node3D
	if escudo == null:
		return
	var nucleo: Node3D = por_codigo.get("N01") as Node3D
	var protegido: bool = fase == 3 and nucleo != null and not _dependencias_cumplidas(nucleo)
	escudo.visible = protegido
	if nucleo != null and fase == 3:
		var rotulo_nucleo: Label3D = nucleo.get("rotulo") as Label3D
		if rotulo_nucleo != null and not bool(nucleo.call("completo")):
			rotulo_nucleo.text = "Escudo cerrado: reforesta" if protegido else "Núcleo expuesto: desarmar"

func _al_activar_baliza(b: Node3D) -> void:
	if numero == 3 and fase > 0 and arena != null and b != arena:
		hud.mostrar_mensaje("Carga recuperada. La baliza de la arena conserva la fase.")
		return
	super._al_activar_baliza(b)



