extends CharacterBody3D
## Guardián del Mundo 1: movimiento isométrico, salto y animaciones del bláster.
## Las animaciones del FBX se transfieren al Skeleton3D del Guardián.
## Durante el disparo no camina ni salta. El brazo apunta al objetivo 3D.
## El bláster sigue LeftHand (mano izquierda) y compensa el pivote del FBX.
##
## Sistemas del GDD agregados (5.2, 5.4, 7.2, 7.3, 8.1):
##  - Caminar con WASD/flechas y correr con Mayús gastando resistencia; cansancio 1,5 s.
##  - Salto, doble salto con las botas y frenado de caída manteniendo Espacio.
##  - Cinco segmentos de vida, 1 s de invulnerabilidad y daño por caída alta.
##  - Carga del EcoBláster, alcance limitado y ayuda de apuntado.
##  - Interacción con E, inventario de 6 residuos y cambio de modo con Q.

signal vida_cambiada(vida: int, maxima: int)
signal energia_cambiada(valor: float, maxima: float)
signal resistencia_cambiada(valor: float, maxima: float, mostrando: bool)
signal carga_cambiada(valor: float, maxima: float)
signal inventario_cambiado(inventario: Array)
signal interaccion_cambiada(texto: String)
signal mensaje(texto: String)
signal derrotado
signal accion_tutorial(accion: String)
var _ultimo_texto_interaccion: String = ""
var _interaccion_informada: bool = false

@export_group("Movimiento")
@export var velocidad: float = 6.5
@export var velocidad_carrera: float = 9.5
@export var velocidad_cansado: float = 3.5
@export var velocidad_salto: float = 7.5
@export var velocidad_doble_salto: float = 7.0
@export var gravedad: float = 18.0
@export var velocidad_giro: float = 12.0
@export_group("Resistencia y botas")
@export var resistencia_maxima: float = 100.0
@export var gasto_resistencia: float = 28.0
@export var recuperacion_resistencia: float = 22.0
@export var segundos_cansancio: float = 1.5
@export var energia_maxima: float = 100.0
@export var costo_doble_salto: float = 25.0
@export var gasto_frenado: float = 35.0
@export var recuperacion_energia: float = 30.0
@export var velocidad_caida_frenada: float = 2.5
@export_group("Vida")
@export var vida_maxima: int = 5
@export var segundos_invulnerable: float = 1.0
@export var altura_caida_peligrosa: float = 7.0
@export_group("Modelo")
# La escala y la posición del modelo se ajustan en el editor desde
# JugadorGuia/ReferenciaPersonaje/GuardianModelo; NO se recalculan en juego.
@export var giro_modelo_grados: float = 0.0
@export_group("Bláster")
@export var segundos_antes_de_enfundar: float = 2.0
@export var escala_blaster: float = 0.65
# Transformación LOCAL de BlasterEquipado, fijada en el inspector remoto.
# Se aplica directamente sin compensaciones de escala, posición ni giro.
@export var posicion_blaster_en_mano: Vector3 = Vector3(2.235, 0.293, 1.449)
@export var rotacion_blaster_en_mano: Quaternion = Quaternion(-0.603359, 0.301659, 0.380691, 0.632483)
@export var carga_maxima: float = 100.0
@export var costo_disparo: float = 5.0
@export var alcance: float = 16.0
@export var potencia_limpieza: float = 1.0
## Radio de ayuda de apuntado: si el clic cae cerca de algo limpiable, se apunta a ello.
@export var ayuda_apuntado: float = 1.8
@export_group("Disparo al cursor")
@export_range(0.0, 1.0, 0.05) var momento_proyectil_desenfunde: float = 0.60
@export_range(0.0, 1.0, 0.05) var momento_proyectil_disparo: float = 0.30
# El FBX apunta en el sentido inverso al vector antebrazo->mano original.
# Girar 180 grados invierte el frente sin modificar ni la camara ni el proyectil.
@export_range(-180.0, 180.0, 1.0) var ajuste_fino_apuntado_grados: float = 180.0
@export_group("Inventario")
@export var capacidad_inventario: int = 6
@export var distancia_interaccion: float = 2.4

const PROYECTIL: PackedScene = preload("res://Scenes/proyectil_ecoblaster.tscn")

const ANIMACIONES: Dictionary = {
	"correr": "res://Assets/Animations/Running.fbx",
	"saltar": "res://Assets/Animations/Jumping.fbx",
	"desenfundar_disparar": "res://Assets/Animations/Desenfunde y Disparo.fbx",
	"disparar": "res://Assets/Animations/Disparo.fbx",
}

## Modos del EcoBláster (GDD 5.3). Solo Limpieza existe en el Mundo 1.
const MODOS: Array[String] = ["Limpieza", "Sembrador", "Purificador", "Red", "Estabilizador"]

@onready var camara: Camera3D = $CamaraIsometrica
@onready var pivote_visual: Node3D = $ReferenciaPersonaje
@onready var modelo_guardian: Node3D = $ReferenciaPersonaje/GuardianModelo

var reproductor: AnimationPlayer
var esqueleto: Skeleton3D
var arma: Node3D
var boca_blaster: Marker3D
# Ángulo horizontal del antebrazo durante el instante real del disparo.
# Sirve para corregir los FBX cuyo eje frontal NO coincide con +Z.
var angulos_de_apuntado: Dictionary = {}
var anim_actual: String = ""
var sobre_suelo_anterior: bool = false
var armado: bool = false
var accion_disparo: bool = false
var objetivos_en_cola: Array[Vector3] = []
var clics_pendientes: Array[Vector2] = []
var objetivo_disparo: Vector3 = Vector3.ZERO
@onready var encuadre_base := Vector2(camara.h_offset, camara.v_offset)
var retroceso_camara: Tween
var proyectil_de_esta_animacion: bool = false
var tiempo_sin_disparar: float = 0.0
var direccion_actual: Vector3 = Vector3.FORWARD

