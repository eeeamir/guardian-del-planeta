class_name HerramientasM3
extends Node3D
## Herramientas y máscara del Guardián en el Mundo 3.
## Se agrega como hijo del Guardián desde el nivel, sin modificar el
## controlador compartido (guardian_guia_nivel1.gd):
##  - Q y los botones del HUD cambian entre las herramientas obtenidas.
##  - El Purificador usa el mismo disparo del EcoBláster, pero gasta FILTRO
##    en lugar de carga y no limpia basura (potencia 0).
##  - La máscara gasta filtro al respirar smog. Sin filtro el Guardián tose
##    y camina más lento; no pierde vida (consecuencia PROPUESTA).
## Al ser hijo del Guardián recibe la entrada antes que él.

signal modo_cambiado(modo: String)
signal filtro_cambiado(valor: float, maximo: float)
signal cartucho_cambiado(tiene: bool)
signal respirando_smog(dentro: bool, sin_filtro: bool)

const D = preload("res://Scripts/Mundo3/datos_mundo3.gd")
const SEMILLAS_MAXIMAS: int = 4

## Herramienta activa; las nubes, robots y torres la consultan al recibir un chorro.
static var modo: String = "limpieza"

var jugador: CharacterBody3D
var hud: CanvasLayer
var obtenidas: Array[String] = []
var filtro: float = D.FILTRO_MAXIMO
var cartucho: bool = false
var dentro_smog: bool = false
var _potencia_original: float = 1.0
var semillas: int = SEMILLAS_MAXIMAS
var _aviso_bajo_dado: bool = false
var _tiempo_tos: float = 0.0
var _proxy_lentitud: Node3D


func configurar(j: CharacterBody3D, h: CanvasLayer, herramientas: Array[String]) -> void:
	jugador = j
	hud = h
	obtenidas = herramientas
	name = "HerramientasM3"
	_potencia_original = float(jugador.get("potencia_limpieza"))
	jugador.add_child(self)
	# Proxy en el grupo "mancha": el Guardián ya reduce su velocidad dentro
	# de una mancha; así se frena sin filtro sin tocar su script.
	_proxy_lentitud = Node3D.new()
	_proxy_lentitud.name = "LentitudSinFiltro"
	_proxy_lentitud.set_script(preload("res://Scripts/Mundo3/lentitud_sin_filtro.gd"))
	_proxy_lentitud.set("herramientas", self)
	add_child(_proxy_lentitud)
	_conectar_botones()
	cambiar_modo(D.LIMPIEZA, false)
	filtro_cambiado.emit(filtro, D.FILTRO_MAXIMO)


func _exit_tree() -> void:
	modo = D.LIMPIEZA


# ------------------------------------------------------------ Entrada

func _unhandled_input(event: InputEvent) -> void:
	if jugador == null or bool(jugador.get("bloqueado")) or bool(jugador.get("muerto")):
		return
	if event.is_action_pressed("cambiar_modo"):
		siguiente_modo()
		get_viewport().set_input_as_handled()


func siguiente_modo() -> void:
	var i: int = obtenidas.find(modo)
	cambiar_modo(obtenidas[(i + 1) % obtenidas.size()])


func cambiar_modo(nuevo: String, con_mensaje: bool = true) -> void:
	if con_mensaje and (bool(jugador.get("accion_disparo")) or not (jugador.get("objetivos_en_cola") as Array).is_empty() or not (jugador.get("clics_pendientes") as Array).is_empty()):
		_actualizar_botones()
		return
	if not nuevo in obtenidas:
		if con_mensaje:
			jugador.emit_signal("mensaje", "%s: se construye en otro mundo." % String(D.NOMBRE_HERRAMIENTA.get(nuevo, nuevo)))
		_actualizar_botones()
		return
	modo = nuevo
	jugador.set("potencia_limpieza", 0.0 if nuevo == D.PURIFICADOR else _potencia_original)
	jugador.set("modo_actual", D.ORDEN_HERRAMIENTAS.find(nuevo))
	_actualizar_botones()
	if con_mensaje:
		Sonidos.reproducir("ecodato", -10.0, 1.3)
		match nuevo:
			D.PURIFICADOR:
				jugador.emit_signal("mensaje", "PURIFICADOR: absorbe smog. Gasta filtro.")
			D.LIMPIEZA:
				jugador.emit_signal("mensaje", "LIMPIEZA: chorro de agua. Gasta limpiador.")
			_:
				jugador.emit_signal("mensaje", "Modo %s activo." % String(D.NOMBRE_HERRAMIENTA[nuevo]))
	modo_cambiado.emit(nuevo)


# ------------------------------------------------------------ HUD de herramientas

func _boton(i: int) -> Button:
	return hud.get_node_or_null("%Herramientas/Modo" + str(i + 1)) as Button


func _conectar_botones() -> void:
	for i in range(D.ORDEN_HERRAMIENTAS.size()):
		var b: Button = _boton(i)
		if b == null:
			continue
		var id: String = D.ORDEN_HERRAMIENTAS[i]
		b.disabled = not id in obtenidas
		b.visible = id in obtenidas
		var ilus: CanvasItem = b.get_node_or_null("Ilustracion") as CanvasItem
		if ilus != null:
			ilus.self_modulate = Color.WHITE if id in obtenidas else Color(0.66, 0.7, 0.75, 0.85)
		b.tooltip_text = "%s - %s" % [D.NOMBRE_HERRAMIENTA[id], "Q para cambiar" if id in obtenidas else "bloqueado"]
		if not b.pressed.is_connected(cambiar_modo):
			b.pressed.connect(cambiar_modo.bind(id))


