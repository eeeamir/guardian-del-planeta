extends Node3D
const REGLAS = preload("res://Scripts/Mundo2/reglas_bosque.gd")
const FUEGO = preload("res://Scripts/Mundo2/fuego_incendiaria.gd")
const SIERRA = preload("res://Scripts/Mundo2/sierra_talador.gd")
const VISUAL = preload("res://Scripts/Sistemas/visual_ajustable.gd")
signal cambiado(objetivo: Node3D, completado: bool)
signal aviso_incendio(objetivo: Node3D)
signal aviso_corte(objetivo: Node3D)
signal fuego_en_suelo(objetivo: Node3D, punto: Vector3)
@export var codigo: String = ""
@export_enum("plantar", "joven", "fuego", "cortadora", "incendiaria", "brazo", "lanzador", "nucleo", "arbol_incendio", "nucleo_generador") var tipo: String = "plantar"
@export var fase: int = 1
@export var opcional: bool = false
@export var dependencias: Array[String] = []
@export var amplitud_patrulla: float = 2.0
@export var eje_patrulla: Vector3 = Vector3.RIGHT
@export_range(2.5, 12.0, 0.5) var intervalo_ataque: float = 5.5
@export_range(1.5, 5.0, 0.1) var radio_ataque: float = 3.3
@export_range(0.6, 2.5, 0.1) var aviso_segundos: float = 1.1
var anillo_ataque: MeshInstance3D
var humo: CPUParticles3D
var llama: CPUParticles3D
var estado: int = 0
var habilitado: bool = false
var permiso: Callable
var jugador: Node3D
var origen: Vector3
var tiempo: float = 0.0
var ataque: float = 5.0
var blanco_sierra: Vector3 = Vector3.ZERO
var aviso: bool = false
var arbol_danado: bool = false
var intentos: int = 0
var forma: CollisionShape3D
var visual: Node3D
var rotulo: Label3D
var destruccion: Tween
var fase_paso: float = 0.0
var retroceso: float = 0.0
var impacto: float = 0.0
@export var intervalo_sierra: float = 1.8
@export var alcance_sierra: float = 16.0
@export var aviso_sierra: float = 0.55
@export var velocidad_patrulla: float = 1.65
# Solo se habilita en las incendiarias del mapa 2-2.
@export var ataque_fuego: bool = false
@export var alcance_fuego: float = 12.0
@export var escala_modelo: float = 1.0
@export var fuego_sin_suelo: bool = false
# Modelo alternativo para incendios que deben desaparecer por completo.
@export var modelo_fuego: PackedScene
@export var nombre_fuego: String = ""

func _ready() -> void:
	# La vista de editor permite ubicar cada prefab sin ejecutar el juego.
	var editor_vista := get_node_or_null("EditorVista")
	if editor_vista != null:
		remove_child(editor_vista)
		editor_vista.queue_free()
	origen = position
	ataque = _intervalo_real()
	var cuerpo := AnimatableBody3D.new()
	cuerpo.sync_to_physics = false
	cuerpo.name = "CuerpoPrincipal"
	add_child(cuerpo)
	forma = CollisionShape3D.new()
	var caja := BoxShape3D.new()
	caja.size = Vector3(1.8, 1.7, 1.8) * escala_modelo
	forma.position.y = caja.size.y * 0.5
	forma.shape = caja
	cuerpo.add_child(forma)
	visual = Node3D.new()
	add_child(visual)
	rotulo = Label3D.new()
	rotulo.font = preload("res://Assets/Fonts/Fredoka/Fredoka-Medium.ttf")
	rotulo.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	rotulo.position.y = 2.7 * escala_modelo
	rotulo.font_size = 42
	rotulo.outline_size = 9
	rotulo.pixel_size = 0.006
	add_child(rotulo)
	add_to_group("m2_objetivo")
	_crear_aviso()
	refrescar()

func punto_de_mira() -> Vector3:
	return to_global(forma.position if forma != null else Vector3.UP * 0.85)

