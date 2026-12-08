@tool
extends Node3D
## El pivote jugable nunca se modifica; solo se ajusta la malla importada.
@export var tamano_objetivo: Vector3 = Vector3.ONE
@export var centrar_vertical: bool = false
@export var ajuste_exacto: bool = false

func _ready() -> void:
	var pivote: Node3D = get_node_or_null("Ajuste") as Node3D
	if pivote != null:
		ajustar(pivote, tamano_objetivo, centrar_vertical, ajuste_exacto)

## Caja de todas las mallas en coordenadas locales de la raíz.
static func limites(raiz: Node3D) -> AABB:
	var cajas: Array[AABB] = []
	_recorrer(raiz, Transform3D.IDENTITY, cajas)
	if cajas.is_empty():
		return AABB()
	var total: AABB = cajas[0]
	for caja in cajas:
		total = total.merge(caja)
	return total

static func _recorrer(nodo: Node3D, tr: Transform3D, cajas: Array[AABB]) -> void:
	if nodo is MeshInstance3D:
		var malla: MeshInstance3D = nodo as MeshInstance3D
		if malla.mesh != null:
			var caja: AABB=malla.get_aabb()
			if malla.mesh is ArrayMesh and (malla.mesh as ArrayMesh).custom_aabb!=AABB():caja=(malla.mesh as ArrayMesh).custom_aabb
			cajas.append(tr * caja)
	for hijo in nodo.get_children():
		if hijo is Node3D:
			var n: Node3D = hijo as Node3D
			_recorrer(n, tr * n.transform, cajas)

static func ajustar(pivote: Node3D, objetivo: Vector3, centrado: bool = false, exacto: bool = false) -> void:
	var caja: AABB = limites(pivote)
	if caja.size.length_squared() < 0.000001:
		return
	var factor: Vector3 = objetivo / Vector3(maxf(caja.size.x, 0.001), maxf(caja.size.y, 0.001), maxf(caja.size.z, 0.001))
	if not exacto:
		factor = Vector3.ONE * minf(factor.x, minf(factor.y, factor.z))
	var centro: Vector3 = caja.get_center()
	if not centrado:
		centro.y = caja.position.y
	pivote.scale = factor
	pivote.position = -centro * factor

static func instalar(padre: Node3D, escena: PackedScene, objetivo: Vector3, centrado: bool = false) -> Node3D:
	var pivote: Node3D = Node3D.new()
	pivote.name = "ModeloAsset"
	padre.add_child(pivote)
	pivote.add_child(escena.instantiate())
	ajustar(pivote, objetivo, centrado)
	if not Engine.is_editor_hint():
		# Modelos revisados sin animación de hojas: sólo fusionar hermanas,
		# conservando pivotes, límites e interacción del contenedor jugable.
		var ruta: String=escena.resource_path
		if preload("res://Scripts/Sistemas/Render/hojas_estaticas.gd").modelo_revisado(ruta):preload("res://Scripts/Sistemas/Render/hojas_estaticas.gd").aplicar(pivote)
		preload("res://Scripts/Sistemas/Render/superficies_cubicas.gd").aplicar(pivote)
	return pivote
