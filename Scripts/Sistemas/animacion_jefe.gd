extends Node3D
## Anima solo el contenedor visual; no mueve colisiones ni objetivos.
@export var pieza: NodePath
@export var amplitud_vertical: float = 0.06
@export var amplitud_giro: float = 0.04
var visual: Node3D
var origen: Vector3
var giro: Vector3
var escala_original: Vector3
var fase_actual: int = 0
var derrotado: bool = false
var tiempo: float = 0.0
var golpe: float = 0.0
var aviso: float = 0.0
var derrota_t: float = 0.0

func _ready() -> void:
	visual = get_node_or_null(pieza) as Node3D
	if visual != null:
		origen = visual.position
		giro = visual.rotation
		escala_original = visual.scale

func actualizar_estado(nueva_fase: int, finalizado: bool) -> void:
	if nueva_fase != fase_actual and not finalizado:
		aviso = 0.9
	fase_actual = nueva_fase
	if finalizado and not derrotado:
		derrota_t = 0.0
	derrotado = finalizado

func impacto() -> void:
	golpe = 0.28

func anticipar() -> void:
	if not derrotado:
		aviso = 0.7

func _process(delta: float) -> void:
	if visual == null or not visible:
		return
	tiempo += delta
	golpe = maxf(0.0, golpe - delta)
	aviso = maxf(0.0, aviso - delta)
	if derrotado:
		derrota_t = minf(1.0, derrota_t + delta * 0.8)
		visual.position = origen + Vector3.DOWN * 0.35 * derrota_t
		visual.rotation = giro + Vector3(0.08, 0, -0.16) * derrota_t
		visual.scale = escala_original.lerp(escala_original * 0.78, derrota_t)
		return
	derrota_t = 0.0
	var pulso: float = sin(PI * golpe / 0.28) if golpe > 0.0 else 0.0
	var tension: float = sin(PI * aviso / 0.9) if aviso > 0.0 else 0.0
	visual.position = origen + Vector3.UP * (sin(tiempo * 2.4) * amplitud_vertical + 0.08 * pulso)
	visual.rotation = giro + Vector3(0.10 * tension - 0.13 * pulso, sin(tiempo * 1.4) * amplitud_giro, 0.06 * pulso)
	visual.scale = escala_original * (1.0 + 0.035 * tension - 0.04 * pulso)
