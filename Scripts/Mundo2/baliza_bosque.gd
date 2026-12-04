extends "res://Scripts/Nivel/baliza.gd"

func texto_interaccion(_jugador: Node) -> String:
	return "Recargar y guardar progreso" if activa else "Activar baliza y guardar"

func interactuar(jugador: Node) -> void:
	if not activa:
		super.interactuar(jugador)
		return
	jugador.call("recargar", 1000.0)
	Sonidos.reproducir("reparacion", -4.0)
	activada.emit(self)