func _crear_aviso() -> void:
	anillo_ataque = MeshInstance3D.new()
	var disco := CylinderMesh.new()
	var radio_local: float = radio_ataque / maxf(absf(global_transform.basis.get_scale().x), 0.01) if tipo == "cortadora" else radio_ataque
	disco.top_radius = radio_local
	disco.bottom_radius = radio_local
	disco.height = 0.018
	disco.radial_segments = 32
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(1.0, 0.22, 0.04, 0.24)
	disco.material = m
	anillo_ataque.mesh = disco
	anillo_ataque.position.y = 0.04
	anillo_ataque.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(anillo_ataque)
	anillo_ataque.hide()

func _particulas(color: Color, cantidad: int, velocidad: float, tamano: float, altura: float) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.amount = cantidad
	p.lifetime = 1.0
	p.local_coords = true
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 0.45
	p.position.y = altura * escala_modelo if ataque_fuego else altura
	p.direction = Vector3.UP
	p.spread = 30.0
	p.gravity = Vector3(0, 0.3, 0)
	p.initial_velocity_min = velocidad * 0.5
	p.initial_velocity_max = velocidad
	p.scale_amount_min = 0.5
	p.scale_amount_max = 1.1
	var mesh := BoxMesh.new()
	mesh.size = Vector3.ONE * tamano
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = color
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mesh.material = mat
	p.mesh = mesh
	p.emitting = true
	visual.add_child(p)
	return p

func completo() -> bool:
	return REGLAS.completo(tipo, estado)

# El chorro de agua compartido con los mundos 1 y 3 llega aquí al impactar.
func recibir_limpieza(_potencia: float, _punto: Vector3) -> void:
	var respuesta: Dictionary = recibir_herramienta(REGLAS.AGUA)
	if is_instance_valid(jugador):
		jugador.emit_signal("mensaje", String(respuesta.get("texto", "")))

func recibir_herramienta(modo: String) -> Dictionary:
	var disponible: bool = not permiso.is_valid() or bool(permiso.call(self))
	var r: Dictionary = REGLAS.aplicar(tipo, estado, modo, habilitado, disponible)
	if not bool(r["ok"]):
		intentos += 1
		if intentos >= 2:
			r["texto"] = String(r["texto"]) + " Q cambia de modo."
		return r
	intentos = 0
	estado = int(r["estado"])
	if completo():
		var efecto: String = "foco_limpio" if tipo == "fuego" else ("mugrin_desarmado" if tipo in ["cortadora", "incendiaria", "brazo", "lanzador", "nucleo", "nucleo_generador"] else "reparacion")
		Sonidos.reproducir(efecto, -6.0)
	arbol_danado = false
	# Los impactos no reinician continuamente el ataque del Talador.
	if (tipo != "cortadora" and not ataque_fuego) or completo():
		aviso = false
		ataque = _intervalo_real()
	if tipo in ["cortadora", "incendiaria", "brazo", "lanzador", "nucleo_generador"] and completo():
		_destruir_talador()
	else:
		refrescar()
		if tipo in ["cortadora", "incendiaria", "brazo", "lanzador"] and not completo():
			impacto = 0.22
	cambiado.emit(self, completo())
	return r

func establecer_fase(activo: bool) -> void:
	if habilitado == activo:
		return
	habilitado = activo
	if destruccion != null and destruccion.is_running():
		return
	refrescar()

func restaurar(valor: int, danado: bool = false) -> void:
	estado = clampi(valor, 0, REGLAS.impactos_necesarios(tipo))
	if destruccion != null and destruccion.is_valid():
		destruccion.kill()
	arbol_danado = danado
	retroceso = 0.0
	impacto = 0.0
	fase_paso = 0.0
	aviso = false
	ataque = _intervalo_real()
	position = origen
	refrescar()

func recibir_corte() -> void:
	if tipo in ["joven", "plantar"] and habilitado and not completo() and not arbol_danado:
		arbol_danado = true
		if tipo == "plantar":
			estado = 0
		refrescar()
		cambiado.emit(self, false)

