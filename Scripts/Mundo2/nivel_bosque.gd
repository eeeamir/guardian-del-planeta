extends "res://Scripts/Nivel/nivel_base.gd"
const REGLAS = preload("res://Scripts/Mundo2/reglas_bosque.gd")
const FOCO_DINAMICO = preload("res://Scenes/Mundo2/Objetos/FocoIncendio.tscn")
const BICHO_NUCLEO = preload("res://Scenes/Objetos/ala_sucia_nivel2.tscn")
const RESIDUO = preload("res://Scenes/Objetos/residuo.tscn")
const RUTAS = ["res://Scenes/Mundo2/nivel_1_raices.tscn", "res://Scenes/Mundo2/nivel_2_incendios.tscn", "res://Scenes/Mundo2/nivel_3_tronchador.tscn"]
const TITULOS = ["Raíces en peligro", "Incendios en la arboleda", "Tronchador"]
@export_range(1, 3) var numero: int = 1
# Habilita las colisiones y el ajuste al terreno de la base remodelada.
@export var mapa_remodelado: bool = false
# Base editable del nivel 3, sin activar todavía las fases del jefe.
@export var base_temporal_tronchador: bool = false
var fase: int = 1
var fase_maxima: int = 2
var objetivos_bosque: Array[Node3D] = []
var por_codigo: Dictionary = {}
var salvamento: Dictionary = {}
var botones_modo: Array[Button] = []
var panel_herramientas: Control
var arena: Node3D
var actualizacion_pendiente: bool = false
var clave_guia: String = ""
var tiempo_guia: float = 0.0
var incendios_dinamicos: Dictionary = {}
var impactos_fuego: Dictionary = {}
var bichos_nucleo: Array[Node3D] = []
var tiempo_bichos: float = 2.0
var serie_bichos: int = 0
const INTERVALO_BICHOS: float = 4.0
const MAX_BICHOS: int = 2
const RADIO_NUCLEO: float = 13.0
# Capa adicional para ajustar objetos solamente al terreno remodelado.
const CAPA_SUELO_M2: int = 1 << 19

func id_nivel() -> String:
	return "2-%d" % numero
func titulo_nivel() -> String:
	return TITULOS[numero - 1]
func subtitulo_nivel() -> String:
	return "Mundo 2 · Nivel %d" % numero
func frase_final() -> String:
	return "Proteger los bosques requiere prevenir daños y recuperar la vegetación."
func siguiente_nivel() -> String:
	return RUTAS[numero] if numero < 3 else "res://Scenes/Mundo3/nivel_3_1_ciudad_humo.tscn"

func _usa_base_incendios() -> bool:
	return mapa_remodelado and (numero == 2 or (numero == 3 and base_temporal_tronchador))

func _usa_fases_tronchador() -> bool:
	return numero == 3 and not base_temporal_tronchador

func _revision_mapa() -> String:
	if base_temporal_tronchador and numero == 3:
		return "tronchador_base_incendios_v1"
	return ("incendios_v3" if numero == 2 else "base_raices_v1") if mapa_remodelado else ""

func _ready() -> void:
	# Mismo encuadre que Mundo 1, nivel 1; NivelBase conserva el look_at común.
	camara.transform = Transform3D(
		Vector3(0.68518287, -0.5672494, 0.45689443),
		Vector3(0, 0.6272825, 0.7787918),
		Vector3(-0.7283711, -0.5336148, 0.42980322),
		Vector3(5.7530866, 9.5425625, 5.541378)
	)
	camara.h_offset = 0.03
	camara.v_offset = -0.55
	camara.fov = 34.8
	camara.size = 8.061
	camara.near = 0.001
	camara.far = 475.77
	jugador.set("encuadre_base", Vector2(camara.h_offset, camara.v_offset))
	fase = 0 if _usa_fases_tronchador() else 1
	fase_maxima = 3 if _usa_fases_tronchador() else (1 if _usa_base_incendios() else 2)
	arena = get_node_or_null("07_Juego/BalizaArena") as Node3D
	var reservados: Dictionary = {}
	var candidatos: Array[Node] = $"07_Juego/Objetivos".get_children()
	if numero == 3 and not base_temporal_tronchador:
		candidatos = $"07_Juego/Objetivos".find_children("*", "Node3D", true, false)
	for obj in candidatos:
		if obj.has_method("recibir_herramienta"):
			var original := String(obj.get("codigo"))
			if not original.is_empty():
				reservados[original] = true
	for obj in candidatos:
		if not obj.has_method("recibir_herramienta"):
			continue
		var n := obj as Node3D
		var codigo: String = String(n.get("codigo"))
		if codigo.is_empty() or por_codigo.has(codigo):
			var base := String(n.name)
			codigo = base
			var sufijo := 2
			while por_codigo.has(codigo) or reservados.has(codigo):
				codigo = "%s_%d" % [base, sufijo]
				sufijo += 1
			push_warning("Código forestal corregido en %s: %s" % [n.name, codigo])
			n.set("codigo", codigo)
		por_codigo[codigo] = n
		objetivos_bosque.append(n)
		n.set("jugador", jugador)
		n.set("permiso", _dependencias_cumplidas)
		n.connect("cambiado", _al_cambiar_bosque)
		n.connect("aviso_incendio", _al_incendiar)
		n.connect("aviso_corte", _al_cortar)
		n.connect("fuego_en_suelo", _al_fuego_en_suelo)
	_aplicar_fase()
	if numero == 1 or mapa_remodelado:
		_colisiones_mapa_remodelado()
	else:
		var suelo := get_node_or_null("Suelo") as StaticBody3D
		if suelo != null:
			suelo.collision_layer |= CAPA_SUELO_M2
	_preparar_ids_coleccionables()
	# No restaurar checkpoints de versiones incompatibles del mapa.
	if _usa_base_incendios():
		var cp: Dictionary = Progreso.checkpoint_de(id_nivel())
		var revisiones_validas: Array = ["incendios_v2", "incendios_v3"] if numero == 2 else [_revision_mapa()]
		if not cp.is_empty() and String(cp.get("estado", {}).get("extra", {}).get("revision_mapa", "")) not in revisiones_validas:
			Progreso.borrar_checkpoint(id_nivel())
			Progreso.reanudar_desde_baliza = false
			Progreso.guardar()
	super._ready()
	# Solo proyectar al suelo los coleccionables de las escenas remodeladas;
	# no modificar la altura de las pasarelas de las otras escenas.
	if numero == 1 or mapa_remodelado:
		_ajustar_coleccionables_suelo()
	if _usa_base_incendios():
		_ajustar_objetivos_incendios_suelo()
	jugador.connect("semillas_cambiadas", hud.set_semillas)
	hud.set_semillas(int(jugador.get("semillas")), int(jugador.get("semillas_maximas")))
	_crear_selector_modos()
	_actualizar_barra()
	_actualizar_sectores()
	_actualizar_escudo()

