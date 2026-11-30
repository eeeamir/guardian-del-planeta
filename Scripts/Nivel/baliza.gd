extends Node3D
## Baliza de recuperación (CP). Se activa con E: guarda el progreso, recarga el
## EcoBláster y pasa a ser el punto de reaparición (GDD 4.5 y 7.2).

signal activada(baliza: Node3D)

@export var id_baliza: String = "P01"
var activa: bool = false
var radio_interaccion: float = 0.8

@onready var bandera: Node3D = get_node_or_null("Bandera")
@onready var luz: OmniLight3D = get_node_or_null("Luz")
@onready var anillo: MeshInstance3D = get_node_or_null("Anillo")


func _ready() -> void:
	add_to_group("interactuable")
	add_to_group("baliza")
	if luz != null:
		luz.visible = false


func puede_interactuar(_jugador: Node) -> bool:
	return true


func texto_interaccion(_jugador: Node) -> String:
	return "Recargar en la baliza" if activa else "Activar baliza (guarda tu progreso)"


func resaltar(activo: bool) -> void:
	Resaltado.aplicar(get_node_or_null("Poste"), activo)


func interactuar(jugador: Node) -> void:
	jugador.call("recargar", 1000.0)
	if activa:
		Sonidos.reproducir("reparacion", -4.0)
		jugador.emit_signal("mensaje", "EcoBláster recargado en la baliza.")
		return
	encender(true)
	activada.emit(self)


func encender(con_efectos: bool) -> void:
	activa = true
	if luz != null:
		luz.visible = true
	if anillo != null and anillo.mesh != null:
		var m: StandardMaterial3D = Resaltado.material_plano(Color(0.3, 0.95, 1.0), 1.5)
		anillo.material_override = m
	if bandera != null:
		if con_efectos:
			var t: Tween = create_tween()
			t.tween_property(bandera, "position:y", 2.6, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		else:
			bandera.position.y = 2.6
	if con_efectos:
		Sonidos.reproducir("baliza")


func punto_reaparicion() -> Vector3:
	return global_position + Vector3(0, 1.1, 1.6)
