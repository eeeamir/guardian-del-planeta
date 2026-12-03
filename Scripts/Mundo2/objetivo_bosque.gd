extends Node3D
const REGLAS = preload("res://Scripts/Mundo2/reglas_bosque.gd")
const VISUAL = preload("res://Scripts/Sistemas/visual_ajustable.gd")
signal cambiado(objetivo: Node3D, completado: bool)
signal aviso_incendio(objetivo: Node3D)
signal aviso_corte(objetivo: Node3D)
@export var codigo: String = ""
@export_enum("plantar", "joven", "fuego", "cortadora", "incendiaria", "brazo", "lanzador", "nucleo") var tipo: String = "plantar"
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
var aviso: bool = false
var arbol_danado: bool = false
var intentos: int = 0
var forma: CollisionShape3D
var visual: Node3D
var rotulo: Label3D
var piezas: Array[Node3D] = []

func _ready() -> void:
	# La vista de editor permite ubicar cada prefab sin ejecutar el juego.
	var editor_vista := get_node_or_null("EditorVista")
	if editor_vista != null:
		remove_child(editor_vista)
		editor_vista.queue_free()
	origen = position
	ataque = intervalo_ataque
	var cuerpo := AnimatableBody3D.new()
	cuerpo.sync_to_physics = false
	add_child(cuerpo)
	forma = CollisionShape3D.new()
	var caja := BoxShape3D.new()
	caja.size = Vector3(1.8, 1.7, 1.8)
	forma.position.y = caja.size.y * 0.5
	forma.shape = caja
	cuerpo.add_child(forma)
	visual = Node3D.new()
	add_child(visual)
	rotulo = Label3D.new()
	rotulo.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	rotulo.position.y = 2.7
	rotulo.font_size = 42
	rotulo.outline_size = 9
	rotulo.pixel_size = 0.006
	add_child(rotulo)
	add_to_group("m2_objetivo")
	_crear_aviso()
	refrescar()

func punto_de_mira() -> Vector3:
	return global_position + Vector3.UP * (forma.position.y if forma != null else 0.85)

func _crear_aviso() -> void:
	anillo_ataque = MeshInstance3D.new()
	var disco := CylinderMesh.new()
	disco.top_radius = radio_ataque
	disco.bottom_radius = radio_ataque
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
	p.position.y = altura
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
		var efecto: String = "foco_limpio" if tipo == "fuego" else ("mugrin_desarmado" if tipo in ["cortadora", "incendiaria", "brazo", "lanzador", "nucleo"] else "reparacion")
		Sonidos.reproducir(efecto, -6.0)
	arbol_danado = false
	aviso = false
	ataque = intervalo_ataque
	refrescar()
	cambiado.emit(self, completo())
	return r

func establecer_fase(activo: bool) -> void:
	habilitado = activo
	refrescar()

func restaurar(valor: int, danado: bool = false) -> void:
	estado = clampi(valor, 0, 2)
	arbol_danado = danado
	aviso = false
	ataque = intervalo_ataque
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
		VISUAL.instalar(visual, escena, dimensiones)

func _caja(tamano: Vector3, color: Color, pos: Vector3) -> Node3D:
	var mi := MeshInstance3D.new()
	var m := BoxMesh.new()
	m.size = tamano
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	m.material = mat
	mi.mesh = m
	mi.position = pos
	visual.add_child(mi)
	return mi

