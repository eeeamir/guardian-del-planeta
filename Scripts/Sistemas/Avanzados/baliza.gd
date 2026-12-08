extends "res://Scripts/Nivel/baliza.gd"
var destino_fase: Vector3 = Vector3.INF
func interactuar(_jugador: Node) -> void:
	if activa: return
	encender(true)
	activada.emit(self)
func texto_interaccion(_jugador: Node) -> String:
	return "Guardar progreso" if not activa else "Progreso guardado"
func punto_reaparicion() -> Vector3:
	return destino_fase if destino_fase != Vector3.INF else super.punto_reaparicion()