# Estado de los sistemas del GDD
var vida: int = 5
var resistencia: float = 100.0
var energia: float = 100.0
var carga: float = 100.0
var cansancio: float = 0.0
var corriendo: bool = false
var saltos_aereos: int = 0
var tiempo_coyote: float = 0.0
var frenando: bool = false
var altura_inicio_caida: float = 0.0
var cayendo: bool = false
var invulnerable: float = 0.0
var muerto: bool = false
## true mientras hay un menú abierto o una escena de cierre: no hay control.
var bloqueado: bool = false
var inventario: Array = []          # [{"tipo": String, "id": String}]
var interactuable_actual: Node = null
var modo_actual: int = 0
var empuje: Vector3 = Vector3.ZERO
var _parpadeo: float = 0.0
var particulas_botas: CPUParticles3D


func _ready() -> void:
	add_to_group("jugador")
	vida = vida_maxima
	resistencia = resistencia_maxima
	energia = energia_maxima
	carga = carga_maxima
	# Preservar el tamaño visto en el editor: el ajuste dinámico anterior
	# calculaba una escala incorrecta a partir de la caja del FBX.
	_cargar_animaciones()
	_calibrar_apuntado_animaciones()
	_colocar_blaster()
	_crear_particulas_botas()
	sobre_suelo_anterior = is_on_floor()
	_reproducir("idle", 0.0)
	_informar_estado("Arma: guardada")
	call_deferred("emitir_estado_completo")
	call_deferred("_aplicar_outline_guardian")


func emitir_estado_completo() -> void:
	vida_cambiada.emit(vida, vida_maxima)
	energia_cambiada.emit(energia, energia_maxima)
	resistencia_cambiada.emit(resistencia, resistencia_maxima, false)
	carga_cambiada.emit(carga, carga_maxima)
	inventario_cambiado.emit(inventario)


func _physics_process(delta: float) -> void:
	_actualizar_temporizadores(delta)
	# Los raycasts de disparo se calculan en el ciclo físico, no en _input.
	while not clics_pendientes.is_empty():
		_solicitar_disparo(clics_pendientes.pop_front())
	# El cuerpo no recibe WASD ni salto mientras reproduce un disparo.
	var sin_control: bool = accion_disparo or bloqueado or muerto
	var entrada: Vector2 = Vector2.ZERO if sin_control else _leer_entrada_movimiento()
	var adelante: Vector3 = -camara.global_transform.basis.z
	adelante.y = 0.0
	adelante = adelante.normalized()
	var derecha: Vector3 = camara.global_transform.basis.x
	derecha.y = 0.0
	derecha = derecha.normalized()
	var direccion: Vector3 = (derecha * entrada.x - adelante * entrada.y).normalized()
	if entrada.length_squared() > 0.01:
		accion_tutorial.emit("mover")

	var rapidez: float = _calcular_rapidez(direccion, delta) * _factor_manchas()
	if accion_disparo or bloqueado or muerto:
		# Frenar al instante, incluso si se disparó durante la carrera.
		velocity.x = empuje.x
		velocity.z = empuje.z
	else:
		velocity.x = direccion.x * rapidez + empuje.x
		velocity.z = direccion.z * rapidez + empuje.z
		if direccion.length_squared() > 0.001:
			direccion_actual = direccion
			var orientacion: float = atan2(direccion.x, direccion.z) + deg_to_rad(giro_modelo_grados)
			pivote_visual.rotation.y = lerp_angle(pivote_visual.rotation.y, orientacion, minf(1.0, velocidad_giro * delta))
	empuje = empuje.move_toward(Vector3.ZERO, 14.0 * delta)

	_procesar_salto(delta, sin_control)
	if particulas_botas != null:
		particulas_botas.emitting = frenando

	move_and_slide()
	_comprobar_aterrizaje()
	_actualizar_movimiento(direccion)

	# El proyectil sale durante el gesto de disparo, no al desenfundar.
	if accion_disparo and not proyectil_de_esta_animacion and reproductor != null:
		var fraccion: float = momento_proyectil_desenfunde if anim_actual == "guardian/desenfundar_disparar" else momento_proyectil_disparo
		var longitud: float = reproductor.current_animation_length
		if longitud > 0.0 and reproductor.current_animation_position >= longitud * fraccion:
			_lanzar_proyectil()

	if armado and not accion_disparo:
		tiempo_sin_disparar -= delta
		if tiempo_sin_disparar <= 0.0:
			_guardar_arma_sin_animacion()

	_buscar_interactuable()


# ------------------------------------------------------------------ Movimiento

func _leer_entrada_movimiento() -> Vector2:
	return Input.get_vector("mover_izquierda", "mover_derecha", "mover_arriba", "mover_abajo")


func _calcular_rapidez(direccion: Vector3, delta: float) -> float:
	var quiere_correr: bool = Input.is_action_pressed("correr") and direccion.length_squared() > 0.01 and not bloqueado
	var antes: bool = corriendo
	if cansancio > 0.0:
		corriendo = false
		resistencia = minf(resistencia_maxima, resistencia + recuperacion_resistencia * delta)
		resistencia_cambiada.emit(resistencia, resistencia_maxima, true)
		return velocidad_cansado
	if quiere_correr and resistencia > 0.0:
		corriendo = true
		resistencia = maxf(0.0, resistencia - gasto_resistencia * delta)
		accion_tutorial.emit("correr")
		if resistencia <= 0.0:
			# Cansancio: la velocidad baja 1,5 s y después se recupera (GDD 5.4).
			cansancio = segundos_cansancio
			mensaje.emit("Estás cansado: espera un momento para volver a correr.")
		resistencia_cambiada.emit(resistencia, resistencia_maxima, true)
		return velocidad_carrera
	corriendo = false
	if resistencia < resistencia_maxima:
		resistencia = minf(resistencia_maxima, resistencia + recuperacion_resistencia * delta)
		resistencia_cambiada.emit(resistencia, resistencia_maxima, resistencia < resistencia_maxima)
	elif antes:
		resistencia_cambiada.emit(resistencia, resistencia_maxima, false)
	return velocidad


