extends Node3D
## Bolsa de basura frágil (GDD 9.3): al recibir un chorro se rompe, suelta
## residuos y ensucia el sector con manchas que frenan y hay que limpiar.

signal rota(bolsa: Node3D)

@export var id_bolsa: String = "BL"
@export var residuos: Array[String] = ["botella_plastico", "resto_manzana"]
@export var manchas: int = 4

const ESCENA_RESIDUO: PackedScene = preload("res://Scenes/Objetos/residuo.tscn")
const ESCENA_MANCHA: PackedScene = preload("res://Scenes/Objetos/mancha.tscn")

const VISUAL = preload("res://Scripts/Sistemas/visual_ajustable.gd")
const MODELO_BOLSA: PackedScene = preload("res://Assets/Mundo 1/Basura/Monton de Basura2.fbx")

var rota_ya: bool = false


func _ready() -> void:
	add_to_group("limpiable")
	add_to_group("bolsa")
	if get_node_or_null("Cuerpo") == null:
		var c: Node3D = Node3D.new()
		c.name = "Cuerpo"
		add_child(c)
		VISUAL.instalar(c, MODELO_BOLSA, Vector3(1.4, 1.0, 1.0))
		var cuerpo: StaticBody3D = StaticBody3D.new()
		cuerpo.name = "CuerpoFisico"
		var forma: CollisionShape3D = CollisionShape3D.new()
		var caja: BoxShape3D = BoxShape3D.new()
		caja.size = Vector3(1.4, 1.0, 1.0)
		forma.shape = caja
		forma.position = Vector3(0.25, 0.5, 0.1)
		cuerpo.add_child(forma)
		add_child(cuerpo)
	var l: Label3D = Label3D.new()
	l.font = preload("res://Assets/Fonts/Fredoka/Fredoka-Medium.ttf")
	l.name = "Rotulo"
	l.text = "BOLSA ROTA"
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.font_size = 34
	l.outline_size = 8
	l.pixel_size = 0.007
	l.position = Vector3(0.2, 1.6, 0)
	add_child(l)


func esta_limpio() -> bool:
	return rota_ya


func punto_de_mira() -> Vector3:
	return global_position + Vector3.UP * 0.5


func recibir_limpieza(_potencia: float, _punto: Vector3) -> void:
	if rota_ya:
		return
	romper(true, [])


func romper(efectos: bool, ya_recogidos: Array) -> void:
	rota_ya = true
	remove_from_group("limpiable")
	var cuerpo: Node = get_node_or_null("CuerpoFisico")
	if cuerpo != null:
		cuerpo.queue_free()
	hide()
	var padre: Node = get_parent()
	for i in range(residuos.size()):
		var id_r: String = "%s_r%d" % [id_bolsa, i]
		if id_r in ya_recogidos:
			continue
		var r: Node3D = ESCENA_RESIDUO.instantiate() as Node3D
		r.set("tipo", residuos[i])
		r.set("id_residuo", id_r)
		r.add_to_group("residuo_de_" + id_bolsa)
		padre.add_child(r)
		r.global_position = global_position + Vector3(-0.8 + i * 1.6, 0, 0.9)
	if efectos:
		Sonidos.reproducir("mugrin_desarmado", -4.0, 0.8)
		for i in range(manchas):
			var m: Node3D = ESCENA_MANCHA.instantiate() as Node3D
			padre.add_child(m)
			var a: float = TAU * float(i) / float(manchas)
			m.global_position = global_position + Vector3(cos(a), 0, sin(a)) * 1.6
		rota.emit(self)