func reencender() -> void:
	if tipo == "fuego" and habilitado and estado > 0:
		estado = 0
		refrescar()
		cambiado.emit(self, false)

func _modelo(ruta: String, dimensiones: Vector3) -> void:
	var escena := load("res://Assets/Mundo 2/" + ruta) as PackedScene
	if escena != null:
		VISUAL.instalar(visual, escena, dimensiones * escala_modelo)

func refrescar() -> void:
	if visual == null:
		return
	for hijo in visual.get_children():
		visual.remove_child(hijo)
		hijo.queue_free()
	humo = null
	llama = null
	if anillo_ataque != null:
		anillo_ataque.hide()
	visual.rotation = Vector3.ZERO
	visual.position = Vector3.ZERO
	visual.scale = Vector3.ONE
	rotulo.show()
	var listo: bool = completo()
	if tipo == "arbol_incendio":
		var altura: float = 2.5 if estado == 0 else (0.65 if estado <= 2 else 2.0)
		(forma.shape as BoxShape3D).size = Vector3(1.8, altura, 1.8) * escala_modelo
		forma.position.y = altura * escala_modelo * 0.5
	if tipo in ["cortadora", "incendiaria", "brazo", "lanzador", "nucleo_generador"] and listo:
		hide()
		forma.set_deferred("disabled", true)
		return
	if tipo == "fuego" and fuego_sin_suelo and listo:
		hide()
		forma.set_deferred("disabled", true)
		return
	# Retirar brazos y lanzadores de fases superadas, sin volver a generar materiales.
	visible = habilitado or (listo and tipo not in ["brazo", "lanzador"])
	forma.set_deferred("disabled", not visible or (listo and tipo not in ["plantar", "joven", "arbol_incendio"]))
	rotulo.modulate = Color(0.55, 1.0, 0.65) if listo else Color(1.0, 0.9, 0.55)
	match tipo:
		"plantar":
			_modelo("Funcionales/N32_Parcela_siembra.fbx", Vector3(1.8, 0.35, 1.8))
			if estado == 1:
				_modelo("Vegetacion/N05_Brote_plantado.fbx", Vector3(0.9, 1.2, 0.9))
			elif listo:
				_modelo("Vegetacion/N08_Arbol_sano_restaurado.fbx", Vector3(2.5, 3.1, 2.5))
			if arbol_danado and estado == 0:
				_modelo("Decoracion/O05_Tocon_arbol.fbx", Vector3(1.1, 0.7, 1.1))
			rotulo.text = ["Sembrar", "Regar brote", "Árbol recuperado"][mini(estado, 2)]
			if estado == 0 and arbol_danado:
				rotulo.text = "Árbol dañado: replantar"
			if listo and habilitado:
				visual.scale = Vector3(0.8, 0.35, 0.8)
				create_tween().tween_property(visual, "scale", Vector3.ONE, 0.65).set_trans(Tween.TRANS_SINE)
			else:
				visual.scale = Vector3.ONE
		"arbol_incendio":
			if estado == 0:
				_modelo("Contaminacion/N27_Arbol_llamas.fbx", Vector3(2.5, 3.5, 2.5))
				if habilitado:
					llama = _particulas(Color(1, 0.36, 0.04, 0.9), 30, 2.0, 0.18, 0.8)
					humo = _particulas(Color(0.25, 0.23, 0.21, 0.5), 14, 1.2, 0.28, 2.0)
			else:
				_modelo("Funcionales/N32_Parcela_siembra.fbx", Vector3(1.8, 0.35, 1.8))
				if estado == 2:
					_modelo("Vegetacion/N05_Brote_plantado.fbx", Vector3(0.9, 1.2, 0.9))
				elif listo:
					_modelo("Vegetacion/N08_Arbol_sano_restaurado.fbx", Vector3(2.5, 3.1, 2.5))
			rotulo.text = ["Árbol en llamas: agua", "Sembrar", "Regar brote", "Árbol recuperado"][mini(estado, 3)]
		"joven":
			var arbol: String = "Vegetacion/N07_Arbol_crecimiento_etapa2.fbx" if listo else "Vegetacion/N06_Arbol_joven_etapa1.fbx"
			if arbol_danado and not listo:
				arbol = "Decoracion/O05_Tocon_arbol.fbx"
			_modelo(arbol, Vector3(1.8, 2.4, 1.8))
			rotulo.text = "Árbol protegido" if listo else ("Recuperar árbol: riego" if arbol_danado else "Proteger: riego")
		"fuego":
			if not fuego_sin_suelo:
				_modelo("Terreno/O01_Suelo_cesped.fbx" if listo else "Terreno/O03_Suelo_quemado.fbx", Vector3(2.5, 0.35, 2.5))
			if not listo:
				if modelo_fuego != null:
					visual.add_child(modelo_fuego.instantiate())
					var limites_modelo: AABB = VISUAL.limites(visual)
					if limites_modelo.size.length_squared() > 0.000001:
						(forma.shape as BoxShape3D).size = limites_modelo.size.max(Vector3(0.15, 0.15, 0.15))
						forma.position = limites_modelo.get_center()
				else:
					_modelo("Contaminacion/O09_Foco_incendio.fbx", Vector3(2.0, 1.7, 2.0))
				if habilitado:
					llama = _particulas(Color(1, 0.43, 0.06, 0.85), 18, 1.5, 0.14, 0.3)
					humo = _particulas(Color(0.34, 0.31, 0.29, 0.42), 10, 1.0, 0.22, 1.0)
			rotulo.text = "Fuego apagado" if listo else (nombre_fuego + ": agua" if not nombre_fuego.is_empty() else "Apagar: agua")
			if modelo_fuego != null:
				rotulo.position.y = forma.position.y + (forma.shape as BoxShape3D).size.y * 0.5 + 0.35
		"nucleo_generador":
			_modelo("Funcionales/N39_Generador_energia.fbx", Vector3(1.7, 1.6, 1.7))
			if estado == 0:
				llama = _particulas(Color(1.0, 0.55, 0.12, 0.85), 12, 0.8, 0.10, 1.0)
			else:
				humo = _particulas(Color(0.65, 0.81, 0.88, 0.5), 10, 0.7, 0.12, 0.85)
			rotulo.text = "Núcleo · %d/3 vida" % (3 - estado) + (" · genera bichitos" if estado == 0 else " · mojado")
		"nucleo":
			_modelo("Funcionales/N39_Generador_energia.fbx", Vector3(1.7, 1.6, 1.7))
			rotulo.text = "Tronchador inactivo" if listo else "Núcleo: mojar"
		_:
			var talador: bool = tipo in ["cortadora", "brazo"]
			var ruta: String = "Enemigos/Talador.fbx" if talador else "Enemigos/Maquina Incendiaria.fbx"
			_modelo(ruta, Vector3(1.8, 1.7, 1.8))
			# Diferencia visual entre máquina caliente, enfriada y desactivada.
			if estado == 0:
				humo = _particulas(Color(0.30, 0.28, 0.24, 0.42), 8, 0.65, 0.14, 1.0)
			elif listo:
				visual.rotation.z = -0.12
			else:
				humo = _particulas(Color(0.68, 0.86, 0.96, 0.40), 6, 0.45, 0.09, 1.0)
			var nombre: String = {"cortadora":"Talador", "incendiaria":"Máquina incendiaria", "brazo":"Módulo de corte", "lanzador":"Módulo incendiario"}.get(tipo, tipo)
			if tipo == "cortadora":
				rotulo.text = "Talador · %d/3 vida" % (3 - estado)
				if aviso:
					anillo_ataque.show()
					rotulo.modulate = Color.ORANGE_RED
					rotulo.text = "¡Sierra! Muévete a un lado"
			else:
				rotulo.text = nombre + (": desactivado" if listo else (": mojar de nuevo" if estado == 1 else ": enfriar con agua"))
				if ataque_fuego and aviso:
					anillo_ataque.show()
					rotulo.modulate = Color.ORANGE_RED
					rotulo.text = "¡Fuego! Esquiva"

