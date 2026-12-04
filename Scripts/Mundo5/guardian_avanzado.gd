extends "res://Scripts/guardian_guia_nivel1.gd"
const MUNDO: int = 5
const MODOS_LOCAL: Array[String] = ["Limpieza","Sembrador","Riego","Desarmador","Purificador","Red","Hielo","Estabilizador"]
signal modo_local_cambiado(nombre: String)
var modo_local: int = 0
var volando: bool = false
var vuelo_origen: Vector3
var vuelo_destino: Vector3
var vuelo_t: float = 0.0
var vuelo_duracion: float = 1.0
var vuelo_fin: Callable
var filtro: float = 100.0
var criogenia: float = 100.0

func _cambiar_modo() -> void:
	seleccionar_modo((modo_local + 1) % MODOS_LOCAL.size())

func seleccionar_modo(i: int) -> void:
	if muerto or bloqueado or accion_disparo or volando or not clics_pendientes.is_empty() or not objetivos_en_cola.is_empty():
		return
	if i >= 0 and i < MODOS_LOCAL.size():
		modo_local = i
		modo_local_cambiado.emit(MODOS_LOCAL[i])
		mensaje.emit("Modo: " + MODOS_LOCAL[i])

func _ajustar_objetivo(punto: Vector3, cursor: Vector2) -> Vector3:
	var mejor: float = 42.0 * get_viewport().get_visible_rect().size.y / 900.0
	var origen: Vector3 = global_position + Vector3.UP * 0.5
	for candidato in get_tree().get_nodes_in_group("mundo5_objetivo"):
		var n := candidato as Node3D
		if n == null or not n.is_visible_in_tree() or not bool(n.call("apuntable")):
			continue
		var centro: Vector3 = n.call("punto_de_mira")
		if camara.is_position_behind(centro) or origen.distance_to(centro) > alcance:
			continue
		var d: float = camara.unproject_position(centro).distance_to(cursor)
		if d >= mejor:
			continue
		var q := PhysicsRayQueryParameters3D.create(origen, centro, 3)
		q.exclude = [get_rid()]
		var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(q)
		var collider: Node = hit.get("collider") as Node
		if collider != null and (collider == n or n.is_ancestor_of(collider)):
			mejor = d
			punto = centro
	return _limitar_alcance(punto)

func _lanzar_proyectil() -> void:
	if proyectil_de_esta_animacion:
		return
	var origen: Vector3 = global_position + Vector3.UP * 0.5
	var rumbo: Vector3 = objetivo_disparo - origen
	if rumbo.length_squared() < 0.0001:
		proyectil_de_esta_animacion = true
		return
	var q := PhysicsRayQueryParameters3D.create(origen, origen + rumbo.normalized() * minf(alcance, rumbo.length() + 0.3), 3)
	q.exclude = [get_rid()]
	var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(q)
	var n: Node = hit.get("collider") as Node
	while n != null and not n.has_method("recibir_modo"):
		n = n.get_parent()
	if n == null:
		if modo_local == 0:
			super._lanzar_proyectil()
		else:
			proyectil_de_esta_animacion = true
			mensaje.emit("Apunta al objetivo señalado y acércate si está lejos.")
		return
	proyectil_de_esta_animacion = true
	var modo: String = MODOS_LOCAL[modo_local]
	if carga < costo_disparo:
		mensaje.emit("Recarga en una estación o baliza.")
		return
	if modo == "Hielo" and criogenia < 15.0:
		mensaje.emit("Necesitas suministros criogénicos. Pulsa E en una baliza o dispensador.")
		return
	if modo == "Purificador" and filtro < 10.0:
		mensaje.emit("Filtro agotado. Recarga en una baliza o dispensador.")
		return
	var r: Dictionary = n.call("recibir_modo", modo, self)
	mensaje.emit(String(r.get("texto", "")))
	if not bool(r.get("ok", false)):
		return
	carga = maxf(0.0, carga - costo_disparo)
	if modo == "Hielo":
		criogenia = maxf(0.0, criogenia - 15.0)
	elif modo == "Purificador":
		filtro = maxf(0.0, filtro - 10.0)
	carga_cambiada.emit(carga, carga_maxima)
	Sonidos.reproducir("disparo", -4.0, 0.85 if modo == "Hielo" else 1.15)
	_animar_retroceso(rumbo.normalized())
	accion_tutorial.emit("disparar")
	var trazo := MeshInstance3D.new()
	var m := BoxMesh.new()
	var fin: Vector3 = hit["position"]
	m.size = Vector3(0.12, 0.12, maxf(0.1, origen.distance_to(fin)))
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color.SKY_BLUE if modo in ["Hielo", "Red", "Riego"] else Color.GREEN_YELLOW
	m.material = mat
	trazo.mesh = m
	get_tree().current_scene.add_child(trazo)
	trazo.global_position = (origen + fin) * 0.5
	if absf(rumbo.normalized().dot(Vector3.UP)) < 0.99:
		trazo.look_at(fin)
	get_tree().create_timer(0.18, false).timeout.connect(trazo.queue_free)

func recargar(cantidad: float) -> void:
	super.recargar(cantidad)
	if cantidad >= 100.0:
		filtro = 100.0
		criogenia = 100.0

func iniciar_vuelo(destino: Vector3, al_llegar: Callable) -> bool:
	if MUNDO != 5 or volando or muerto or bloqueado or accion_disparo:
		return false
	if energia < 30.0:
		mensaje.emit("Espera a que las botas recuperen energía en la plataforma.")
		return false
	energia -= 30.0
	energia_cambiada.emit(energia, energia_maxima)
	vuelo_origen = global_position
	vuelo_destino = destino
	vuelo_duracion = clampf(vuelo_origen.distance_to(destino) / 8.0, 0.7, 2.5)
	vuelo_t = 0.0
	vuelo_fin = al_llegar
	volando = true
	velocity = Vector3.ZERO
	accion_tutorial.emit("saltar")
	Sonidos.reproducir("doble_salto")
	_rafaga_botas(28)
	return true

func _physics_process(delta: float) -> void:
	if not volando:
		super._physics_process(delta)
		return
	_actualizar_temporizadores(delta)
	if muerto:
		volando = false
		return
	vuelo_t = minf(1.0, vuelo_t + delta / vuelo_duracion)
	var siguiente: Vector3 = vuelo_origen.lerp(vuelo_destino, vuelo_t) + Vector3.UP * sin(PI * vuelo_t) * 2.0
	var impacto := move_and_collide(siguiente - global_position)
	if impacto != null:
		global_position = vuelo_origen
		volando = false
		mensaje.emit("Ruta de vuelo obstruida. Inténtalo de nuevo.")
		return
	if vuelo_t >= 1.0:
		volando = false
		cayendo = false
		velocity = Vector3.ZERO
		if vuelo_fin.is_valid():
			vuelo_fin.call()

func _unhandled_input(event: InputEvent) -> void:
	if not volando:
		super._unhandled_input(event)

func reaparecer(posicion: Vector3) -> void:
	volando = false
	super.reaparecer(posicion)
	filtro = 100.0
	criogenia = 100.0

func cancelar_vuelo() -> void:
	volando = false
	velocity = Vector3.ZERO
	cayendo = false
