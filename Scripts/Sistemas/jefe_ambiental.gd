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
var _fisica_previa: bool = true
var _menu_previo: bool = false
var _rotulo: Label3D
var articulaciones: Array[Dictionary] = []
var brazos_objetivo: Array[Node3D] = []
var nucleo_original: Node3D
var estados_actuales: Dictionary = {}
var recuperacion: float = 0.0
var transicion_fase: float = 0.0
var ultima_fase_animada: int = 1
var _rotulos_cine: Dictionary = {}
var _jugador: Node3D
var _carga_basura: Node3D
var _halo: Node3D
var _original: Node3D
var _render_articulado: Node3D

func _ready() -> void:
	nivel = get_parent().get_parent()
	visual = get_node_or_null("Modelo") as Node3D
	if visual == null:
		visual = modelo.instantiate() as Node3D
		add_child(visual)
	pose = visual.get_node("Pose") as Node3D
	_jugador=nivel.get_node("JugadorGuia") as Node3D
	_carga_basura=pose.get_node_or_null("CargaBasura") as Node3D
	_halo=pose.get_node_or_null("HaloEnergetico") as Node3D
	_original=pose.get_node_or_null("Original") as Node3D
	_registrar_original()
	# Mantener también la agrupación transparente ya validada de estos dos
	# jefes; el resto de la campaña sólo agrupa superficies opacas.
	preload("res://Scripts/Sistemas/Render/superficies_cubicas.gd").aplicar(pose,true,true)
	if mundo == 5:
		_render_articulado = preload("res://Scripts/Sistemas/Render/articulaciones_agrupadas.gd").new()
		pose.add_child(_render_articulado)
		_render_articulado.call("configurar",pose)
	_rotulo = get_node_or_null("Estado") as Label3D
	camara_jefe = Camera3D.new()
	camara_jefe.name = "CamaraJefe"
	add_child(camara_jefe)
	cuerpo = StaticBody3D.new()
	cuerpo.name = "CuerpoJefe"
	add_child(cuerpo)
	forma = CollisionShape3D.new()
	var caja := BoxShape3D.new()
	caja.size = Vector3(2.8, 2.4, 2.0) if mundo == 4 else Vector3(2.7, 4.2, 1.95)
	forma.shape = caja
	forma.position = Vector3(0, 1.25, -0.3) if mundo == 4 else Vector3(0, 4.5, 0)
	cuerpo.add_child(forma)
	inicializado = true

func _registrar_original() -> void:
	for nodo in pose.find_children("*PIVOTE", "Node3D", true, false):
		var parte := nodo as Node3D
		var nombre: String = String(parte.name)
		if "Tentaculo" in nombre or "_Ala_" in nombre or "_Brazo_" in nombre:
			articulaciones.append({"nodo": parte, "base": parte.rotation, "ala": "_Ala_" in nombre, "lado": -1.0 if parte.global_position.x < global_position.x else 1.0})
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
		if nucleo != null and nucleo_original != null and not bool(nucleo.call("preparando_material")) and not bool(nucleo.call("completo")):
			nucleo.global_position = nucleo_original.global_position - Vector3.UP * 0.45
	else:
		var nucleo: Node3D = estados_actuales.get("S01") as Node3D
		if nucleo != null:
			nucleo.global_position = _original.to_global(Vector3(0, 2.39, 0.54)) - Vector3.UP * 0.45

func actualizar(fase: int, completo: bool, estados: Dictionary) -> void:
	if not inicializado:
		return
	if presentado and fase != ultima_fase_animada and not completo:
		transicion_fase=1.5
		_onda(Color(.3,.85,1,.5) if mundo==4 else Color(1,.75,.2,.5))
	ultima_fase_animada=fase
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
		if _render_articulado != null: _render_articulado.call("desactivar")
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
	carga = 1.4

