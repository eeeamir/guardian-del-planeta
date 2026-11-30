extends CharacterBody3D
## Ala-Sucia: enemigo volador de residuos con alas cúbicas (GDD 6.2).
## Recorre un círculo sobre su zona y ataca en picada. Antes de bajar proyecta
## una sombra roja en el suelo que avisa dónde caerá. Solo se puede limpiar
## cuando está bajo o si el Guardián se acerca con doble salto.
## Dos impactos efectivos lo desarman en residuos.

signal neutralizado(ala: Node3D)
signal impacto(ala: Node3D)

enum Estado { PATRULLA, AVISO, PICADA, ABAJO, SUBIDA, NEUTRALIZADO, DORMIDO }

@export var id_ala: String = "AS"
@export var radio_vuelo: float = 5.0
@export var altura_vuelo: float = 5.5
@export var velocidad_giro: float = 0.6
## Distancia desde el centro de su zona a la que detecta al Guardián.
@export var radio_zona: float = 11.0
@export var impactos_necesarios: int = 2
@export var segundos_aviso: float = 1.1
@export var segundos_abajo: float = 1.8
@export var pausa_entre_ataques: float = 2.6
@export var residuos: Array[String] = ["bolsa_plastico", "lata"]
@export var empieza_dormido: bool = false

const ESCENA_RESIDUO: PackedScene = preload("res://Scenes/Objetos/residuo.tscn")

var estado: Estado = Estado.PATRULLA
var impactos: int = 0
var centro: Vector3
var suelo_y: float = 0.0
var angulo: float = 0.0
var temporizador: float = 0.0
var objetivo_picada: Vector3
var desde_picada: Vector3
var jugador: Node3D
var _aviso_alto: float = 0.0
var _avisado: bool = false

@onready var cuerpo: Node3D = $Cuerpo
@onready var ala_izq: Node3D = get_node_or_null("Cuerpo/AlaIzq")
@onready var ala_der: Node3D = get_node_or_null("Cuerpo/AlaDer")
@onready var modelo_ala: Node3D = get_node_or_null("Cuerpo/VisualAsset")
@onready var aviso: Label3D = get_node_or_null("Aviso")
@onready var pips: Node3D = get_node_or_null("Pips")
var sombra: MeshInstance3D
var marca_picada: MeshInstance3D


func _ready() -> void:
	add_to_group("limpiable")
	add_to_group("ala_sucia")
	centro = global_position
	suelo_y = global_position.y
	angulo = randf() * TAU
	global_position = _punto_circulo(angulo)
	temporizador = pausa_entre_ataques * randf_range(0.5, 1.0)
	if aviso != null:
		aviso.visible = false
	sombra = _disco(0.7, Color(0, 0, 0, 0.35))
	marca_picada = _disco(1.3, Color(1.0, 0.2, 0.15, 0.5))
	marca_picada.visible = false
	if empieza_dormido:
		estado = Estado.DORMIDO
		visible = false
		sombra.visible = false
		process_mode = Node.PROCESS_MODE_DISABLED
	_actualizar_pips()


func _disco(radio: float, color: Color) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	var c: CylinderMesh = CylinderMesh.new()
	c.top_radius = radio
	c.bottom_radius = radio
	c.height = 0.03
	c.radial_segments = 20
	var m: StandardMaterial3D = Resaltado.material_plano(color)
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	c.material = m
	mi.mesh = c
	mi.add_to_group("sin_contorno")
	get_parent().add_child.call_deferred(mi)
	return mi


func despertar() -> void:
	if estado != Estado.DORMIDO:
		return
	visible = true
	sombra.visible = true
	process_mode = Node.PROCESS_MODE_INHERIT
	estado = Estado.PATRULLA


# ------------------------------------------------------------------ Interfaz común de enemigos

func esta_neutralizado() -> bool:
	return estado == Estado.NEUTRALIZADO

func esta_limpio() -> bool:
	return estado == Estado.NEUTRALIZADO or estado == Estado.DORMIDO

func id_enemigo() -> String:
	return id_ala

func xp_valor() -> int:
	return int(Progreso.XP["ala_sucia"])

func nombre_enemigo() -> String:
	return "Ala-Sucia"

func punto_de_mira() -> Vector3:
	return global_position


# ------------------------------------------------------------------ Vuelo

func _punto_circulo(a: float) -> Vector3:
	return centro + Vector3(cos(a) * radio_vuelo, altura_vuelo, sin(a) * radio_vuelo)