func _physics_process(delta: float) -> void:
	if not habilitado or completo() or jugador == null or bool(jugador.get("muerto")) or bool(jugador.get("bloqueado")):
		return
	tiempo += delta
	if tipo == "fuego" or (tipo == "arbol_incendio" and estado == 0):
		if jugador.global_position.distance_to(global_position + Vector3.UP) < 1.6:
			jugador.call("recibir_danio", 1, global_position, "Evita el fuego. Usa Limpieza y riego.")
		return
	if tipo not in ["cortadora", "incendiaria", "brazo", "lanzador"]:
		return
	if estado != 0 and tipo != "cortadora" and not ataque_fuego:
		_animar_maquina(delta, Vector3.ZERO)
		return
	var desplazamiento := Vector3.ZERO
	if (tipo == "cortadora" or ataque_fuego) and not aviso and retroceso <= 0.0:
		var anterior: Vector3 = global_position
		fase_paso += delta
		position = origen + eje_patrulla.normalized() * sin(fase_paso * velocidad_patrulla) * amplitud_patrulla
		desplazamiento = global_position - anterior
	_animar_maquina(delta, desplazamiento)
	if jugador.global_position.distance_to(global_position) > (alcance_sierra if tipo == "cortadora" else (alcance_fuego if ataque_fuego else 8.0)) and not aviso:
		return
	ataque -= delta
	if ataque <= (aviso_sierra if tipo == "cortadora" else aviso_segundos) and not aviso:
		aviso = true
		anillo_ataque.show()
		rotulo.modulate = Color.ORANGE_RED
		rotulo.text = "¡Sierra! Muévete a un lado" if tipo == "cortadora" else ("¡Fuego! Esquiva" if ataque_fuego else "¡Aléjate! Ataque próximo")
		blanco_sierra = jugador.global_position + Vector3.UP * 0.3
		Sonidos.reproducir("aviso_mugrin", -12.0, 0.8)
		if tipo in ["brazo", "lanzador"]:
			var nivel := get_parent().get_parent().get_parent()
			var jefe_visual := nivel.get_node_or_null("07_Juego/CuerpoTronchador")
			if jefe_visual != null and jefe_visual.has_method("anticipar"):
				jefe_visual.call("anticipar")
	if ataque > 0.0:
		return
	retroceso = 0.30
	if tipo == "cortadora":
		_lanzar_sierra()
	elif ataque_fuego:
		_lanzar_fuego()
	elif jugador.global_position.distance_to(global_position + Vector3.UP) < radio_ataque:
		jugador.call("recibir_danio", 1, global_position, "Esquiva la maquinaria.")
	if tipo in ["incendiaria", "lanzador"]:
		if not ataque_fuego:
			aviso_incendio.emit(self)
	else:
		aviso_corte.emit(self)
	aviso = false
	ataque = _intervalo_real()
	anillo_ataque.hide()
	rotulo.modulate = Color(1.0, 0.9, 0.55)
	rotulo.text = "Talador · %d/3 vida" % (3 - estado) if tipo == "cortadora" else "Enfriar máquina"



