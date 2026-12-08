class_name SenorSmog
extends Node3D
## Señor Smog, jefe del Mundo 3 (GDD 6.4). Torbellino simbólico de humo
## alimentado por chimeneas y robots. Su barra es "Contaminación": no es
## daño físico. Diseño aprobado: las capas de nubes, ojos, núcleo y escudo
## forman su representación definitiva; no sustituir por el antiguo O18.
##
## Fases (cada transición depende de objetivos ambientales, no de daño):
##  1. Lanza nubes pequeñas: absorber NUBES_FASE_1 con el purificador.
##  2. Se esconde tras un escudo y enciende los generadores: apagarlos todos.
##  3. Se habilitan las tres torres: encenderlas; después se expone su núcleo
##     y se purifica con el PURIFICADOR.

signal fase_cambiada(fase: int)
signal contaminacion_cambiada(valor: float)
signal refuerzo_creado(enemigo: Node3D)
signal derrotado

const U = preload("res://Scripts/Mundo3/util_m3.gd")
const D = preload("res://Scripts/Mundo3/datos_mundo3.gd")
const NUBE = preload("res://Scripts/Mundo3/nube_smog.gd")
const BOLA = preload("res://Scripts/Mundo3/bola_smog.gd")
const ROBOT = preload("res://Scripts/Mundo3/robot_emisor.gd")

const NUBES_FASE_1: int = 8
const MAX_NUBES_VIVAS: int = 4

var fase: int = 0
var nubes_absorbidas: int = 0
var nucleo_golpes: int = 0
var refuerzos: Array[Node3D] = []
var generadores: Array[Node3D] = []
var torres: Array[Node3D] = []
var _nubes: Array[Node3D] = []
var _t_nube: float = 2.0
var _t_ataque: float = 4.0
var _t: float = 0.0
var _torbellino: Node3D
var _escudo: MeshInstance3D
var _nucleo: MeshInstance3D
var _ojos: Node3D
var _blanco: StaticBody3D
var _rotulo: Label3D
var _escala_objetivo: float = 1.0


func _ready() -> void:
	add_to_group("jefe")
	add_to_group("limpiable")
	_construir()


func _construir() -> void:
	_torbellino = Node3D.new()
	_torbellino.name = "Torbellino"
	add_child(_torbellino)
	# Espiral aprobada; Capa* es contrato de la animación de desintegración.
	var rutas: Array[String] = ["Contaminacion/N34_Nube_smog_densa.fbx", "Contaminacion/O05_Nube_de_smog.fbx", "Contaminacion/N35_Nube_smog_ligera.fbx"]
	for i in range(9):
		var capa: Node3D = Node3D.new()
		capa.name = "Capa%d" % i
		var radio: float = lerpf(1.2, 3.4, float(i) / 8.0)
		capa.position = Vector3(cos(i * 1.3) * radio * 0.4, 0.9 + i * 0.85, sin(i * 1.3) * radio * 0.4)
		_torbellino.add_child(capa)
		U.modelo(capa, rutas[i % 3], lerpf(2.4, 4.6, float(i) / 8.0), "Nube", true)
	_ojos = Node3D.new()
	_ojos.position = Vector3(0, 6.2, 1.9)
	_torbellino.add_child(_ojos)
	for x in [-0.6, 0.6]:
		var o: MeshInstance3D = MeshInstance3D.new()
		var b: BoxMesh = BoxMesh.new()
		b.size = Vector3(0.55, 0.3, 0.2)
		var m: StandardMaterial3D = StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color = Color(1.0, 0.35, 0.2)
		b.material = m
		o.mesh = b
		o.position.x = x
		_ojos.add_child(o)
	_escudo = MeshInstance3D.new()
	var e: SphereMesh = SphereMesh.new()
	e.radius = 4.2
	e.height = 9.0
	var me: StandardMaterial3D = StandardMaterial3D.new()
	me.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	me.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	me.albedo_color = Color(0.55, 0.3, 0.7, 0.28)
	e.material = me
	_escudo.mesh = e
	_escudo.position.y = 4.5
	_escudo.visible = false
	add_child(_escudo)
	_nucleo = MeshInstance3D.new()
	var n: BoxMesh = BoxMesh.new()
	n.size = Vector3.ONE * 1.3
	var mn: StandardMaterial3D = StandardMaterial3D.new()
	mn.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mn.albedo_color = Color(0.95, 0.4, 0.95)
	n.material = mn
	_nucleo.mesh = n
	_nucleo.position.y = 3.2
	_nucleo.visible = false
	add_child(_nucleo)
	_blanco = StaticBody3D.new()
	_blanco.collision_layer = 1 << 9
	_blanco.collision_mask = 0
	var f: CollisionShape3D = CollisionShape3D.new()
	var c: CylinderShape3D = CylinderShape3D.new()
	c.radius = 2.2
	c.height = 8.0
	f.shape = c
	f.position.y = 4.0
	_blanco.add_child(f)
	add_child(_blanco)
	_rotulo = U.letrero(self, "Señor Smog", 0.4, Color(0.85, 0.85, 0.9, 0.7), 26)


