@tool
class_name IconoMaterial
extends Control
## Dibuja una ilustración low poly de cada categoría de reciclaje.
## Se usa en el HUD, el inventario y la estación (icono reconocible + color).

@export_enum("plastico", "papel", "organico", "metal", "vidrio", "vacio") var categoria: String = "plastico":
	set(valor):
		categoria = valor
		queue_redraw()
@export var resaltado: bool = false:
	set(valor):
		resaltado = valor
		queue_redraw()


const TEXTURAS: Dictionary = {
	"plastico": preload("res://Assets/UI/Reciclaje/plastico.png"),
	"papel": preload("res://Assets/UI/Reciclaje/papel.png"),
	"organico": preload("res://Assets/UI/Reciclaje/organico.png"),
	"metal": preload("res://Assets/UI/Reciclaje/metal.png"),
	"vidrio": preload("res://Assets/UI/Reciclaje/vidrio.png"),
}


func _draw() -> void:
	var lado: float = minf(size.x, size.y)
	var centro: Vector2 = size * 0.5
	if not TEXTURAS.has(categoria):
		draw_arc(centro, lado * 0.36, 0.0, TAU, 32, Color(1, 1, 1, 0.25), 2.0, true)
		return
	var textura: Texture2D = TEXTURAS[categoria]
	var dimension: Vector2 = Vector2.ONE * lado
	draw_texture_rect(textura, Rect2(centro - dimension * 0.5, dimension), false)
	if resaltado:
		draw_arc(centro, lado * 0.48, 0.0, TAU, 32, Color(1, 1, 1, 0.8), 1.5, true)
