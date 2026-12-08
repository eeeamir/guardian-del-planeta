class_name FiltroSuelto
extends Node3D
## Filtro nuevo suelto (N30): se recoge por contacto y suma filtro a la máscara.

signal recogido_filtro(objeto: Node3D)

const U = preload("res://Scripts/Mundo3/util_m3.gd")
const D = preload("res://Scripts/Mundo3/datos_mundo3.gd")

@export var id_objeto: String = "F1"
var tomado: bool = false
var _visual: Node3D
var _t: float = 0.0


func _ready() -> void:
	add_to_group("filtro_suelto")
	_visual = Node3D.new()
	_visual.position.y = 0.4
	add_child(_visual)
	U.modelo(_visual, "Funcionales/N30_Filtro_nuevo.fbx", 1.1)
	var zona: Area3D = Area3D.new()
	var f: CollisionShape3D = CollisionShape3D.new()
	var s: SphereShape3D = SphereShape3D.new()
	s.radius = 1.0
	f.shape = s
	f.position.y = 0.8
	zona.add_child(f)
	add_child(zona)
	zona.body_entered.connect(_al_entrar)


func _process(delta: float) -> void:
	_t += delta
	_visual.rotation.y += delta * 1.5
	_visual.position.y = 0.4 + sin(_t * 2.2) * 0.1


func _al_entrar(cuerpo: Node3D) -> void:
	if tomado or not cuerpo.is_in_group("jugador"):
		return
	var h: HerramientasM3 = cuerpo.get_node_or_null("HerramientasM3") as HerramientasM3
	if h == null:
		return
	if h.filtro >= D.FILTRO_MAXIMO:
		cuerpo.emit_signal("mensaje", "Tu filtro está lleno: guarda este para después.")
		return
	h.sumar_filtro(D.FILTRO_RECOGIBLE)
	Sonidos.reproducir("recoger")
	cuerpo.emit_signal("mensaje", "Filtro nuevo: +%d %%." % int(D.FILTRO_RECOGIBLE))
	retirar()
	recogido_filtro.emit(self)


func retirar() -> void:
	tomado = true
	hide()
	process_mode = Node.PROCESS_MODE_DISABLED