func reunir(gens: Array[Node3D], trs: Array[Node3D]) -> void:
	generadores = gens
	torres = trs
	for g in generadores:
		g.connect("apagado", _al_apagar_generador)
	for t in torres:
		t.connect("activada", _al_activar_torre)


# ------------------------------------------------------------ Fases

func empezar(desde: int) -> void:
	fase = desde
	_t_nube = 1.5
	_t_ataque = 4.0
	match fase:
		1:
			nubes_absorbidas = 0
			_escudo.visible = false
			_nucleo.visible = false
		2:
			_escudo.visible = true
			for g in generadores:
				if not bool(g.call("esta_apagado")):
					g.call("activar")
			_crear_refuerzos()
			if _generadores_apagados() >= generadores.size():
				_pasar_a(3)
				return
		3:
			_escudo.visible = true
			for t in torres:
				t.call("habilitar", true)
			if _torres_activas() >= torres.size():
				_exponer_nucleo()
	fase_cambiada.emit(fase)
	contaminacion_cambiada.emit(contaminacion())


func _pasar_a(nueva: int) -> void:
	_limpiar_nubes()
	empezar(nueva)


## Barra "Contaminación" de 100 a 0 según los objetivos cumplidos.
func contaminacion() -> float:
	match fase:
		0, 1:
			return 100.0 - 30.0 * float(nubes_absorbidas) / float(NUBES_FASE_1)
		2:
			return 70.0 - 30.0 * float(_generadores_apagados()) / float(maxi(1, generadores.size()))
		3:
			var torres_p: float = float(_torres_activas()) / float(maxi(1, torres.size()))
			return 40.0 - 30.0 * torres_p - 10.0 * float(nucleo_golpes) / float(D.GOLPES_NUCLEO_SMOG)
	return 0.0


func texto_estado() -> String:
	match fase:
		1:
			return "Absorbe sus nubes pequeñas: %d / %d" % [nubes_absorbidas, NUBES_FASE_1]
		2:
			return "Apaga las fuentes de smog: %d / %d" % [_generadores_apagados(), generadores.size()]
		3:
			if _torres_activas() < torres.size():
				return "Enciende las torres de aire limpio: %d / %d" % [_torres_activas(), torres.size()]
			return "¡Núcleo expuesto! Purifícalo: %d / %d" % [nucleo_golpes, D.GOLPES_NUCLEO_SMOG]
	return ""


func nucleo_expuesto() -> bool:
	return fase == 3 and _torres_activas() >= torres.size()


func _generadores_apagados() -> int:
	return generadores.filter(func(g): return bool(g.call("esta_apagado"))).size()


func _torres_activas() -> int:
	return torres.filter(func(t): return bool(t.get("activa"))).size()


func generador_pendiente() -> Node3D:
	var mejor: Node3D = null
	for g in generadores:
		if not bool(g.call("esta_apagado")):
			mejor = g
			break
	return mejor


