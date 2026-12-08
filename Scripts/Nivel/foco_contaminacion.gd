extends Node3D
## Foco de contaminación (montón de basura) que se limpia con el EcoBláster.
## Al limpiarse se desarma en residuos reciclables y el suelo se recupera
## (GDD 3.1.2, 5.1 y 9.2). Si "bloquea_paso" está activo, su cuerpo cierra
## el acceso hasta que se limpie (sector B del nivel 1).

signal limpiado(foco: Node3D)
signal impacto(foco: Node3D)

@export var id_foco: String = "foco"
@export var nombre_visible: String = "Foco de basura"
@export var suciedad_maxima: float = 5.0
@export var residuos: Array[String] = ["botella_plastico", "caja_carton", "lata"]
@export var bloquea_paso: bool = false
@export var es_opcional: bool = false
@export var radio_residuos: float = 1.8

const ESCENA_RESIDUO: PackedScene = preload("res://Scenes/Objetos/residuo.tscn")

var suciedad: float = 5.0
var limpio: bool = false
var _tween_pila: Tween

@onready var pila: Node3D = get_node_or_null("Pila")
@onready var escala_pila: Vector3 = pila.scale if pila != null else Vector3.ONE
@onready var cuerpo: StaticBody3D = get_node_or_null("Cuerpo")
@onready var suelo_sucio: Node3D = get_node_or_null("SueloSucio")
@onready var suelo_restaurado: Node3D = get_node_or_null("SueloRestaurado")
@onready var senal: Node3D = get_node_or_null("Senal")
@onready var barra: Node3D = get_node_or_null("Senal/Barra")
@onready var contenedor_volcado: Node3D = get_node_or_null("ContenedorVolcado")


func _ready() -> void:
	add_to_group("limpiable")
	add_to_group("foco")
	suciedad = suciedad_maxima
	if suelo_restaurado != null:
		suelo_restaurado.visible = false
		suelo_restaurado.scale = Vector3(0.01, 1.0, 0.01)
	_actualizar_barra()
	if cuerpo != null and contenedor_volcado != null:
		for nodo in contenedor_volcado.find_children("*", "MeshInstance3D", true, false):
			var malla := nodo as MeshInstance3D
			if malla.mesh is BoxMesh:
				var forma := ConvexPolygonShape3D.new()
				var mitad: Vector3 = (malla.mesh as BoxMesh).size * 0.5
				var relativa: Transform3D = cuerpo.global_transform.affine_inverse() * malla.global_transform
				var puntos := PackedVector3Array()
				for x in [-1.0,1.0]:
					for y in [-1.0,1.0]:
						for z in [-1.0,1.0]: puntos.append(relativa * (mitad * Vector3(x,y,z)))
				forma.points = puntos
				var colision := CollisionShape3D.new()
				colision.shape = forma
				cuerpo.add_child(colision)


func esta_limpio() -> bool:
	return limpio


func punto_de_mira() -> Vector3:
	return global_position + Vector3.UP * 0.8


func recibir_limpieza(potencia: float, _punto: Vector3) -> void:
	if limpio:
		return
	suciedad = maxf(0.0, suciedad - potencia)
	impacto.emit(self)
	_actualizar_barra()
	if pila != null and suciedad > 0.0:
		if _tween_pila != null and _tween_pila.is_valid():
			_tween_pila.kill()
		var proporcion: float = 0.4 + 0.6 * (suciedad / suciedad_maxima)
		_tween_pila = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		_tween_pila.tween_property(pila, "scale", escala_pila * (proporcion * 1.12), 0.06)
		_tween_pila.tween_property(pila, "scale", escala_pila * proporcion, 0.12)
	if suciedad <= 0.0:
		_limpiar(true, [])


func _actualizar_barra() -> void:
	if barra != null:
		barra.scale.x = maxf(0.001, suciedad / suciedad_maxima)


## Limpia el foco. Con efectos=false se usa al restaurar una baliza guardada.
## "ya_recogidos" evita volver a crear residuos que el jugador ya tomó.
func _limpiar(efectos: bool, ya_recogidos: Array) -> void:
	if limpio:
		return
	limpio = true
	if _tween_pila != null and _tween_pila.is_valid():
		_tween_pila.kill()
	remove_from_group("limpiable")
	if cuerpo != null:
		cuerpo.process_mode = Node.PROCESS_MODE_DISABLED
		for hijo in cuerpo.get_children():
			if hijo is CollisionShape3D:
				(hijo as CollisionShape3D).set_deferred("disabled", true)
	if senal != null:
		senal.visible = false
	if contenedor_volcado != null:
		contenedor_volcado.hide()
	_soltar_residuos(efectos, ya_recogidos)
	if efectos:
		Sonidos.reproducir("foco_limpio")
		if pila != null:
			var t: Tween = create_tween()
			t.tween_property(pila, "scale", escala_pila * 0.01, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
			t.tween_callback(pila.hide)
	elif pila != null:
		pila.hide()
	if suelo_sucio != null:
		suelo_sucio.hide()
	if suelo_restaurado != null:
		suelo_restaurado.visible = true
		if efectos:
			var t2: Tween = create_tween()
			t2.tween_interval(0.25)
			t2.tween_property(suelo_restaurado, "scale", Vector3.ONE, 0.7).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
		else:
			suelo_restaurado.scale = Vector3.ONE
	limpiado.emit(self)


func restaurar_limpio(ya_recogidos: Array) -> void:
	_limpiar(false, ya_recogidos)


func ids_residuos() -> Array[String]:
	var ids: Array[String] = []
	for i in range(residuos.size()):
		ids.append("%s_r%d" % [id_foco, i])
	return ids


func _soltar_residuos(efectos: bool, ya_recogidos: Array) -> void:
	var contenedor: Node = get_parent()
	for i in range(residuos.size()):
		var id_r: String = "%s_r%d" % [id_foco, i]
		if id_r in ya_recogidos:
			continue
		var r: Node3D = ESCENA_RESIDUO.instantiate() as Node3D
		r.set("tipo", residuos[i])
		r.set("id_residuo", id_r)
		var angulo: float = TAU * float(i) / float(maxi(1, residuos.size())) + 0.4
		var destino: Vector3 = global_position + Vector3(cos(angulo), 0.0, sin(angulo)) * radio_residuos
		contenedor.add_child(r)
		r.add_to_group("residuo_de_" + id_foco)
		if efectos:
			r.global_position = global_position + Vector3.UP * 0.8
			var t: Tween = r.create_tween()
			t.tween_property(r, "global_position", destino + Vector3.UP * 0.6, 0.18)
			t.tween_property(r, "global_position", destino, 0.2).set_ease(Tween.EASE_IN)
		else:
			r.global_position = destino
