extends Node
## GDD 3.1.4, 5.3 y 5.4: las botas crean apoyo temporal sobre el agua.
## Complementan las placas renovables de los cruces; permiten usar la Red al caminar.
const VISUAL = preload("res://Scripts/Sistemas/visual_ajustable.gd")
const HIELO = preload("res://Assets/Mundo 4/Pisos modulares/N16_Hielo_temporal.fbx")
const PASO: float = 1.6
const COSTO: float = 3.0
const DURACION: float = 24.0
var actor: CharacterBody3D
var placas: Dictionary = {}
var ultimo_aviso: float = 0.0

func actualizar(delta: float) -> void:
	if actor == null or bool(actor.get("muerto")) or bool(actor.get("bloqueado")):
		return
	ultimo_aviso = maxf(0.0, ultimo_aviso - delta)
	for celda in placas.keys():
		var registro: Dictionary = placas[celda]
		registro["tiempo"] = maxf(0.0, float(registro["tiempo"]) - delta)
		var rotulo: Label3D = registro["rotulo"]
		rotulo.visible = float(registro["tiempo"]) <= 5.0 and actor.global_position.distance_to(registro["cuerpo"].global_position) < 4.0
		rotulo.text = "¡Hielo! %d s" % ceili(float(registro["tiempo"]))
		if float(registro["tiempo"]) <= 0.0:
			(registro["cuerpo"] as Node).queue_free()
			placas.erase(celda)
	var nivel: Node = actor.get_parent()
	if not nivel.has_method("puede_congelar_agua") or actor.global_position.y > 2.0 or actor.global_position.y < 0.25:
		return
	var rumbo := Vector3(actor.velocity.x, 0, actor.velocity.z)
	var puntos: Array[Vector3] = [actor.global_position]
	if rumbo.length_squared() > 0.01:
		puntos.append(actor.global_position + rumbo.normalized() * 1.05)
	for punto in puntos:
		if not bool(nivel.call("puede_congelar_agua", punto)) or not _agua_bajo(punto):
			continue
		var celda := Vector2i(roundi(punto.x / PASO), roundi(punto.z / PASO))
		if placas.has(celda):
			# Renovar solo al agotarse el apoyo, con el mismo coste; no gasta cada frame.
			if float(placas[celda]["tiempo"]) <= 3.0 and float(actor.get("criogenia")) >= COSTO:
				actor.set("criogenia", float(actor.get("criogenia")) - COSTO)
				placas[celda]["tiempo"] = DURACION
			continue
		if float(actor.get("criogenia")) < COSTO:
			if ultimo_aviso <= 0.0:
				actor.emit_signal("mensaje", "Botas sin criogenia. Regresa al muelle o busca suministros.")
				ultimo_aviso = 4.0
			continue
		_crear(celda)
		actor.set("criogenia", float(actor.get("criogenia")) - COSTO)

func _agua_bajo(punto: Vector3) -> bool:
	var consulta := PhysicsRayQueryParameters3D.create(Vector3(punto.x, 1.8, punto.z), Vector3(punto.x, -0.8, punto.z), 1)
	consulta.exclude = [actor.get_rid()]
	var hit := actor.get_world_3d().direct_space_state.intersect_ray(consulta)
	return hit.is_empty() or (hit.get("collider") as Node).is_in_group("hielo_botas")

func _crear(celda: Vector2i) -> void:
	var cuerpo := StaticBody3D.new()
	cuerpo.name = "PlacaBotas_%d_%d" % [celda.x, celda.y]
	actor.get_parent().add_child(cuerpo)
	cuerpo.position = Vector3(celda.x * PASO, 0, celda.y * PASO)
	cuerpo.add_to_group("hielo_botas")
	cuerpo.add_to_group("no_transparentar")
	var colision := CollisionShape3D.new()
	var caja := BoxShape3D.new()
	caja.size = Vector3(2.0, 0.24, 2.0)
	colision.shape = caja
	colision.position.y = -0.12
	cuerpo.add_child(colision)
	var visual := Node3D.new()
	cuerpo.add_child(visual)
	visual.position.y = -0.22
	var pivote: Node3D = VISUAL.instalar(visual, HIELO, Vector3(2.0, 0.24, 2.0))
	VISUAL.ajustar(pivote, Vector3(2.0, 0.24, 2.0), false, true)
	var rotulo := Label3D.new()
	rotulo.font = preload("res://Assets/Fonts/Fredoka/Fredoka-Medium.ttf")
	rotulo.font_size = 28
	rotulo.pixel_size = 0.004
	rotulo.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	rotulo.modulate = Color(1.0, 0.75, 0.25)
	rotulo.position.y = 0.5
	rotulo.hide()
	cuerpo.add_child(rotulo)
	placas[celda] = {"cuerpo": cuerpo, "tiempo": DURACION, "rotulo": rotulo}
