class_name UtilM3
extends RefCounted
## Funciones de apoyo de los objetos del Mundo 3 (modelos FBX, letreros,
## partículas y avisos de herramienta incorrecta).

const VISUAL = preload("res://Scripts/Sistemas/visual_ajustable.gd")
const D = preload("res://Scripts/Mundo3/datos_mundo3.gd")
const CARPETA: String = "res://Assets/Mundo 3/"

static var _ultimo_aviso: Dictionary = {}


## Igual que modelo(), pero si la escena ya trae el nodo (vista previa en el
## editor) lo reutiliza en lugar de crear otro.
static func modelo_o_existente(padre: Node3D, ruta_relativa: String, tamano: float, nombre: String = "Modelo", centrado: bool = false) -> Node3D:
	var existente: Node3D = padre.get_node_or_null(nombre) as Node3D
	if existente != null:
		fusionar(existente)
		return existente
	return modelo(padre, ruta_relativa, tamano, nombre, centrado)


## Instala un FBX del Mundo 3 ajustado a "tamano" (lado mayor) y apoyado en el suelo.
static func modelo(padre: Node3D, ruta_relativa: String, tamano: float, nombre: String = "Modelo", centrado: bool = false) -> Node3D:
	var escena: PackedScene = load(CARPETA + ruta_relativa) as PackedScene
	var pivote: Node3D = Node3D.new()
	pivote.name = nombre
	padre.add_child(pivote)
	if escena == null:
		push_warning("Falta el modelo " + ruta_relativa)
		return pivote
	pivote.add_child(escena.instantiate())
	var caja: AABB = VISUAL.limites(pivote)
	var lado: float = maxf(caja.size.x, maxf(caja.size.y, caja.size.z))
	if lado > 0.001:
		VISUAL.ajustar(pivote, caja.size * (tamano / lado), centrado, true)
	fusionar(pivote)
	return pivote


static func letrero(padre: Node3D, texto: String, altura: float, color: Color = Color.WHITE, tam: int = 44) -> Label3D:
	var l: Label3D = Label3D.new()
	l.font = preload("res://Assets/Fonts/Fredoka/Fredoka-Medium.ttf")
	l.name = "Letrero"
	l.text = texto
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.font_size = tam
	l.outline_size = 10
	l.pixel_size = 0.008
	l.modulate = color
	l.position = Vector3(0, altura, 0)
	padre.add_child(l)
	return l


## Humo que sale de una chimenea o de un robot.
static func humo(padre: Node3D, posicion: Vector3, escala: float = 1.0) -> CPUParticles3D:
	var p: CPUParticles3D = CPUParticles3D.new()
	p.name = "Humo"
	p.position = posicion
	p.amount = 14
	p.lifetime = 2.4
	p.direction = Vector3.UP
	p.spread = 18.0
	p.gravity = Vector3(0.4, 0.6, 0)
	p.initial_velocity_min = 1.2 * escala
	p.initial_velocity_max = 2.0 * escala
	p.scale_amount_min = 0.5 * escala
	p.scale_amount_max = 1.1 * escala
	var curva: Curve = Curve.new()
	curva.add_point(Vector2(0, 0.4))
	curva.add_point(Vector2(0.5, 1.0))
	curva.add_point(Vector2(1, 0.2))
	p.scale_amount_curve = curva
	var malla: BoxMesh = BoxMesh.new()
	malla.size = Vector3.ONE * 0.45
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = Color(0.45, 0.4, 0.52)
	m.roughness = 1.0
	malla.material = m
	p.mesh = malla
	padre.add_child(p)
	return p


## Partículas que van hacia el centro: el purificador absorbe el humo.
static func absorcion(escena: Node, punto: Vector3, color: Color = Color(0.8, 0.9, 1.0)) -> void:
	var p: CPUParticles3D = CPUParticles3D.new()
	p.one_shot = true
	p.emitting = false
	p.local_coords = false
	p.amount = 16
	p.lifetime = 0.5
	p.explosiveness = 0.9
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 1.2
	p.radial_accel_min = -14.0
	p.radial_accel_max = -10.0
	p.gravity = Vector3.ZERO
	p.scale_amount_min = 0.6
	p.scale_amount_max = 1.0
	var malla: BoxMesh = BoxMesh.new()
	malla.size = Vector3.ONE * 0.14
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = color
	malla.material = m
	p.mesh = malla
	escena.add_child(p)
	p.global_position = punto
	p.restart()
	p.finished.connect(p.queue_free)


## Mensaje cuando el jugador usa la herramienta equivocada (máximo uno cada 3 s).
static func aviso_herramienta(objeto: Node, texto: String) -> void:
	var ahora: int = Time.get_ticks_msec()
	var clave: String = texto
	if ahora - int(_ultimo_aviso.get(clave, -10000)) < 3000:
		return
	_ultimo_aviso[clave] = ahora
	var j: Node = objeto.get_tree().get_first_node_in_group("jugador")
	if j != null:
		j.emit_signal("mensaje", texto)
	Sonidos.reproducir("clasificar_neutral", -6.0)


static func es_purificador() -> bool:
	return HerramientasM3.modo == D.PURIFICADOR