func _physics_process(delta: float) -> void:
	if estado == Estado.NEUTRALIZADO or estado == Estado.DORMIDO:
		return
	if jugador == null or not is_instance_valid(jugador):
		jugador = get_tree().get_first_node_in_group("jugador") as Node3D
	var en_zona: bool = false
	if jugador != null and not bool(jugador.get("muerto")) and not bool(jugador.get("bloqueado")):
		var d: Vector3 = jugador.global_position - centro
		d.y = 0.0
		en_zona = d.length() < radio_zona
	_aleteo(delta)
	match estado:
		Estado.PATRULLA:
			angulo += velocidad_giro * delta
			global_position = global_position.lerp(_punto_circulo(angulo), minf(1.0, 3.0 * delta))
			temporizador -= delta
			if en_zona and temporizador <= 0.0:
				_empezar_aviso()
		Estado.AVISO:
			# Se queda sobre el punto mientras la sombra roja crece.
			temporizador -= delta
			var p: float = 1.0 - temporizador / segundos_aviso
			marca_picada.scale = Vector3.ONE * lerpf(0.3, 1.0, p)
			global_position = global_position.lerp(objetivo_picada + Vector3.UP * altura_vuelo * 0.8, minf(1.0, 2.5 * delta))
			if temporizador <= 0.0:
				estado = Estado.PICADA
				desde_picada = global_position
				temporizador = 0.0
				Sonidos.reproducir("lanzamiento", -2.0, 1.4)
		Estado.PICADA:
			temporizador += delta / 0.45
			global_position = desde_picada.lerp(objetivo_picada + Vector3.UP * 0.9, minf(1.0, temporizador))
			_golpear_si_toca()
			if temporizador >= 1.0:
				estado = Estado.ABAJO
				temporizador = segundos_abajo
				marca_picada.visible = false
		Estado.ABAJO:
			# Vulnerable: se queda a ras del suelo un momento.
			temporizador -= delta
			global_position.y = objetivo_picada.y + 0.9 + sin(Time.get_ticks_msec() * 0.01) * 0.1
			_golpear_si_toca()
			if temporizador <= 0.0:
				estado = Estado.SUBIDA
				desde_picada = global_position
				temporizador = 0.0
		Estado.SUBIDA:
			temporizador += delta / 1.0
			global_position = desde_picada.lerp(_punto_circulo(angulo), minf(1.0, temporizador))
			if temporizador >= 1.0:
				estado = Estado.PATRULLA
				temporizador = pausa_entre_ataques
	if sombra != null and is_instance_valid(sombra) and sombra.is_inside_tree():
		sombra.global_position = Vector3(global_position.x, suelo_y + 0.05, global_position.z)
	if _aviso_alto > 0.0:
		_aviso_alto -= delta


func _aleteo(delta: float) -> void:
	var t: float = Time.get_ticks_msec() * 0.012
	if modelo_ala != null:
		# El FBX es una sola malla: balanceo y cabeceo, sin inventar un rig.
		var inclinacion: float = -0.40 if estado == Estado.PICADA else (0.22 if estado == Estado.SUBIDA else 0.0)
		modelo_ala.rotation.x = lerpf(modelo_ala.rotation.x, inclinacion + sin(t * 0.65) * 0.055, minf(1.0, delta * 8.0))
		modelo_ala.rotation.z = sin(t) * 0.11
		modelo_ala.position.y = sin(t * 1.4) * 0.055
	if ala_izq != null:
		ala_izq.rotation.z = sin(t) * 0.6
	if ala_der != null:
		ala_der.rotation.z = -sin(t) * 0.6
	if jugador != null:
		var d: Vector3 = jugador.global_position - global_position
		if Vector2(d.x, d.z).length_squared() > 0.01:
			cuerpo.rotation.y = lerp_angle(cuerpo.rotation.y, atan2(d.x, d.z), minf(1.0, 4.0 * delta))


func _empezar_aviso() -> void:
	estado = Estado.AVISO
	temporizador = segundos_aviso
	objetivo_picada = jugador.global_position + Vector3(0, -1.0, 0)
	objetivo_picada.y = maxf(objetivo_picada.y, suelo_y)
	marca_picada.global_position = objetivo_picada + Vector3.UP * 0.06
	marca_picada.visible = true
	if aviso != null:
		aviso.visible = true
		get_tree().create_timer(segundos_aviso).timeout.connect(aviso.hide)
	Sonidos.reproducir("aviso_mugrin", -6.0, 1.3)


