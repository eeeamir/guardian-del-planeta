extends Node3D
## Las dos variantes están colocadas en la escena, no se instancian al jugar.
@export var objetivos: Array[String] = []
@onready var seco: Node3D = $Danado
@onready var verde: Node3D = $Restaurado
var restaurado: bool = false
var transicion: Tween

func _ready() -> void:
	seco.show()
	verde.hide()
	add_to_group("m2_sector_visual")

func set_restaurado(valor: bool) -> void:
	if valor == restaurado:
		return
	restaurado = valor
	if transicion != null and transicion.is_valid():
		transicion.kill()
	seco.visible = not valor
	verde.visible = valor
	verde.scale = Vector3.ONE
	if valor:
		verde.scale = Vector3(1, 0.25, 1)
		transicion = create_tween()
		transicion.tween_property(verde, "scale", Vector3.ONE, 0.7).set_trans(Tween.TRANS_SINE)
