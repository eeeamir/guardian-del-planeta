extends Node3D
## Residuo que se recoge con E y se clasifica en la estación (GDD 5.5).
## El cuerpo cambia según el tipo y arriba flota un icono del residuo.
## Un único sprite cambia de icono a rótulo con icono al acercarse.

signal recogido(residuo: Node3D)

@export var tipo: String = "botella_plastico"
@export var id_residuo: String = ""

const VISUAL = preload("res://Scripts/Sistemas/visual_ajustable.gd")
const ASSETS_RESIDUO: Dictionary = {
	"botella_vidrio": preload("res://Assets/Mundo 1/Basura/Botella de Vidrio.fbx"),
	"lata": preload("res://Assets/Mundo 1/Basura/Lata de Frijoles.fbx"),
	"cascara_banana": preload("res://Assets/Mundo 1/Basura/Materia Organica.fbx"),
	"resto_manzana": preload("res://Assets/Mundo 1/Basura/Materia Organica.fbx"),
}
const ICONOS_RESIDUO: Dictionary = {
	"botella_plastico": preload("res://Assets/UI/Reciclaje/Emojis/botella_plastico.png"),
	"bolsa_plastico": preload("res://Assets/UI/Reciclaje/Emojis/bolsa_plastico.png"),
	"caja_carton": preload("res://Assets/UI/Reciclaje/Emojis/caja_carton.png"),
	"periodico": preload("res://Assets/UI/Reciclaje/Emojis/periodico.png"),
	"cascara_banana": preload("res://Assets/UI/Reciclaje/Emojis/cascara_banana.png"),
	"resto_manzana": preload("res://Assets/UI/Reciclaje/Emojis/resto_manzana.png"),
	"lata": preload("res://Assets/UI/Reciclaje/Emojis/lata.png"),
	"tapa_metal": preload("res://Assets/UI/Reciclaje/Emojis/tapa_metal.png"),
	"botella_vidrio": preload("res://Assets/UI/Reciclaje/Emojis/botella_vidrio.png"),
	"frasco_vidrio": preload("res://Assets/UI/Reciclaje/Emojis/frasco_vidrio.png"),
}

const ROTULOS_RESIDUO: Dictionary = {
	"botella_plastico": preload("res://Assets/UI/Reciclaje/Rotulos/botella_plastico.png"),
	"bolsa_plastico": preload("res://Assets/UI/Reciclaje/Rotulos/bolsa_plastico.png"),
	"caja_carton": preload("res://Assets/UI/Reciclaje/Rotulos/caja_carton.png"),
	"periodico": preload("res://Assets/UI/Reciclaje/Rotulos/periodico.png"),
	"cascara_banana": preload("res://Assets/UI/Reciclaje/Rotulos/cascara_banana.png"),
	"resto_manzana": preload("res://Assets/UI/Reciclaje/Rotulos/resto_manzana.png"),
	"lata": preload("res://Assets/UI/Reciclaje/Rotulos/lata.png"),
	"tapa_metal": preload("res://Assets/UI/Reciclaje/Rotulos/tapa_metal.png"),
	"botella_vidrio": preload("res://Assets/UI/Reciclaje/Rotulos/botella_vidrio.png"),
	"frasco_vidrio": preload("res://Assets/UI/Reciclaje/Rotulos/frasco_vidrio.png"),
}

var radio_interaccion: float = 0.2
var _cuerpo: Node3D
var _simbolo: Sprite3D
var _seleccionado: bool = false
var _tiempo: float = 0.0
var _tomado: bool = false


func _ready() -> void:
	add_to_group("interactuable")
	add_to_group("residuo")
	_tiempo = randf() * TAU
	_construir()


