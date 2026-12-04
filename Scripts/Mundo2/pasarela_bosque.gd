@tool
extends Node3D
## Geometría física simple separada del FBX decorativo; rampa accesible sin salto.
const VISUAL = preload("res://Scripts/Sistemas/visual_ajustable.gd")
@export var plataforma: PackedScene
@export var rampa: PackedScene
@export_range(0.3, 1.6, 0.1) var altura: float = 0.8
@export var ancho: float = 4.0
@export var profundidad: float = 4.0
@export var recorrido: float = 3.0

func _ready() -> void:
	if has_node("BasePasarela"):
		return
	_soporte("BasePasarela", Vector3(ancho, altura, profundidad), Vector3(0, altura * 0.5, 0), 0.0, Color(0.43, 0.29, 0.17))
	var largo: float = sqrt(recorrido * recorrido + altura * altura)
	var angulo: float = atan2(altura, recorrido)
	var inclinada := _soporte("RampaFisica", Vector3(ancho, 0.20, largo), Vector3(0, altura * 0.5 - 0.10, profundidad * 0.5 + recorrido * 0.5), angulo, Color(0.51, 0.40, 0.23))
	if plataforma != null:
		var capa := Node3D.new()
		capa.position.y = altura - 0.04
		add_child(capa)
		_modelo(capa, plataforma, Vector3(ancho, 0.13, profundidad))
	if rampa != null:
		var capa := Node3D.new()
		inclinada.add_child(capa)
		capa.position.y = 0.09
		_modelo(capa, rampa, Vector3(ancho, 0.12, largo))

func _modelo(padre: Node3D, escena: PackedScene, medidas: Vector3) -> void:
	var pivote: Node3D = VISUAL.instalar(padre, escena, medidas)
	VISUAL.ajustar(pivote, medidas, false, true)

func _soporte(nombre: String, tamano: Vector3, punto: Vector3, giro: float, color: Color) -> StaticBody3D:
	var cuerpo := StaticBody3D.new()
	cuerpo.name = nombre
	cuerpo.position = punto
	cuerpo.rotation.x = giro
	add_child(cuerpo)
	cuerpo.add_to_group("no_transparentar")
	var c := CollisionShape3D.new()
	var caja := BoxShape3D.new()
	caja.size = tamano
	c.shape = caja
	cuerpo.add_child(c)
	var v := MeshInstance3D.new()
	var m := BoxMesh.new()
	m.size = tamano
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.95
	m.material = mat
	v.mesh = m
	cuerpo.add_child(v)
	return cuerpo
