extends Node3D
## Punto de salida (SA). Permanece apagado hasta cumplir los objetivos
## obligatorios; después el jugador lo alcanza para cerrar la misión (GDD 4.2).

signal alcanzada

var activa: bool = false

@onready var zona: Area3D = get_node_or_null("Zona")
@onready var visual: Node3D = get_node_or_null("Visual")
@onready var bloqueo: Node3D = get_node_or_null("Bloqueado")


func _ready() -> void:
	add_to_group("salida")
	if visual != null:
		visual.visible = false
	if zona != null:
		zona.body_entered.connect(_al_entrar)


func activar() -> void:
	if activa:
		return
	activa = true
	if bloqueo != null:
		bloqueo.hide()
	if visual != null:
		visual.visible = true
		visual.scale = Vector3.ONE * 0.05
		var t: Tween = create_tween()
		t.tween_property(visual, "scale", Vector3.ONE, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _process(delta: float) -> void:
	if activa and visual != null:
		var bandera: Node3D = visual.get_node_or_null("Bandera") as Node3D
		if bandera != null:
			bandera.rotation.y += delta * 1.5


func _al_entrar(cuerpo: Node3D) -> void:
	if activa and cuerpo.is_in_group("jugador"):
		alcanzada.emit()
