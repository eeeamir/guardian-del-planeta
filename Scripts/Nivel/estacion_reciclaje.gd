extends Node3D
## Estación de reciclaje (RC). Con E abre la clasificación del inventario y
## recarga el EcoBláster (GDD 5.2 "recuperable mediante estaciones").
## Cada compartimiento tiene nombre, color y símbolo propios.

signal abrir_clasificacion(estacion: Node3D)

@export var id_estacion: String = "RC1"
@export var recarga_habilitada: bool = true
var radio_interaccion: float = 1.6
const VISUAL = preload("res://Scripts/Sistemas/visual_ajustable.gd")
var _rotulo_asset: Label3D
var _tween_asset: Tween


func _ready() -> void:
	add_to_group("interactuable")
	add_to_group("estacion")
	if not has_node("Compartimientos"):
		_preparar_asset_importado()


func _preparar_asset_importado() -> void:
	# La estación del nivel 1 conserva su FBX, escala y posición originales.
	var caja: AABB = VISUAL.limites(self)
	if caja.size.length_squared() < 0.001:
		return
	var fisica: StaticBody3D = StaticBody3D.new()
	fisica.name = "CuerpoFisico"
	var colision: CollisionShape3D = CollisionShape3D.new()
	var forma: BoxShape3D = BoxShape3D.new()
	forma.size = caja.size
	colision.shape = forma
	colision.position = caja.get_center()
	fisica.add_child(colision)
	add_child(fisica)
	# Permite interactuar desde el borde, incluso con la escala original del FBX.
	var dimensiones: Vector3 = caja.size * global_transform.basis.get_scale().abs()
	radio_interaccion = maxf(1.6, maxf(dimensiones.x, dimensiones.z) * 0.5)
	_rotulo_asset = Label3D.new()
	_rotulo_asset.font = preload("res://Assets/Fonts/Fredoka/Fredoka-Medium.ttf")
	_rotulo_asset.name = "Titulo"
	_rotulo_asset.text = "ESTACIÓN DE RECICLAJE"
	_rotulo_asset.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_rotulo_asset.font_size = 48
	_rotulo_asset.outline_size = 10
	_rotulo_asset.pixel_size = 0.004
	_rotulo_asset.modulate = Color(0.6, 1.0, 0.7)
	_rotulo_asset.position = Vector3(caja.get_center().x, caja.end.y + 0.4, caja.get_center().z)
	add_child(_rotulo_asset)


func _feedback_asset(categoria: String, correcto: bool) -> void:
	if _rotulo_asset == null or not CatalogoResiduos.CATEGORIAS.has(categoria):
		return
	if _tween_asset != null and _tween_asset.is_valid():
		_tween_asset.kill()
	_rotulo_asset.text = ("✓ " if correcto else "Recipiente: ") + String(CatalogoResiduos.CATEGORIAS[categoria]["nombre"])
	_rotulo_asset.modulate = CatalogoResiduos.CATEGORIAS[categoria]["color"]
	_tween_asset = create_tween()
	_tween_asset.tween_interval(1.4)
	_tween_asset.tween_callback(_restaurar_rotulo)


func _restaurar_rotulo() -> void:
	if _rotulo_asset != null:
		_rotulo_asset.text = "ESTACIÓN DE RECICLAJE"
		_rotulo_asset.modulate = Color(0.6, 1.0, 0.7)


func puede_interactuar(_jugador: Node) -> bool:
	return true


func texto_interaccion(jugador: Node) -> String:
	var cantidad: int = (jugador.get("inventario") as Array).size()
	if not recarga_habilitada:
		return "Clasificar residuos (%d)" % cantidad
	if cantidad == 0:
		return "Recargar EcoBláster (no llevas residuos)"
	return "Clasificar residuos (%d) y recargar" % cantidad


func resaltar(activo: bool) -> void:
	var titulo := get_node_or_null("Titulo") as Label3D
	if titulo != null and (_tween_asset == null or not _tween_asset.is_running()):
		titulo.modulate = Color(1.0, 0.94, 0.55) if activo else Color(0.6, 1.0, 0.7)


func interactuar(jugador: Node) -> void:
	if recarga_habilitada:
		jugador.call("recargar", 1000.0)
	Sonidos.reproducir("reparacion", -4.0)
	if (jugador.get("inventario") as Array).is_empty():
		jugador.emit_signal("mensaje", "Trae residuos para clasificarlos aquí." if not recarga_habilitada else "Limpiador recargado. Trae residuos para clasificarlos aquí.")
		return
	abrir_clasificacion.emit(self)


## Ilumina brevemente el compartimiento correcto tras un error (GDD 4.3).
func iluminar(categoria: String) -> void:
	var c: Node3D = get_node_or_null("Compartimientos/" + categoria) as Node3D
	if c == null:
		_feedback_asset(categoria, false)
		return
	var luz: OmniLight3D = OmniLight3D.new()
	luz.light_color = CatalogoResiduos.CATEGORIAS[categoria]["color"]
	luz.light_energy = 3.0
	luz.omni_range = 2.5
	luz.position = Vector3(0, 2.0, 0.8)
	c.add_child(luz)
	var t: Tween = create_tween()
	t.tween_property(c, "scale", Vector3.ONE * 1.12, 0.15)
	t.tween_property(c, "scale", Vector3.ONE, 0.15)
	t.tween_property(c, "scale", Vector3.ONE * 1.12, 0.15)
	t.tween_property(c, "scale", Vector3.ONE, 0.15)
	t.tween_property(luz, "light_energy", 0.0, 0.8)
	t.tween_callback(luz.queue_free)


## Pequeño salto de la tapa al recibir un residuo correcto.
func confirmar(categoria: String) -> void:
	var tapa: Node3D = get_node_or_null("Compartimientos/%s/VisualAsset" % categoria) as Node3D
	if tapa == null:
		_feedback_asset(categoria, true)
		return
	var y: float = 0.0
	var t: Tween = create_tween()
	t.tween_property(tapa, "position:y", y + 0.12, 0.1)
	t.tween_property(tapa, "position:y", y, 0.18).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