func torre_pendiente() -> Node3D:
	for t in torres:
		if not bool(t.get("activa")):
			return t
	return null


func nube_pendiente() -> Node3D:
	for n in _nubes:
		if is_instance_valid(n) and not bool(n.get("absorbida")):
			return n
	return null


func refuerzos_pendientes() -> Array[Node3D]:
	return refuerzos.filter(func(r): return is_instance_valid(r) and not bool(r.call("esta_neutralizado")))


func _al_apagar_generador(_g: Node3D) -> void:
	contaminacion_cambiada.emit(contaminacion())
	if fase == 2 and _generadores_apagados() >= generadores.size():
		_pasar_a(3)


func _al_activar_torre(_t2: Node3D) -> void:
	_escala_objetivo = lerpf(1.0, 0.55, float(_torres_activas()) / float(maxi(1, torres.size())))
	contaminacion_cambiada.emit(contaminacion())
	if fase == 3 and _torres_activas() >= torres.size():
		_exponer_nucleo()


func _exponer_nucleo() -> void:
	_escudo.visible = false
	_nucleo.visible = true
	var j: Node = get_tree().get_first_node_in_group("jugador")
	if j != null:
		j.emit_signal("mensaje", "¡Las tres torres funcionan! Purifica el NÚCLEO con el PURIFICADOR.")


func _crear_refuerzos() -> void:
	if not refuerzos.is_empty():
		return
	var padre: Node = get_parent()
	for i in range(2):
		var r: CharacterBody3D = CharacterBody3D.new()
		r.set_script(ROBOT)
		r.set("id_robot", "SS_RE%d" % (i + 1))
		r.set("puntos_patrulla", [Vector3(-3, 0, 0), Vector3(3, 0, 0)] as Array[Vector3])
		r.set("max_nubes", 1)
		r.name = "Refuerzo%d" % (i + 1)
		var lado: float = -1.0 if i == 0 else 1.0
		r.position = (padre as Node3D).to_local(global_position + Vector3(lado * 9.0, 0.1, 7.0))
		padre.add_child(r)
		refuerzos.append(r)
		refuerzo_creado.emit(r)


# ------------------------------------------------------------ Combate

func _process(delta: float) -> void:
	if fase >= 4: return
	_t += delta
	_torbellino.rotation.y += delta * (1.6 if fase == 2 else 0.9)
	var s: float = lerpf(_torbellino.scale.x, _escala_objetivo, minf(1.0, delta * 2.0))
	_torbellino.scale = Vector3.ONE * s
	for i in range(_torbellino.get_child_count()):
		var capa: Node3D = _torbellino.get_child(i) as Node3D
		if capa.name.begins_with("Capa"):
			capa.rotation.y = sin(_t * 0.7 + i) * 0.5
	if _nucleo.visible:
		_nucleo.rotation += Vector3(1.0, 1.4, 0.0) * delta
	if fase < 1 or fase > 3:
		return
	var j: Node3D = get_tree().get_first_node_in_group("jugador") as Node3D
	var activo: bool = j != null and not bool(j.get("muerto")) and not bool(j.get("bloqueado"))
	if not activo:
		return
	_nubes = _nubes.filter(func(n): return is_instance_valid(n) and not bool(n.get("absorbida")))
	if fase == 1:
		_t_nube -= delta
		if _t_nube <= 0.0 and _nubes.size() < MAX_NUBES_VIVAS:
			_t_nube = 3.0
			_lanzar_nube()
	_t_ataque -= delta
	if _t_ataque <= 0.0:
		_t_ataque = 5.5 if fase == 1 else 7.0
		_ataque(j)


func _lanzar_nube() -> void:
	var n: Node3D = Node3D.new()
	n.set_script(NUBE)
	n.set("tipo", "ligera")
	n.set("cuenta_como_objetivo", false)
	n.set("golpes_necesarios", 1)
	n.set("radio", 2.0)
	n.set("altura_nube", 1.9)
	n.set("velocidad_deriva", 1.1)
	n.set("vida", 18.0)
	n.name = "NubeJefe"
	get_parent().add_child(n)
	var ang: float = randf() * TAU
	n.global_position = global_position + Vector3(cos(ang) * 5.0, 0, sin(ang) * 5.0)
	n.connect("limpiado", _al_absorber_nube)
	_nubes.append(n)