func datos_mision() -> Dictionary:
	var objetivos: Array = []
	match numero:
		1: objetivos = ["Siembra y riega las parcelas.", "Destruye los taladores con tres impactos de agua.", "Recicla el metal y recoge los EcoDatos para alcanzar el 100 %."]
		2: objetivos = ["Apaga los focos y los árboles en llamas con agua; siembra y riega las nuevas parcelas.", "Destruye los taladores y las máquinas incendiarias; apaga los nuevos focos y moja el núcleo para detener los bichitos.", "Recicla el metal y recoge los EcoDatos para completar la restauración."]
		3: objetivos = ["Prepara la entrada; protege árboles jóvenes e inutiliza los módulos de corte.", "Apaga incendios y destruye módulos incendiarios con agua.", "Siembra y riega para exponer el núcleo; derrota a Tronchador y recupera el bosque."]
	var historia: String = ["Detén las máquinas y devuelve vida al bosque.", "La maquinaria incendiaria está propagando el fuego. Detén las máquinas, apaga los incendios y reforesta la arboleda antes de llegar a Tronchador.", "La maquinaria central amenaza los últimos árboles. Desactiva sus módulos y restaura el bosque."][numero - 1]
	if numero == 3 and base_temporal_tronchador:
		objetivos = ["Apaga los incendios con agua.", "Detén las máquinas, siembra y riega.", "Recicla el metal y recoge los EcoDatos."]
		historia = "Restaura el bosque y prepara el terreno para el enfrentamiento final."
	return {"titulo": titulo_nivel(), "subtitulo": subtitulo_nivel(), "historia": historia, "objetivos": objetivos, "consejo": "Q cambia el modo; clic usa la herramienta; E activa balizas, el dispensador y el semillero. Sigue la guía amarilla."}

func _crear_selector_modos() -> void:
	# Reutiliza las tarjetas del HUD compartido. No crear una segunda barra.
	panel_herramientas = hud.get_node("Raiz/PanelHerramientas") as Control
	var contenedor := hud.get_node("%Herramientas") as VBoxContainer
	for i in range(contenedor.get_child_count()):
		var b := contenedor.get_child(i) as Button
		if b == null:
			continue
		if i >= REGLAS.MODOS.size():
			# Mantener las tarjetas originales y sus iconos de mundos futuros.
			b.hide()
			b.disabled = true
			b.set_pressed_no_signal(false)
			continue
		b.show()
		b.disabled = false
		b.toggle_mode = true
		b.focus_mode = Control.FOCUS_NONE
		# Solo el modo activo tiene el fondo y borde verdes; los demás son neutros.
		var neutro := b.get_theme_stylebox("disabled")
		b.add_theme_stylebox_override("normal", neutro)
		b.add_theme_stylebox_override("hover", neutro)
		b.add_theme_stylebox_override("hover_pressed", b.get_theme_stylebox("pressed"))
		b.pressed.connect(_seleccionar_modo.bind(i))
		botones_modo.append(b)
	hud.call("configurar_herramientas",["Limpieza","Sembrador"] as Array[String])
	jugador.connect("modo_forestal_cambiado", _mostrar_modo)
	_mostrar_modo(REGLAS.MODOS[int(jugador.get("modo_forestal"))])
	hud.pausa_cambiada.connect(_al_pausar_selector)


func _al_pausar_selector(pausado: bool) -> void:
	panel_herramientas.visible = not pausado and not terminado and not bool(jugador.get("muerto")) and not bool(jugador.get("bloqueado"))


func _seleccionar_modo(indice: int) -> void:
	if not get_tree().paused and not terminado:
		jugador.call("seleccionar_modo", indice)
	# Si el personaje está disparando, conserva la selección real.
	_mostrar_modo(REGLAS.MODOS[int(jugador.get("modo_forestal"))])


func _mostrar_modo(nombre: String) -> void:
	for i in range(botones_modo.size()):
		var activo: bool = REGLAS.MODOS[i] == nombre
		var b: Button = botones_modo[i]
		b.set_pressed_no_signal(activo)
		b.tooltip_text = REGLAS.MODOS[i] + (" — modo activo" if activo else " — Q o clic para seleccionar")
		var ilustracion := b.get_node("Ilustracion") as TextureRect
		ilustracion.self_modulate = Color.WHITE if activo else Color(0.72, 0.76, 0.8, 1.0)