func _factor_manchas() -> float:
	# Las manchas de los Mugrines frenan un poco al Guardián hasta limpiarlas.
	if not is_on_floor():
		return 1.0
	for m in get_tree().get_nodes_in_group("mancha"):
		if m.call("contiene", global_position):
			return 0.6
	return 1.0


func _procesar_salto(delta: float, sin_control: bool) -> void:
	frenando = false
	if is_on_floor():
		tiempo_coyote = 0.12
		saltos_aereos = 0
		if energia < energia_maxima:
			energia = minf(energia_maxima, energia + recuperacion_energia * delta)
			energia_cambiada.emit(energia, energia_maxima)
	else:
		tiempo_coyote -= delta

	var pulso: bool = not sin_control and Input.is_action_just_pressed("saltar")
	if pulso and (is_on_floor() or tiempo_coyote > 0.0):
		velocity.y = velocidad_salto
		tiempo_coyote = 0.0
		cayendo = false
		_reproducir("saltar", 0.12, true)
		accion_tutorial.emit("saltar")
		return
	if pulso and saltos_aereos == 0 and not is_on_floor():
		if energia >= costo_doble_salto:
			# Doble salto: las botas emiten un impulso visible (GDD 7.3).
			saltos_aereos = 1
			energia -= costo_doble_salto
			energia_cambiada.emit(energia, energia_maxima)
			velocity.y = velocidad_doble_salto
			cayendo = false
			_rafaga_botas(28)
			Sonidos.reproducir("doble_salto")
			_reproducir("saltar", 0.08, true)
			accion_tutorial.emit("doble_salto")
			return
		mensaje.emit("Las botas necesitan energía: toca el suelo para recargarlas.")

	if is_on_floor():
		velocity.y = -0.1
		return
	velocity.y -= gravedad * delta
	if velocity.y < 0.0:
		if not cayendo:
			cayendo = true
			altura_inicio_caida = global_position.y
		# Frenado de caída: mantener Espacio gasta energía de las botas.
		if not sin_control and Input.is_action_pressed("saltar") and energia > 0.0:
			frenando = true
			velocity.y = maxf(velocity.y, -velocidad_caida_frenada)
			energia = maxf(0.0, energia - gasto_frenado * delta)
			energia_cambiada.emit(energia, energia_maxima)
			altura_inicio_caida = global_position.y
			accion_tutorial.emit("frenar")


func _comprobar_aterrizaje() -> void:
	var en_suelo: bool = is_on_floor()
	if en_suelo and not sobre_suelo_anterior:
		if cayendo and altura_inicio_caida - global_position.y > altura_caida_peligrosa:
			recibir_danio(1, global_position, "Caída muy alta: mantén Espacio para frenar con las botas.")
		cayendo = false
	sobre_suelo_anterior = en_suelo


func _actualizar_temporizadores(delta: float) -> void:
	if cansancio > 0.0:
		cansancio -= delta
	if invulnerable > 0.0:
		invulnerable -= delta
		_parpadeo -= delta
		if _parpadeo <= 0.0:
			_parpadeo = 0.08
			modelo_guardian.visible = not modelo_guardian.visible
		if invulnerable <= 0.0:
			modelo_guardian.visible = true


# ------------------------------------------------------------------ Vida

func recibir_danio(cantidad: int, origen: Vector3 = Vector3.ZERO, aviso: String = "") -> void:
	if invulnerable > 0.0 or muerto or bloqueado:
		return
	vida = maxi(0, vida - cantidad)
	invulnerable = segundos_invulnerable
	Sonidos.reproducir("danio")
	var lejos: Vector3 = global_position - origen
	lejos.y = 0.0
	if lejos.length_squared() > 0.01:
		empuje = lejos.normalized() * 6.0
	vida_cambiada.emit(vida, vida_maxima)
	if aviso != "":
		mensaje.emit(aviso)
	if vida <= 0:
		muerto = true
		accion_disparo = false
		objetivos_en_cola.clear()
		_reproducir("idle", 0.2)
		derrotado.emit()


func curar(cantidad: int) -> bool:
	if vida >= vida_maxima:
		return false
	vida = mini(vida_maxima, vida + cantidad)
	vida_cambiada.emit(vida, vida_maxima)
	return true


func reaparecer(posicion: Vector3) -> void:
	global_position = posicion
	velocity = Vector3.ZERO
	empuje = Vector3.ZERO
	vida = vida_maxima
	energia = energia_maxima
	resistencia = resistencia_maxima
	cansancio = 0.0
	invulnerable = 1.5
	muerto = false
	bloqueado = false
	cayendo = false
	accion_disparo = false
	objetivos_en_cola.clear()
	_guardar_arma_sin_animacion()
	emitir_estado_completo()


# ------------------------------------------------------------------ EcoBláster

func recargar(cantidad: float) -> void:
	carga = minf(carga_maxima, carga + cantidad)
	carga_cambiada.emit(carga, carga_maxima)


func _unhandled_input(event: InputEvent) -> void:
	if bloqueado or muerto:
		return
	if event.is_action_pressed("disparar"):
		# Se usa la posición del propio clic (ya en coordenadas del viewport);
		# con la tecla J se apunta a donde está el ratón.
		var punto: Vector2 = (event as InputEventMouse).position if event is InputEventMouse else get_viewport().get_mouse_position()
		clics_pendientes.append(punto)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("interactuar"):
		if interactuable_actual != null and is_instance_valid(interactuable_actual):
			if not interactuable_actual.has_method("puede_interactuar") or bool(interactuable_actual.call("puede_interactuar", self)):
				interactuable_actual.call("interactuar", self)
			get_viewport().set_input_as_handled()
	elif event.is_action_pressed("cambiar_modo"):
		_cambiar_modo()
		get_viewport().set_input_as_handled()


