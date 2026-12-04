extends "res://Scripts/Nivel/baliza.gd"
func interactuar(jugador: Node) -> void:
	if not activa:
		super.interactuar(jugador)
		return
	jugador.call("recargar",1000.0)
	activada.emit(self)
	Sonidos.reproducir("reparacion",-4.0)

func texto_interaccion(_jugador: Node) -> String:
	return "Recargar y guardar progreso"
