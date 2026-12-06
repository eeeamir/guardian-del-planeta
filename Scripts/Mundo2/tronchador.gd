extends Node3D
## Control del jefe sobre el FBX colocado en el editor. Las zonas de impacto
## tienen botones físicos independientes, como en el Rey Basurón.
const SIERRA = preload("res://Scripts/Mundo2/sierra_talador.gd")
const FUEGO = preload("res://Scripts/Mundo2/fuego_incendiaria.gd")
const VISUAL = preload("res://Scripts/Sistemas/visual_ajustable.gd")
var nivel
var modelo: Node3D
var cuerpo: StaticBody3D
var forma: CollisionShape3D
var rotulo: Label3D
var escudo: MeshInstance3D
var aviso: MeshInstance3D
var centro: Vector3
var reloj: float = 3.0
var anticipando: bool = false
var blanco: Vector3
var golpe: float = 0.0
var tiempo: float = 0.0
var turno: int = 0
var habilitado: bool = false
var derrotado: bool = false
var tipo: String = "nucleo"
var codigo: String = "TRONCHADOR"
var estado: int = 0
var modulos: Array[int] = [0, 0, 0, 0, 0]
const MAXIMOS: Array[int] = [4, 4, 3, 3, 8]
const PARTE = preload("res://Scripts/Nivel/parte_jefe.gd")
var marcas: Array[Node3D] = []
var pose: Node3D
var recuperacion: float = 0.0
var dimension: Vector3
var _caras: PackedVector3Array = PackedVector3Array()
var _limites: AABB
var _muerte_animada: bool = false

func configurar(nivel_padre: Node3D, asset: Node3D) -> void:
	nivel = nivel_padre
	modelo = asset
	var caja: AABB = asset.global_transform * VISUAL.limites(asset)
	if caja.size.length_squared() < 0.01:
		caja = AABB(asset.global_position - Vector3(3, 0, 2), Vector3(6, 5, 4))
	global_position = Vector3(caja.get_center().x, caja.position.y, caja.get_center().z)
	modelo.reparent(self, true)
	pose = Node3D.new()
	pose.name = "VisualAnimado"
	add_child(pose)
	modelo.reparent(pose, true)
	centro = Vector3(0, clampf(caja.size.y * 0.38, 1.2, 3.2), 0)
	cuerpo = StaticBody3D.new()
	cuerpo.name = "CuerpoPrincipal"
	add_child(cuerpo)
	forma = CollisionShape3D.new()
	var caja_fisica := BoxShape3D.new()
	caja_fisica.size = Vector3(maxf(2.5, caja.size.x * 0.76), maxf(2.8, caja.size.y * 0.8), maxf(2.5, caja.size.z * 0.8))
	forma.shape = caja_fisica
	forma.position.y = caja_fisica.size.y * 0.5
	cuerpo.add_child(forma)
	dimension = caja.size
	_limites = AABB(to_local(caja.position), caja.size)
	for nodo_malla in modelo.find_children("*", "MeshInstance3D", true, false):
		var malla: MeshInstance3D = nodo_malla as MeshInstance3D
		if malla.mesh == null:
			continue
		var tr: Transform3D = global_transform.affine_inverse() * malla.global_transform
		for v in malla.mesh.get_faces():
			_caras.append(tr * v)
	rotulo = Label3D.new()
	rotulo.font = preload("res://Assets/Fonts/Fredoka/Fredoka-Bold.ttf")
	rotulo.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	rotulo.font_size = 48
	rotulo.pixel_size = 0.012
	rotulo.outline_size = 10
	rotulo.position.y = caja.size.y + 0.5
	add_child(rotulo)
	# Dos botones para cada módulo de corte/incendio y uno para el núcleo.
	var ubicaciones: Array[Vector2] = [Vector2(-0.39, 0.35), Vector2(0.39, 0.35), Vector2(-0.28, 0.76), Vector2(0.28, 0.76), Vector2(0, 0.48)]
	for i in range(5):
		_crear_boton(i, ubicaciones[i], caja_fisica.size.z * 0.5)
	_caras.clear()
	escudo = MeshInstance3D.new()
	var esfera_escudo := SphereMesh.new()
	esfera_escudo.radius = 1.0
	esfera_escudo.height = 2.0
	var mat := StandardMaterial3D.new()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(0.22, 0.85, 0.4, 0.18)
	esfera_escudo.material = mat
	escudo.mesh = esfera_escudo
	escudo.scale = caja_fisica.size * 0.7
	escudo.position = forma.position
	add_child(escudo)
	aviso = MeshInstance3D.new()
	var disco := CylinderMesh.new()
	disco.top_radius = 3.0
	disco.bottom_radius = 3.0
	disco.height = 0.04
	var rojo := StandardMaterial3D.new()
	rojo.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rojo.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rojo.albedo_color = Color(1.0, 0.18, 0.035, 0.35)
	disco.material = rojo
	aviso.mesh = disco
	aviso.top_level = true
	add_child(aviso)
	aviso.hide()
	add_to_group("m2_objetivo")
	actualizar()

