class_name TorreAire
extends MaquinaAire
## Torre de aire limpio (N50) de la arena de Señor Smog (GDD 6.4, fase 3).
## Estados: inactiva / activa. Solo se enciende cuando el jefe está en la
## fase 3 ("habilitada") y el Guardián tiene filtro suficiente; se cuenta
## una sola vez.

signal activada(torre: Node3D)

var habilitada: bool = false
var activa: bool = false
var _haz: MeshInstance3D
var _luz: OmniLight3D


## Cada torre tiene su color para distinguirlas (A celeste, B verde, C amarillo).
const COLORES: Dictionary = {"A": Color(0.35, 0.8, 1.0), "B": Color(0.45, 1.0, 0.5), "C": Color(1.0, 0.85, 0.3)}


func color_torre() -> Color:
	return COLORES.get(id_maquina, Color(0.4, 1.0, 0.9))


func _construir() -> void:
	modelo = U.modelo_o_existente(self, "Funcionales/N50_Purificador_de_arena.fbx", tamano)
	# Anillo de color en la base: identifica la torre aunque esté apagada.
	var anillo: MeshInstance3D = MeshInstance3D.new()
	var cm: CylinderMesh = CylinderMesh.new()
	cm.top_radius = tamano * 0.55
	cm.bottom_radius = tamano * 0.55
	cm.height = 0.06
	cm.radial_segments = 32
	var am: StandardMaterial3D = StandardMaterial3D.new()
	am.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	am.albedo_color = color_torre().darkened(0.25)
	cm.material = am
	anillo.mesh = cm
	anillo.position.y = 0.04
	anillo.add_to_group("sin_contorno")
	add_child(anillo)
	_luz = OmniLight3D.new()
	_luz.light_color = color_torre()
	_luz.light_energy = 2.0
	_luz.omni_range = 7.0
	_luz.position.y = tamano
	_luz.visible = false
	add_child(_luz)
	poner_letrero("TORRE %s" % id_maquina, Color(0.7, 0.75, 0.8), tamano + 0.9)


func _puede_usar(_j: Node) -> bool:
	return not activa


func _texto_uso(j: Node) -> String:
	if not habilitada:
		return "Torre sin energía: primero apaga las fuentes de smog"
	var h: HerramientasM3 = herramientas_de(j)
	if h != null and h.filtro < D.FILTRO_POR_TORRE:
		return "Necesitas %d %% de filtro para cargar la torre" % int(D.FILTRO_POR_TORRE)
	return "E: encender la torre (usa %d %% de filtro)" % int(D.FILTRO_POR_TORRE)


func _usar(j: Node) -> void:
	if not habilitada:
		j.emit_signal("mensaje", "La torre aún no tiene energía.")
		Sonidos.reproducir("clasificar_neutral", -4.0)
		return
	var h: HerramientasM3 = herramientas_de(j)
	if h == null or h.filtro < D.FILTRO_POR_TORRE:
		j.emit_signal("mensaje", "Recarga el filtro en una estación para encender la torre.")
		Sonidos.reproducir("sin_carga")
		return
	h.gastar_filtro(D.FILTRO_POR_TORRE)
	encender(true)


func habilitar(si: bool) -> void:
	habilitada = si
	if not activa:
		poner_letrero(("TORRE %s - E" % id_maquina) if si else ("TORRE %s" % id_maquina), Color(1.0, 0.9, 0.5) if si else Color(0.7, 0.75, 0.8), tamano + 0.9)


func encender(con_efectos: bool) -> void:
	if activa:
		return
	activa = true
	_luz.visible = true
	poner_letrero("TORRE %s ACTIVA" % id_maquina, color_torre(), tamano + 0.9)
	_haz = MeshInstance3D.new()
	var c: CylinderMesh = CylinderMesh.new()
	c.top_radius = 0.35
	c.bottom_radius = 0.6
	c.height = 18.0
	c.cap_top = false
	c.cap_bottom = false
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	var ct: Color = color_torre()
	m.albedo_color = Color(ct.r, ct.g, ct.b, 0.35)
	c.material = m
	_haz.mesh = c
	_haz.position.y = tamano + 9.0
	_haz.add_to_group("sin_contorno")
	add_child(_haz)
	if con_efectos:
		Sonidos.reproducir("baliza", 0.0, 1.2)
		activada.emit(self)