func _intervalo_real() -> float:
	return intervalo_sierra if tipo == "cortadora" else intervalo_ataque

# Pose inspirada en Mugrin: girar, balanceo de marcha, anticipación y retroceso.
# Solo se anima el pivote visual; la caja física y los objetivos no cambian.
func _animar_maquina(delta: float, desplazamiento: Vector3) -> void:
	var direccion: Vector3 = desplazamiento
	if aviso or retroceso > 0.0:
		direccion = (blanco_sierra if tipo == "cortadora" or ataque_fuego else jugador.global_position) - global_position
	if direccion.length_squared() > 0.000001:
		var local: Vector3 = global_basis.inverse() * direccion
		visual.rotation.y = lerp_angle(visual.rotation.y, atan2(local.x, local.z), minf(delta * 14.0, 1.0))
	var caminando: bool = desplazamiento.length_squared() > 0.000001
	var paso: float = tiempo * 12.0
	var altura: float = absf(sin(paso)) * 0.075 if caminando else 0.012 * (1.0 + sin(tiempo * 4.0))
	var inclinacion: float = sin(paso) * 0.065 if caminando else 0.0
	var cabeceo: float = 0.0
	var escala := Vector3.ONE
	if aviso:
		var duracion: float = aviso_sierra if tipo == "cortadora" else aviso_segundos
		var intensidad: float = clampf(1.0 - ataque / maxf(duracion, 0.01), 0.0, 1.0)
		cabeceo = -0.24 * intensidad
		escala = Vector3.ONE.lerp(Vector3(1.12, 0.84, 1.12), intensidad)
		altura = 0.0
		inclinacion = 0.0
	elif retroceso > 0.0:
		var pulso: float = sin(clampf(retroceso / 0.30, 0.0, 1.0) * PI)
		cabeceo = 0.35 * pulso
		escala = Vector3.ONE.lerp(Vector3(0.94, 1.13, 0.94), pulso)
		altura = 0.10 * pulso
	if impacto > 0.0:
		var golpe: float = sin(clampf(impacto / 0.22, 0.0, 1.0) * PI)
		escala *= Vector3.ONE.lerp(Vector3(1.13, 0.87, 1.13), golpe)
		inclinacion += 0.12 * golpe
	var mezcla: float = minf(delta * 18.0, 1.0)
	visual.position.y = lerpf(visual.position.y, altura, mezcla)
	visual.rotation.x = lerpf(visual.rotation.x, cabeceo, mezcla)
	visual.rotation.z = lerpf(visual.rotation.z, inclinacion, mezcla)
	visual.scale = visual.scale.lerp(escala, mezcla)
	retroceso = maxf(0.0, retroceso - delta)
	impacto = maxf(0.0, impacto - delta)