func _process(delta: float) -> void:
	super._process(delta)
	if _usa_base_incendios() and not terminado:
		_actualizar_bichos_nucleo(delta)
	if is_instance_valid(panel_herramientas):
		_al_pausar_selector(get_tree().paused)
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
		if cuerpo.has_method("actualizar_estado"):
			cuerpo.call("actualizar_estado", fase, _obligatorios_cumplidos())
		var colision := cuerpo.get_node_or_null("CuerpoFisico/Forma") as CollisionShape3D
		if colision != null:
			colision.set_deferred("disabled", fase == 0)
		var etiqueta := cuerpo.get_node_or_null("Estado") as Label3D
		if etiqueta != null:
			etiqueta.text = "TRONCHADOR · FASE %d/3" % fase

func _fase_lista() -> bool:
	for obj in objetivos_bosque:
		if int(obj.get("fase")) == fase and not bool(obj.get("opcional")) and not bool(obj.call("completo")):
			return false
	return true

func _al_cambiar_bosque(obj: Node3D, completado: bool) -> void:
	if numero == 1 and String(obj.get("tipo")) in ["plantar","joven"]:
		CinematicasReservadas.solicitar("TE05")
	var jefe_visual := get_node_or_null("07_Juego/CuerpoTronchador")
	if jefe_visual != null and jefe_visual.has_method("impacto") and String(obj.get("tipo")) in ["brazo", "lanzador", "nucleo"]:
		jefe_visual.call("impacto")
	if completado:
		if String(obj.get("tipo")) == "nucleo_generador":
			_retirar_bichos_nucleo()
		var id: String = String(obj.get("codigo"))
		dar_xp("bosque/" + id, 10 if bool(obj.get("opcional")) else 15)
		if _da_material(obj):
			_generar_material(obj)
	if not actualizacion_pendiente:
		actualizacion_pendiente = true
		call_deferred("_actualizar_fase")

func _da_material(obj: Node3D) -> bool:
	return String(obj.get("tipo")) in ["cortadora", "incendiaria", "brazo", "lanzador", "nucleo", "nucleo_generador"]

func _cantidad_material(obj: Node3D) -> int:
	return 3 if String(obj.get("tipo")) in ["cortadora", "nucleo_generador"] else 1

func _generar_material(obj: Node3D) -> void:
	var base: String = id_nivel() + "/material/" + String(obj.get("codigo"))
	var cantidad := _cantidad_material(obj)
	for i in range(cantidad):
		# El primer ID mantiene compatibilidad con los checkpoints existentes.
		var id := base if i == 0 else base + "/" + str(i)
		if id in recogidos or salvamento.has(id):
			continue
		var r := RESIDUO.instantiate() as Node3D
		r.set("id_residuo", id)
		r.set("tipo", "lata" if i == 1 else "tapa_metal")
		var angulo := TAU * float(i) / float(cantidad) + 0.7
		var destino := obj.global_position + Vector3(cos(angulo), 0.05, sin(angulo)) * 1.4
		r.position = juego.to_local(destino)
		juego.add_child(r)
		salvamento[id] = r
		if numero == 1 or mapa_remodelado:
			_ajustar_objeto_suelo(r)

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
		if _usa_fases_tronchador() and arena != null:
			Sonidos.reproducir("rugido_basuron", -10.0, 0.75)
			baliza_actual = arena
			if not bool(arena.get("activa")):
				arena.call("encender", false)
				jugador.call("recargar_todo")
			guardar_checkpoint()
			hud.mostrar_mensaje("Fase %d: progreso guardado." % fase, 3.0)
		else:
			hud.mostrar_mensaje("¡Bien! Continúa al siguiente sector.", 3.0)
	_actualizar_todo()
	_actualizar_barra()
	_actualizar_sectores()
	_actualizar_escudo()

func _definir_pasos() -> Array:
	var lista: Array = [{"id":"bosque", "objetivo":"Restaura el bosque", "indicacion":"Q cambia de modo. Apunta y usa clic.", "cumplido":_obligatorios_cumplidos, "guia":_guia_bosque}]
	lista.append({"id":"restauracion", "objetivo":"Completa la restauración", "indicacion":"Recicla el metal, recupera la parcela opcional y recoge los EcoDatos. La salida ya está disponible.", "cumplido":_secundarios_cumplidos, "guia":_guia_restauracion})
	lista.append({"id":"salida", "objetivo":"Alcanza la salida", "indicacion":"Sigue la bandera verde.", "cumplido":func(): return terminado, "guia":func(): return salida})
	return lista

func _guia_restauracion() -> Node3D:
	var pendientes: Array = []
	for obj in objetivos_bosque:
		if bool(obj.get("opcional")) and not bool(obj.call("completo")) and _dependencias_cumplidas(obj):
			pendientes.append(obj)
	var objetivo := mas_cercano(pendientes)
	if objetivo != null:
		return _guia_recarga(objetivo)
	if clasificados < _residuos_extra_totales():
		if bool(jugador.call("inventario_lleno")):
			return estacion_cercana()
		var residuos: Array = residuos_en_suelo()
		if not residuos.is_empty():
			return mas_cercano(residuos)
		if not jugador.get("inventario").is_empty():
			return estacion_cercana()
	var datos_pendientes: Array = ecodatos.filter(func(e): return not bool(e.get("tomado")))
	return mas_cercano(datos_pendientes) if not datos_pendientes.is_empty() else salida

func _guia_bosque() -> Node3D:
	var pendientes: Array = []
	for obj in objetivos_bosque:
		if bool(obj.get("habilitado")) and not bool(obj.get("opcional")) and not bool(obj.call("completo")) and _dependencias_cumplidas(obj):
			pendientes.append(obj)
	return _guia_recarga(mas_cercano(pendientes))

