@tool
extends "res://Scripts/Sistemas/decoracion_editable.gd"
## Variante ambiental local autorizada: no cambia el FBX ni sus materiales fuente.
@export var proyecta_sombra: bool = true
@export var dimensiones_colision: Vector3 = Vector3.ZERO
@export var tinte: Color = Color(0, 0, 0, 0)
func _ready() -> void:
	super._ready()
	var col := get_node_or_null("Colision") as CollisionShape3D
	if col != null and col.shape is BoxShape3D:
		var limites: AABB = VISUAL.limites($ModeloAsset)
		limites = $ModeloAsset.transform * limites
		var caja := BoxShape3D.new()
		caja.size = dimensiones_colision if dimensiones_colision != Vector3.ZERO else limites.size
		col.shape = caja
		col.position = Vector3(0,dimensiones_colision.y*0.5,0) if dimensiones_colision != Vector3.ZERO else limites.get_center()
	if not proyecta_sombra:
		for nodo in find_children("*", "MeshInstance3D", true, false):
			(nodo as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if tinte.a <= 0.0:
		return
	var material := StandardMaterial3D.new()
	material.albedo_color = tinte
	material.roughness = 0.85
	for nodo in find_children("*", "MeshInstance3D", true, false):
		(nodo as MeshInstance3D).material_override = material