func _cambiar_modo() -> void:
	# Solo Limpieza está construida en el Mundo 1; las demás aparecen bloqueadas.
	mensaje.emit("Modo %s activo. Las demás herramientas se construyen en los próximos mundos." % MODOS[modo_actual])


func _objetivo_del_cursor(punto_pantalla: Vector2) -> Vector3:
	# El impacto directo conserva el punto exacto bajo el cursor.
	var origen: Vector3 = camara.project_ray_origin(punto_pantalla)
	var rumbo: Vector3 = camara.project_ray_normal(punto_pantalla)
	var consulta: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(origen, origen + rumbo * 700.0)
	consulta.exclude = [get_rid()]
	var choque: Dictionary = get_world_3d().direct_space_state.intersect_ray(consulta)
	var punto: Vector3 = origen + rumbo * 40.0
	if not choque.is_empty():
		punto = choque["position"] as Vector3
		var blanco: Node = choque["collider"] as Node
		while blanco != null:
			if blanco.has_method("recibir_limpieza"):
				return _limitar_alcance(punto)
			blanco = blanco.get_parent()
	else:
		var suelo: Plane = Plane(Vector3.UP, global_position.y - 1.0)
		var cruce: Variant = suelo.intersects_ray(origen, rumbo)
		if cruce is Vector3:
			punto = cruce as Vector3
	return _ajustar_objetivo(punto, punto_pantalla)


func _ajustar_objetivo(punto: Vector3, cursor: Vector2) -> Vector3:
	# Ayuda pequeña en pantalla, no por cercanía X/Z: evita seleccionar
	# aves o enemigos de otra altura al apuntar al pavimento.
	if ayuda_apuntado <= 0.0:
		return _limitar_alcance(punto)
	var mejor_d: float = 22.0 * get_viewport().get_visible_rect().size.y / 900.0
	mejor_d *= clampf(ayuda_apuntado / 1.8, 0.0, 1.0)
	for nodo in get_tree().get_nodes_in_group("limpiable"):
		var n3: Node3D = nodo as Node3D
		if n3 == null or not n3.is_visible_in_tree():
			continue
		if n3.has_method("esta_limpio") and n3.call("esta_limpio"):
			continue
		var centro: Vector3 = n3.call("punto_de_mira") if n3.has_method("punto_de_mira") else n3.global_position
		if camara.is_position_behind(centro) or centro.distance_to(global_position + Vector3.UP) > alcance:
			continue
		var d: float = camara.unproject_position(centro).distance_to(cursor)
		if d >= mejor_d:
			continue
		# No seleccionar automáticamente un objetivo tapado por otro cuerpo.
		var consulta: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(camara.project_ray_origin(camara.unproject_position(centro)), centro)
		consulta.exclude = [get_rid()]
		var choque: Dictionary = get_world_3d().direct_space_state.intersect_ray(consulta)
		if not choque.is_empty():
			var cuerpo: Node = choque["collider"] as Node
			if cuerpo != n3 and (cuerpo == null or not n3.is_ancestor_of(cuerpo)):
				continue
		mejor_d = d
		punto = centro
	return _limitar_alcance(punto)


func _limitar_alcance(punto: Vector3) -> Vector3:
	var desde: Vector3 = global_position + Vector3.UP
	var hacia: Vector3 = punto - desde
	if hacia.length() > alcance:
		punto = desde + hacia.normalized() * alcance
	return punto


func _solicitar_disparo(punto_pantalla: Vector2) -> void:
	if reproductor == null or bloqueado or muerto:
		return
	var objetivo: Vector3 = _objetivo_del_cursor(punto_pantalla)
	if accion_disparo:
		if objetivos_en_cola.size() < 2:
			objetivos_en_cola.append(objetivo)
		return
	_empezar_disparo(objetivo)


func tipo_municion() -> String:
	var m3 := get_node_or_null("HerramientasM3")
	if m3 != null:
		return String(m3.call("tipo_municion"))
	return "limpiador"


# Una baliza recarga los depósitos del Guardián, no monedas ni cartuchos.
func recargar_todo() -> void:
	recargar(carga_maxima)
	if has_method("recargar_semillas"):
		call("recargar_semillas", int(get("semillas_maximas")))
	var m3 := get_node_or_null("HerramientasM3")
	if m3 != null:
		m3.call("recargar_municiones")


func tiene_municion() -> bool:
	var m3 := get_node_or_null("HerramientasM3")
	if m3 != null and tipo_municion() != "limpiador":
		return bool(m3.call("tiene_municion"))
	return carga >= costo_disparo


func consumir_municion() -> bool:
	if not tiene_municion():
		return false
	var m3 := get_node_or_null("HerramientasM3")
	if m3 != null and tipo_municion() != "limpiador":
		return bool(m3.call("consumir_municion"))
	carga = maxf(0.0, carga - costo_disparo)
	carga_cambiada.emit(carga, carga_maxima)
	return true


func mensaje_sin_municion() -> String:
	match tipo_municion():
		"filtro": return "Filtro agotado. Busca una máquina de filtros."
		"semillas": return "Sin semillas. Busca un semillero o una baliza sin activar."
	if has_node("HerramientasM3"):
		return "Sin limpiador. Busca una baliza sin activar o recupera el checkpoint."
	return "Sin limpiador. Busca una estación, dispensador o baliza sin activar."