func _guia_recarga(objetivo: Node3D) -> Node3D:
	if objetivo != null:
		var modo_requerido: String = REGLAS.herramienta(String(objetivo.get("tipo")), int(objetivo.get("estado")))
		if modo_requerido == REGLAS.SEMBRADOR and int(jugador.get("semillas")) <= 0:
			var semilleros: Array = get_tree().get_nodes_in_group("recarga_semillas")
			if Progreso.monedas("nitrogeno") < 3:
				var gratuitos: Array = semilleros.filter(func(n): return int(n.get("costo_nitrogeno")) == 0)
				if not gratuitos.is_empty():
					return mas_cercano(gratuitos)
			return mas_cercano(semilleros)
		if modo_requerido == REGLAS.AGUA and float(jugador.get("carga")) < float(jugador.get("costo_disparo")):
			if Progreso.monedas("nitrogeno") < 3:
				var libres: Array = balizas.filter(func(b): return not bool(b.get("activa")))
				if not libres.is_empty():
					return mas_cercano(libres)
				if not jugador.get("inventario").is_empty():
					return estacion_cercana()
				var residuos: Array = residuos_en_suelo()
				if not residuos.is_empty():
					return mas_cercano(residuos)
				var gratuitas: Array = get_tree().get_nodes_in_group("recarga_limpiador").filter(func(n): return int(n.get("costo_nitrogeno")) == 0)
				if not gratuitas.is_empty():
					return mas_cercano(gratuitas)
				var monedas_libres: Array = _monedas_nivel().filter(func(m): return not bool(m.get("tomado")))
				if not monedas_libres.is_empty():
					return mas_cercano(monedas_libres)
			return mas_cercano(get_tree().get_nodes_in_group("recarga_limpiador"))
	return objetivo

func _obligatorios_cumplidos() -> bool:
	for obj in objetivos_bosque:
		if not bool(obj.get("opcional")) and not bool(obj.call("completo")):
			return false
	return not objetivos_bosque.is_empty()

func _secundarios_cumplidos() -> bool:
	for obj in objetivos_bosque:
		if bool(obj.get("opcional")) and not bool(obj.call("completo")):
			return false
	return _ecodatos_encontrados() >= ecodatos.size() and clasificados >= _residuos_extra_totales()

func _texto_progreso() -> String:
	return "Bosque %d/%d · Metal %d/%d · EcoDatos %d/%d · %d %%" % [int(_tareas_extra()[0]) - _ecodatos_encontrados(), objetivos_bosque.size(), clasificados, _residuos_extra_totales(), _ecodatos_encontrados(), ecodatos.size(), _porcentaje_restauracion()]

func _lista_objetivos() -> Array:
	var lista: Array = []
	for obj in objetivos_bosque:
		if int(obj.get("fase")) > fase:
			continue
		var tipo: String = String(obj.get("tipo"))
		var texto: String = {"plantar":"Sembrar y regar", "joven":"Proteger árbol", "arbol_incendio":"Apagar, sembrar y regar", "fuego":"Apagar fuego", "cortadora":"Destruir talador con agua", "incendiaria":"Desactivar máquina incendiaria con agua", "brazo":"Inutilizar módulo de corte", "lanzador":"Desactivar módulo incendiario con agua", "nucleo":"Desactivar núcleo", "nucleo_generador":"Destruir núcleo generador con agua"}.get(tipo, tipo)
		if tipo == "fuego" and not String(obj.get("nombre_fuego")).is_empty():
			texto = "Apagar " + String(obj.get("nombre_fuego")).to_lower()
		lista.append([texto + " · " + String(obj.get("codigo")) + (" (opcional)" if bool(obj.get("opcional")) else ""), bool(obj.call("completo"))])
	lista.append(["Clasificar materiales recuperados (%d/%d)" % [clasificados, _residuos_extra_totales()], clasificados >= _residuos_extra_totales()])
	lista.append(["EcoDatos (%d/%d)" % [_ecodatos_encontrados(), ecodatos.size()], _ecodatos_encontrados() >= ecodatos.size()])
	lista.append(["Monedas de nitrógeno (%d/%d) · recursos" % [_monedas_nivel().filter(func(m): return bool(m.get("tomado"))).size(), _monedas_nivel().size()], _monedas_nivel().filter(func(m): return bool(m.get("tomado"))).size() >= _monedas_nivel().size()])
	return lista

func _tareas_extra() -> Array:
	var hechas: int = 0
	for obj in objetivos_bosque:
		if bool(obj.call("completo")):
			hechas += 1
	return [hechas + _ecodatos_encontrados(), objetivos_bosque.size() + ecodatos.size()]

func _residuos_extra_totales() -> int:
	var total: int = 0
	for obj in objetivos_bosque:
		if _da_material(obj):
			total += _cantidad_material(obj)
	return total

func _actualizar_todo() -> void:
	super._actualizar_todo()
	if not _obligatorios_cumplidos():
		var objetivo: String = "Restaura el sector %d" % maxi(1, fase)
		if _usa_fases_tronchador():
			objetivo = ["Prepárate para Tronchador", "Protege árboles y desactiva módulos de corte con agua", "Apaga incendios y desactiva módulos incendiarios con agua", "Reforesta para exponer el núcleo"][fase]
		hud.set_paso(maxi(1, fase), fase_maxima, objetivo, "Q: modo · Clic: herramienta · E: interacción")
	clave_guia = ""
	_refrescar_indicacion()
	_actualizar_sectores()
	_actualizar_escudo()

