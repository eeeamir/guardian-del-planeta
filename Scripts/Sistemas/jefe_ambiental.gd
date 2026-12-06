extends Node3D
## Director visual y de cámara compartido. Los objetivos y reglas siguen siendo
## propiedad de cada mundo; no agrega una segunda barra ni un segundo sistema de daño.
@export var mundo: int = 4
@export var modelo: PackedScene
var nivel: Node3D
var pose: Node3D
var visual: Node3D
var camara_jefe: Camera3D
var cuerpo: StaticBody3D
var forma: CollisionShape3D
var tiempo: float = 0.0
var impacto: float = 0.0
var carga: float = 0.0
var fase_actual: int = 1
var presentado: bool = false
var cierre: bool = false
var en_cinematica: bool = false
var derrotado: bool = false
var inicializado: bool = false
var aspecto_restaurado: bool = false
var _hud_oculto: bool = false
var _bloqueo_previo: bool = false
var _menu_previo: bool = false
var _rotulo: Label3D
var articulaciones: Array[Dictionary] = []
var brazos_objetivo: Array[Node3D] = []
var nucleo_original: Node3D
var estados_actuales: Dictionary = {}

func _ready() -> void:
	nivel = get_parent().get_parent()
	visual = get_node_or_null("Modelo") as Node3D
	if visual == null:
		visual = modelo.instantiate() as Node3D
		add_child(visual)
	pose = visual.get_node("Pose") as Node3D
	_registrar_original()
	_rotulo = get_node_or_null("Estado") as Label3D
	camara_jefe = Camera3D.new()
	camara_jefe.name = "CamaraJefe"
	add_child(camara_jefe)
	cuerpo = StaticBody3D.new()
	cuerpo.name = "CuerpoJefe"
	add_child(cuerpo)
	forma = CollisionShape3D.new()
	var caja := BoxShape3D.new()
	caja.size = Vector3(2.1, 1.8, 1.5) if mundo == 4 else Vector3(1.8, 2.8, 1.3)
	forma.shape = caja
	forma.position = Vector3(0, 0.95, -0.3) if mundo == 4 else Vector3(0, 3.0, 0)
	cuerpo.add_child(forma)
	inicializado = true

func _registrar_original() -> void:
	for nodo in pose.find_children("*PIVOTE", "Node3D", true, false):
		var parte := nodo as Node3D
		var nombre: String = String(parte.name)
		if "Tentaculo" in nombre or "_Ala_" in nombre or "_Brazo_" in nombre:
			articulaciones.append({"nodo": parte, "base": parte.rotation, "ala": "_Ala_" in nombre})
	if mundo == 4:
		for rama in ["08", "01", "07"]:
			brazos_objetivo.append(pose.find_child("O17_Tentaculo_%s_Segmento_3_PIVOTE" % rama, true, false) as Node3D)
		nucleo_original = pose.find_child("O17_Nucleo_PIVOTE", true, false) as Node3D

func _alinear_objetivos() -> void:
	if mundo == 4:
		for i in range(brazos_objetivo.size()):
			var obj: Node3D = estados_actuales.get("B0%d" % (i + 1)) as Node3D
			if obj != null and brazos_objetivo[i] != null:
				obj.global_position = brazos_objetivo[i].global_position - Vector3.UP * 0.45
		var nucleo: Node3D = estados_actuales.get("N01") as Node3D
		if nucleo != null and nucleo_original != null:
			nucleo.global_position = nucleo_original.global_position - Vector3.UP * 0.45
	else:
		var nucleo: Node3D = estados_actuales.get("S01") as Node3D
		if nucleo != null:
			var original := pose.get_node("Original") as Node3D
			nucleo.global_position = original.to_global(Vector3(0, 2.39, 0.54)) - Vector3.UP * 0.45

func actualizar(fase: int, completo: bool, estados: Dictionary) -> void:
	if not inicializado:
		return
	fase_actual = fase
	estados_actuales = estados
	derrotado = completo
	if _rotulo != null:
		_rotulo.text = ("KRAKEN PLÁSTICO" if mundo == 4 else "SOLARIS") + (" · RESTAURADO" if completo else " · FASE %d" % fase)
	forma.set_deferred("disabled", completo)
	if mundo == 4:
		for i in range(3):
			var obj: Node = estados.get("B0%d" % (i + 1))
			if i < brazos_objetivo.size() and brazos_objetivo[i] != null and obj != null:
				var rama: Node = brazos_objetivo[i].get_parent().get_parent()
				for residuo in rama.find_children("*Residuos*", "Node3D", true, false):
					(residuo as Node3D).visible = not bool(obj.call("completo"))
	_alinear_objetivos()
	if completo and cierre and not en_cinematica:
		_pose_restaurada()

