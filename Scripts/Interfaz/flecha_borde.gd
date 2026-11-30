extends Control
## Flecha en el borde de la pantalla que apunta al objetivo cuando no se ve.

@export var color: Color = Color(1.0, 0.85, 0.2)
var angulo: float = 0.0:
	set(valor):
		angulo = valor
		queue_redraw()


func _draw() -> void:
	var c: Vector2 = size * 0.5
	var r: float = minf(size.x, size.y) * 0.5
	var punta: Vector2 = c + Vector2.from_angle(angulo) * r
	var izq: Vector2 = c + Vector2.from_angle(angulo + 2.5) * r * 0.75
	var der: Vector2 = c + Vector2.from_angle(angulo - 2.5) * r * 0.75
	var puntos: PackedVector2Array = [punta, izq, c + Vector2.from_angle(angulo) * r * 0.1, der]
	draw_colored_polygon(puntos, color)
	var borde: PackedVector2Array = puntos.duplicate()
	borde.append(punta)
	draw_polyline(borde, Color(0, 0, 0, 0.7), 3.0, true)