func _actualizar_botones() -> void:
	hud.call("configurar_herramientas",["Limpieza","Purificador"] as Array[String])
	for i in range(D.ORDEN_HERRAMIENTAS.size()):
		var b: Button = _boton(i)
		if b != null:
			b.set_pressed_no_signal(D.ORDEN_HERRAMIENTAS[i] == modo)


# ------------------------------------------------------------ Disparo del purificador

func tipo_municion() -> String:
	match modo:
		D.PURIFICADOR: return "filtro"
		D.SEMBRADOR: return "semillas"
	return "limpiador"


func tiene_municion() -> bool:
	return semillas > 0 if modo == D.SEMBRADOR else filtro > 0.0


func consumir_municion() -> bool:
	if not tiene_municion():
		return false
	if modo == D.SEMBRADOR:
		semillas -= 1
	else:
		gastar_filtro(D.FILTRO_POR_DISPARO)
	return true


func recargar_municiones() -> void:
	semillas = SEMILLAS_MAXIMAS
	recargar_filtro(D.FILTRO_MAXIMO)


func _tenir_proyectil(p: Node) -> void:
	var nucleo: MeshInstance3D = p.get_node_or_null("NucleoLuminoso") as MeshInstance3D
	if nucleo != null:
		var m: StandardMaterial3D = StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color = Color(0.85, 0.95, 1.0)
		m.emission_enabled = true
		m.emission = Color(0.7, 0.85, 1.0)
		m.emission_energy_multiplier = 2.0
		nucleo.material_override = m
		nucleo.scale = Vector3.ONE * 1.5
	var luz: OmniLight3D = p.get_node_or_null("LuzSuave") as OmniLight3D
	if luz != null:
		luz.light_color = Color(0.8, 0.9, 1.0)


# ------------------------------------------------------------ Filtro y smog

func gastar_filtro(cantidad: float) -> void:
	var antes: float = filtro
	filtro = maxf(0.0, filtro - cantidad)
	if filtro != antes:
		filtro_cambiado.emit(filtro, D.FILTRO_MAXIMO)
	if filtro <= D.FILTRO_BAJO and not _aviso_bajo_dado and filtro > 0.0:
		_aviso_bajo_dado = true
		jugador.emit_signal("mensaje", "Filtro bajo: busca una estación de filtrado.")
		Sonidos.reproducir("sin_carga", -6.0)


func recargar_filtro(hasta: float) -> bool:
	if filtro >= hasta:
		return false
	filtro = minf(D.FILTRO_MAXIMO, hasta)
	_aviso_bajo_dado = false
	filtro_cambiado.emit(filtro, D.FILTRO_MAXIMO)
	return true


func sumar_filtro(cantidad: float) -> void:
	filtro = minf(D.FILTRO_MAXIMO, filtro + cantidad)
	if filtro > D.FILTRO_BAJO:
		_aviso_bajo_dado = false
	filtro_cambiado.emit(filtro, D.FILTRO_MAXIMO)


func set_cartucho(tiene: bool) -> void:
	cartucho = tiene
	cartucho_cambiado.emit(tiene)


func sin_filtro() -> bool:
	return filtro <= 0.0


func _physics_process(delta: float) -> void:
	if jugador == null or bool(jugador.get("muerto")):
		return
	var estaba: bool = dentro_smog
	dentro_smog = false
	var pos: Vector3 = jugador.global_position
	for s in get_tree().get_nodes_in_group("smog"):
		if s.call("contiene", pos):
			dentro_smog = true
			break
	if dentro_smog and not bool(jugador.get("bloqueado")):
		gastar_filtro(D.FILTRO_EN_SMOG * delta)
		if sin_filtro():
			_tiempo_tos -= delta
			if _tiempo_tos <= 0.0:
				_tiempo_tos = 4.0
				jugador.emit_signal("mensaje", "*Cof, cof* Sin filtro: sal del humo o recarga la máscara.")
	if estaba != dentro_smog:
		respirando_smog.emit(dentro_smog, sin_filtro())
	elif dentro_smog:
		respirando_smog.emit(true, sin_filtro())


# ------------------------------------------------------------ Guardado

func estado() -> Dictionary:
	return {"filtro": filtro, "cartucho": cartucho, "modo": modo, "semillas": semillas}


func restaurar(e: Dictionary) -> void:
	semillas = clampi(int(e.get("semillas", SEMILLAS_MAXIMAS)), 0, SEMILLAS_MAXIMAS)
	filtro = clampf(float(e.get("filtro", D.FILTRO_MAXIMO)), 0.0, D.FILTRO_MAXIMO)
	filtro_cambiado.emit(filtro, D.FILTRO_MAXIMO)
	set_cartucho(bool(e.get("cartucho", false)))
	var guardado: String = String(e.get("modo", D.LIMPIEZA))
	cambiar_modo(guardado if guardado in obtenidas else D.LIMPIEZA, false)