func _golpear_si_toca() -> void:
	if jugador == null:
		return
	if global_position.distance_to(jugador.global_position) < 1.4:
		jugador.call("recibir_danio", 1, global_position)


## Está a tiro si vuela bajo o si el Guardián está cerca (doble salto).
func al_alcance() -> bool:
	if estado in [Estado.PICADA, Estado.ABAJO]:
		return true
	if global_position.y - suelo_y < 3.0:
		return true
	return jugador != null and global_position.distance_to(jugador.global_position) < 4.5


func recibir_limpieza(_potencia: float, _punto: Vector3) -> void:
	if esta_limpio():
		return
	if not al_alcance():
		_mostrar_muy_alto()
		return
	impactos += 1
	impacto.emit(self)
	_actualizar_pips()
	var t: Tween = create_tween()
	t.tween_property(cuerpo, "scale", Vector3(1.25, 0.75, 1.25), 0.07)
	t.tween_property(cuerpo, "scale", Vector3.ONE, 0.12)
	if impactos >= impactos_necesarios:
		_neutralizar(true, [])


func _mostrar_muy_alto() -> void:
	if aviso != null:
		aviso.text = "¡Muy alto!"
		aviso.visible = true
		get_tree().create_timer(0.9).timeout.connect(_restaurar_aviso)
	if not _avisado and jugador != null:
		_avisado = true
		jugador.emit_signal("mensaje", "El Ala-Sucia vuela muy alto: espera a que baje en picada o acércate con doble salto.")


func _restaurar_aviso() -> void:
	if is_instance_valid(aviso):
		aviso.text = "!"
		aviso.hide()


func _actualizar_pips() -> void:
	if pips == null:
		return
	for i in range(pips.get_child_count()):
		(pips.get_child(i) as Node3D).visible = i >= impactos


func _neutralizar(efectos: bool, ya_recogidos: Array) -> void:
	estado = Estado.NEUTRALIZADO
	remove_from_group("limpiable")
	if marca_picada != null:
		marca_picada.visible = false
	if sombra != null:
		sombra.visible = false
	if aviso != null:
		aviso.visible = false
	if pips != null:
		pips.visible = false
	$Colision.set_deferred("disabled", true)
	_soltar_residuos(efectos, ya_recogidos)
	if efectos:
		Sonidos.reproducir("mugrin_desarmado", 0.0, 1.3)
		var t: Tween = create_tween()
		t.tween_property(self, "global_position:y", suelo_y + 0.3, 0.4).set_ease(Tween.EASE_IN)
		for pieza in cuerpo.get_children():
			if pieza is Node3D:
				var p3: Node3D = pieza as Node3D
				var dir: Vector3 = Vector3(randf_range(-1, 1), randf_range(0.2, 1.0), randf_range(-1, 1))
				var t2: Tween = create_tween()
				t2.set_parallel(true)
				t2.tween_property(p3, "position", p3.position + dir * 1.3, 0.5)
				t2.tween_property(p3, "scale", Vector3.ONE * 0.01, 0.5)
		get_tree().create_timer(0.7).timeout.connect(hide)
		neutralizado.emit(self)
	else:
		visible = true
		hide()
		process_mode = Node.PROCESS_MODE_DISABLED


func restaurar_neutralizado(ya_recogidos: Array) -> void:
	process_mode = Node.PROCESS_MODE_INHERIT
	_neutralizar(false, ya_recogidos)


func _soltar_residuos(efectos: bool, ya_recogidos: Array) -> void:
	var contenedor: Node = get_parent()
	var base: Vector3 = Vector3(global_position.x, suelo_y, global_position.z)
	if efectos == false:
		base = Vector3(centro.x, suelo_y, centro.z)
	for i in range(residuos.size()):
		var id_r: String = "%s_r%d" % [id_ala, i]
		if id_r in ya_recogidos:
			continue
		var r: Node3D = ESCENA_RESIDUO.instantiate() as Node3D
		r.set("tipo", residuos[i])
		r.set("id_residuo", id_r)
		r.add_to_group("residuo_de_" + id_ala)
		contenedor.add_child(r)
		var a: float = TAU * float(i) / float(maxi(1, residuos.size()))
		r.global_position = base + Vector3(cos(a), 0.0, sin(a)) * 1.2


func reiniciar_posicion() -> void:
	if esta_limpio():
		return
	estado = Estado.PATRULLA
	temporizador = pausa_entre_ataques
	marca_picada.visible = false
	global_position = _punto_circulo(angulo)
