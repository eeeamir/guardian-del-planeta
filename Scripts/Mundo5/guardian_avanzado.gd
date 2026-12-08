extends "res://Scripts/Sistemas/Avanzados/guardian_avanzado.gd"
## Adaptador de escena; la lógica se conserva en Sistemas/Avanzados.

func _init() -> void:
	MUNDO = 5
	MODOS_LOCAL = ["Limpieza", "Estabilizador", "Sembrador", "Purificador"]