func _al_absorber_nube(n: Node3D) -> void:
	# Solo cuentan las que absorbe el jugador (no las que caducan).
	if fase != 1 or float(n.get("vida")) <= 0.0:
		return
	nubes_absorbidas += 1
	contaminacion_cambiada.emit(contaminacion())
	if nubes_absorbidas >= NUBES_FASE_1:
		_pasar_a(2)


func _ataque(j: Node3D) -> void:
	var bola: Node3D = Node3D.new()
	bola.set_script(BOLA)
	get_tree().current_scene.add_child(bola)
	var salida: Vector3 = global_position + Vector3.UP * 6.0
	bola.global_position = salida
	bola.set("danio", 2 if fase == 3 else 1)
	bola.call("lanzar", salida, j.global_position + Vector3.DOWN, 1.4, [])
	Sonidos.reproducir("rugido_basuron", -10.0, 1.4)


func _limpiar_nubes() -> void:
	for n in _nubes:
		if is_instance_valid(n):
			n.queue_free()
	_nubes.clear()


func punto_de_mira() -> Vector3:
	return global_position + Vector3.UP * (3.2 if _nucleo.visible else 4.0)


func esta_limpio() -> bool:
	return fase >= 4


func recibir_limpieza(_potencia: float, _punto: Vector3) -> void:
	if fase < 1 or fase >= 4:
		return
	if not nucleo_expuesto():
		var texto: String = "Absorbe las nubes pequeñas que lanza."
		if fase == 2:
			texto = "Su escudo lo protege: apaga las fuentes de smog."
		elif fase == 3:
			texto = "Enciende las tres torres para exponer su núcleo."
		U.aviso_herramienta(self, texto)
		return
	if not U.es_purificador():
		U.aviso_herramienta(self, "El núcleo es humo: usa el PURIFICADOR (Q).")
		return
	nucleo_golpes += 1
	U.absorcion(get_tree().current_scene, punto_de_mira(), Color(1.0, 0.8, 1.0))
	Sonidos.reproducir("impacto", -2.0, 0.8)
	var t: Tween = create_tween()
	t.tween_property(_nucleo, "scale", Vector3.ONE * 1.3, 0.06)
	t.tween_property(_nucleo, "scale", Vector3.ONE * lerpf(1.0, 0.4, float(nucleo_golpes) / float(D.GOLPES_NUCLEO_SMOG)), 0.12)
	contaminacion_cambiada.emit(contaminacion())
	if nucleo_golpes >= D.GOLPES_NUCLEO_SMOG:
		_derrotar()


func _derrotar() -> void:
	fase = 4
	remove_from_group("limpiable")
	_limpiar_nubes()
	for g in generadores:
		g.call("apagar", false)
	_blanco.queue_free()
	_rotulo.visible = false
	Sonidos.reproducir("victoria", -4.0)
	# Each layer unravels upward; the nucleus fades as the atmosphere recovers.
	for i in range(_torbellino.get_child_count()):
		var capa := _torbellino.get_child(i) as Node3D
		var t: Tween = create_tween()
		t.tween_interval(i * 0.10)
		t.tween_property(capa, "position", capa.position + Vector3(sin(i)*2.5, 3.0, cos(i)*2.5), 1.6)
		t.parallel().tween_property(capa, "scale", Vector3.ONE * 0.01, 1.6)
	var nucleo_t: Tween = create_tween()
	nucleo_t.tween_property(_nucleo, "scale", Vector3.ONE * 0.01, 2.7)
	nucleo_t.tween_interval(0.7)
	nucleo_t.tween_callback(hide)

	contaminacion_cambiada.emit(0.0)
	fase_cambiada.emit(4)
	derrotado.emit()