func _pose_restaurada() -> void:
	if aspecto_restaurado:
		return
	aspecto_restaurado = true
	if mundo == 4:
		visual.hide()
	else:
		pose.position = Vector3.ZERO
		pose.rotation = Vector3.ZERO
		for nodo in pose.find_children("*", "MeshInstance3D", true, false):
			var malla := nodo as MeshInstance3D
			for superficie in range(malla.mesh.get_surface_count()):
				var original := malla.get_active_material(superficie) as StandardMaterial3D
				if original != null and ("energia" in original.resource_name or "magenta" in original.resource_name or "rojo_luz" in original.resource_name):
					var mat := original.duplicate() as StandardMaterial3D
					mat.albedo_color = Color(0.18, 0.9, 0.86)
					mat.emission = Color(0.18, 0.9, 0.86)
					malla.set_surface_override_material(superficie, mat)

func reaccion() -> void:
	impacto = 0.24

func anticipar() -> void:
	carga = 0.9

func golpear() -> void:
	carga = 0.0
	impacto = 0.35

func _process(delta: float) -> void:
	if not inicializado or en_cinematica or derrotado:
		return
	tiempo += delta
	impacto = maxf(0.0, impacto - delta)
	carga = maxf(0.0, carga - delta)
	var j := nivel.get("jugador") as Node3D
	if j == null:
		return
	var cerca: bool = j.global_position.z < (-16.8 if mundo == 4 else -36.0) and j.global_position.distance_to(global_position) < 11.0 and not bool(j.get("muerto")) and not bool(j.get("bloqueado"))
	if cerca and not presentado and not bool(j.get("volando")) and bool(nivel.get("_empezo")):
		_presentacion.call_deferred()
		presentado = true
	var golpe: float = sin(impacto * 55.0) * impacto * 0.35
	pose.position.y = sin(tiempo * 1.7) * (0.08 if mundo == 4 else 0.16) + carga * 0.12
	pose.rotation.z = golpe
	for i in range(articulaciones.size()):
		var registro: Dictionary = articulaciones[i]
		var parte: Node3D = registro["nodo"]
		var base: Vector3 = registro["base"]
		parte.rotation = base + Vector3(sin(tiempo * 1.7 + i) * 0.045 - carga * 0.06, 0, sin(tiempo * 1.4 + i) * (0.055 if registro["ala"] else 0.018))
	_alinear_objetivos()

func _bloquear() -> bool:
	if en_cinematica or bool(nivel.get("terminado")) or get_tree().paused:
		return false
	var j := nivel.get("jugador") as CharacterBody3D
	if j == null or bool(j.get("muerto")) or bool(j.get("volando")):
		return false
	en_cinematica = true
	_bloqueo_previo = bool(j.get("bloqueado"))
	j.set("bloqueado", true)
	j.set("accion_disparo", false)
	j.set("proyectil_de_esta_animacion", true)
	(j.get("objetivos_en_cola") as Array).clear()
	(j.get("clics_pendientes") as Array).clear()
	j.set("empuje", Vector3.ZERO)
	j.velocity = Vector3.ZERO
	var hud: CanvasLayer = nivel.get("hud")
	hud.call("cerrar_clasificacion")
	j.set("bloqueado", true)
	_menu_previo = bool(hud.get("menu_final_abierto"))
	hud.set("menu_final_abierto", true)
	var raiz := hud.get_node("Raiz") as Control
	_hud_oculto = not raiz.visible
	raiz.hide()
	for nombre in ["flecha", "marcador", "faro"]:
		var guia := nivel.get(nombre) as Node3D
		if guia != null: guia.hide()
	for n in get_tree().get_nodes_in_group("proyectil_enemigo"):
		if nivel.is_ancestor_of(n): n.queue_free()
	return true

func _encuadrar() -> void:
	var cam: Camera3D = nivel.get("camara")
	camara_jefe.global_transform = cam.global_transform
	camara_jefe.projection = cam.projection
	camara_jefe.size = cam.size
	camara_jefe.fov = cam.fov
	camara_jefe.h_offset = cam.h_offset
	camara_jefe.v_offset = cam.v_offset
	camara_jefe.current = true
	var foco: Vector3 = global_position + Vector3.UP * (2.0 if mundo == 4 else 3.0)
	var origen: Vector3 = foco + Vector3(7.0, 5.5, 9.5)
	var objetivo := Transform3D(Basis.IDENTITY, origen).looking_at(foco, Vector3.UP)
	var t := create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE)
	t.tween_property(camara_jefe, "global_transform", objetivo, 1.05)
	t.tween_property(camara_jefe, "size", 10.0, 1.05)
	t.tween_property(camara_jefe, "fov", 48.0, 1.05)
	t.tween_property(camara_jefe, "h_offset", 0.0, 1.05)
	t.tween_property(camara_jefe, "v_offset", 0.0, 1.05)
	await t.finished