func _empezar_disparo(objetivo: Vector3) -> void:
	if not tiene_municion():
		Sonidos.reproducir("sin_carga")
		mensaje.emit(mensaje_sin_municion())
		objetivos_en_cola.clear()
		return
	objetivo_disparo = objetivo
	proyectil_de_esta_animacion = false
	var clip: String = "disparar" if armado else "desenfundar_disparar"
	_mirar_hacia(objetivo, clip)
	velocity.x = 0.0
	velocity.z = 0.0
	if not armado:
		armado = true
		if arma != null:
			arma.visible = true
		_informar_estado("Arma: desenfundando y disparando (sin movimiento)")
		_iniciar_animacion_disparo("desenfundar_disparar")
	else:
		_informar_estado("Arma: disparando (sin movimiento)")
		_iniciar_animacion_disparo("disparar")

func _mirar_hacia(objetivo: Vector3, clip: String) -> void:
	# No basta con mirar en +Z: el modelo Mixamo tiene otra orientación
	# de brazo. Usar la dirección REAL del antebrazo en el fotograma
	# donde sale el proyectil da la base del giro; el ajuste de 180°
	# compensa el sentido inverso observado con este modelo concreto.
	var direccion: Vector3 = objetivo - global_position
	direccion.y = 0.0
	if direccion.length_squared() < 0.0001:
		return
	direccion_actual = direccion.normalized()
	var angulo_cursor: float = atan2(direccion_actual.x, direccion_actual.z)
	var angulo_brazo: float = float(angulos_de_apuntado.get(clip, -deg_to_rad(giro_modelo_grados)))
	pivote_visual.rotation.y = angulo_cursor - angulo_brazo + deg_to_rad(ajuste_fino_apuntado_grados)

func _calibrar_apuntado_animaciones() -> void:
	# Tomamos el brazo justo cuando cada animación realiza el disparo.
	# El antebrazo usado para calibrar DEBE ser el izquierdo,
	# porque es LeftHand quien sostiene el bláster. No usar RightForeArm.
	if reproductor == null or esqueleto == null:
		return
	var indice_codo: int = esqueleto.find_bone(_resolver_hueso("LeftForeArm"))
	var indice_mano: int = esqueleto.find_bone(_resolver_hueso("LeftHand"))
	if indice_codo < 0 or indice_mano < 0:
		push_warning("No se halló el antebrazo/mano para orientar el disparo; se usará el giro manual.")
		return
	for clip in ["desenfundar_disparar", "disparar"]:
		var ruta: String = "guardian/" + clip
		if not reproductor.has_animation(ruta):
			continue
		reproductor.play(ruta, 0.0)
		var momento: float = momento_proyectil_desenfunde if clip == "desenfundar_disparar" else momento_proyectil_disparo
		reproductor.seek(reproductor.current_animation_length * momento, true)
		reproductor.advance(0.0)
		# Transformar el vector antebrazo->mano a coordenadas del pivote.
		# Ignoramos la altura: el personaje solo necesita girar en Y.
		var codo_local: Vector3 = esqueleto.get_bone_global_pose(indice_codo).origin
		var mano_local: Vector3 = esqueleto.get_bone_global_pose(indice_mano).origin
		var vector_mundo: Vector3 = esqueleto.global_transform.basis * (mano_local - codo_local)
		var vector_pivote: Vector3 = pivote_visual.global_transform.basis.inverse() * vector_mundo
		vector_pivote.y = 0.0
		if vector_pivote.length_squared() > 0.00001:
			angulos_de_apuntado[clip] = atan2(vector_pivote.x, vector_pivote.z)
		else:
			push_warning("Antebrazo vertical en " + clip + "; se utilizará la orientación configurable.")
	reproductor.stop()
	esqueleto.reset_bone_poses()
	anim_actual = ""

func _iniciar_animacion_disparo(nombre: String) -> void:
	accion_disparo = true
	tiempo_sin_disparar = segundos_antes_de_enfundar
	if not _reproducir(nombre, 0.10):
		# Si faltase el FBX, no bloquear al jugador permanentemente.
		accion_disparo = false
		_lanzar_proyectil()
		_actualizar_movimiento(Vector3.ZERO)

func _lanzar_proyectil() -> void:
	if proyectil_de_esta_animacion:
		return
	proyectil_de_esta_animacion = true
	if not consumir_municion():
		return
	var salida: Vector3 = global_position + Vector3(0.0, 1.0, 0.0)
	if is_instance_valid(boca_blaster):
		salida = boca_blaster.global_position
	# El disparo sale del extremo del arma, no del origen remoto del FBX.
	var rumbo: Vector3 = (objetivo_disparo - salida).normalized()
	salida += rumbo * 0.08
	var bala: Node3D = PROYECTIL.instantiate() as Node3D
	get_tree().current_scene.add_child(bala)
	bala.global_position = salida
	bala.call("configurar", objetivo_disparo, [get_rid()], potencia_limpieza)
	if tipo_municion() == "semillas":
		bala.call("usar_semilla", self)
	elif tipo_municion() == "filtro":
		get_node("HerramientasM3").call("_tenir_proyectil", bala)
	Sonidos.reproducir("disparo", -4.0, randf_range(0.95, 1.08))
	_animar_retroceso(rumbo)
	accion_tutorial.emit("disparar")


func _animar_retroceso(rumbo: Vector3) -> void:
	if retroceso_camara != null:
		retroceso_camara.kill()
	var lateral := -rumbo.dot(camara.global_basis.x) * 0.045
	retroceso_camara = create_tween().set_trans(Tween.TRANS_SINE)
	retroceso_camara.tween_property(camara, "h_offset", encuadre_base.x + lateral, 0.035)
	retroceso_camara.parallel().tween_property(camara, "v_offset", encuadre_base.y + 0.035, 0.035)
	retroceso_camara.tween_property(camara, "h_offset", encuadre_base.x, 0.14)
	retroceso_camara.parallel().tween_property(camara, "v_offset", encuadre_base.y, 0.14)


