extends Node3D
## Dispensador de recargas: canjea monedas de nitrógeno por carga del
## EcoBláster (GDD 5.3). Las monedas no sustituyen la XP ni el reciclaje.

@export var costo_nitrogeno: int = 3
@export var carga_entregada: float = 100.0
var radio_interaccion: float = 0.6


func _ready() -> void:
	add_to_group("interactuable")


func puede_interactuar(_jugador: Node) -> bool:
	return true


func texto_interaccion(_jugador: Node) -> String:
	return "Canjear %d nitrógeno por carga (tienes %d)" % [costo_nitrogeno, Progreso.monedas("nitrogeno")]


func resaltar(activo: bool) -> void:
	Resaltado.aplicar(get_node_or_null("Cuerpo"), activo)


func interactuar(jugador: Node) -> void:
	if float(jugador.get("carga")) >= float(jugador.get("carga_maxima")):
		jugador.emit_signal("mensaje", "El EcoBláster ya tiene la carga completa.")
		return
	if not Progreso.gastar_monedas("nitrogeno", costo_nitrogeno):
		Sonidos.reproducir("clasificar_neutral", -4.0)
		jugador.emit_signal("mensaje", "Necesitas %d monedas de nitrógeno. Búscalas flotando por el parque." % costo_nitrogeno)
		return
	jugador.call("recargar", carga_entregada)
	Sonidos.reproducir("reparacion")
	jugador.emit_signal("mensaje", "Recarga entregada: EcoBláster al máximo.")