func golpear() -> void:
	carga = 0.0
	impacto = 0.35
	recuperacion = 0.8
	_onda(Color(0.15,0.65,0.85,0.32) if mundo == 4 else Color(1.0,0.65,0.14,0.35))

func _process(delta: float) -> void:
	if not inicializado or en_cinematica or derrotado:
		return
	tiempo += delta
	transicion_fase=maxf(0.0,transicion_fase-delta)
	impacto = maxf(0.0, impacto - delta)
	carga = maxf(0.0, carga - delta)
	recuperacion = maxf(0.0, recuperacion - delta)
	var j: Node3D = _jugador
	if j == null:
		return
	var cerca: bool = j.global_position.z < global_position.z + 6.0 and j.global_position.distance_to(global_position) < 11.0 and not bool(j.get("muerto")) and not bool(j.get("bloqueado"))
	if mundo==4 and not _entrada_recuperada(): cerca=false
	if mundo==5 and int(nivel.get("fase"))<4: cerca=false
	if cerca and not presentado and not bool(j.get("volando")) and bool(nivel.get("_empezo")):
		presentado = true
		_presentacion()
	var golpe: float = sin(impacto * 55.0) * impacto * 0.35
	pose.position.x=sin(tiempo*.6)*(0.10 if mundo==4 else .28)
	if _carga_basura!=null: _carga_basura.scale=Vector3.ONE*(1.0 if fase_actual==1 else .82 if fase_actual==2 else .58)
	if _halo!=null: _halo.rotation.z=sin(tiempo*(.6+fase_actual*.15))*.06
	pose.position.y = sin(tiempo * 1.7) * (0.08 if mundo == 4 else 0.16) + carga * 0.12
	pose.rotation.z = golpe+sin(transicion_fase*4)*transicion_fase*.05
	pose.rotation.x = -sin(minf(carga,1.2)/1.2 * PI * 0.5) * (0.08 if mundo == 4 else 0.12) + sin(recuperacion*PI/0.8)*0.06
	var esfuerzo: float = sin(minf(carga,1.2)/1.2 * PI * 0.5)
	var retorno: float = sin(recuperacion*PI/0.8)
	for i in range(articulaciones.size()):
		var registro: Dictionary = articulaciones[i]
		var parte: Node3D = registro["nodo"]
		var base: Vector3 = registro["base"]
		if mundo == 4:
			# Ocho ramas conservan su articulación original; onda escalonada y golpe/retorno.
			parte.rotation = base + Vector3(sin(tiempo*1.7+i*0.65)*0.07 - esfuerzo*0.16 + retorno*0.11, sin(tiempo*0.7+i)*0.025, sin(tiempo*1.4+i)*0.035)
		else:
			var lado: float = registro["lado"]
			parte.rotation = base + Vector3(sin(tiempo*1.6)*0.035-esfuerzo*0.12+retorno*0.09,0,lado*(sin(tiempo*1.4)*0.07+esfuerzo*(0.24 if registro["ala"] else 0.1)))
	_alinear_objetivos()