func _construir() -> void:
	_cuerpo = Node3D.new()
	_cuerpo.name = "Cuerpo"
	add_child(_cuerpo)
	if ASSETS_RESIDUO.has(tipo):
		VISUAL.instalar(_cuerpo, ASSETS_RESIDUO[tipo] as PackedScene, Vector3(0.58, 0.5, 0.52))
	else:
		match tipo:
			"botella_plastico":
				_cuerpo.add_child(_cilindro(0.1, 0.36, Color(0.85, 0.95, 1.0, 0.85), Vector3(0, 0.18, 0)))
				_cuerpo.add_child(_cilindro(0.05, 0.08, Color(0.95, 0.75, 0.1), Vector3(0, 0.4, 0)))
				_cuerpo.rotation.z = deg_to_rad(80)
				_cuerpo.position.y = 0.1
			"bolsa_plastico":
				_cuerpo.add_child(Resaltado.caja(Vector3(0.42, 0.34, 0.36), Color(0.96, 0.92, 0.6), Vector3(0, 0.17, 0)))
				_cuerpo.add_child(Resaltado.caja(Vector3(0.12, 0.12, 0.06), Color(0.96, 0.92, 0.6), Vector3(0, 0.38, 0)))
			"caja_carton":
				_cuerpo.add_child(Resaltado.caja(Vector3(0.48, 0.32, 0.38), Color(0.72, 0.52, 0.3), Vector3(0, 0.16, 0)))
				_cuerpo.add_child(Resaltado.caja(Vector3(0.5, 0.04, 0.1), Color(0.6, 0.42, 0.22), Vector3(0, 0.33, 0)))
			"periodico":
				_cuerpo.add_child(Resaltado.caja(Vector3(0.5, 0.08, 0.36), Color(0.88, 0.88, 0.84), Vector3(0, 0.04, 0)))
				_cuerpo.add_child(Resaltado.caja(Vector3(0.3, 0.02, 0.08), Color(0.25, 0.25, 0.25), Vector3(0, 0.09, -0.08)))
			"cascara_banana":
				_cuerpo.add_child(Resaltado.caja(Vector3(0.42, 0.1, 0.12), Color(0.95, 0.85, 0.2), Vector3(0, 0.05, 0)))
				_cuerpo.add_child(Resaltado.caja(Vector3(0.12, 0.1, 0.3), Color(0.85, 0.75, 0.15), Vector3(0.18, 0.05, 0.12)))
			"resto_manzana":
				_cuerpo.add_child(Resaltado.caja(Vector3(0.24, 0.28, 0.24), Color(0.85, 0.2, 0.18), Vector3(0, 0.14, 0)))
				_cuerpo.add_child(Resaltado.caja(Vector3(0.04, 0.1, 0.04), Color(0.4, 0.25, 0.1), Vector3(0, 0.33, 0)))
			"lata":
				_cuerpo.add_child(_cilindro(0.1, 0.26, Color(0.75, 0.78, 0.82), Vector3(0, 0.13, 0)))
				_cuerpo.add_child(_cilindro(0.101, 0.1, Color(0.85, 0.2, 0.2), Vector3(0, 0.13, 0)))
				_cuerpo.rotation.x = deg_to_rad(90)
				_cuerpo.position.y = 0.1
			"tapa_metal":
				_cuerpo.add_child(_cilindro(0.14, 0.04, Color(0.7, 0.72, 0.76), Vector3(0, 0.02, 0)))
			"botella_vidrio":
				_cuerpo.add_child(_cilindro(0.1, 0.34, Color(0.25, 0.7, 0.4, 0.8), Vector3(0, 0.17, 0)))
				_cuerpo.add_child(_cilindro(0.045, 0.14, Color(0.25, 0.7, 0.4, 0.8), Vector3(0, 0.4, 0)))
				_cuerpo.rotation.z = deg_to_rad(75)
				_cuerpo.position.y = 0.1
			"frasco_vidrio":
				_cuerpo.add_child(_cilindro(0.12, 0.22, Color(0.6, 0.9, 0.75, 0.75), Vector3(0, 0.11, 0)))
				_cuerpo.add_child(_cilindro(0.125, 0.05, Color(0.7, 0.7, 0.7), Vector3(0, 0.24, 0)))
			_:
				_cuerpo.add_child(Resaltado.caja(Vector3(0.3, 0.3, 0.3), Color(0.5, 0.5, 0.5), Vector3(0, 0.15, 0)))
	_simbolo = Sprite3D.new()
	_simbolo.name = "IconoResiduo"
	_simbolo.texture = ICONOS_RESIDUO.get(tipo, null) as Texture2D
	_simbolo.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_simbolo.no_depth_test = false
	_simbolo.shaded = false
	_simbolo.double_sided = true
	_simbolo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_simbolo.pixel_size = 0.006
	_simbolo.position = Vector3(0, 0.85, 0)
	add_child(_simbolo)


func _cilindro(radio: float, alto: float, color: Color, pos: Vector3) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	var c: CylinderMesh = CylinderMesh.new()
	c.top_radius = radio
	c.bottom_radius = radio
	c.height = alto
	c.radial_segments = 10
	c.rings = 1
	c.material = Resaltado.material_plano(color)
	mi.mesh = c
	mi.position = pos
	return mi


func _process(delta: float) -> void:
	_tiempo += delta
	if _simbolo != null:
		_simbolo.position.y = 1.25 if _seleccionado else 0.85 + sin(_tiempo * 2.5) * 0.06


func puede_interactuar(_jugador: Node) -> bool:
	return not _tomado


func texto_interaccion(jugador: Node) -> String:
	if jugador.call("inventario_lleno"):
		return "Inventario lleno: ve a la estación de reciclaje"
	return "Recoger %s" % CatalogoResiduos.nombre_de(tipo).to_lower()


func resaltar(activo: bool) -> void:
	# No usar material_overlay: el contorno de las mallas importadas puede
	# generar fragmentos amarillos lejos del residuo al expandir sus vértices.
	_seleccionado = activo
	if _simbolo != null:
		_simbolo.texture = (ROTULOS_RESIDUO if activo else ICONOS_RESIDUO).get(tipo, null) as Texture2D
		_simbolo.pixel_size = 0.0055 if activo else 0.006
		_simbolo.position.y = 1.25 if activo else 0.85


func interactuar(jugador: Node) -> void:
	if _tomado:
		return
	if not jugador.call("agregar_residuo", tipo, id_residuo):
		Sonidos.reproducir("clasificar_neutral", -6.0)
		return
	_tomado = true
	remove_from_group("interactuable")
	Sonidos.reproducir("recoger")
	recogido.emit(self)
	var t: Tween = create_tween()
	t.set_parallel(true)
	t.tween_property(self, "global_position", (jugador as Node3D).global_position + Vector3.UP * 1.2, 0.25)
	t.tween_property(self, "scale", Vector3.ONE * 0.2, 0.25)
	t.chain().tween_callback(queue_free)