func _actualizar_barra() -> void:
	if not _usa_fases_tronchador() or fase == 0 or terminado:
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
	var datos_recogidos: Array = []
	for ed in ecodatos:
		if bool(ed.get("tomado")):
			datos_recogidos.append(String(ed.get("id_objeto")))
	return {"ecodatos_partida": datos_recogidos, "revision_mapa": _revision_mapa(), "incendios_dinamicos": incendios_dinamicos.duplicate(true), "impactos_fuego": impactos_fuego.duplicate(true), "version_bosque": 2, "fase_bosque": fase, "objetivos_bosque": estados, "danos_bosque": danos, "herramienta_forestal": "sembrador" if int(jugador.get("modo_forestal")) == 1 else "limpiador", "modo_forestal": int(jugador.get("modo_forestal")), "semillas": int(jugador.get("semillas")), "limpiador": float(jugador.get("carga"))}

func _restaurar_extra(estado: Dictionary) -> void:
	for ed in ecodatos:
		if String(ed.get("id_objeto")) in estado.get("ecodatos_partida", []):
			ed.call("retirar", false)
	fase = clampi(int(estado.get("fase_bosque", 0 if _usa_fases_tronchador() else 1)), 0 if _usa_fases_tronchador() else 1, fase_maxima)
	if _usa_base_incendios():
		impactos_fuego = estado.get("impactos_fuego", {}).duplicate(true)
		var guardados: Dictionary = estado.get("incendios_dinamicos", {})
		for codigo in guardados:
			var coordenadas: Array = guardados[codigo]
			if coordenadas.size() == 3:
				_crear_foco_dinamico(String(codigo), Vector3(float(coordenadas[0]), float(coordenadas[1]), float(coordenadas[2])))
	var estados: Dictionary = estado.get("objetivos_bosque", {})
	var danos: Dictionary = estado.get("danos_bosque", {})
	for obj in objetivos_bosque:
		var codigo: String = String(obj.get("codigo"))
		var valor := int(estados.get(codigo, 0))
		# El núcleo antiguo se completaba en un impacto. Conservar su victoria y
		# regenerar solo el metal nuevo que aún no se hubiera recogido.
		if String(obj.get("tipo")) == "nucleo_generador" and estado.get("revision_mapa", "") == "incendios_v2" and valor > 0:
			valor = REGLAS.impactos_necesarios("nucleo_generador")
		if int(estado.get("version_bosque", 1)) < 2 and String(obj.get("tipo")) == "cortadora" and valor == 2:
			valor = 3
		obj.call("restaurar", valor, bool(danos.get(codigo, false)))
		if bool(obj.call("completo")) and _da_material(obj):
			_generar_material(obj)
	_aplicar_fase()
	jugador.set("modo_forestal", (1 if String(estado["herramienta_forestal"]) == "sembrador" else 0) if estado.has("herramienta_forestal") else REGLAS.restaurar_modo(int(estado.get("modo_forestal", 0))))
	jugador.set("carga", clampf(float(estado.get("limpiador", jugador.get("carga_maxima"))), 0.0, float(jugador.get("carga_maxima"))))
	jugador.set("semillas", clampi(int(estado.get("semillas", jugador.get("semillas_maximas"))), 0, int(jugador.get("semillas_maximas"))))
	_actualizar_sectores()
	_actualizar_escudo()

func _monedas_nivel() -> Array:
	return get_tree().get_nodes_in_group("moneda").filter(func(m): return is_ancestor_of(m))

func _preparar_ids_coleccionables() -> void:
	# Los objetos duplicados o nuevos del editor necesitan IDs propios.
	var usados: Dictionary = {}
	for r in get_tree().get_nodes_in_group("recolectable"):
		if not is_ancestor_of(r):
			continue
		var id := String(r.get("id_objeto"))
		if id.is_empty() or usados.has(id):
			id = id_nivel() + "/" + String(r.get("clase")) + "/" + String(get_path_to(r))
			while usados.has(id):
				id += "_"
			r.set("id_objeto", id)
		usados[id] = true

func _preparar_ecodatos() -> void:
	var monedas_previas: Array = Progreso.datos.get("m2_monedas_recogidas", [])
	# Nuevo intento: los coleccionables reaparecen, sin duplicar el álbum.
	# Reanudar: respetar el checkpoint y las monedas ya acreditadas.
	if not Progreso.reanudar_desde_baliza or Progreso.checkpoint_de(id_nivel()).is_empty():
		var ids_nivel: Array = _monedas_nivel().map(func(m): return String(m.get("id_objeto")))
		monedas_previas = monedas_previas.filter(func(id): return not (id in ids_nivel or String(id).begins_with(id_nivel() + "/")))
		Progreso.datos["m2_monedas_recogidas"] = monedas_previas
		Progreso.guardar()
	for r in _monedas_nivel():
		if String(r.get("id_objeto")) in monedas_previas:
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
	NavegacionGuardian.ir(get_tree().current_scene.scene_file_path,false)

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
	hud.menu_final_abierto = true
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
	var medallas: Array = [true, restauracion >= 75, restauracion >= 100 and _secundarios_cumplidos()]
	Progreso.registrar_resultado(id_nivel(), medallas, restauracion, materiales)
	_florecer()
	jugador.call("celebrar")
	await get_tree().create_timer(2.8).timeout
	hud.mostrar_victoria({"xp_ganada":xp_nivel, "xp_total":Progreso.xp_total(), "medallas":medallas, "restauracion":restauracion, "materiales":materiales, "frase":frase_final(), "siguiente_disponible":numero == 3 or Progreso.nivel_desbloqueado("2-%d" % (numero + 1)), "xp_faltante":0, "hay_siguiente":true})