# Botón rojo con soporte metálico y colisión propia; comparte el script
# de puntos débiles del Rey Basurón (incluye reacción visual al impacto).
func _crear_boton(indice: int, uv: Vector2, frente_cuerpo: float) -> void:
	var parte := Node3D.new()
	parte.name = "PuntoDebil%d" % indice
	parte.set_script(PARTE)
	parte.set("golpes_necesarios", MAXIMOS[indice])
	parte.set("activa", false)
	var x: float = _limites.get_center().x + uv.x * _limites.size.x
	var y: float = _limites.position.y + uv.y * _limites.size.y
	var origen := Vector3(x, y, _limites.end.z + 3.0)
	var frente: float = -INF
	for i in range(0, _caras.size() - 2, 3):
		var cruce: Variant = Geometry3D.ray_intersects_triangle(origen, Vector3.FORWARD, _caras[i], _caras[i + 1], _caras[i + 2])
		if cruce is Vector3:
			frente = maxf(frente, (cruce as Vector3).z)
	if frente == -INF:
		frente = _limites.end.z
	var radio: float = clampf(dimension.x * 0.048, 0.32, 0.72)
	# La caja del cuerpo nunca debe interceptar un disparo al botón.
	parte.position = Vector3(x, y, maxf(frente, frente_cuerpo) + radio * 0.45)
	var visual := Node3D.new()
	visual.name = "Malla"
	parte.add_child(visual)
	var base := MeshInstance3D.new()
	var bisel := CylinderMesh.new()
	bisel.top_radius = radio * 0.86
	bisel.bottom_radius = radio
	bisel.height = radio * 0.38
	bisel.radial_segments = 8
	var metal := StandardMaterial3D.new()
	metal.albedo_color = Color(0.23, 0.12, 0.11)
	metal.metallic = 0.45
	bisel.material = metal
	base.mesh = bisel
	base.rotation.x = PI / 2.0
	visual.add_child(base)
	var luz := MeshInstance3D.new()
	var disco := CylinderMesh.new()
	disco.top_radius = radio * 0.70
	disco.bottom_radius = radio * 0.79
	disco.height = radio * 0.33
	disco.radial_segments = 12
	var rojo := StandardMaterial3D.new()
	rojo.albedo_color = Color(1.0, 0.18, 0.10)
	rojo.emission_enabled = true
	rojo.emission = Color(1.0, 0.12, 0.06)
	rojo.emission_energy_multiplier = 2.1
	disco.material = rojo
	luz.mesh = disco
	luz.rotation.x = PI / 2.0
	luz.position.z = radio * 0.22
	visual.add_child(luz)
	var fisico := StaticBody3D.new()
	fisico.name = "Cuerpo"
	parte.add_child(fisico)
	var col := CollisionShape3D.new()
	var caja := BoxShape3D.new()
	caja.size = Vector3(radio * 2.0, radio * 2.0, radio * 0.8)
	col.shape = caja
	col.disabled = true
	fisico.add_child(col)
	pose.add_child(parte)
	parte.add_to_group("m2_punto_debil")
	parte.connect("golpeada", _al_golpear_boton.bind(indice))
	marcas.append(parte)


