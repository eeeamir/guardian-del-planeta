class_name Resaltado
extends RefCounted
## Contorno discreto para objetos interactivos (GDD 3.1.6 y 8.2).
## Usa material_overlay con caras invertidas y crecimiento: funciona en Compatibility.

static var _material: StandardMaterial3D


static func material_contorno() -> StandardMaterial3D:
	if _material == null:
		_material = StandardMaterial3D.new()
		_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_material.cull_mode = BaseMaterial3D.CULL_FRONT
		_material.grow = true
		_material.grow_amount = 0.045
		_material.albedo_color = Color(1.0, 0.95, 0.35)
	return _material


static func aplicar(raiz: Node, activo: bool) -> void:
	if raiz == null:
		return
	var pila: Array[Node] = [raiz]
	while not pila.is_empty():
		var n: Node = pila.pop_back()
		if n is MeshInstance3D and not n.is_in_group("sin_contorno"):
			(n as MeshInstance3D).material_overlay = material_contorno() if activo else null
		for h in n.get_children():
			pila.append(h)


## Material plano y propio, como pide el estilo cúbico del GDD (9.6).
static func material_plano(color: Color, emision: float = 0.0) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.85
	if color.a < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if emision > 0.0:
		m.emission_enabled = true
		m.emission = color
		m.emission_energy_multiplier = emision
	return m


static func caja(tamano: Vector3, color: Color, posicion: Vector3 = Vector3.ZERO, nombre: String = "Cubo") -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = nombre
	var malla: BoxMesh = BoxMesh.new()
	malla.size = tamano
	malla.material = material_plano(color)
	mi.mesh = malla
	mi.position = posicion
	return mi