func _guardar_arma_sin_animacion() -> void:
	# "Disparo y Enfunde.fbx" fue eliminado: no se intenta cargar ni reproducir.
	armado = false
	tiempo_sin_disparar = 0.0
	if arma != null:
		arma.visible = false
	_informar_estado("Arma: guardada (lista para desenfundar)")
	_actualizar_movimiento(Vector3(velocity.x, 0.0, velocity.z))

func _on_animacion_terminada(nombre: StringName) -> void:
	var actual: String = String(nombre)
	if actual != "guardian/desenfundar_disparar" and actual != "guardian/disparar":
		return
	# Seguridad: un FBX muy corto también debe generar un proyectil.
	_lanzar_proyectil()
	accion_disparo = false
	tiempo_sin_disparar = segundos_antes_de_enfundar
	if not objetivos_en_cola.is_empty():
		var siguiente: Vector3 = objetivos_en_cola.pop_front()
		_empezar_disparo(siguiente)
	else:
		_informar_estado("Arma: lista (2 s sin disparos para guardar)")
		_actualizar_movimiento(Vector3(velocity.x, 0.0, velocity.z))

func _actualizar_movimiento(direccion: Vector3) -> void:
	if accion_disparo or muerto:
		return
	if reproductor != null:
		reproductor.speed_scale = 1.25 if corriendo else (0.8 if cansancio > 0.0 else 1.0)
	if not is_on_floor():
		_reproducir("saltar", 0.15)
	elif direccion.length_squared() > 0.08:
		_reproducir("correr", 0.18)
	else:
		_reproducir("idle", 0.2)

func _reproducir(nombre: String, transicion: float = 0.15, reiniciar: bool = false) -> bool:
	if reproductor == null:
		return false
	var ruta: String = "guardian/" + nombre
	if not reproductor.has_animation(ruta):
		return false
	if anim_actual == ruta and reproductor.is_playing():
		if reiniciar:
			reproductor.seek(0.0, true)
		return true
	anim_actual = ruta
	if not ruta.begins_with("guardian/correr"):
		reproductor.speed_scale = 1.0
	reproductor.play(ruta, transicion)
	return true

func _cargar_animaciones() -> void:
	reproductor = _buscar_animation_player(modelo_guardian)
	esqueleto = _buscar_esqueleto(modelo_guardian)
	if reproductor == null or esqueleto == null:
		push_error("No se encontró AnimationPlayer o Skeleton3D en Guardian with Idle.fbx")
		return

	var biblioteca: AnimationLibrary = AnimationLibrary.new()
	var nombre_idle: String = _primera_animacion(reproductor)
	if nombre_idle != "":
		var idle: Animation = reproductor.get_animation(nombre_idle).duplicate(true) as Animation
		idle.loop_mode = Animation.LOOP_LINEAR
		biblioteca.add_animation("idle", idle)
	else:
		push_warning("El archivo Guardian with Idle.fbx no contiene animación Idle")

	for nombre in ANIMACIONES.keys():
		var archivo: String = ANIMACIONES[nombre]
		var escena: PackedScene = load(archivo) as PackedScene
		if escena == null:
			push_warning("No se importó la animación: " + archivo)
			continue
		var fuente: Node = escena.instantiate()
		add_child(fuente)
		var reproductor_fuente: AnimationPlayer = _buscar_animation_player(fuente)
		if reproductor_fuente != null:
			var nombre_fuente: String = _primera_animacion(reproductor_fuente)
			if nombre_fuente != "":
				var original: Animation = reproductor_fuente.get_animation(nombre_fuente)
				var animacion: Animation = original.duplicate(true) as Animation
				var pistas_mapeadas: int = _adaptar_pistas(animacion, reproductor_fuente, nombre)
				if pistas_mapeadas > 0:
					animacion.loop_mode = Animation.LOOP_LINEAR if nombre == "correr" else Animation.LOOP_NONE
					biblioteca.add_animation(nombre, animacion)
				else:
					push_warning("No se pudieron asociar los huesos para: " + archivo)
		else:
			push_warning("No se encontró AnimationPlayer en: " + archivo)
		fuente.queue_free()

	var resultado: Error = reproductor.add_animation_library("guardian", biblioteca)
	if resultado != OK:
		push_error("Error al instalar biblioteca de animaciones del Guardián: " + str(resultado))
	if not reproductor.animation_finished.is_connected(_on_animacion_terminada):
		reproductor.animation_finished.connect(_on_animacion_terminada)