func _ir_siguiente() -> void:
	if numero == 3 and bool(Progreso.info_nivel("2-3").get("completado", false)):
		get_tree().paused = false
		Progreso.reanudar_desde_baliza = not Progreso.checkpoint_de("3-1").is_empty()
		NavegacionGuardian.ir("res://Scenes/Mundo3/nivel_3_1_ciudad_humo.tscn")
	elif numero < 3 and Progreso.nivel_desbloqueado("2-%d" % (numero + 1)):
		get_tree().paused = false
		Progreso.reanudar_desde_baliza = not Progreso.checkpoint_de("2-%d" % (numero+1)).is_empty()
		NavegacionGuardian.ir(siguiente_nivel())
	else:
		_volver_niveles()

func _volver_niveles() -> void:
	get_tree().paused = false
	NavegacionGuardian.ir("res://Scenes/Mundo2/seleccion_bosque_desarrollo.tscn")

# Instrucciones contextuales y transformación por sectores. Sin modificar el HUD común.
func _refrescar_indicacion() -> void:
	if terminado:
		return
	var principales := _obligatorios_cumplidos()
	if principales and _secundarios_cumplidos():
		return
	var n: Node3D = _guia_restauracion() if principales else _guia_bosque()
	if n == null:
		return
	var texto: String = ""
	var indicacion: String = ""
	var clave: String = ""
	if n.is_in_group("baliza"):
		clave = "recarga/baliza/" + String(n.name)
		texto = "Recarga en la baliza"
		indicacion = "Pulsa E para guardar y recuperar municiones una sola vez."
	elif n.is_in_group("recarga_limpiador") or n.is_in_group("recarga_semillas"):
		clave = "recarga/" + String(n.name)
		texto = "Recarga semillas en el semillero" if n.is_in_group("recarga_semillas") else "Recarga limpiador en el dispensador"
		indicacion = "Acércate y pulsa E. No pierdes objetivos."
	elif n.is_in_group("ecodato"):
		clave = "ecodato/" + String(n.name)
		texto = "Recoge los EcoDatos"
		indicacion = "Acércate al EcoDato dorado para completar la restauración."
	elif n.is_in_group("moneda"):
		clave = "moneda/" + String(n.name)
		texto = "Recoge nitrógeno"
		indicacion = "Acércate a la moneda azul para financiar la recarga."
	elif n == salida:
		return
	elif n.is_in_group("estacion"):
		clave = "reciclaje/" + String(n.name)
		texto = "Clasifica residuos para conseguir nitrógeno"
		indicacion = "Pulsa E en la estación de reciclaje."
	elif n.is_in_group("residuo"):
		clave = "residuo/" + String(n.name)
		texto = "Recoge metal para reciclar"
		indicacion = "Lleva los residuos a la estación."
	else:
		var tipo: String = String(n.get("tipo"))
		var estado: int = int(n.get("estado"))
		var modo: String = REGLAS.herramienta(tipo, estado)
		clave = String(n.get("codigo")) + "/" + str(estado) + "/" + modo
		texto = "%s · %s" % [modo, String(n.get("codigo"))]
		match tipo:
			"plantar": indicacion = "Q: Sembrador. Clic sobre la parcela." if estado == 0 else "Q: Limpieza y riego. Clic sobre el brote."
			"arbol_incendio": indicacion = ["Q: Limpieza y riego. Apaga las llamas.", "Q: Sembrador. Siembra la nueva parcela.", "Q: Limpieza y riego. Riega el brote."][mini(estado, 2)]
			"fuego": indicacion = "Q: Limpieza y riego. Apunta al fuego desde una zona segura."
			"joven": indicacion = "Q: Limpieza y riego. Protege o recupera el árbol."
			"nucleo": indicacion = "Escudo abierto. Moja el núcleo con Limpieza y riego."
			"nucleo_generador": indicacion = "Moja el núcleo para detener los bichitos; destrúyelo con %d impactos restantes." % (3 - estado)
			"cortadora": indicacion = "Limpieza y riego: %d impactos restantes. Esquiva las sierras." % (3 - estado)
			_: indicacion = "Q: Limpieza y riego. Moja la máquina para enfriarla." if estado == 0 else "Usa otro chorro de agua para desactivar la máquina."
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
	var cuerpo := get_node_or_null("07_Juego/CuerpoTronchador")
	if cuerpo != null and cuerpo.has_method("actualizar_estado"):
		cuerpo.call("actualizar_estado", fase, _obligatorios_cumplidos())
	var escudo := get_node_or_null("07_Juego/CuerpoTronchador/Escudo") as Node3D
	if escudo == null:
		return
	var nucleo: Node3D = por_codigo.get("N01") as Node3D
	var protegido: bool = fase == 3 and nucleo != null and not _dependencias_cumplidas(nucleo)
	escudo.visible = protegido
	if nucleo != null and fase == 3:
		var rotulo_nucleo: Label3D = nucleo.get("rotulo") as Label3D
		if rotulo_nucleo != null and not bool(nucleo.call("completo")):
			rotulo_nucleo.text = "Escudo cerrado: reforesta" if protegido else "Núcleo expuesto: mojar"

func _al_activar_baliza(b: Node3D) -> void:
	if _usa_fases_tronchador() and fase > 0 and arena != null and b != arena and baliza_actual != null:
		guardar_checkpoint()
		hud.mostrar_mensaje("Baliza activada. La baliza de la arena conserva la fase.")
		return
	super._al_activar_baliza(b)




