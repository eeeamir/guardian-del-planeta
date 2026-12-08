extends Node3D
## Adaptador de interacción para las consolas y compactadoras del mapa final.
signal abrir_clasificacion(estacion: Node3D)
var nivel: Node3D
var equipo: Node3D
var modo: String = ""
var radio_interaccion: float = 1.0
var rotulo: Label3D
var _resaltado: bool = false

func configurar(n: Node3D, modelo: Node3D, tipo: String, caja: AABB) -> void:
	nivel = n
	equipo = modelo
	modo = tipo
	global_position = caja.get_center()
	# La interacción se mide desde el centro real del equipo.
	radio_interaccion = maxf(1.0, maxf(caja.size.x, caja.size.z) * 0.5)
	add_to_group("interactuable")
	if modo == "compactadora":
		add_to_group("estacion")
	rotulo = Label3D.new()
	rotulo.font = preload("res://Assets/Fonts/Fredoka/Fredoka-Medium.ttf")
	rotulo.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	rotulo.font_size = 40
	rotulo.pixel_size = 0.008
	rotulo.outline_size = 8
	rotulo.no_depth_test = true
	rotulo.position.y = caja.size.y * 0.5 + 0.45
	add_child(rotulo)
	actualizar()

func actualizar() -> void:
	if rotulo == null:
		return
	rotulo.text = String(nivel.call("estado_terminal", modo))
	rotulo.modulate = Color(1.0, 0.92, 0.5) if _resaltado else Color(0.64, 1.0, 0.76)

func puede_interactuar(_j: Node) -> bool:
	if nivel.has_method("consola_disponible") and not bool(nivel.call("consola_disponible", modo)):
		return false
	return not bool(nivel.get("terminado")) and (modo == "compactadora" or not bool((nivel.get("_abiertas") as Dictionary).get(modo, false)))

func texto_interaccion(_j: Node) -> String:
	return String(nivel.call("texto_terminal", modo))

func resaltar(activo: bool) -> void:
	_resaltado = activo
	actualizar()

func interactuar(j: Node) -> void:
	if modo != "compactadora":
		nivel.call("usar_consola", modo)
	elif bool(nivel.call("compactadora_lista")):
		nivel.call("activar_compactadora", self)
	else:
		j.call("recargar", 1000.0)
		if (j.get("inventario") as Array).is_empty():
			j.emit_signal("mensaje", "EcoBláster recargado. " + String(nivel.call("estado_terminal", modo)))
		else:
			abrir_clasificacion.emit(self)

func confirmar(_categoria: String) -> void:
	actualizar()

func iluminar(_categoria: String) -> void:
	# El HUD ya ilumina el recipiente correcto.
	pass