func _al_golpear_boton(_parte: Node3D, indice: int) -> void:
	if not habilitado or derrotado or not marcas[indice].visible:
		return
	modulos[indice] += 1
	golpe = 0.24
	Sonidos.reproducir("impacto", -6.0)
	if modulos[indice] == MAXIMOS[indice]:
		nivel.call("modulo_destruido", indice)
	if modulos[4] >= MAXIMOS[4]:
		derrotado = true
		# Bloquear salida y combate antes de que la actualización compruebe victoria.
		nivel.call("_al_derrotar_tronchador")
	actualizar()
	nivel.call("actualizar_combate")


func completo() -> bool:
	return derrotado

func punto_de_mira() -> Vector3:
	return to_global(centro)

func impactos() -> int:
	var total := 0
	for valor in modulos:
		total += valor
	return total

func actualizar() -> void:
	var f: int = int(nivel.get("fase"))
	habilitado = f > 0 and bool(nivel.get("presentado")) and not bool(nivel.get("_en_cinematica")) and not derrotado
	var protegido: bool = f == 3 and not bool(nivel.call("parcelas_listas"))
	escudo.visible = not derrotado and (f == 0 or not bool(nivel.get("presentado")) or protegido or (f == 2 and modulos[2] + modulos[3] >= 6))
	for i in range(5):
		var fase_boton := 1 if i < 2 else (2 if i < 4 else 3)
		var activo: bool = habilitado and f == fase_boton and modulos[i] < MAXIMOS[i] and (i != 4 or not protegido)
		marcas[i].call("set_activa", activo)
	if derrotado:
		rotulo.text = "TRONCHADOR DERROTADO"
		forma.set_deferred("disabled", true)
		aviso.hide()
	elif f == 0 or not bool(nivel.get("presentado")):
		rotulo.text = "TRONCHADOR · BLOQUEADO"
	elif f == 1:
		rotulo.text = "SIERRAS · %d/8" % (8 - modulos[0] - modulos[1])
	elif f == 2:
		rotulo.text = "LANZADORES · %d/6" % (6 - modulos[2] - modulos[3])
	else:
		rotulo.text = "ESCUDO · REFORESTA" if protegido else "NÚCLEO · %d/8" % (8 - modulos[4])

func recibir_limpieza(_potencia: float, _punto: Vector3) -> void:
	# La armadura no recibe daño: solo los botones físicos activos.
	if habilitado and not derrotado:
		if int(nivel.get("fase")) == 3 and not bool(nivel.call("parcelas_listas")):
			nivel.hud.mostrar_mensaje("Restaura las cuatro parcelas para exponer el núcleo.")
		else:
			nivel.hud.mostrar_mensaje("¡Apunta a los botones rojos!", 1.2)

func recibir_herramienta(_modo: String) -> Dictionary:
	return {"ok": false, "texto": "Usa Limpieza y riego contra la maquinaria."}

func restaurar_modulos(valores: Array) -> void:
	for i in range(mini(valores.size(), modulos.size())):
		modulos[i] = clampi(int(valores[i]), 0, MAXIMOS[i])
	for i in range(5):
		marcas[i].set("golpes", modulos[i])
		marcas[i].set("limpia", modulos[i] >= MAXIMOS[i])
	derrotado = modulos[4] == MAXIMOS[4]
	if derrotado:
		_muerte_animada = true
		modelo.hide()
		rotulo.hide()
	actualizar()

