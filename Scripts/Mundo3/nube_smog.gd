class_name NubeSmog
extends Node3D
## Nube de smog (GDD 3.1.5 y 9.5). Estado contaminada -> absorbida.
## Solo el PURIFICADOR la absorbe; el agua no limpia el aire.
## Mientras existe, quien entra en su zona respira smog (gasta filtro).
## Con "cuenta_como_objetivo" se comporta como un foco del Mundo 1
## (grupo "foco", señal "limpiado"), así NivelBase la cuenta como tarea
## ambiental una sola vez. Las nubes que crean emisores y robots no cuentan.

signal limpiado(foco: Node3D)
signal impacto(foco: Node3D)

const U = preload("res://Scripts/Mundo3/util_m3.gd")
const D = preload("res://Scripts/Mundo3/datos_mundo3.gd")

@export var id_foco: String = "N"
@export var nombre_visible: String = "Nube de smog"
@export_enum("ligera", "media", "densa") var tipo: String = "media"
@export var golpes_necesarios: int = D.GOLPES_NUBE_PEQUENA
## Radio de la zona donde se respira smog.
@export var radio: float = 3.5
@export var altura_nube: float = 2.6
@export var cuenta_como_objetivo: bool = true
@export var es_opcional: bool = false
## Las nubes no sueltan residuos: lista vacía para el conteo de NivelBase.
@export var residuos: Array[String] = []
## Si es mayor que 0, la nube avanza hacia el jugador (nubes del jefe).
@export var velocidad_deriva: float = 0.0
## Segundos de vida para nubes temporales (0 = permanente).
@export var vida: float = 0.0

var golpes: int = 0
var absorbida: bool = false
var origen_emisor: Node3D = null
var _modelo: Node3D
var _zona: MeshInstance3D
var _pips: Node3D
var _t: float = 0.0
var _escala_base: Vector3 = Vector3.ONE
var _jugador: Node3D


func _ready() -> void:
	add_to_group("limpiable")
	add_to_group("smog")
	add_to_group("nube_smog")
	if cuenta_como_objetivo:
		add_to_group("foco")
	_t = randf() * TAU
	_construir()


func _construir() -> void:
	var ruta: String = "Contaminacion/O05_Nube_de_smog.fbx"
	match tipo:
		"ligera":
			ruta = "Contaminacion/N35_Nube_smog_ligera.fbx"
		"densa":
			ruta = "Contaminacion/N34_Nube_smog_densa.fbx"
	var cuerpo: Node3D = get_node_or_null("Cuerpo") as Node3D
	if cuerpo == null:
		cuerpo = Node3D.new()
		cuerpo.name = "Cuerpo"
		add_child(cuerpo)
	cuerpo.position.y = altura_nube * 0.45
	_modelo = U.modelo_o_existente(cuerpo, ruta, radio * 1.05, "Modelo", true)
	_escala_base = cuerpo.scale
	# Disco transparente que marca la zona donde se respira smog.
	_zona = MeshInstance3D.new()
	_zona.name = "ZonaSmog"
	var cil: CylinderMesh = CylinderMesh.new()
	cil.top_radius = radio
	cil.bottom_radius = radio
	cil.height = 0.06
	cil.radial_segments = 24
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(0.45, 0.32, 0.6, 0.32)
	cil.material = m
	_zona.mesh = cil
	_zona.position.y = 0.06
	_zona.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_zona.add_to_group("sin_contorno")
	add_child(_zona)
	# Cuerpo para que el chorro choque con la nube.
	var area: StaticBody3D = StaticBody3D.new()
	area.name = "Blanco"
	# Capa 10: el chorro y el cursor la detectan, el Guardián la atraviesa.
	area.collision_layer = 1 << 9
	area.collision_mask = 0
	var forma: CollisionShape3D = CollisionShape3D.new()
	var esfera: SphereShape3D = SphereShape3D.new()
	esfera.radius = radio * 0.45
	forma.shape = esfera
	forma.position.y = altura_nube * 0.55
	area.add_child(forma)
	add_child(area)
	if golpes_necesarios > 1:
		_pips = U.crear_pips(self, golpes_necesarios, altura_nube + 0.7, Color(0.8, 0.9, 1.0))