func _devolver() -> void:
	var cam: Camera3D = nivel.get("camara")
	var t := create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE)
	t.tween_property(camara_jefe, "global_transform", cam.global_transform, 0.85)
	t.tween_property(camara_jefe, "size", cam.size, 0.85)
	t.tween_property(camara_jefe, "fov", cam.fov, 0.85)
	t.tween_property(camara_jefe, "h_offset", cam.h_offset, 0.85)
	t.tween_property(camara_jefe, "v_offset", cam.v_offset, 0.85)
	await t.finished
	cam.current = true
	var hud: CanvasLayer = nivel.get("hud")
	(hud.get_node("Raiz") as Control).visible = not _hud_oculto
	hud.set("menu_final_abierto", _menu_previo)
	var j: Node3D = nivel.get("jugador")
	j.set("bloqueado", _bloqueo_previo)
	en_cinematica = false

func _presentacion() -> void:
	if not _bloquear():
		presentado = false
		return
	await _encuadrar()
	Sonidos.reproducir("rugido_basuron" if mundo == 4 else "aviso_mugrin", -5.0, 0.64 if mundo == 4 else 1.35)
	var t := create_tween().set_trans(Tween.TRANS_SINE)
	t.tween_property(pose, "position:y", 0.8 if mundo == 4 else 1.25, 0.55)
	t.parallel().tween_property(pose, "rotation:z", -0.12 if mundo == 4 else 0.24, 0.55)
	t.tween_property(pose, "position:y", 0.0, 0.38)
	t.parallel().tween_property(pose, "rotation:z", 0.0, 0.38)
	await t.finished
	_onda(Color(0.18, 0.75, 0.96, 0.65) if mundo == 4 else Color(1, 0.58, 0.12, 0.65))
	await get_tree().create_timer(0.55, false).timeout
	await _devolver()
	var cp: Node3D = nivel.get("cp_arena") if mundo == 4 else nivel.get("cp_final")
	if cp != null:
		nivel.set("baliza_actual", cp)
		cp.call("encender", false)
		nivel.call("guardar_checkpoint")
	(nivel.get("hud") as CanvasLayer).call("mostrar_mensaje", "Retira el plástico de los brazos." if mundo == 4 else "Estabiliza los nodos antes de intervenir el núcleo.")

func iniciar_derrota() -> void:
	if cierre or en_cinematica or not derrotado:
		return
	if not _bloquear():
		return
	cierre = true
	await _encuadrar()
	Sonidos.reproducir("foco_limpio", -2.0, 0.7)
	var t := create_tween().set_trans(Tween.TRANS_SINE)
	if mundo == 4:
		t.tween_property(pose, "position:y", 0.45, 0.4)
		t.parallel().tween_property(pose, "rotation:z", 0.14, 0.4)
		t.tween_property(pose, "position:y", -2.2, 1.1)
		t.parallel().tween_property(pose, "scale", Vector3.ONE * 0.18, 1.1)
	else:
		for registro in articulaciones:
			t.parallel().tween_property(registro["nodo"], "rotation", registro["base"], 1.0)
		t.tween_property(pose, "position:y", 0.0, 0.5)
	await t.finished
	_pose_restaurada()
	_onda(Color(0.30, 1, 0.72, 0.85) if mundo == 4 else Color(0.15, 0.85, 1, 0.85))
	await get_tree().create_timer(0.9, false).timeout
	await _devolver()
	nivel.call("_actualizar_todo")
	if nivel.get("baliza_actual") != null: nivel.call("guardar_checkpoint")
	(nivel.get("hud") as CanvasLayer).call("mostrar_mensaje", "¡Océano recuperado! Completa el reciclaje y llega a la salida." if mundo == 4 else "¡Atmósfera estabilizada! El Sol no es el enemigo. Completa la restauración.")

func _onda(color: Color) -> void:
	var onda := MeshInstance3D.new()
	var aro := TorusMesh.new()
	aro.inner_radius = 0.85
	aro.outer_radius = 1.0
	aro.rings = 32
	aro.ring_segments = 6
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = color
	aro.material = mat
	onda.mesh = aro
	add_child(onda)
	onda.position.y = 0.42 if mundo == 4 else 1.3
	var t := create_tween().set_parallel(true)
	t.tween_property(onda, "scale", Vector3(7, 0.35, 7), 0.8)
	t.tween_property(mat, "albedo_color:a", 0.0, 0.8)
	t.chain().tween_callback(onda.queue_free)