func _physics_process(delta: float) -> void:
	if not is_instance_valid(nivel) or derrotado or bool(nivel.get("terminado")) or bool(nivel.get("_en_cinematica")):
		return
	tiempo += delta
	golpe = maxf(0.0, golpe - delta)
	recuperacion = maxf(0.0, recuperacion - delta)
	var j: Node3D = nivel.get("jugador") as Node3D
	if not habilitado or not is_instance_valid(j) or bool(j.get("muerto")) or bool(j.get("bloqueado")) or j.global_position.z > -22.0 or j.global_position.distance_to(global_position) > 27.0:
		anticipando = false
		aviso.hide()
		reloj = maxf(reloj, 1.4)
		_animar_pose(0.0)
		return
	_animar_pose(clampf(1.0 - reloj / 1.2, 0.0, 1.0) if anticipando else 0.0)
	var f: int = int(nivel.get("fase"))
	reloj -= delta
	if reloj <= 1.2 and not anticipando:
		anticipando = true
		blanco = j.global_position
		var consulta := PhysicsRayQueryParameters3D.create(blanco + Vector3.UP * 4.0, blanco - Vector3.UP * 6.0, 1 << 19)
		var piso := get_world_3d().direct_space_state.intersect_ray(consulta)
		aviso.global_position = piso.get("position", blanco - Vector3.UP * 0.75) + Vector3.UP * 0.06
		aviso.show()
		Sonidos.reproducir("aviso_mugrin", -9.0, 0.75)
	if reloj > 0.0:
		return
	anticipando = false
	aviso.hide()
	turno += 1
	recuperacion = 0.35
	var direccion := blanco - global_position
	direccion.y = 0.0
	if direccion.length_squared() < 0.01:
		direccion = Vector3.FORWARD
	direccion = direccion.normalized()
	var radio := maxf((forma.shape as BoxShape3D).size.x, (forma.shape as BoxShape3D).size.z) * 0.55 + 0.3
	var desde := global_position + direccion * radio
	# Proyectiles reutilizados: fuego con partículas y sierra física.
	if f == 1 or (f == 3 and turno % 2 == 0):
		var sierra := SIERRA.new()
		nivel.add_child(sierra)
		sierra.configurar(desde + Vector3.UP * 0.5, blanco, cuerpo.get_rid())
	else:
		var fuego := FUEGO.new()
		nivel.add_child(fuego)
		fuego.configurar(desde + Vector3.UP * 1.8, aviso.global_position, cuerpo.get_rid(), _fuego_suelo)
	if f in [1, 3] and turno % 3 == 0 and j.global_position.distance_to(blanco) < 2.8:
		j.call("recibir_danio", 1, global_position, "¡Esquiva el impacto del Tronchador!")
	reloj = [3.0, 3.0, 2.6, 1.9][f]

func _fuego_suelo(punto: Vector3) -> void:
	if habilitado and not derrotado and int(nivel.get("fase")) == 2:
		nivel.call("_al_fuego_en_suelo", self, punto)


func _animar_pose(carga: float) -> void:
	var balanceo: float = sin(tiempo * 2.2) * 0.032
	var inclinacion: float = -carga * 0.14
	var altura: float = absf(sin(tiempo * 2.2)) * 0.07 + carga * 0.30
	if (turno + 1) % 3 == 0 and int(nivel.get("fase")) in [1, 3]:
		altura += carga * 0.30
		inclinacion -= carga * 0.10
	if recuperacion > 0.0:
		inclinacion += sin(recuperacion / 0.35 * PI) * 0.18
	if golpe > 0.0:
		balanceo += sin(golpe * 65.0) * 0.065
	pose.position = Vector3(0, altura, 0)
	pose.rotation = Vector3(inclinacion, 0, balanceo)
	# Mantener los botones, modelo y caja física sincronizados.
	cuerpo.transform = pose.transform


func animar_presentacion(cam: Camera3D) -> void:
	rotulo.hide()
	escudo.hide()
	var t := create_tween().set_trans(Tween.TRANS_SINE)
	t.tween_property(pose, "rotation", Vector3(-0.22, 0, 0.06), 0.40)
	t.parallel().tween_property(pose, "position", Vector3(0, 0.35, 0), 0.40)
	await t.finished
	Sonidos.reproducir("rugido_basuron", -1.0, 0.72)
	var golpe_intro := create_tween()
	golpe_intro.tween_property(pose, "rotation", Vector3(0.15, 0, -0.04), 0.16)
	golpe_intro.parallel().tween_property(pose, "position", Vector3.ZERO, 0.16)
	await golpe_intro.finished
	_onda_final(Color(1, 0.65, 0.25, 0.8), 0.55)
	await _sacudir_camara(cam, 0.18, 0.65).finished
	var volver := create_tween().set_parallel(true)
	volver.tween_property(pose, "rotation", Vector3.ZERO, 0.35)
	volver.tween_property(pose, "position", Vector3.ZERO, 0.35)
	await volver.finished
	cuerpo.transform = pose.transform
	rotulo.show()