func _lanzar_sierra() -> void:
	var cuerpo := forma.get_parent() as CollisionObject3D
	if cuerpo == null:
		return
	var desde: Vector3 = global_position + Vector3.UP * 0.85
	var sierra := SIERRA.new()
	get_tree().current_scene.add_child(sierra)
	sierra.configurar(desde, blanco_sierra, cuerpo.get_rid())
	Sonidos.reproducir("disparo", -9.0, 0.7)


# Como los Mugrines: pierde la colisión, cae, se encoge y desaparece.
# Conservamos el nodo lógico para los objetivos y checkpoints.
func _destruir_talador() -> void:
	forma.set_deferred("disabled", true)
	anillo_ataque.hide()
	rotulo.hide()
	if humo != null:
		humo.emitting = false
	var chispas := _particulas(Color(1.0, 0.56, 0.15, 0.9), 14, 2.0, 0.12, 0.5)
	chispas.one_shot = true
	chispas.emitting = true
	Sonidos.reproducir("mugrin_desarmado", -8.0)
	destruccion = create_tween().set_parallel(true)
	destruccion.tween_property(visual, "rotation:z", 0.85, 0.38)
	destruccion.tween_property(visual, "scale", Vector3.ONE * 0.01, 0.45)
	destruccion.chain().tween_callback(hide)

func _lanzar_fuego() -> void:
	var cuerpo := forma.get_parent() as CollisionObject3D
	if cuerpo == null:
		return
	var desde := global_position + Vector3.UP * (0.9 * escala_modelo)
	# Apuntar al lugar marcado durante el aviso, no perseguir al jugador.
	var consulta := PhysicsRayQueryParameters3D.create(blanco_sierra + Vector3.UP * 3.0, blanco_sierra - Vector3.UP * 5.0, 1 << 19)
	var suelo := get_world_3d().direct_space_state.intersect_ray(consulta)
	var destino: Vector3 = suelo.get("position", blanco_sierra - Vector3.UP * 0.6)
	var fuego := FUEGO.new()
	get_tree().current_scene.add_child(fuego)
	fuego.configurar(desde, destino, cuerpo.get_rid(), _notificar_fuego_en_suelo)

func _notificar_fuego_en_suelo(punto: Vector3) -> void:
	if is_inside_tree():
		fuego_en_suelo.emit(self, punto)