func _bloquear() -> bool:
	if en_cinematica or bool(nivel.get("terminado")) or get_tree().paused:
		return false
	var j := nivel.get("jugador") as CharacterBody3D
	if j == null or bool(j.get("muerto")) or bool(j.get("volando")):
		return false
	en_cinematica = true
	_bloqueo_previo = bool(j.get("bloqueado"))
	_fisica_previa = j.is_physics_processing()
	j.set_physics_process(false)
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
	for etiqueta in nivel.find_children("*","Label3D",true,false):
		if etiqueta != _rotulo:
			_rotulos_cine[etiqueta]=etiqueta.visible
			etiqueta.hide()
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
	var foco: Vector3 = global_position + Vector3.UP * (3.0 if mundo == 4 else 5.0)
	var origen: Vector3 = foco + Vector3(8.5, 8.5, 15.0)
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
	for etiqueta in _rotulos_cine:
		if is_instance_valid(etiqueta): etiqueta.visible=_rotulos_cine[etiqueta]
	_rotulos_cine.clear()
	j.set("bloqueado", _bloqueo_previo)
	j.set_physics_process(_fisica_previa)
	j.set("invulnerable", maxf(1.0,float(j.get("invulnerable"))))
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
	for registro in articulaciones:
		var apertura := Vector3(-0.14 if mundo == 4 else -0.10,0,float(registro["lado"])*(0.08 if mundo == 4 else 0.30 if registro["ala"] else 0.18))
		t.parallel().tween_property(registro["nodo"],"rotation",registro["base"]+apertura,0.55)
	t.tween_property(pose, "position:y", 0.0, 0.38)
	t.parallel().tween_property(pose, "rotation:z", 0.0, 0.38)
	for registro in articulaciones:
		t.parallel().tween_property(registro["nodo"],"rotation",registro["base"],0.38)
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
	_liberar_contaminacion_visual()
	var t := create_tween().set_trans(Tween.TRANS_SINE)
	if mundo == 4:
		t.tween_property(pose, "position:y", 0.45, 0.4)
		t.parallel().tween_property(pose, "rotation:z", 0.14, 0.4)
		t.tween_property(pose, "position:y", -2.2, 1.1)
		t.parallel().tween_property(pose, "scale", Vector3.ONE * 0.18, 1.1)
	else:
		for registro in articulaciones:
			var reposo: Vector3=registro["base"]+Vector3(0,0,float(registro["lado"])*.16 if registro["ala"] else 0.0)
			t.parallel().tween_property(registro["nodo"], "rotation", reposo, 1.0)
		t.tween_property(pose, "position:y", 0.0, 0.5)
	await t.finished
	_pose_restaurada()
	_onda(Color(0.30, 1, 0.72, 0.85) if mundo == 4 else Color(0.15, 0.85, 1, 0.85))
	await get_tree().create_timer(0.9, false).timeout
	await _devolver()
	nivel.call("_actualizar_todo")
	if nivel.get("baliza_actual") != null: nivel.call("guardar_checkpoint")
	(nivel.get("hud") as CanvasLayer).call("mostrar_mensaje", "¡Océano recuperado! Completa el reciclaje y llega a la salida." if mundo == 4 else "¡Atmósfera estabilizada! El Sol no es el enemigo. Completa la restauración.")

func _liberar_contaminacion_visual() -> void:
	# Fragmentos escénicos: no entregan materiales ni alteran el progreso real.
	var raiz:=Node3D.new()
	nivel.add_child(raiz)
	raiz.global_position=global_position+Vector3.UP*(1.7 if mundo==4 else 3.0)
	var mat:=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color=Color(.24,.7,.85) if mundo==4 else Color(1,.65,.12)
	for i in range(12):
		var parte:=MeshInstance3D.new()
		var m:=BoxMesh.new();m.size=Vector3(.16,.23,.16);m.material=mat
		parte.mesh=m;parte.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		raiz.add_child(parte)
		var angulo: float=TAU*i/12
		parte.position=Vector3(cos(angulo),0,sin(angulo))*.8
		var t:=parte.create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE)
		t.tween_property(parte,"position",Vector3(cos(angulo)*3.2,2.7+float(i%3)*.25,sin(angulo)*3.2),1.25)
		t.tween_property(parte,"rotation",Vector3(i*.4,TAU,i*.2),1.25)
		t.tween_property(parte,"scale",Vector3.ONE*.05,.45).set_delay(.8)
	var limpieza:=create_tween()
	limpieza.tween_interval(1.5)
	limpieza.tween_callback(raiz.queue_free)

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

func _entrada_recuperada() -> bool:
	for id in ["ACCESO","AX01","AX02"]:
		if estados_actuales.has(id) and not bool(estados_actuales[id].call("completo")): return false
	return true
