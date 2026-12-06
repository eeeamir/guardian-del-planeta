extends "res://Scripts/Sistemas/Avanzados/nivel.gd"
## Adaptador de escena; la lógica se conserva en Sistemas/Avanzados.

func _init() -> void:
	MUNDO = 5
	MODOS_LOCAL = ["Limpieza","Sembrador","Riego","Desarmador","Purificador","Red","Hielo","Estabilizador"]
	TITULOS = ["Vuelo entre nodos","Escudos atmosféricos","Solaris"]
	RUTAS = ["res://Scenes/Mundo5/nivel_1_vuelo.tscn","res://Scenes/Mundo5/nivel_2_escudos.tscn","res://Scenes/Mundo5/nivel_3_solaris.tscn"]
