class_name GeneradorJefe
extends Node3D
## Generador de smog del jefe (N52), fuente de emisión de la fase 2.
## Inactivo -> activo (lo enciende Señor Smog) -> apagado.
## Activo tiene un escudo de smog que se absorbe con el PURIFICADOR; después
## se apaga con E en su panel. Un símbolo brillante lo marca aunque haya
## poca visibilidad.

signal apagado(generador: Node3D)

const U = preload("res://Scripts/Mundo3/util_m3.gd")
const D = preload("res://Scripts/Mundo3/datos_mundo3.gd")
const TERMINAL = preload("res://Scripts/Mundo3/terminal_m3.gd")

@export var id_generador: String = "G1"
@export var tamano: float = 3.6

var estado: String = "inactivo"   # inactivo / activo / apagado
var golpes_escudo: int = 0
var _escudo: MeshInstance3D
var _blanco: StaticBody3D
var _humo: CPUParticles3D
var _simbolo: Label3D
var _terminal: Node3D
var _pips: Node3D


func _ready() -> void:
	add_to_group("generador_jefe")
	add_to_group("limpiable")
	var m: Node3D = U.modelo_o_existente(self, "Funcionales/N52_Generador_de_smog_del_jefe.fbx", tamano)
	var cuerpo: StaticBody3D = StaticBody3D.new()
	add_child(cuerpo)
	U.colision_de(m, cuerpo, 0.8)
	_humo = U.humo(self, Vector3(0, tamano * 0.95, 0), 1.4)
	_humo.emitting = false
	# Escudo: esfera violeta translúcida que recibe el chorro.
	_escudo = MeshInstance3D.new()
	var esfera: SphereMesh = SphereMesh.new()
	esfera.radius = tamano * 0.75
	esfera.height = tamano * 1.5
	esfera.radial_segments = 16
	esfera.rings = 8
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(0.5, 0.3, 0.65, 0.35)
	esfera.material = mat
	_escudo.mesh = esfera
	_escudo.position.y = tamano * 0.5
	_escudo.visible = false
	_escudo.add_to_group("sin_contorno")
	add_child(_escudo)
	_blanco = StaticBody3D.new()
	_blanco.collision_layer = 1 << 9
	_blanco.collision_mask = 0
	var f: CollisionShape3D = CollisionShape3D.new()
	var s: SphereShape3D = SphereShape3D.new()
	s.radius = tamano * 0.75
	f.shape = s
	f.position.y = tamano * 0.5
	_blanco.add_child(f)
	add_child(_blanco)
	_simbolo = U.letrero(self, "FUENTE %s" % id_generador, tamano + 1.6, Color(1.0, 0.85, 0.3), 56)
	_simbolo.visible = false
	_terminal = Node3D.new()
	_terminal.set_script(TERMINAL)
	_terminal.position = Vector3(0, 0, tamano * 0.75)
	add_child(_terminal)
	_terminal.set("dueno", self)
	U.modelo(_terminal, "Funcionales/N38_Consola_de_reparacion.fbx", 1.5)
	_pips = U.crear_pips(self, D.GOLPES_ESCUDO_GENERADOR, tamano + 0.8, Color(0.8, 0.9, 1.0))
	_pips.visible = false


func activar() -> void:
	if estado != "inactivo":
		return
	estado = "activo"
	golpes_escudo = 0
	_humo.emitting = true
	_escudo.visible = true
	_simbolo.visible = true
	_simbolo.text = "FUENTE %s" % id_generador
	_simbolo.modulate = Color(1.0, 0.85, 0.3)
	_pips.visible = true
	U.actualizar_pips(_pips, D.GOLPES_ESCUDO_GENERADOR)


func esta_apagado() -> bool:
	return estado == "apagado"


func escudo_activo() -> bool:
	return estado == "activo" and golpes_escudo < D.GOLPES_ESCUDO_GENERADOR


func punto_de_mira() -> Vector3:
	return global_position + Vector3.UP * tamano * 0.5


func esta_limpio() -> bool:
	return not escudo_activo()


func recibir_limpieza(_potencia: float, _punto: Vector3) -> void:
	if not escudo_activo():
		return
	if not U.es_purificador():
		U.aviso_herramienta(self, "El escudo es de smog: usa el PURIFICADOR (Q).")
		return
	golpes_escudo += 1
	U.absorcion(get_tree().current_scene, punto_de_mira())
	U.actualizar_pips(_pips, D.GOLPES_ESCUDO_GENERADOR - golpes_escudo)
	Sonidos.reproducir("impacto", -3.0, 1.1)
	if golpes_escudo >= D.GOLPES_ESCUDO_GENERADOR:
		_escudo.visible = false
		_simbolo.text = "E: APAGAR %s" % id_generador
		var j: Node = get_tree().get_first_node_in_group("jugador")
		if j != null:
			j.emit_signal("mensaje", "Escudo absorbido: apaga la fuente con E en su consola.")


func terminal_puede(_j: Node) -> bool:
	return estado == "activo"


func terminal_texto(_j: Node) -> String:
	if escudo_activo():
		return "Primero absorbe el escudo de smog con el PURIFICADOR"
	return "E: apagar la fuente de smog"


func terminal_usar(j: Node) -> void:
	if escudo_activo():
		j.emit_signal("mensaje", "El escudo de smog protege la consola. Absórbelo primero.")
		Sonidos.reproducir("clasificar_neutral", -4.0)
		return
	apagar(true)


func apagar(con_efectos: bool) -> void:
	if estado == "apagado":
		return
	estado = "apagado"
	_humo.emitting = false
	_escudo.visible = false
	_pips.visible = false
	remove_from_group("limpiable")
	_simbolo.visible = true
	_simbolo.text = "APAGADO"
	_simbolo.modulate = Color(0.5, 1.0, 0.6)
	if con_efectos:
		Sonidos.reproducir("reparacion")
		apagado.emit(self)
