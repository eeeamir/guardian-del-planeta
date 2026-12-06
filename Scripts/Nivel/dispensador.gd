@tool
extends Node3D
## Recarga compartida: modelo y tipo de munición independientes del mundo.
const VISUAL = preload("res://Scripts/Sistemas/visual_ajustable.gd")
@export var costo_nitrogeno: int = 3
@export var carga_entregada: float = 100.0
@export var cooldown: float = 0.0
@export_enum("limpiador", "semillas") var municion: String = "limpiador"
@export var recurso: PackedScene
@export var dimensiones: Vector3 = Vector3(2, 2.5, 2)
var radio_interaccion: float = 0.8
var restante: float = 0.0
var rotulo: Label3D

func _ready() -> void:
	if Engine.is_editor_hint():
		if recurso != null and not has_node("ModeloAsset"):
			VISUAL.instalar(self, recurso, dimensiones)
		set_process(false)
		return
	add_to_group("interactuable")
	add_to_group("recarga_" + municion)
	if recurso != null:
		VISUAL.instalar(self, recurso, dimensiones)
		var caja: AABB = VISUAL.limites(self)
		if caja.size.length_squared() > 0.001:
			var cuerpo := StaticBody3D.new()
			cuerpo.name = "CuerpoFisico"
			add_child(cuerpo)
			var col := CollisionShape3D.new()
			var forma := BoxShape3D.new()
			forma.size = caja.size
			col.shape = forma
			col.position = caja.get_center()
			cuerpo.add_child(col)
			var escala: Vector3 = global_transform.basis.get_scale().abs()
			radio_interaccion = maxf(0.8, maxf(caja.size.x * escala.x, caja.size.z * escala.z) * 0.5)
		rotulo = Label3D.new()
		rotulo.font = preload("res://Assets/Fonts/Fredoka/Fredoka-Medium.ttf")
		rotulo.name = "Rotulo"
		rotulo.position.y = dimensiones.y + 0.35
		rotulo.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		rotulo.font_size = 40
		rotulo.outline_size = 10
		rotulo.pixel_size = 0.006
		add_child(rotulo)
	else:
		rotulo = get_node_or_null("Rotulo") as Label3D
	_actualizar_rotulo()

func _process(delta: float) -> void:
	if restante > 0.0:
		restante = maxf(0.0, restante - delta)
		_actualizar_rotulo()

func _nombre() -> String:
	return "SEMILLERO" if municion == "semillas" else "DISPENSADOR"

func _actualizar_rotulo() -> void:
	if rotulo == null:
		return
	var estado: String = "%ds" % ceili(restante) if restante > 0.0 else ("%d nitrógeno" % costo_nitrogeno if costo_nitrogeno > 0 else "Disponible · Gratis")
	rotulo.text = _nombre() + "\n" + estado
	rotulo.modulate = Color(0.76, 1, 0.48) if municion == "semillas" else Color(0.6, 0.9, 1)

func puede_interactuar(jugador: Node) -> bool:
	return municion != "semillas" or jugador.has_method("recargar_semillas")

func texto_interaccion(_jugador: Node) -> String:
	if restante > 0.0:
		return "%s · espera %ds" % [_nombre(), ceili(restante)]
	return "Recargar %s (%s)" % [municion, "%d nitrógeno" % costo_nitrogeno if costo_nitrogeno > 0 else "gratis"]

func resaltar(activo: bool) -> void:
	if rotulo != null:
		rotulo.modulate = Color.YELLOW if activo else (Color(0.76, 1, 0.48) if municion == "semillas" else Color(0.6, 0.9, 1))

func interactuar(jugador: Node) -> void:
	if not puede_interactuar(jugador):
		return
	if restante > 0.0:
		jugador.emit_signal("mensaje", "Espera %d segundos para la próxima recarga." % ceili(restante))
		return
	var lleno: bool = int(jugador.get("semillas")) >= int(jugador.get("semillas_maximas")) if municion == "semillas" else float(jugador.get("carga")) >= float(jugador.get("carga_maxima"))
	if lleno:
		jugador.emit_signal("mensaje", "Ya tienes la munición completa: " + municion)
		return
	if costo_nitrogeno > 0 and not Progreso.gastar_monedas("nitrogeno", costo_nitrogeno):
		Sonidos.reproducir("clasificar_neutral", -4.0)
		jugador.emit_signal("mensaje", "Necesitas %d nitrógeno para recargar." % costo_nitrogeno)
		return
	if municion == "semillas":
		jugador.call("recargar_semillas", int(jugador.get("semillas_maximas")))
	else:
		jugador.call("recargar", carga_entregada)
	if costo_nitrogeno > 0:
		Progreso.guardar()
	restante = cooldown
	_actualizar_rotulo()
	Sonidos.reproducir("reparacion")
	jugador.emit_signal("mensaje", "Recarga de %s completada." % municion)