func _adaptar_pistas(animacion: Animation, origen: AnimationPlayer, nombre: String) -> int:
	var total: int = 0
	var raiz_origen: Node = origen.get_node_or_null(origen.root_node)
	var raiz_destino: Node = reproductor.get_node_or_null(reproductor.root_node)
	if raiz_destino == null:
		raiz_destino = modelo_guardian
	var ruta_esqueleto: String = String(raiz_destino.get_path_to(esqueleto))
	for i in range(animacion.get_track_count()):
		var ruta: NodePath = animacion.track_get_path(i)
		if ruta.get_subname_count() < 1:
			# Excluir traslaciones del nodo raíz; el jugador mueve el cuerpo.
			animacion.track_set_enabled(i, false)
			continue
		var hueso_origen: String = String(ruta.get_subname(0))
		var nodo_pista: Node = null
		if raiz_origen != null:
			var ruta_nodo: String = String(ruta.get_concatenated_names())
			nodo_pista = raiz_origen.get_node_or_null(NodePath(ruta_nodo if ruta_nodo != "" else "."))
		if nodo_pista != null and not (nodo_pista is Skeleton3D):
			animacion.track_set_enabled(i, false)
			continue
		var hueso_destino: String = _resolver_hueso(hueso_origen)
		if hueso_destino == "":
			animacion.track_set_enabled(i, false)
			continue
		var nueva_ruta: String = ruta_esqueleto + ":" + hueso_destino
		# Conservar subnombres adicionales si existen (pistas de propiedades).
		for sub in range(1, ruta.get_subname_count()):
			nueva_ruta += ":" + String(ruta.get_subname(sub))
		animacion.track_set_path(i, NodePath(nueva_ruta))
		# El FBX Running trae root motion en Hips: mantener piernas y torso
		# animados, pero cancelar el desplazamiento X/Z del hueso raíz.
		# La traslación real la controla SOLO CharacterBody3D.
		if nombre == "correr" and animacion.track_get_type(i) == Animation.TYPE_POSITION_3D:
			var nombre_corto: String = _limpiar_nombre_hueso(hueso_destino)
			if nombre_corto == "hips" or nombre_corto == "root":
				for clave in range(animacion.track_get_key_count(i)):
					var posicion: Vector3 = animacion.track_get_key_value(i, clave) as Vector3
					posicion.x = 0.0
					posicion.z = 0.0
					animacion.track_set_key_value(i, clave, posicion)
		total += 1
	return total

func _resolver_hueso(nombre: String) -> String:
	if esqueleto.find_bone(nombre) >= 0:
		return nombre
	var buscado: String = _limpiar_nombre_hueso(nombre)
	for i in range(esqueleto.get_bone_count()):
		var candidato: String = esqueleto.get_bone_name(i)
		if _limpiar_nombre_hueso(candidato) == buscado:
			return candidato
	return ""

func _limpiar_nombre_hueso(nombre: String) -> String:
	return nombre.to_lower().replace("mixamorig", "").replace(":", "").replace("_", "").replace(" ", "").replace("-", "")

func _primera_animacion(player: AnimationPlayer) -> String:
	for nombre in player.get_animation_list():
		if String(nombre).get_file() != "RESET" and not String(nombre).ends_with("/RESET"):
			return String(nombre)
	return ""

func _buscar_animation_player(raiz: Node) -> AnimationPlayer:
	if raiz is AnimationPlayer:
		return raiz as AnimationPlayer
	for hijo in raiz.get_children():
		var resultado: AnimationPlayer = _buscar_animation_player(hijo)
		if resultado != null:
			return resultado
	return null

func _buscar_esqueleto(raiz: Node) -> Skeleton3D:
	if raiz is Skeleton3D:
		return raiz as Skeleton3D
	for hijo in raiz.get_children():
		var resultado: Skeleton3D = _buscar_esqueleto(hijo)
		if resultado != null:
			return resultado
	return null

func _colocar_blaster() -> void:
	if esqueleto == null:
		return
	var mano: String = _resolver_hueso("LeftHand")
	if mano == "":
		push_warning("No hay hueso LeftHand para el bláster")
		return
	var escena_blaster: PackedScene = load("res://Assets/Guardian/Blaster.fbx") as PackedScene
	if escena_blaster == null:
		push_warning("No se encontró Blaster.fbx")
		return

	# El anclaje sigue la transformación animada (posición Y rotación) de la mano.
	var anclaje: BoneAttachment3D = BoneAttachment3D.new()
	anclaje.name = "AnclajeBlaster_ManoIzquierda"
	anclaje.bone_name = mano
	esqueleto.add_child(anclaje)

	arma = escena_blaster.instantiate() as Node3D
	if arma == null:
		push_warning("La escena Blaster.fbx no produjo un Node3D")
		return
	arma.name = "BlasterEquipado"
	anclaje.add_child(arma)
	# Valores del Inspector Remote guardados permanentemente en la escena.
	arma.position = posicion_blaster_en_mano
	arma.quaternion = rotacion_blaster_en_mano.normalized()
	arma.scale = Vector3.ONE * escala_blaster

	# Ubicar la boca del disparo usando las mallas del FBX, SIN mover
	# BlasterEquipado: sus coordenadas son las ajustadas manualmente.
	# El arma sigue anclada al hueso LeftHand durante las animaciones.
	var extremos: Array[Vector3] = []
	_recolectar_esquinas_blaster(arma, anclaje, extremos)
	boca_blaster = Marker3D.new()
	boca_blaster.name = "BocaDelBlaster"
	anclaje.add_child(boca_blaster)
	if extremos.is_empty():
		push_warning("No se encontraron mallas en Blaster.fbx")
		boca_blaster.position = arma.position + Vector3.UP * 0.15
	else:
		var menor: Vector3 = extremos[0]
		var mayor: Vector3 = extremos[0]
		for punto in extremos:
			menor = menor.min(punto)
			mayor = mayor.max(punto)
		var dimensiones: Vector3 = mayor - menor
		var centro_visual: Vector3 = (menor + mayor) * 0.5
		boca_blaster.position = centro_visual + Vector3.UP * dimensiones.y * 0.68

	arma.visible = false

func _recolectar_esquinas_blaster(nodo: Node, referencia: Node3D, salida: Array[Vector3]) -> void:
	# Calcula la caja de la geometría importada, INCLUYENDO los transforms
	# de los subnodos FBX; nunca toma por válido el origen del archivo.
	if nodo is MeshInstance3D:
		var malla: MeshInstance3D = nodo as MeshInstance3D
		if malla.mesh != null:
			var caja: AABB = malla.get_aabb()
			for x in [0.0, 1.0]:
				for y in [0.0, 1.0]:
					for z in [0.0, 1.0]:
						var esquina: Vector3 = caja.position + caja.size * Vector3(x, y, z)
						salida.append(referencia.to_local(malla.to_global(esquina)))
	for hijo in nodo.get_children():
		_recolectar_esquinas_blaster(hijo, referencia, salida)

