extends Node3D
## Cada sector conserva sus colisiones y reemplaza solo la representación visual.
const VISUAL = preload("res://Scripts/Sistemas/visual_ajustable.gd")
@export var objetivos: Array[String] = []
@export var suelo_danado: PackedScene
@export var suelo_sano: PackedScene
@export var arbol_danado: PackedScene
@export var arbol_sano: PackedScene
@export var dimensiones: Vector3 = Vector3(4, 0.15, 4)
var seco: Node3D
var verde: Node3D
var restaurado: bool = false

func _ready() -> void:
	seco = Node3D.new()
	verde = Node3D.new()
	add_child(seco)
	add_child(verde)
	if suelo_danado != null:
		var pivote: Node3D = VISUAL.instalar(seco, suelo_danado, dimensiones)
		VISUAL.ajustar(pivote, dimensiones, false, true)
	if suelo_sano != null:
		var pivote: Node3D = VISUAL.instalar(verde, suelo_sano, dimensiones)
		VISUAL.ajustar(pivote, dimensiones, false, true)
	for i in range(2):
		var punto := Vector3(-1.2 if i == 0 else 1.2, 0, -0.8)
		if arbol_danado != null:
			var p := Node3D.new()
			p.position = punto
			seco.add_child(p)
			VISUAL.instalar(p, arbol_danado, Vector3(0.8, 0.6, 0.8))
		if arbol_sano != null:
			var p := Node3D.new()
			p.position = punto
			verde.add_child(p)
			VISUAL.instalar(p, arbol_sano, Vector3(0.8, 0.6, 0.8))
	verde.hide()
	add_to_group("m2_sector_visual")

func set_restaurado(valor: bool) -> void:
	if valor == restaurado or seco == null or verde == null:
		return
	restaurado = valor
	seco.visible = not valor
	verde.visible = valor
	if valor:
		verde.scale = Vector3(1, 0.25, 1)
		create_tween().tween_property(verde, "scale", Vector3.ONE, 0.7).set_trans(Tween.TRANS_SINE)
	else:
		verde.scale = Vector3.ONE