func refrescar() -> void:
	if visual == null:
		return
	for hijo in visual.get_children():
		visual.remove_child(hijo)
		hijo.queue_free()
	piezas.clear()
	humo = null
	llama = null
	if anillo_ataque != null:
		anillo_ataque.hide()
	var listo: bool = completo()
	# Retirar brazos y lanzadores de fases superadas, sin volver a generar materiales.
	visible = habilitado or (listo and tipo not in ["brazo", "lanzador"])
	forma.set_deferred("disabled", not visible or (listo and tipo not in ["plantar", "joven"]))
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
		"joven":
			var arbol: String = "Vegetacion/N07_Arbol_crecimiento_etapa2.fbx" if listo else "Vegetacion/N06_Arbol_joven_etapa1.fbx"
			if arbol_danado and not listo:
				arbol = "Decoracion/O05_Tocon_arbol.fbx"
			_modelo(arbol, Vector3(1.8, 2.4, 1.8))
			rotulo.text = "Árbol protegido" if listo else ("Recuperar árbol: riego" if arbol_danado else "Proteger: riego")
		"fuego":
			_modelo("Terreno/O01_Suelo_cesped.fbx" if listo else "Terreno/O03_Suelo_quemado.fbx", Vector3(2.5, 0.35, 2.5))
			if not listo:
				_modelo("Contaminacion/O09_Foco_incendio.fbx", Vector3(2.0, 1.7, 2.0))
				if habilitado:
					llama = _particulas(Color(1, 0.43, 0.06, 0.85), 18, 1.5, 0.14, 0.3)
					humo = _particulas(Color(0.34, 0.31, 0.29, 0.42), 10, 1.0, 0.22, 1.0)
			rotulo.text = "Fuego apagado" if listo else "Apagar: riego"
		"nucleo":
			_caja(Vector3(1.6, 1.5, 1.6), Color.DARK_SLATE_GRAY, Vector3(0, 0.75, 0))
			_caja(Vector3(0.8, 0.8, 0.8), Color.SEA_GREEN if listo else Color.GOLD, Vector3(0, 1.1, 0.85))
			rotulo.text = "Tronchador inactivo" if listo else "Núcleo: desarmar"
		_:
			# O13/O14/O15 pendientes: piezas provisionales.
			var color := Color.DIM_GRAY if listo else (Color.STEEL_BLUE if estado == 1 else Color.DARK_ORANGE)
			_caja(Vector3(1.6, 0.55, 1.6), Color.DARK_SLATE_GRAY, Vector3(0, 0.28, 0))
			_caja(Vector3(1.25, 0.85, 1.15), color, Vector3(0, 0.95, 0))
			for lado in [-1.0, 1.0]:
				piezas.append(_caja(Vector3(0.45, 0.45, 1.2), color, Vector3(lado * 0.9, 0.85, 0.25)))
			if tipo in ["cortadora", "brazo"]:
				for lado in [-1.0, 1.0]:
					var sierra := MeshInstance3D.new()
					var rueda := CylinderMesh.new()
					rueda.top_radius = 0.44
					rueda.bottom_radius = 0.44
					rueda.height = 0.09
					rueda.radial_segments = 12
					var metal := StandardMaterial3D.new()
					metal.albedo_color = Color(0.58, 0.65, 0.68)
					rueda.material = metal
					sierra.mesh = rueda
					sierra.rotation.z = PI * 0.5
					sierra.position = Vector3(lado * 1.05, 0.78, 0.82)
					visual.add_child(sierra)
					piezas.append(sierra)
			elif tipo in ["incendiaria", "lanzador"]:
				_caja(Vector3(0.48, 0.48, 1.2), color, Vector3(0, 1.4, 0.6))
			_caja(Vector3(0.65, 0.22, 0.08), Color.GREEN if listo else Color.RED, Vector3(0, 1.2, 0.6))
			var nombre: String = {"cortadora":"Cortadora", "incendiaria":"Incendiaria", "brazo":"Brazo cortador", "lanzador":"Lanzador"}.get(tipo, tipo)
			rotulo.text = nombre + (": inactiva" if listo else (": desarmar" if estado == 1 else ": enfriar")) + "\n[Provisional]"

func _physics_process(delta: float) -> void:
	if not habilitado or completo() or jugador == null or bool(jugador.get("muerto")) or bool(jugador.get("bloqueado")):
		return
	tiempo += delta
	if tipo == "fuego":
		if jugador.global_position.distance_to(global_position + Vector3.UP) < 1.6:
			jugador.call("recibir_danio", 1, global_position, "Evita el fuego. Usa riego.")
		return
	if tipo not in ["cortadora", "incendiaria", "brazo", "lanzador"] or estado != 0:
		return
	if tipo == "cortadora" and not aviso:
		position = origen + eje_patrulla.normalized() * sin(tiempo * 0.65) * amplitud_patrulla
	for p in piezas:
		p.rotation.x = sin(tiempo * 5.0) * 0.25
	if jugador.global_position.distance_to(global_position) > 8.0 and not aviso:
		return
	ataque -= delta
	if ataque <= aviso_segundos and not aviso:
		aviso = true
		anillo_ataque.show()
		rotulo.modulate = Color.ORANGE_RED
		rotulo.text = "¡Aléjate! Ataque próximo"
		Sonidos.reproducir("aviso_mugrin", -12.0, 0.8)
	if ataque > 0.0:
		return
	if jugador.global_position.distance_to(global_position + Vector3.UP) < radio_ataque:
		jugador.call("recibir_danio", 1, global_position, "Esquiva la maquinaria.")
	if tipo in ["incendiaria", "lanzador"]:
		aviso_incendio.emit(self)
	else:
		aviso_corte.emit(self)
	aviso = false
	ataque = intervalo_ataque
	anillo_ataque.hide()
	rotulo.modulate = Color(1.0, 0.9, 0.55)
	rotulo.text = "Enfriar máquina [Provisional]"