# Los FBX de terreno y las vallas remodeladas se conservan. Las paredes
# continuas de la escena cierran huecos entre los módulos de valla.
func _colisiones_mapa_remodelado() -> void:
	var suelo := get_node_or_null("Suelo") as StaticBody3D
	if suelo != null:
		suelo.collision_layer |= CAPA_SUELO_M2
	for nombre in ["N01_Sendero_recto", "O01_Suelo_cesped", "O02_Suelo_tierra_expuesta", "O02_Suelo_tierra_expuesta2", "O02_Suelo_tierra_expuesta3", "07_Juego/Objetivos/O02_Suelo_tierra_expuesta"]:
		var n := get_node_or_null(nombre) as Node3D
		if n != null:
			_colision_mallas_terreno(n)
	if _usa_base_incendios():
		for ruta in ["Decoracion/O01_Suelo_cesped", "O02_Suelo_tierra_expuesta4"]:
			var n := get_node_or_null(ruta) as Node3D
			if n != null:
				_colision_mallas_terreno(n)
		for ruta in ["N43_Roca_mediana", "N48_Raices_obstaculo", "O04_Arbol_quemado", "O04_Arbol_quemado2", "O04_Arbol_quemado3"]:
			var obstaculo := get_node_or_null(ruta) as Node3D
			if obstaculo != null:
				_colision_del_modelo(obstaculo)

func _colision_mallas_terreno(n: Node3D) -> void:
	# Una malla de suelo escalada puede superar el umbral de altura visual.
	n.add_to_group("suelo_no_ocultar")
	_colision_del_modelo(n)
	var cuerpo := n.get_node_or_null("ColisionModelo") as StaticBody3D
	if cuerpo != null:
		cuerpo.collision_layer |= CAPA_SUELO_M2

func _ajustar_coleccionables_suelo() -> void:
	for r in get_tree().get_nodes_in_group("recolectable"):
		if is_ancestor_of(r):
			_ajustar_objeto_suelo(r as Node3D)

func _ajustar_objeto_suelo(obj: Node3D) -> void:
	# Espera a que el motor registre las colisiones nuevas. Conserva X/Z del editor.
	await get_tree().physics_frame
	await get_tree().physics_frame
	if not is_instance_valid(obj) or not obj.is_inside_tree():
		return
	var pos := obj.global_position
	var consulta := PhysicsRayQueryParameters3D.create(pos + Vector3.UP * 12.0, pos - Vector3.UP * 12.0, CAPA_SUELO_M2)
	var impacto_suelo := get_world_3d().direct_space_state.intersect_ray(consulta)
	if not impacto_suelo.is_empty():
		var contacto: Vector3 = impacto_suelo["position"]
		obj.global_position = Vector3(pos.x, contacto.y + 0.04, pos.z)

# El mapa remodelado no utiliza las carpetas de vegetación del Mundo 1.
# Registrar sus mallas reales para el mismo sistema de transparencia de cámara.
func _registrar_altos_sin_colision() -> void:
	super._registrar_altos_sin_colision()
	for ruta in ["Decoracion", "Limite Norte", "Limite Sur", "Limite Este", "Limite Oeste", "Funcionales", "LimitesVisuales"]:
		var carpeta := get_node_or_null(ruta)
		if carpeta == null:
			continue
		for objeto in carpeta.get_children():
			if not objeto is Node3D or objeto is Label3D:
				continue
			var n := objeto as Node3D
			if n.is_in_group("suelo_no_ocultar") or String(n.name).begins_with("Suelo") or String(n.name).contains("_Suelo_") or String(n.name).contains("_Sendero_"):
				continue
			var caja: AABB = AABB()
			var primera := true
			for nodo in n.find_children("*", "MeshInstance3D", true, false):
				var m := nodo as MeshInstance3D
				if m.mesh == null or not m.is_visible_in_tree():
					continue
				var limites: AABB = m.global_transform * m.get_aabb()
				caja = limites if primera else caja.merge(limites)
				primera = false
			if not primera and caja.size.y > 1.4:
				_altos_sin_colision.append([n, caja])
	if _usa_base_incendios():
		for ruta in ["O04_Arbol_quemado", "O04_Arbol_quemado2", "O04_Arbol_quemado3", "N48_Raices_obstaculo", "Estacion de Reciclaje"]:
			var objeto := get_node_or_null(ruta) as Node3D
			if objeto == null:
				continue
			var caja := AABB()
			var primera := true
			for nodo in objeto.find_children("*", "MeshInstance3D", true, false):
				var m := nodo as MeshInstance3D
				if m.mesh == null or not m.is_visible_in_tree():
					continue
				var limites: AABB = m.global_transform * m.get_aabb()
				caja = limites if primera else caja.merge(limites)
				primera = false
			if not primera and caja.size.y > 1.4:
				_altos_sin_colision.append([objeto, caja])

# Cada incendiaria puede generar hasta dos focos nuevos por intento.
# Los impactos contra muros o jugadores no producen focos en el suelo.
func _al_fuego_en_suelo(obj: Node3D, punto: Vector3) -> void:
	if not _usa_base_incendios() or terminado or bool(obj.call("completo")):
		return
	var origen_id: String = String(obj.get("codigo"))
	var cuenta: int = int(impactos_fuego.get(origen_id, 0)) + 1
	impactos_fuego[origen_id] = cuenta
	if cuenta < 3:
		return
	var codigo: String = ""
	for i in range(1, 3):
		var candidato := "FD_%s_%d" % [origen_id, i]
		if not incendios_dinamicos.has(candidato):
			codigo = candidato
			break
	if codigo.is_empty():
		return
	# Evitar incendios superpuestos a objetivos o estaciones de recarga.
	for otro in objetivos_bosque:
		if not bool(otro.call("completo")) and otro.global_position.distance_to(punto) < 2.4:
			return
	for grupo in ["estacion", "baliza", "recarga_limpiador", "recarga_semillas", "salida"]:
		for otro in get_tree().get_nodes_in_group(grupo):
			if otro is Node3D and is_ancestor_of(otro) and otro.global_position.distance_to(punto) < 2.8:
				return
	impactos_fuego[origen_id] = 0
	_crear_foco_dinamico(codigo, punto)
	hud.mostrar_mensaje("¡Se ha propagado un incendio! Apágalo con agua.")
	if not actualizacion_pendiente:
		actualizacion_pendiente = true
		call_deferred("_actualizar_fase")