# ------------------------------------------------------------------ Interacción e inventario

func _buscar_interactuable() -> void:
	var mejor: Node = null
	var mejor_d: float = distancia_interaccion
	if not (bloqueado or muerto):
		for nodo in get_tree().get_nodes_in_group("interactuable"):
			var n3: Node3D = nodo as Node3D
			if n3 == null or not n3.is_visible_in_tree():
				continue
			if n3.has_method("puede_interactuar") and not n3.call("puede_interactuar", self):
				continue
			var d: float = n3.global_position.distance_to(global_position)
			var radio: float = float(n3.get("radio_interaccion")) if n3.get("radio_interaccion") != null else 0.0
			d -= radio
			if d < mejor_d:
				mejor_d = d
				mejor = n3
	if mejor == interactuable_actual:
		if mejor != null:
			# El texto puede cambiar (por ejemplo, inventario lleno).
			_informar_interaccion(String(mejor.call("texto_interaccion", self)))
		return
	if interactuable_actual != null and is_instance_valid(interactuable_actual) and interactuable_actual.has_method("resaltar"):
		interactuable_actual.call("resaltar", false)
	interactuable_actual = mejor
	if mejor != null:
		if mejor.has_method("resaltar"):
			mejor.call("resaltar", true)
		_informar_interaccion(String(mejor.call("texto_interaccion", self)))
	else:
		_informar_interaccion("")

## El texto se consulta cada tick (puede cambiar por inventario/estado), pero
## no se vuelve a dibujar el mismo indicador mediante señales redundantes.
func _informar_interaccion(texto: String) -> void:
	if _interaccion_informada and texto==_ultimo_texto_interaccion:return
	_interaccion_informada=true
	_ultimo_texto_interaccion=texto
	interaccion_cambiada.emit(texto)


func inventario_lleno() -> bool:
	return inventario.size() >= capacidad_inventario


func agregar_residuo(tipo: String, id: String) -> bool:
	if inventario_lleno():
		mensaje.emit("Inventario lleno (%d/%d): clasifica en la estación de reciclaje para seguir recogiendo." % [inventario.size(), capacidad_inventario])
		return false
	inventario.append({"tipo": tipo, "id": id})
	inventario_cambiado.emit(inventario)
	accion_tutorial.emit("recoger")
	return true


func quitar_residuo(indice: int) -> Dictionary:
	if indice < 0 or indice >= inventario.size():
		return {}
	var item: Dictionary = inventario[indice]
	inventario.remove_at(indice)
	inventario_cambiado.emit(inventario)
	return item


# ------------------------------------------------------------------ Efectos

func _crear_particulas_botas() -> void:
	particulas_botas = CPUParticles3D.new()
	particulas_botas.name = "PropulsorBotas"
	particulas_botas.amount = 40
	particulas_botas.lifetime = 0.35
	particulas_botas.emitting = false
	particulas_botas.direction = Vector3.DOWN
	particulas_botas.spread = 25.0
	particulas_botas.initial_velocity_min = 3.0
	particulas_botas.initial_velocity_max = 5.0
	particulas_botas.gravity = Vector3.ZERO
	particulas_botas.scale_amount_min = 0.6
	particulas_botas.scale_amount_max = 1.0
	var malla: BoxMesh = BoxMesh.new()
	malla.size = Vector3.ONE * 0.12
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(0.45, 0.95, 1.0)
	mat.emission_enabled = true
	mat.emission = Color(0.3, 0.9, 1.0)
	malla.material = mat
	particulas_botas.mesh = malla
	# El origen visual está en GuardianModelo, no siempre en el pivote:
	# el nivel 1 baja ReferenciaPersonaje; las escenas instanciadas bajan el FBX.
	# Convertimos su punto de los pies al espacio del pivote sin heredar escala del FBX.
	particulas_botas.position = pivote_visual.to_local(modelo_guardian.to_global(Vector3(0, 0.05, 0)))
	pivote_visual.add_child(particulas_botas)


func _rafaga_botas(cantidad: int) -> void:
	if particulas_botas == null:
		return
	var rafaga: CPUParticles3D = particulas_botas.duplicate() as CPUParticles3D
	rafaga.emitting = false
	rafaga.one_shot = true
	rafaga.amount = cantidad
	rafaga.explosiveness = 0.9
	rafaga.spread = 45.0
	get_tree().current_scene.add_child(rafaga)
	rafaga.global_position = particulas_botas.global_position
	rafaga.restart()
	rafaga.emitting = true
	get_tree().create_timer(1.0).timeout.connect(rafaga.queue_free)


## Pequeños saltos de alegría al restaurar la zona.
func celebrar() -> void:
	bloqueado = true
	accion_disparo = false
	_guardar_arma_sin_animacion()
	for i in range(2):
		if is_on_floor():
			velocity.y = velocidad_salto * 0.7
			_reproducir("saltar", 0.1, true)
		await get_tree().create_timer(0.7).timeout


func _informar_estado(texto: String) -> void:
	# Antes escribía en InterfazGuia; ahora el HUD muestra la carga del EcoBláster.
	pass


## Contorno visual exclusivo del modelo del Guardián; no altera su material base.
func _aplicar_outline_guardian() -> void:
	if not is_instance_valid(modelo_guardian):
		return
	var contorno := ShaderMaterial.new()
	contorno.shader = preload("res://Scripts/Sistemas/Render/outline_guardian.gdshader")
	for nodo in modelo_guardian.find_children("*", "MeshInstance3D", true, false):
		var malla := nodo as MeshInstance3D
		if malla.mesh == null or malla.is_in_group("sin_contorno"):
			continue
		if is_instance_valid(arma) and arma.is_ancestor_of(malla):
			continue
		if malla.material_overlay == null:
			malla.material_overlay = contorno
