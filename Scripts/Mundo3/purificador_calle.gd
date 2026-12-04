class_name PurificadorCalle
extends MaquinaAire
## Purificador de aire de la calle (O12). Empieza con el filtro averiado.
## Se repara instalando un cartucho (E). Encendido, absorbe poco a poco las
## nubes de smog cercanas. Un saboteador puede apagarlo un tiempo.

signal reparado(maquina: Node3D)

@export var radio_limpieza: float = 9.0
@export var empieza_activo: bool = false

var activo: bool = false
var _filtro_roto: Node3D
var _anillo: MeshInstance3D
var _luz: OmniLight3D
var _tiempo: float = 0.0


func _construir() -> void:
	modelo = U.modelo_o_existente(self, "Funcionales/O12_Purificador_de_aire.fbx", tamano)
	_filtro_roto = Node3D.new()
	_filtro_roto.position = Vector3(1.3, 0, 0.6)
	add_child(_filtro_roto)
	U.modelo(_filtro_roto, "Funcionales/N29_Filtro_averiado.fbx", 1.0)
	_anillo = MeshInstance3D.new()
	var c: CylinderMesh = CylinderMesh.new()
	c.top_radius = radio_limpieza
	c.bottom_radius = radio_limpieza
	c.height = 0.03
	c.radial_segments = 40
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(0.4, 0.95, 1.0, 0.14)
	c.material = m
	_anillo.mesh = c
	_anillo.position.y = 0.05
	_anillo.visible = false
	_anillo.add_to_group("sin_contorno")
	add_child(_anillo)
	_luz = OmniLight3D.new()
	_luz.light_color = Color(0.4, 0.95, 1.0)
	_luz.light_energy = 1.6
	_luz.omni_range = 6.0
	_luz.position.y = tamano
	_luz.visible = false
	add_child(_luz)
	poner_letrero("PURIFICADOR APAGADO", Color(1.0, 0.7, 0.4), tamano + 0.8)
	if empieza_activo:
		reparar(false)


func funcional() -> bool:
	return activo


func _puede_usar(_j: Node) -> bool:
	return not activo


func _texto_uso(j: Node) -> String:
	var h: HerramientasM3 = herramientas_de(j)
	if h != null and h.cartucho:
		return "E: instalar el cartucho de filtro"
	return "Necesitas un cartucho del rack de cartuchos"


func _usar(j: Node) -> void:
	var h: HerramientasM3 = herramientas_de(j)
	if h == null or not h.cartucho:
		Sonidos.reproducir("clasificar_neutral", -4.0)
		j.emit_signal("mensaje", "Primero toma un cartucho en el RACK DE CARTUCHOS.")
		return
	h.set_cartucho(false)
	reparar(true)


func reparar(con_efectos: bool) -> void:
	if activo:
		return
	activo = true
	_filtro_roto.visible = false
	_anillo.visible = true
	_luz.visible = true
	poner_letrero("AIRE LIMPIO", Color(0.5, 1.0, 0.8), tamano + 0.8)
	if con_efectos:
		Sonidos.reproducir("reparacion")
		var t: Tween = create_tween()
		t.tween_property(modelo, "scale", modelo.scale * 1.12, 0.1)
		t.tween_property(modelo, "scale", modelo.scale, 0.2)
		reparado.emit(self)


func esta_reparado() -> bool:
	return activo


func _al_cambiar_sabotaje(si: bool) -> void:
	_anillo.visible = activo and not si
	_luz.visible = activo and not si


func _process(delta: float) -> void:
	if not activo or saboteada:
		return
	_anillo.rotation.y += delta * 0.3
	_tiempo -= delta
	if _tiempo > 0.0:
		return
	_tiempo = 1.5
	# Absorbe la nube más cercana dentro del radio.
	for n in get_tree().get_nodes_in_group("nube_smog"):
		var n3: Node3D = n as Node3D
		if n3 == null or bool(n3.get("absorbida")):
			continue
		var d: Vector3 = n3.global_position - global_position
		if Vector2(d.x, d.z).length() < radio_limpieza:
			U.absorcion(get_tree().current_scene, n3.global_position + Vector3.UP * 1.5, Color(0.5, 1.0, 1.0))
			n3.call("absorber", true)
			break
