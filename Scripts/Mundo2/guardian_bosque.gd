extends "res://Scripts/guardian_guia_nivel1.gd"
const REGLAS = preload("res://Scripts/Mundo2/reglas_bosque.gd")
signal modo_forestal_cambiado(nombre: String)
var modo_forestal: int = 0

func _cambiar_modo() -> void:
	seleccionar_modo((modo_forestal + 1) % REGLAS.MODOS.size())

func seleccionar_modo(indice: int) -> void:
	if muerto or bloqueado or accion_disparo or not objetivos_en_cola.is_empty() or not clics_pendientes.is_empty():
		return
	if indice < 0 or indice >= REGLAS.MODOS.size():
		return
	modo_forestal = indice
	modo_forestal_cambiado.emit(REGLAS.MODOS[indice])
	mensaje.emit("Modo: " + REGLAS.MODOS[indice])

func _ajustar_objetivo(punto: Vector3, cursor: Vector2) -> Vector3:
	if modo_forestal == 0:
		return super._ajustar_objetivo(punto, cursor)
	# Ayuda en pantalla, con alcance y línea de visión; nunca dispara a través de obstáculos.
	var elegido: Vector3 = punto
	var mejor: float = 44.0 * get_viewport().get_visible_rect().size.y / 900.0
	var origen: Vector3 = global_position + Vector3.UP * 0.6
	for candidato in get_tree().get_nodes_in_group("m2_objetivo"):
		var n := candidato as Node3D
		if n == null or not n.is_visible_in_tree() or not bool(n.get("habilitado")) or bool(n.call("completo")):
			continue
		var centro: Vector3 = n.call("punto_de_mira")
		if camara.is_position_behind(centro) or origen.distance_to(centro) > alcance:
			continue
		var d: float = camara.unproject_position(centro).distance_to(cursor)
		if d >= mejor:
			continue
		var consulta := PhysicsRayQueryParameters3D.create(origen, centro)
		consulta.exclude = [get_rid()]
		var choque: Dictionary = get_world_3d().direct_space_state.intersect_ray(consulta)
		var cuerpo: Node = choque.get("collider") as Node
		if cuerpo != null and (cuerpo == n or n.is_ancestor_of(cuerpo)):
			mejor = d
			elegido = centro
	return _limitar_alcance(elegido)

func _lanzar_proyectil() -> void:
	if modo_forestal == 0:
		super._lanzar_proyectil()
		return
	if proyectil_de_esta_animacion:
		return
	proyectil_de_esta_animacion = true
	if carga < costo_disparo:
		mensaje.emit("Recarga el EcoBláster en una baliza o estación.")
		return
	var origen: Vector3 = global_position + Vector3.UP * 0.6
	var rumbo: Vector3 = objetivo_disparo - origen
	if rumbo.length_squared() < 0.001:
		return
	var fin: Vector3 = origen + rumbo.normalized() * minf(alcance, rumbo.length() + 0.18)
	var consulta := PhysicsRayQueryParameters3D.create(origen, fin)
	consulta.exclude = [get_rid()]
	var choque: Dictionary = get_world_3d().direct_space_state.intersect_ray(consulta)
	var blanco: Node = choque.get("collider") as Node
	while blanco != null and not blanco.has_method("recibir_herramienta"):
		blanco = blanco.get_parent()
	if blanco == null:
		mensaje.emit("Acércate y apunta al centro del objetivo forestal, sin obstáculos.")
		return
	var respuesta: Dictionary = blanco.call("recibir_herramienta", REGLAS.MODOS[modo_forestal])
	mensaje.emit(String(respuesta.get("texto", "")))
	if not bool(respuesta.get("ok", false)):
		return
	carga = maxf(0.0, carga - costo_disparo)
	carga_cambiada.emit(carga, carga_maxima)
	Sonidos.reproducir("disparo", -4.0)
	Sonidos.reproducir("impacto", -7.0, 1.2 if modo_forestal == 1 else 1.0)
	_animar_retroceso(rumbo.normalized())
	accion_tutorial.emit("disparar")
	var trazo := MeshInstance3D.new()
	var malla := BoxMesh.new()
	var impacto: Vector3 = choque["position"]
	malla.size = Vector3(0.09, 0.09, maxf(0.1, origen.distance_to(impacto)))
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = [Color.WHITE, Color.GREEN_YELLOW, Color.SKY_BLUE, Color.GOLD][modo_forestal]
	malla.material = mat
	trazo.mesh = malla
	get_tree().current_scene.add_child(trazo)
	trazo.global_position = (origen + impacto) * 0.5
	if absf(rumbo.normalized().dot(Vector3.UP)) < 0.99:
		trazo.look_at(impacto, Vector3.UP)
	get_tree().create_timer(0.18, false).timeout.connect(trazo.queue_free)

