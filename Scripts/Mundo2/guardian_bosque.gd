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
	# Ayuda en pantalla, con alcance y línea de visión; nunca dispara a través de obstáculos.
	var elegido: Vector3 = punto
	var mejor: float = 44.0 * get_viewport().get_visible_rect().size.y / 900.0
	var origen: Vector3 = global_position + Vector3.UP * 0.6
	var candidatos: Array[Node] = get_tree().get_nodes_in_group("m2_objetivo")
	if modo_forestal == 0:
		candidatos.append_array(get_tree().get_nodes_in_group("bicho_nucleo"))
		candidatos.append_array(get_tree().get_nodes_in_group("m2_punto_debil"))
	for candidato in candidatos:
		var n := candidato as Node3D
		if n == null or not n.is_visible_in_tree():
			continue
		if n.is_in_group("m2_punto_debil"):
			if bool(n.call("esta_limpio")):
				continue
		elif n.is_in_group("bicho_nucleo"):
			if bool(n.call("esta_limpio")):
				continue
		elif String(n.get("codigo")) == "TRONCHADOR":
			# El centro de la armadura no es un objetivo de autoapuntado.
			continue
		elif not bool(n.get("habilitado")) or bool(n.call("completo")):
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

# El EcoBláster usa el mismo disparo para agua y semillas; solo cambia la munición.
signal semillas_cambiadas(valor: int, maxima: int)
@export var semillas_maximas: int = 4
var semillas: int = 4

func _ready() -> void:
	semillas = semillas_maximas
	var colision := $ColisionJugador as CollisionShape3D
	var capsula := colision.shape.duplicate() as CapsuleShape3D
	capsula.height = 1.7072265
	colision.shape = capsula
	colision.position.y = -0.001464963
	# Misma relación entre el modelo y la cápsula que en Mundo 1/Nivel 1.
	modelo_guardian.position.y = -0.729907
	floor_snap_length = 0.3
	super._ready()

func emitir_estado_completo() -> void:
	super.emitir_estado_completo()
	semillas_cambiadas.emit(semillas, semillas_maximas)

func tipo_municion() -> String:
	return "semillas" if modo_forestal == 1 else "limpiador"

func tiene_municion() -> bool:
	return semillas > 0 if modo_forestal == 1 else super.tiene_municion()

func consumir_municion() -> bool:
	if modo_forestal == 0:
		return super.consumir_municion()
	if semillas <= 0:
		return false
	semillas -= 1
	semillas_cambiadas.emit(semillas, semillas_maximas)
	return true

func recargar_semillas(cantidad: int) -> void:
	semillas = mini(semillas_maximas, semillas + cantidad)
	semillas_cambiadas.emit(semillas, semillas_maximas)

func mensaje_sin_municion() -> String:
	return "Sin semillas. Busca el semillero." if modo_forestal == 1 else "Sin limpiador. Busca el dispensador."
