class_name EmisorSmog
extends Node3D
## Fuente de emisión (chimenea o emisor industrial, GDD 3.1.5 y 6.3).
## Mientras está activa crea nubes de smog cerca de ella (nunca más de
## "max_nubes" a la vez). Se apaga con E en su terminal; las nubes que ya
## creó siguen ahí y se pueden purificar.

signal apagado(emisor: Node3D)

const U = preload("res://Scripts/Mundo3/util_m3.gd")
const NUBE = preload("res://Scripts/Mundo3/nube_smog.gd")
const TERMINAL = preload("res://Scripts/Mundo3/terminal_m3.gd")

@export var id_emisor: String = "E1"
@export_enum("chimenea", "pequeno", "grande", "fabrica") var modelo_emisor: String = "chimenea"
@export var intervalo: float = 7.0
@export var max_nubes: int = 2
@export var radio_nubes: float = 6.0
## Posición de la terminal respecto del emisor.
@export var posicion_terminal: Vector3 = Vector3(2.6, 0, 1.6)
@export var tamano: float = 5.0
@export var empieza_apagado: bool = false

var activo: bool = true
var nubes: Array[Node3D] = []
var _tiempo: float = 2.0
var _humo: CPUParticles3D
var _letrero: Label3D
var _terminal: Node3D
var _luz_estado: OmniLight3D


func _ready() -> void:
	add_to_group("emisor")
	var ruta: String = "Contaminacion/O04_Chimenea_contaminante.fbx"
	match modelo_emisor:
		"pequeno":
			ruta = "Contaminacion/N32_Emisor_de_smog_pequeno.fbx"
		"grande":
			ruta = "Contaminacion/N33_Emisor_de_smog_grande.fbx"
		"fabrica":
			ruta = "Edificios/O02_Fabrica_chimeneas_tuberias.fbx"
	var m: Node3D = U.modelo_o_existente(self, ruta, tamano)
	var cuerpo: StaticBody3D = StaticBody3D.new()
	cuerpo.name = "Cuerpo"
	add_child(cuerpo)
	U.colision_de(m, cuerpo, 0.75)
	var caja: AABB = U.VISUAL.limites(m)
	var alto: float = caja.size.y * m.scale.y
	_humo = U.humo(self, Vector3(0, alto * 0.95, 0), 1.3)
	_letrero = U.letrero(self, "EMISOR ACTIVO", alto + 1.2, Color(1.0, 0.45, 0.4))
	_luz_estado = OmniLight3D.new()
	_luz_estado.light_color = Color(1.0, 0.3, 0.2)
	_luz_estado.light_energy = 1.2
	_luz_estado.omni_range = 4.0
	_luz_estado.position = Vector3(0, alto * 0.6, 0)
	add_child(_luz_estado)
	_terminal = Node3D.new()
	_terminal.name = "Terminal"
	_terminal.set_script(TERMINAL)
	_terminal.position = posicion_terminal
	add_child(_terminal)
	_terminal.set("dueno", self)
	U.modelo(_terminal, "Funcionales/N39_Terminal_de_energia.fbx", 1.9)
	var tc: StaticBody3D = StaticBody3D.new()
	_terminal.add_child(tc)
	var forma: CollisionShape3D = CollisionShape3D.new()
	var b: BoxShape3D = BoxShape3D.new()
	b.size = Vector3(0.9, 1.9, 0.9)
	forma.shape = b
	forma.position.y = 0.95
	tc.add_child(forma)
	U.letrero(_terminal, "TERMINAL", 2.4, Color(1.0, 0.9, 0.5), 32)
	if empieza_apagado:
		apagar(false)


func terminal_puede(_j: Node) -> bool:
	return activo


func terminal_texto(_j: Node) -> String:
	return "E: apagar el emisor de smog"


func terminal_usar(_j: Node) -> void:
	apagar(true)


func apagar(con_efectos: bool) -> void:
	if not activo:
		return
	activo = false
	_humo.emitting = false
	_letrero.text = "APAGADO"
	_letrero.modulate = Color(0.5, 1.0, 0.6)
	_luz_estado.light_color = Color(0.3, 1.0, 0.5)
	var lt: Label3D = _terminal.get_node_or_null("Letrero") as Label3D
	if lt != null:
		lt.visible = false
	if con_efectos:
		Sonidos.reproducir("reparacion")
		apagado.emit(self)


func esta_apagado() -> bool:
	return not activo


func punto_de_mira() -> Vector3:
	return _terminal.global_position + Vector3.UP


func terminal() -> Node3D:
	return _terminal


func _process(delta: float) -> void:
	if not activo:
		return
	nubes = nubes.filter(func(n): return is_instance_valid(n) and not bool(n.get("absorbida")))
	_tiempo -= delta
	if _tiempo <= 0.0:
		_tiempo = intervalo
		if nubes.size() < max_nubes:
			_crear_nube()


func _crear_nube() -> void:
	var n: Node3D = Node3D.new()
	n.set_script(NUBE)
	n.set("tipo", "ligera")
	n.set("cuenta_como_objetivo", false)
	n.set("golpes_necesarios", 1)
	n.set("radio", 2.6)
	n.set("altura_nube", 2.2)
	n.name = "NubeEmitida"
	n.set("origen_emisor", self)
	get_parent().add_child(n)
	var ang: float = randf() * TAU
	var dist: float = randf_range(2.5, radio_nubes)
	n.global_position = global_position + Vector3(cos(ang) * dist, 0, sin(ang) * dist)
	n.scale = Vector3.ONE * 0.05
	var t: Tween = n.create_tween()
	t.tween_property(n, "scale", Vector3.ONE, 0.8).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	nubes.append(n)