static func es_limpieza() -> bool:
	return HerramientasM3.modo == D.LIMPIEZA


## Indicadores de golpes restantes (cubitos sobre el objeto).
static func crear_pips(padre: Node3D, cantidad: int, altura: float, color: Color) -> Node3D:
	var pips: Node3D = Node3D.new()
	pips.name = "Pips"
	pips.position = Vector3(0, altura, 0)
	padre.add_child(pips)
	for i in range(cantidad):
		var c: MeshInstance3D = MeshInstance3D.new()
		var b: BoxMesh = BoxMesh.new()
		b.size = Vector3.ONE * 0.22
		var m: StandardMaterial3D = StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color = color
		b.material = m
		c.mesh = b
		c.position.x = (i - (cantidad - 1) * 0.5) * 0.34
		c.add_to_group("sin_contorno")
		pips.add_child(c)
	return pips


static func actualizar_pips(pips: Node3D, restantes: int) -> void:
	if pips == null:
		return
	var i: int = 0
	for c in pips.get_children():
		(c as Node3D).visible = i < restantes
		i += 1
	if pips.get_child_count() > 0:
		pips.visible = restantes > 0


## Caja de colisión estática a partir de los límites visuales de un modelo.
static func colision_de(modelo_raiz: Node3D, cuerpo: StaticBody3D, escala_xz: float = 0.9) -> void:
	var caja: AABB = VISUAL.limites(modelo_raiz)
	if caja.size.length_squared() < 0.0001:
		return
	var forma: BoxShape3D = BoxShape3D.new()
	forma.size = Vector3(caja.size.x * modelo_raiz.scale.x * escala_xz, caja.size.y * modelo_raiz.scale.y, caja.size.z * modelo_raiz.scale.z * escala_xz)
	var c: CollisionShape3D = CollisionShape3D.new()
	c.shape = forma
	c.position = modelo_raiz.position + caja.get_center() * modelo_raiz.scale
	cuerpo.add_child(c)


## Une todas las mallas estáticas de "raiz" en una sola MeshInstance3D con
## una superficie por material. Los FBX del Mundo 3 traen decenas de piezas
## por modelo; unirlas al cargar reduce mucho las llamadas de dibujo sin
## modificar los archivos de arte. Devuelve la nueva malla (o null).
static func fusionar(raiz: Node3D, nombre: String = "MallaFusionada") -> MeshInstance3D:
	var piezas: Array = []
	_juntar_mallas(raiz, Transform3D.IDENTITY, piezas, true)
	if piezas.size() < 2:
		return null
	var grupos: Dictionary = {}   # clave -> [material, SurfaceTool]
	for par in piezas:
		var mi: MeshInstance3D = par[0]
		var tr: Transform3D = par[1]
		for s in range(mi.mesh.get_surface_count()):
			if mi.mesh.surface_get_primitive_type(s) != Mesh.PRIMITIVE_TRIANGLES:
				continue
			var mat: Material = mi.get_active_material(s)
			var formato: int = mi.mesh.surface_get_format(s) & (Mesh.ARRAY_FORMAT_NORMAL | Mesh.ARRAY_FORMAT_TEX_UV | Mesh.ARRAY_FORMAT_COLOR | Mesh.ARRAY_FORMAT_TANGENT | Mesh.ARRAY_FORMAT_TEX_UV2)
			var clave: String = "%d_%d" % [mat.get_instance_id() if mat != null else 0, formato]
			if not grupos.has(clave):
				var st: SurfaceTool = SurfaceTool.new()
				st.begin(Mesh.PRIMITIVE_TRIANGLES)
				grupos[clave] = [mat, st]
			(grupos[clave][1] as SurfaceTool).append_from(mi.mesh, s, tr)
	if grupos.is_empty():
		return null
	var malla: ArrayMesh = ArrayMesh.new()
	for clave in grupos:
		var st2: SurfaceTool = grupos[clave][1]
		st2.commit(malla)
		malla.surface_set_material(malla.get_surface_count() - 1, grupos[clave][0])
	for par in piezas:
		var mi2: MeshInstance3D = par[0]
		mi2.mesh = null
		if mi2.get_child_count() == 0:
			mi2.queue_free()
	var nueva: MeshInstance3D = MeshInstance3D.new()
	nueva.name = nombre
	nueva.mesh = malla
	raiz.add_child(nueva)
	return nueva


static func _juntar_mallas(nodo: Node, tr: Transform3D, salida: Array, es_raiz: bool) -> void:
	var t: Transform3D = tr
	if not es_raiz and nodo is Node3D:
		t = tr * (nodo as Node3D).transform
		if not (nodo as Node3D).visible:
			return
	if nodo is MeshInstance3D and not es_raiz:
		var mi: MeshInstance3D = nodo as MeshInstance3D
		if mi.mesh is ArrayMesh and mi.skin == null and not mi.is_in_group("sin_contorno") and not mi.is_in_group("no_fusionar"):
			salida.append([mi, t])
	for h in nodo.get_children():
		if h is Label3D or h is CPUParticles3D or h is GPUParticles3D:
			continue
		if h.is_in_group("no_fusionar"):
			continue
		_juntar_mallas(h, t, salida, false)
