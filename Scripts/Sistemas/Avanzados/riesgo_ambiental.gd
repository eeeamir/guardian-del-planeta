extends Node3D
## Riesgos ambientales, separados de los objetivos de restauración.
@export var tipo: String = "oleaje"
@export var radio: float = 3.6
@export var intervalo: float = 6.0
@export var fase_desde: int = 1
@export var fase_hasta: int = 4
@export var desactivar_con: Array[String] = []
var aviso: MeshInstance3D
var marca: MeshInstance3D
var tiempo: float = 0.0
var nivel: Node
var jugador: Node3D
var fijado: Vector3
var preparando: bool = false

func _ready() -> void:
	nivel = get_parent().get_parent()
	jugador = nivel.get_node("JugadorGuia")
	aviso = _disco(Color(1,0.25,0.07,0.28),radio)
	marca = _disco(Color(0.65,0.85,1,0.55),radio)
	aviso.hide()
	marca.hide()
	tiempo = intervalo

func _disco(color: Color, r: float) -> MeshInstance3D:
	var v := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = r
	mesh.bottom_radius = r
	mesh.height = 0.035
	var mat := StandardMaterial3D.new()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = color
	mesh.material = mat
	v.mesh = mesh
	add_child(v)
	v.top_level = true
	return v

func _desactivado() -> bool:
	if bool(nivel.get("terminado")) or (int(nivel.get("numero")) == 3 and bool(nivel.call("_obligatorios_cumplidos"))) or int(nivel.get("fase")) < fase_desde or int(nivel.get("fase")) > fase_hasta:
		return true
	if desactivar_con.is_empty():
		return false
	var objetos: Dictionary = nivel.get("por_id")
	for id in desactivar_con:
		if not objetos.has(id) or not bool(objetos[id].call("completo")):
			return false
	return true

func _physics_process(delta: float) -> void:
	if _desactivado() or bool(jugador.get("muerto")) or bool(jugador.get("bloqueado")):
		aviso.hide()
		marca.hide()
		tiempo = intervalo
		preparando = false
		return
	var d: Vector3 = jugador.global_position - global_position
	if not preparando and (Vector2(d.x,d.z).length() > 12.0 or bool(jugador.get("volando"))):
		return
	tiempo -= delta
	if tiempo <= 1.4 and not preparando:
		if nivel.has_method("reservar_ataque") and not bool(nivel.call("reservar_ataque", 2.8)):
			tiempo = 1.4
			return
		preparando = true
		fijado = jugador.global_position
		fijado.y = 0.08
		aviso.global_position = fijado
		aviso.show()
		var jefe: Node3D = nivel.get("jefe") as Node3D
		if jefe != null and (global_position.distance_to(jefe.global_position) < 12.0 or int(nivel.get("MUNDO"))==5 and int(nivel.get("numero"))==3):
			jefe.call("anticipar")
		jugador.emit_signal("mensaje", "¡Oleaje! Sal de la zona marcada." if tipo == "oleaje" else ("¡Tentáculo! Esquiva el golpe." if tipo == "tentaculo" else "¡Pulso atmosférico! Aléjate de la zona marcada."))
		Sonidos.reproducir("aviso_mugrin",-10.0)
	if tiempo <= 0.0:
		preparando = false
		aviso.hide()
		marca.global_position = fijado
		marca.show()
		var jefe: Node3D = nivel.get("jefe") as Node3D
		if jefe != null and (global_position.distance_to(jefe.global_position) < 12.0 or int(nivel.get("MUNDO"))==5 and int(nivel.get("numero"))==3):
			jefe.call("golpear")
		get_tree().create_timer(0.25,false).timeout.connect(_ocultar_marca)
		var distancia: Vector3 = jugador.global_position-fijado
		if Vector2(distancia.x,distancia.z).length() < radio and absf(distancia.y) < 3.4:
			jugador.call("recibir_danio",1,global_position,"Esquiva las zonas de peligro señalizadas.")
		tiempo = intervalo

func _ocultar_marca() -> void:
	if is_instance_valid(marca):
		marca.hide()