func _crear_foco_dinamico(codigo: String, punto: Vector3) -> Node3D:
	if por_codigo.has(codigo):
		return por_codigo[codigo] as Node3D
	var carpeta := get_node("07_Juego/Objetivos") as Node3D
	var foco := FOCO_DINAMICO.instantiate() as Node3D
	foco.name = codigo
	foco.set("codigo", codigo)
	foco.set("fase", 1)
	foco.set("fuego_sin_suelo", true)
	foco.position = carpeta.to_local(punto)
	carpeta.add_child(foco)
	por_codigo[codigo] = foco
	objetivos_bosque.append(foco)
	foco.set("jugador", jugador)
	foco.set("permiso", _dependencias_cumplidas)
	foco.connect("cambiado", _al_cambiar_bosque)
	foco.call("establecer_fase", true)
	incendios_dinamicos[codigo] = [punto.x, punto.y, punto.z]
	return foco

func _ajustar_objetivos_incendios_suelo() -> void:
	await get_tree().physics_frame
	await get_tree().physics_frame
	for obj in objetivos_bosque:
		if not is_instance_valid(obj):
			continue
		var punto := obj.global_position
		var consulta := PhysicsRayQueryParameters3D.create(punto + Vector3.UP * 6.0, punto - Vector3.UP * 6.0, CAPA_SUELO_M2)
		var contacto := get_world_3d().direct_space_state.intersect_ray(consulta)
		if not contacto.is_empty():
			obj.global_position.y = float(contacto["position"].y) + 0.03
			obj.set("origen", obj.position)


# Bichitos temporales: no son objetivos obligatorios ni entregan materiales.
# El núcleo es la fuente del metal, así no se puede cultivar XP o reciclaje infinito.
func _actualizar_bichos_nucleo(delta: float) -> void:
	var nucleo := por_codigo.get("N01") as Node3D
	if not is_instance_valid(nucleo) or String(nucleo.get("tipo")) != "nucleo_generador":
		return
	if int(nucleo.get("estado")) > 0 or not bool(nucleo.get("habilitado")) or bool(jugador.get("muerto")) or bool(jugador.get("bloqueado")):
		return
	var distancia := jugador.global_position - nucleo.global_position
	distancia.y = 0.0
	if distancia.length() > RADIO_NUCLEO:
		return
	tiempo_bichos = maxf(0.0, tiempo_bichos - delta)
	if tiempo_bichos > 0.0:
		return
	bichos_nucleo = bichos_nucleo.filter(func(b): return is_instance_valid(b) and not b.is_queued_for_deletion())
	if bichos_nucleo.size() >= MAX_BICHOS:
		return
	tiempo_bichos = INTERVALO_BICHOS
	_crear_bicho_nucleo(nucleo)

func _crear_bicho_nucleo(nucleo: Node3D) -> void:
	serie_bichos += 1
	var contenedor := Node3D.new()
	contenedor.name = "BichoNucleo_%d" % serie_bichos
	juego.add_child(contenedor)
	contenedor.global_position = nucleo.global_position
	var bicho := BICHO_NUCLEO.instantiate() as CharacterBody3D
	bicho.set("id_ala", "%s/N01/bicho/%d" % [id_nivel(), serie_bichos])
	bicho.set("radio_vuelo", 2.2)
	bicho.set("altura_vuelo", 1.7)
	bicho.set("radio_zona", RADIO_NUCLEO)
	bicho.set("impactos_necesarios", 2)
	var sin_residuos: Array[String] = []
	bicho.set("residuos", sin_residuos)
	bicho.set("segundos_aviso", 1.1)
	bicho.set("pausa_entre_ataques", 3.0)
	bicho.get_node("Cuerpo/VisualAsset").set("tamano_objetivo", Vector3(1.3, 0.65, 0.9))
	var colision := bicho.get_node("Colision") as CollisionShape3D
	var forma_bicho := colision.shape.duplicate() as BoxShape3D
	forma_bicho.size = Vector3(1.2, 0.7, 0.9)
	colision.shape = forma_bicho
	(bicho.get_node("Pips") as Node3D).position.y = 0.65
	(bicho.get_node("Aviso") as Node3D).position.y = 0.9
	bicho.add_to_group("bicho_nucleo")
	contenedor.add_child(bicho)
	bicho.set("jugador", jugador)
	# Mantener la animación de destrucción; después retirar también sus marcas.
	bicho.connect("neutralizado", _al_neutralizar_bicho_nucleo.bind(contenedor))
	bichos_nucleo.append(contenedor)

func _al_neutralizar_bicho_nucleo(_bicho: Node3D, contenedor: Node3D) -> void:
	get_tree().create_timer(0.85, false).timeout.connect(contenedor.queue_free)

func _retirar_bichos_nucleo() -> void:
	for contenedor in bichos_nucleo:
		if is_instance_valid(contenedor):
			contenedor.queue_free()
	bichos_nucleo.clear()