func esta_limpio() -> bool:
	return absorbida


func punto_de_mira() -> Vector3:
	return global_position + Vector3.UP * altura_nube * 0.55


## Zona de respiración: cilindro de radio "radio" y altura de la nube.
func contiene(punto: Vector3) -> bool:
	if absorbida:
		return false
	var d: Vector3 = punto - global_position
	return Vector2(d.x, d.z).length() < radio and d.y > -1.0 and d.y < altura_nube + 1.5


func recibir_limpieza(_potencia: float, _punto: Vector3) -> void:
	if absorbida:
		return
	if not U.es_purificador():
		U.aviso_herramienta(self, "El agua no limpia el aire. Cambia al PURIFICADOR con Q.")
		_sacudir(0.04)
		return
	golpes += 1
	impacto.emit(self)
	U.absorcion(get_tree().current_scene, punto_de_mira())
	Sonidos.reproducir("impacto", -4.0, 1.25)
	U.actualizar_pips(_pips, golpes_necesarios - golpes)
	if golpes >= golpes_necesarios:
		absorber(true)
	else:
		var p: float = 1.0 - float(golpes) / float(golpes_necesarios) * 0.45
		var cuerpo: Node3D = $Cuerpo
		var t: Tween = create_tween()
		t.tween_property(cuerpo, "scale", _escala_base * p * 1.08, 0.06)
		t.tween_property(cuerpo, "scale", _escala_base * p, 0.12)


## Absorción completa (purificador, purificador de calle o torre).
func absorber(con_efectos: bool) -> void:
	if absorbida:
		return
	absorbida = true
	remove_from_group("smog")
	remove_from_group("limpiable")
	if _pips != null:
		_pips.visible = false
	for c in get_children():
		if c is StaticBody3D:
			c.queue_free()
	if con_efectos:
		Sonidos.reproducir("foco_limpio", -2.0, 1.2)
		U.absorcion(get_tree().current_scene, punto_de_mira(), Color(0.9, 1.0, 1.0))
		var t: Tween = create_tween().set_parallel(true)
		t.tween_property($Cuerpo, "scale", Vector3.ONE * 0.01, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
		t.tween_property(_zona, "scale", Vector3(0.01, 1, 0.01), 0.45)
		t.chain().tween_callback(_terminar_absorcion)
	else:
		_terminar_absorcion()
	limpiado.emit(self)


func _terminar_absorcion() -> void:
	if cuenta_como_objetivo:
		hide()
	else:
		queue_free()


## Restaurar desde baliza (misma firma que los focos del Mundo 1).
func restaurar_limpio(_ya_recogidos: Array = []) -> void:
	absorbida = true
	remove_from_group("smog")
	remove_from_group("limpiable")
	hide()
	for c in get_children():
		if c is StaticBody3D:
			c.queue_free()


func ids_residuos() -> Array[String]:
	return []


func _sacudir(fuerza: float) -> void:
	var cuerpo: Node3D = $Cuerpo
	var t: Tween = create_tween()
	t.tween_property(cuerpo, "position:x", fuerza * 4.0, 0.05)
	t.tween_property(cuerpo, "position:x", -fuerza * 4.0, 0.05)
	t.tween_property(cuerpo, "position:x", 0.0, 0.05)


func _process(delta: float) -> void:
	if absorbida:
		return
	_t += delta
	var cuerpo: Node3D = $Cuerpo
	cuerpo.rotation.y += delta * 0.25
	cuerpo.position.y = altura_nube * 0.45 + sin(_t * 1.3) * 0.15
	if vida > 0.0:
		vida -= delta
		if vida <= 0.0:
			absorber(false)
			return
	if velocidad_deriva > 0.0:
		if _jugador == null or not is_instance_valid(_jugador):
			_jugador = get_tree().get_first_node_in_group("jugador") as Node3D
		if _jugador != null:
			var hacia: Vector3 = _jugador.global_position - global_position
			hacia.y = 0.0
			if hacia.length() > 0.5:
				global_position += hacia.normalized() * velocidad_deriva * delta
