class_name MaquinaAire
extends Node3D
## Base de las máquinas de aire limpio del Mundo 3 (purificador de calle,
## rack de cartuchos, dispensador y estación de filtros, torres).
## Se usan con E. Las que tienen "saboteable" pueden ser dañadas por un
## robot saboteador: quedan AVERIADAS hasta neutralizarlo o repararlas con E.

signal usada(maquina: Node3D)
signal saboteada_cambio(maquina: Node3D, saboteada: bool)

const U = preload("res://Scripts/Mundo3/util_m3.gd")
const D = preload("res://Scripts/Mundo3/datos_mundo3.gd")

@export var id_maquina: String = "M1"
@export var saboteable: bool = false
@export var tamano: float = 2.6

var saboteada: bool = false
var reservada: bool = false
var radio_interaccion: float = 0.8
var modelo: Node3D
var letrero: Label3D
var _chispas: CPUParticles3D
var _texto_normal: String = ""
var _color_normal: Color = Color.WHITE


func _ready() -> void:
	add_to_group("interactuable")
	add_to_group("maquina_aire")
	if saboteable:
		add_to_group("saboteable")
	_construir()
	var cuerpo: StaticBody3D = StaticBody3D.new()
	cuerpo.name = "Cuerpo"
	add_child(cuerpo)
	if modelo != null:
		U.colision_de(modelo, cuerpo, 0.8)
		var caja: AABB = U.VISUAL.limites(modelo)
		radio_interaccion = maxf(0.6, maxf(caja.size.x * modelo.scale.x, caja.size.z * modelo.scale.z) * 0.5)


## Cada máquina instala su modelo y su letrero.
func _construir() -> void:
	pass


func poner_letrero(texto: String, color: Color, altura: float) -> void:
	if letrero == null:
		letrero = U.letrero(self, texto, altura, color, 34)
	letrero.text = texto
	letrero.modulate = color
	if not saboteada:
		_texto_normal = texto
		_color_normal = color


# ------------------------------------------------------------ Interacción

func puede_interactuar(j: Node) -> bool:
	if saboteada:
		return not reservada
	return _puede_usar(j)


func texto_interaccion(j: Node) -> String:
	if saboteada:
		return "E: reparar la máquina saboteada"
	return _texto_uso(j)


func resaltar(activo: bool) -> void:
	Resaltado.aplicar(modelo, activo)


func interactuar(j: Node) -> void:
	if saboteada:
		sabotear(false)
		Sonidos.reproducir("reparacion")
		j.emit_signal("mensaje", "Máquina reparada.")
		return
	_usar(j)


func _puede_usar(_j: Node) -> bool:
	return true


func _texto_uso(_j: Node) -> String:
	return "E: usar"


func _usar(_j: Node) -> void:
	pass


func herramientas_de(j: Node) -> HerramientasM3:
	return j.get_node_or_null("HerramientasM3") as HerramientasM3


# ------------------------------------------------------------ Sabotaje

## Una máquina que todavía no funciona no se puede sabotear.
func funcional() -> bool:
	return true


func puede_sabotearse() -> bool:
	return saboteable and funcional() and not saboteada and not reservada


func reservar_sabotaje(si: bool) -> void:
	reservada = si


func sabotear(si: bool) -> void:
	if saboteada == si:
		return
	saboteada = si
	if _chispas == null:
		_chispas = CPUParticles3D.new()
		_chispas.amount = 12
		_chispas.lifetime = 0.5
		_chispas.spread = 80.0
		_chispas.initial_velocity_min = 2.0
		_chispas.initial_velocity_max = 4.0
		var bm: BoxMesh = BoxMesh.new()
		bm.size = Vector3.ONE * 0.08
		var sm: StandardMaterial3D = StandardMaterial3D.new()
		sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		sm.albedo_color = Color(1.0, 0.8, 0.3)
		bm.material = sm
		_chispas.mesh = bm
		_chispas.position.y = 1.6
		add_child(_chispas)
	_chispas.emitting = si
	if letrero != null:
		if si:
			letrero.text = "AVERIADA"
			letrero.modulate = Color(1.0, 0.45, 0.35)
		else:
			letrero.text = _texto_normal
			letrero.modulate = _color_normal
	_al_cambiar_sabotaje(si)
	saboteada_cambio.emit(self, si)


func _al_cambiar_sabotaje(_si: bool) -> void:
	pass
