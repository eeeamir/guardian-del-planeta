extends Node3D
## Objeto que se recoge por contacto con un Area3D (GDD 5.3):
## EcoDatos, monedas de recurso y cápsulas de reparación.

signal recogido(objeto: Node3D)

@export_enum("ecodato", "moneda", "capsula") var clase: String = "moneda"
@export var id_objeto: String = ""
## Para monedas: nitrogeno, oxigeno o calor.
@export var tipo_moneda: String = "nitrogeno"
## Para EcoDatos: título y texto educativo breve.
@export var titulo: String = ""
@export_multiline var texto: String = ""

var tomado: bool = false
var _base_y: float = 0.0
var _t: float = 0.0

@onready var visual: Node3D = get_node_or_null("Visual")
@onready var zona: Area3D = get_node_or_null("Zona")


func _ready() -> void:
	add_to_group("recolectable")
	add_to_group(clase)
	_t = randf() * TAU
	if visual != null:
		_base_y = visual.position.y
	if zona != null:
		zona.body_entered.connect(_al_entrar)


func _process(delta: float) -> void:
	_t += delta
	if visual != null:
		visual.rotation.y += delta * (2.5 if clase == "moneda" else 1.2)
		visual.position.y = _base_y + sin(_t * 2.2) * 0.12


func _al_entrar(cuerpo: Node3D) -> void:
	if tomado or not cuerpo.is_in_group("jugador"):
		return
	if clase == "capsula":
		if not cuerpo.call("curar", 2):
			cuerpo.emit_signal("mensaje", "Tu vida está completa: guarda la cápsula para después.")
			return
		Sonidos.reproducir("reparacion")
	elif clase == "moneda":
		Progreso.sumar_monedas(tipo_moneda, 1)
		Sonidos.reproducir("moneda", -3.0, randf_range(0.95, 1.1))
	else:
		Sonidos.reproducir("ecodato")
	retirar(true)
	recogido.emit(self)


## Quita el objeto del escenario. Sin efectos se usa al restaurar una baliza.
func retirar(con_efectos: bool) -> void:
	tomado = true
	if zona != null:
		zona.set_deferred("monitoring", false)
	if not con_efectos or visual == null:
		hide()
		return
	var t: Tween = create_tween()
	t.set_parallel(true)
	t.tween_property(visual, "position:y", visual.position.y + 1.2, 0.3)
	t.tween_property(visual, "scale", Vector3.ONE * 0.05, 0.3)
	t.chain().tween_callback(hide)