func animar_derrota(cam: Camera3D) -> void:
	if _muerte_animada:
		return
	_muerte_animada = true
	rotulo.hide()
	escudo.hide()
	aviso.hide()
	var t := create_tween().set_trans(Tween.TRANS_SINE)
	t.tween_property(pose, "rotation", Vector3(-0.30, 0, 0.10), 0.45)
	t.parallel().tween_property(pose, "position", Vector3(0, 0.35, 0), 0.45)
	await t.finished
	Sonidos.reproducir("rugido_basuron", 2.0, 0.70)
	await _sacudir_camara(cam, 0.16, 0.55).finished
	# Dos pisotones separados, con inclinación alternada y onda visual.
	for i in range(2):
		var lado: float = -1.0 if i == 0 else 1.0
		var pisoton := create_tween().set_trans(Tween.TRANS_SINE)
		pisoton.tween_property(pose, "position", Vector3(lado * 0.25, 0.75, 0), 0.30)
		pisoton.parallel().tween_property(pose, "rotation", Vector3(-0.12, 0, lado * 0.16), 0.30)
		pisoton.tween_property(pose, "position", Vector3.ZERO, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		pisoton.parallel().tween_property(pose, "rotation", Vector3(0.14, 0, -lado * 0.06), 0.16)
		await pisoton.finished
		Sonidos.reproducir("impacto", 3.0, 0.62)
		_onda_final(Color(1, 0.71, 0.28, 0.8), 0.55)
		await _sacudir_camara(cam, 0.24, 0.38).finished
	var caida := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	caida.tween_property(pose, "rotation", Vector3(-0.08, 0, -0.16), 0.28)
	caida.tween_property(pose, "rotation", Vector3(-0.70, 0, -0.85), 0.68)
	caida.parallel().tween_property(pose, "position", Vector3(0, 0.15, -0.25), 0.68)
	await caida.finished
	Sonidos.reproducir("impacto", 3.0, 0.48)
	await _sacudir_camara(cam, 0.30, 0.40).finished
	Sonidos.reproducir("mugrin_desarmado", 3.0, 0.52)
	_fragmentos_derrota()
	_onda_final(Color(0.48, 1.0, 0.30, 0.95), 0.85)
	var desaparecer := create_tween()
	desaparecer.tween_property(pose, "scale", Vector3.ONE * 0.01, 0.24)
	desaparecer.tween_callback(pose.hide)
	await _sacudir_camara(cam, 0.38, 0.65).finished
	await _hacer_brotar_flores()


func _sacudir_camara(cam: Camera3D, intensidad: float, duracion: float) -> Tween:
	var t: Tween = create_tween()
	var pasos: int = maxi(2, int(ceil(duracion / 0.055)))
	for i in range(pasos):
		var f: float = intensidad * (1.0 - float(i) / float(pasos))
		t.tween_property(cam, "h_offset", randf_range(-f, f), duracion / float(pasos))
		t.parallel().tween_property(cam, "v_offset", randf_range(-f, f), duracion / float(pasos))
	t.tween_property(cam, "h_offset", 0.0, 0.07)
	t.parallel().tween_property(cam, "v_offset", 0.0, 0.07)
	return t


func _onda_final(color: Color, duracion: float) -> void:
	var onda: MeshInstance3D = MeshInstance3D.new()
	var malla: TorusMesh = TorusMesh.new()
	malla.inner_radius = 0.85
	malla.outer_radius = 1.0
	malla.rings = 32
	malla.ring_segments = 6
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = color
	malla.material = mat
	onda.mesh = malla
	onda.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(onda)
	onda.position = Vector3(0, 0.12, 0)
	var t: Tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(onda, "scale", Vector3(5.5, 0.24, 5.5), duracion)
	t.parallel().tween_property(mat, "albedo_color:a", 0.0, duracion)
	t.tween_callback(onda.queue_free)


func _hacer_brotar_flores() -> void:
	# Flores low poly construidas con mallas compartidas, sin añadir colisiones.
	var jardin: Node3D = Node3D.new()
	jardin.name = "FloresDeRestauracion"
	add_child(jardin)
	var tallo: CylinderMesh = CylinderMesh.new()
	tallo.top_radius = 0.045
	tallo.bottom_radius = 0.065
	tallo.height = 0.55
	tallo.radial_segments = 5
	var verde: StandardMaterial3D = StandardMaterial3D.new()
	verde.albedo_color = Color(0.25, 0.64, 0.20)
	tallo.material = verde
	var petalos: Array[SphereMesh] = []
	for color in [Color(1.0, 0.40, 0.59), Color(1.0, 0.82, 0.18), Color(0.70, 0.52, 1.0), Color(0.95, 0.97, 0.85)]:
		var petalo: SphereMesh = SphereMesh.new()
		petalo.radius = 0.20
		petalo.height = 0.25
		petalo.radial_segments = 6
		petalo.rings = 3
		var material: StandardMaterial3D = StandardMaterial3D.new()
		material.albedo_color = color
		petalo.material = material
		petalos.append(petalo)
	var centro_flor: SphereMesh = SphereMesh.new()
	centro_flor.radius = 0.15
	centro_flor.height = 0.18
	centro_flor.radial_segments = 6
	centro_flor.rings = 3
	var dorado: StandardMaterial3D = StandardMaterial3D.new()
	dorado.albedo_color = Color(1.0, 0.73, 0.15)
	centro_flor.material = dorado
	var crecer: Tween = create_tween().set_parallel(true)
	for i in range(19):
		var flor: Node3D = Node3D.new()
		jardin.add_child(flor)
		var angulo: float = float(i) * 2.399963
		var radio: float = sqrt(float(i) / 18.0)
		flor.position = Vector3(cos(angulo) * radio * 3.4, 0.10, sin(angulo) * radio * 2.8)
		flor.rotation.y = angulo
		_agregar_malla_flor(flor, tallo, Vector3(0, 0.275, 0))
		for j in range(5):
			var a: float = TAU * float(j) / 5.0
			_agregar_malla_flor(flor, petalos[i % petalos.size()], Vector3(cos(a) * 0.18, 0.58, sin(a) * 0.18))
		_agregar_malla_flor(flor, centro_flor, Vector3(0, 0.65, 0))
		flor.scale = Vector3.ONE * 0.01
		crecer.tween_property(flor, "scale", Vector3.ONE * randf_range(0.8, 1.4), 0.65).set_delay(float(i) * 0.055).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	Sonidos.reproducir("foco_limpio", 1.0, 1.2)
	await crecer.finished


func _agregar_malla_flor(padre: Node3D, malla: Mesh, posicion: Vector3) -> void:
	var instancia: MeshInstance3D = MeshInstance3D.new()
	instancia.mesh = malla
	padre.add_child(instancia)
	instancia.position = posicion


func _fragmentos_derrota() -> void:
	for color in [Color(0.32, 0.59, 0.35), Color(0.92, 0.68, 0.20), Color(0.52, 0.60, 0.65)]:
		var piezas: CPUParticles3D = CPUParticles3D.new()
		piezas.emitting = false
		piezas.one_shot = true
		piezas.amount = 20
		piezas.lifetime = 1.1
		piezas.explosiveness = 1.0
		piezas.direction = Vector3.UP
		piezas.spread = 80.0
		piezas.initial_velocity_min = 3.0
		piezas.initial_velocity_max = 9.0
		piezas.gravity = Vector3(0, -14, 0)
		piezas.angular_velocity_min = -180.0
		piezas.angular_velocity_max = 180.0
		var malla: BoxMesh = BoxMesh.new()
		malla.size = Vector3(0.23, 0.20, 0.27)
		var mat: StandardMaterial3D = StandardMaterial3D.new()
		mat.albedo_color = color
		malla.material = mat
		piezas.mesh = malla
		add_child(piezas)
		piezas.position = centro
		piezas.restart()
		piezas.emitting = true
		get_tree().create_timer(1.5).timeout.connect(piezas.queue_free)


