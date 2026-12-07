extends Node3D
const VISUAL = preload("res://Scripts/Sistemas/visual_ajustable.gd")
var MUNDO: int = 4
var recogida_marina: bool = false
var apoyo_material: Vector3
var visual_residuo: Node3D
var recoleccion_preparada: bool = false
var pasos_actuales: Array = []
const SECUENCIAS: Dictionary = {
	"residuo": ["Red"], "residuo_limpio": ["Limpieza", "Red"], "brazo": ["Red", "Red"],
	"fauna": ["Red"], "barco": ["Red", "Limpieza"], "submarino": ["Red", "Limpieza"],
	"nucleo_agua": ["Red", "Clasificar"], "hielo": ["Botas"],
	"nodo": ["Estabilizador"], "escudo": ["Estabilizador", "Estabilizador"],
	"vegetacion": ["Sembrador", "Limpieza"], "smog": ["Purificador"],
	"agua": ["Red"], "emisor": ["Purificador", "Limpieza"], "volador": ["Estabilizador", "Limpieza"],
	"residuo_escudo": ["Limpieza", "Red", "Clasificar"], "solar": ["Estabilizador", "Estabilizador"],
	"vuelo": ["Vuelo"]
}
signal cambiado(objetivo: Node3D)
@export var codigo: String = ""
@export var tipo: String = "residuo"
@export var fase: int = 1
@export var opcional: bool = false
@export var transito: bool = false
@export var dependencias: Array[String] = []
@export var modelo: PackedScene
@export var modelo_restaurado: PackedScene
@export var visual_integrado: bool = false
@export var tamano: Vector3 = Vector3(1.5, 1.6, 1.5)
@export var residuo_tipo: String = ""
@export var destino: Vector3
@export var centro_hielo: Vector3
@export var longitud_hielo: float = 6.4
@export var duracion_hielo: float = 24.0
@export var intervalo: float = 5.5
@export var radio_ataque: float = 3.5
@export var amplitud: float = 1.4
var estado: int = 0
var habilitado: bool = false
var permiso: Callable
var jugador: Node3D
var rotulo: Label3D
var visual: Node3D
var forma: CollisionShape3D
var placa: StaticBody3D
var hielo_col: CollisionShape3D
var hielo_t: float = 0.0
var hielo_visual: Node3D
var anillo: MeshInstance3D
var tiempo: float = 0.0
var ataque: float = 5.5
var advertencia: bool = false
var punto_base: Vector3
var amenaza: bool = false
var impacto_centro: Vector3
var radio_interaccion: float = 0.7
var proyectiles: Array[Dictionary] = []
var superficie: bool = true
var punto_debil: MeshInstance3D
var pulso_visual: float = 0.0
var mat_debil: StandardMaterial3D

func _ready() -> void:
	punto_base = position
	ataque = intervalo
	add_to_group("mundo%d_objetivo" % MUNDO)
	amenaza = tipo in ["barco", "submarino", "brazo", "volador", "emisor", "escudo", "solar"]
	var cuerpo := AnimatableBody3D.new()
	cuerpo.name = "CuerpoPrincipal"
	cuerpo.sync_to_physics = false
	cuerpo.collision_layer = 2
	cuerpo.collision_mask = 0
	add_child(cuerpo)
	forma = CollisionShape3D.new()
	var caja := BoxShape3D.new()
	caja.size = Vector3(maxf(0.7, tamano.x), maxf(0.65, tamano.y), maxf(0.7, tamano.z))
	forma.position.y = caja.size.y * 0.5
	forma.shape = caja
	cuerpo.add_child(forma)
	visual = Node3D.new()
	add_child(visual)
	rotulo = Label3D.new()
	rotulo.font = preload("res://Assets/Fonts/Fredoka/Fredoka-Medium.ttf")
	rotulo.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	rotulo.font_size = 40
	rotulo.outline_size = 9
	rotulo.pixel_size = 0.0055
	rotulo.position.y = maxf(1.6, tamano.y + 0.45)
	add_child(rotulo)
	if tipo == "hielo":
		amenaza = false
	add_to_group("interactuable")
	call_deferred("_iniciar_recoleccion")
	if amenaza:
		_crear_aviso()
	if tipo in ["brazo", "nucleo_agua", "solar", "nodo", "escudo"]:
		_crear_punto_debil()
	habilitado = transito
	refrescar()

func _iniciar_recoleccion() -> void:
	_preparar_recoleccion()
	refrescar()

func secuencia_original() -> Array:
	return SECUENCIAS.get(tipo, [])

func secuencia() -> Array:
	if not pasos_actuales.is_empty(): return pasos_actuales
	var pasos: Array = []
	for accion in secuencia_original():
		var modo: String = String(accion)
		if tipo == "hielo": modo = "Botas"
		if MUNDO == 5 and tipo == "agua": modo = "Purificador"
		if modo == "Red" and tipo in ["residuo", "residuo_limpio", "residuo_escudo", "nucleo_agua", "agua"]:
			modo = "Red" if recogida_marina else "Recoger"
		pasos.append(modo)
	if not residuo_tipo.is_empty() and not pasos.is_empty():
		var ultimo: String = String(pasos[-1])
		if ultimo not in ["Recoger", "Red", "Clasificar"]:
			pasos.append("Red" if recogida_marina else "Recoger")
	pasos_actuales = pasos
	return pasos_actuales

func migrar_estado(anterior: int) -> int:
	# Completed legacy rewards remain completed; no second material is generated.
	var original: Array = secuencia_original()
	if anterior >= original.size(): return secuencia().size()
	return mini(anterior, secuencia().size())

func preparando_material() -> bool:
	if completo() or residuo_tipo.is_empty(): return false
	var modo: String = modo_requerido()
	if modo in ["Recoger", "Clasificar"]: return true
	return modo == "Red" and (estado == secuencia().size()-1 or String(secuencia()[-1]) == "Clasificar" and estado == secuencia().size()-2)

func _preparar_recoleccion() -> void:
	if recoleccion_preparada or residuo_tipo.is_empty(): return
	recoleccion_preparada = true
	apoyo_material = global_position
	var nivel: Node3D = get_parent().get_parent().get_parent()
	var suelo: Dictionary = _suelo_material(global_position)
	recogida_marina = MUNDO == 4 and suelo.is_empty()
	pasos_actuales.clear()
	if not suelo.is_empty():
		apoyo_material = suelo["position"] + Vector3.UP * 0.12
	elif MUNDO == 5:
		# Search this installation before falling back to a known safe station.
		var encontrado: bool = false
		for radio in [1.0, 2.0, 3.0, 4.0, 6.0]:
			for i in range(16):
				var angulo: float = TAU * i / 16.0
				suelo = _suelo_material(global_position + Vector3(cos(angulo),0,sin(angulo)) * radio)
				if not suelo.is_empty():
					apoyo_material = suelo["position"] + Vector3.UP * 0.12
					encontrado = true
					break
			if encontrado: break
		if not encontrado:
			var estacion: Node3D = nivel.get_node_or_null("07_Juego/ReciclajeCentral")
			if estacion == null: estacion = nivel.get_node_or_null("07_Juego/ReciclajeEntrada")
			if estacion != null: apoyo_material = estacion.global_position + Vector3(2,0.15,0)

func _suelo_material(punto: Vector3) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(punto + Vector3.UP * 4, Vector3(punto.x,-1,punto.z),1)
	var excluir: Array[RID] = []
	if jugador is CollisionObject3D: excluir.append(jugador.get_rid())
	var nivel: Node = get_parent().get_parent().get_parent()
	for objetivo in nivel.get("objetivos"):
		var col: CollisionShape3D = objetivo.get("forma")
		if col != null: excluir.append((col.get_parent() as CollisionObject3D).get_rid())
	q.exclude = excluir
	var resultado: Dictionary = get_world_3d().direct_space_state.intersect_ray(q)
	if not resultado.is_empty() and (resultado["collider"] as Node).is_in_group("hielo_botas"): return {}
	return resultado

func _mostrar_material() -> void:
	if not preparando_material() or modo_requerido() == "Clasificar":
		if is_instance_valid(visual_residuo): visual_residuo.hide()
		return
	if visual_residuo == null:
		# Reuse the first world's residue visuals and inventory catalog.
		visual_residuo = preload("res://Scripts/Nivel/residuo.gd").new()
		visual_residuo.set("tipo",residuo_tipo)
		add_child(visual_residuo)
		visual_residuo.remove_from_group("interactuable")
		visual_residuo.remove_from_group("residuo")
	visual_residuo.show()
	global_position = apoyo_material
	visual_residuo.global_position = apoyo_material
	visual.hide()
	if punto_debil != null: punto_debil.hide()

func completo() -> bool:
	return estado >= secuencia().size() and not secuencia().is_empty()

func nombre_jugable() -> String:
	match tipo:
		"residuo", "residuo_limpio", "residuo_escudo": return "Residuo contaminante"
		"fauna": return "Fauna atrapada"
		"barco": return "Barco contaminante"
		"submarino": return "Submarino contaminante"
		"brazo": return "Tentáculo cubierto de plástico"
		"nucleo_agua": return "Núcleo plástico"
		"hielo": return "Cruce de hielo"
		"vuelo": return "Plataforma de vuelo"
		"nodo": return "Nodo atmosférico"
		"escudo": return "Escudo atmosférico"
		"vegetacion": return "Parcela de reforestación"
		"smog": return "Nube de smog"
		"agua": return "Instalación de filtración" if MUNDO == 5 else "Agua contaminada"
		"emisor": return "Emisor contaminante"
		"volador": return "Enemigo volador"
		"solar": return "Núcleo de Solaris"
		_: return "Objetivo ambiental"

func modo_requerido() -> String:
	if tipo == "hielo":
		return "Botas"
	if tipo == "vuelo":
		return "Vuelo"
	if completo():
		return ""
	return String(secuencia()[estado])

func apuntable() -> bool:
	if modo_requerido() in ["Recoger", "Clasificar", "Botas"]: return false
	return (habilitado or completo() and tipo == "hielo") and (not permiso.is_valid() or bool(permiso.call(self))) and tipo != "vuelo" and (not completo() or tipo == "hielo") and (tipo != "submarino" or superficie)

func punto_de_mira() -> Vector3:
	return global_position + Vector3.UP * forma.position.y

func id_material() -> String:
	var nivel: Node = get_parent().get_parent().get_parent()
	return String(nivel.call("id_nivel")) + "/material/" + codigo

func _entregar_material(actor: Node) -> bool:
	if residuo_tipo.is_empty():
		return true
	if not actor.call("agregar_residuo", residuo_tipo, id_material()):
		return false
	return true

func recibir_modo(modo: String, actor: Node) -> Dictionary:
	if not apuntable() or (permiso.is_valid() and not bool(permiso.call(self))):
		return {"ok":false, "texto":"Completa primero los objetivos de esta fase."}
	if modo != modo_requerido():
		return {"ok":false, "texto":"Usa " + modo_requerido() + "."}
	var es_recogida: bool = modo == "Red" and not residuo_tipo.is_empty() and (estado == secuencia().size() - 1 or String(secuencia()[-1]) == "Clasificar" and estado == secuencia().size() - 2)
	if es_recogida and not _entregar_material(actor):
		return {"ok":false, "texto":"Inventario lleno. Clasifica antes de recoger."}
	estado += 1
	pulso_visual = 0.22
	advertencia = false
	ataque = intervalo
	refrescar()
	cambiado.emit(self)
	Sonidos.reproducir("foco_limpio" if completo() else "impacto", -5.0)
	return {"ok":true, "texto":"¡Objetivo recuperado!" if completo() else "Siguiente acción: " + modo_requerido()}

func clasificar_material(id: String) -> void:
	if modo_requerido() == "Clasificar" and id == id_material():
		estado += 1
		refrescar()
		cambiado.emit(self)

func puede_interactuar(_actor: Node) -> bool:
	return (tipo == "vuelo" or modo_requerido() == "Recoger") and (habilitado or completo()) and (not permiso.is_valid() or bool(permiso.call(self))) and (tipo == "vuelo" or not completo())

func texto_interaccion(actor: Node) -> String:
	if tipo == "vuelo": return "Volar a la plataforma (30 de energía)"
	return "Inventario lleno: clasifica y regresa" if bool(actor.call("inventario_lleno")) else "Recoger " + CatalogoResiduos.nombre_de(residuo_tipo)

func resaltar(activo: bool) -> void:
	if is_instance_valid(visual_residuo): visual_residuo.call("resaltar", activo)

func interactuar(actor: Node) -> void:
	if not puede_interactuar(actor): return
	if tipo == "vuelo":
		actor.call("iniciar_vuelo", destino, _al_aterrizar)
	elif _entregar_material(actor):
		estado += 1
		refrescar()
		cambiado.emit(self)
		Sonidos.reproducir("recoger")
	else:
		actor.emit_signal("mensaje", "Inventario lleno. El residuo permanece aquí.")

func _al_aterrizar() -> void:
	estado = 1
	refrescar()
	if not transito:
		cambiado.emit(self)

func restaurar(nuevo: int) -> void:
	estado = clampi(nuevo, 0, secuencia().size())
	superficie = true
	advertencia = false
	ataque = intervalo
	position = punto_base
	if tipo == "hielo":
		hielo_t = 0.0
	refrescar()

func establecer_fase(activo: bool) -> void:
	habilitado = activo or transito
	refrescar()

func refrescar() -> void:
	if visual == null:
		return
	if recoleccion_preparada: _mostrar_material()
	visual.visible = not preparando_material()
	visible = true # Los sectores futuros se ven, pero no aceptan herramientas ni atacan antes de su fase.
	if punto_debil != null:
		punto_debil.visible = habilitado and not completo() and modo_requerido() != "Clasificar"
		mat_debil.albedo_color = Color(0.20, 0.95, 1.0) if estado > 0 else Color(1, 0.32, 0.09)
		mat_debil.emission = mat_debil.albedo_color
	if anillo != null:
		anillo.hide()
	if tipo != "hielo":
		forma.set_deferred("disabled", not habilitado or completo() or modo_requerido() in ["Recoger", "Clasificar"])
		var caja: BoxShape3D = forma.shape as BoxShape3D
		if caja != null:
			caja.size = Vector3(0.65,0.65,0.65) if preparando_material() else Vector3(maxf(0.7,tamano.x),maxf(0.65,tamano.y),maxf(0.7,tamano.z))
			forma.position.y = caja.size.y * 0.5
		var cuerpo := forma.get_parent() as CollisionObject3D
		cuerpo.set_deferred("collision_layer", 3 if tipo in ["barco", "submarino", "emisor", "escudo", "solar", "nodo", "brazo"] else 2)
	for h in visual.get_children():
		visual.remove_child(h)
		h.queue_free()
	visual.rotation = Vector3.ZERO
	var escena: PackedScene = modelo_restaurado if completo() and modelo_restaurado != null else modelo
	if preparando_material():
		pass
	elif visual_integrado:
		pass # La geometría pertenece al jefe original; este nodo conserva interacción.
	elif escena != null and (not completo() or modelo_restaurado != null or tipo in ["hielo", "vuelo"]):
		VISUAL.instalar(visual, escena, tamano)
	elif not completo():
		_caja(visual, tamano * 0.8, Color.GOLD if tipo == "solar" else Color.SLATE_GRAY, Vector3.UP * tamano.y * 0.4)
	# Los generadores luminosos y sus campos no necesitan duplicar sus superficies en el mapa de sombras.
	if MUNDO == 5 and tipo in ["nodo","escudo"]:
		for pieza in visual.find_children("*","MeshInstance3D",true,false):
			(pieza as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rotulo.modulate = Color.GREEN_YELLOW if completo() else Color.WHITE
	rotulo.text = nombre_jugable() + " · " + ("Restaurado" if completo() else modo_requerido())
	if tipo == "hielo":
		forma.set_deferred("disabled", true)
		rotulo.text = "Ruta de botas criogénicas"
	elif tipo == "vuelo":
		rotulo.text = "Plataforma de vuelo · E"
	elif modo_requerido() == "Clasificar":
		rotulo.text = "Clasifica el material en la estación"
	if completo() and modelo_restaurado == null and tipo not in ["hielo","vuelo"]:
		rotulo.hide()
	else:
		rotulo.show()

func _caja(padre: Node3D, medidas: Vector3, color: Color, punto: Vector3) -> void:
	var mesh := BoxMesh.new()
	mesh.size = medidas
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mesh.material = mat
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = punto
	padre.add_child(mi)

func _crear_punto_debil() -> void:
	punto_debil = MeshInstance3D.new()
	var m := SphereMesh.new()
	m.radius = 0.23
	m.height = 0.46
	m.radial_segments = 8
	m.rings = 4
	mat_debil = StandardMaterial3D.new()
	mat_debil.albedo_color = Color(1, 0.32, 0.09)
	mat_debil.emission_enabled = true
	mat_debil.emission = mat_debil.albedo_color
	mat_debil.emission_energy_multiplier = 0.8
	m.material = mat_debil
	punto_debil.mesh = m
	punto_debil.position = Vector3(0, maxf(0.4, tamano.y * 0.7), tamano.z * 0.5 + 0.05)
	add_child(punto_debil)

func _crear_aviso() -> void:
	anillo = MeshInstance3D.new()
	var m := CylinderMesh.new()
	m.top_radius = radio_ataque
	m.bottom_radius = radio_ataque
	m.height = 0.025
	var mat := StandardMaterial3D.new()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(1.0, 0.27, 0.06, 0.30)
	m.material = mat
	anillo.mesh = m
	add_child(anillo)
	anillo.top_level = true
	anillo.hide()

func _physics_process(delta: float) -> void:
	if tipo == "hielo" and jugador != null and not completo() and jugador.global_position.distance_to(global_position + centro_hielo) < 3.0:
		estado = 1
		refrescar()
		cambiado.emit(self)
	if jugador != null:
		rotulo.visible = habilitado and not completo() and not bool(jugador.get("bloqueado")) and (advertencia or jugador.global_position.distance_to(global_position) < 7.0)
	_actualizar_proyectiles(delta)
	if punto_debil != null:
		pulso_visual = maxf(0.0, pulso_visual - delta)
		punto_debil.scale = Vector3.ONE * (1.0 + 0.14 * sin(Time.get_ticks_msec() * 0.008) + pulso_visual)
		if permiso.is_valid():
			punto_debil.visible = habilitado and not completo() and modo_requerido() != "Clasificar" and bool(permiso.call(self))
	if not habilitado or completo() or preparando_material() or not amenaza or jugador == null or bool(jugador.get("muerto")) or bool(jugador.get("bloqueado")) or (permiso.is_valid() and not bool(permiso.call(self))):
		if anillo != null:
			anillo.hide()
		advertencia = false
		ataque = intervalo
		return
	tiempo += delta
	if not advertencia:
		if tipo in ["barco", "volador"]:
			position.x = punto_base.x + sin(tiempo * 0.8) * amplitud
			visual.rotation.y = sin(tiempo * 0.8 + PI * 0.5) * 0.22
			if tipo == "volador":
				position.y = punto_base.y + sin(tiempo * 2.1) * 0.22
				visual.rotation.z = sin(tiempo * 1.6) * 0.10
		elif tipo == "submarino":
			# Emerge durante una ventana de 3 segundos; se sumerge y no puede recibir herramientas.
			superficie = fmod(tiempo, 6.0) < 3.0
			position.y = move_toward(position.y, punto_base.y if superficie else punto_base.y - 1.4, delta * 2.6)
			forma.set_deferred("disabled", not superficie)
			rotulo.text = nombre_jugable() + " · " + modo_requerido() if superficie else nombre_jugable() + " · Espera a que emerja"
		elif tipo == "brazo":
			visual.rotation.z = sin(tiempo * 3.5) * 0.18
	if (jugador.global_position.distance_to(global_position) > 12.0 or bool(jugador.get("volando"))) and not advertencia:
		return
	ataque -= delta
	if ataque <= 1.2 and not advertencia:
		var director: Node = get_parent().get_parent().get_parent()
		if director.has_method("reservar_ataque") and not bool(director.call("reservar_ataque", 2.8)):
			ataque = 1.2
			return
		advertencia = true
		var jefe: Node = director.get("jefe")
		if jefe != null and tipo in ["brazo", "solar"]: jefe.call("anticipar")
		impacto_centro = jugador.global_position
		impacto_centro.y = maxf(0.03, jugador.global_position.y - 1.05)
		anillo.global_position = impacto_centro
		anillo.show()
		rotulo.text = "¡Alerta! Esquiva el pulso"
		Sonidos.reproducir("aviso_mugrin", -8.0)
	if ataque <= 0.0:
		anillo.hide()
		advertencia = false
		ataque = intervalo
		var jefe: Node = get_parent().get_parent().get_parent().get("jefe")
		if jefe != null and tipo in ["brazo", "solar"]: jefe.call("golpear")
		var d: Vector3 = jugador.global_position - impacto_centro
		if (MUNDO == 4 and tipo in ["barco", "submarino", "volador"]) or (MUNDO == 5 and tipo in ["volador", "emisor"]):
			_lanzar_residuo(impacto_centro)
		elif Vector2(d.x, d.z).length() < radio_ataque and absf(d.y) < 3.5:
			jugador.call("recibir_danio", 1, global_position, "Esquiva la zona de ataque marcada." if MUNDO == 4 else "Evita los pulsos de protección debilitada.")
		rotulo.text = nombre_jugable() + " · " + modo_requerido()
		Sonidos.reproducir("lanzamiento", -8.0)

# Proyectiles telegrafiados: destino fijo; no persiguen al jugador.
func _lanzar_residuo(destino_impacto: Vector3) -> void:
	var bola := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.38, 0.38, 0.38)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.45, 0.28, 0.15) if MUNDO == 4 else Color(0.95, 0.48, 0.12)
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mesh.material = mat
	bola.mesh = mesh
	get_tree().current_scene.add_child(bola)
	var inicio: Vector3 = global_position + Vector3.UP * 1.7
	bola.global_position = inicio
	proyectiles.append({"nodo":bola,"origen":inicio,"destino":destino_impacto + Vector3.UP * 0.8,"t":0.0})

func _actualizar_proyectiles(delta: float) -> void:
	for i in range(proyectiles.size()-1,-1,-1):
		var p: Dictionary = proyectiles[i]
		var b: Node3D = p.get("nodo") as Node3D
		if not is_instance_valid(b):
			proyectiles.remove_at(i)
			continue
		if completo() or not habilitado or jugador == null or bool(jugador.get("muerto")) or bool(jugador.get("bloqueado")):
			b.queue_free()
			proyectiles.remove_at(i)
			continue
		p["t"] = minf(1.0, float(p["t"]) + delta / 0.8)
		var origen: Vector3 = p["origen"]
		var destino_final: Vector3 = p["destino"]
		var siguiente: Vector3 = origen.lerp(destino_final,float(p["t"])) + Vector3.UP*sin(float(p["t"])*PI)*1.2
		var consulta := PhysicsRayQueryParameters3D.create(b.global_position, siguiente, 1)
		var cuerpo := forma.get_parent() as CollisionObject3D
		var actor := jugador as CollisionObject3D
		consulta.exclude = [cuerpo.get_rid(), actor.get_rid()]
		if not get_world_3d().direct_space_state.intersect_ray(consulta).is_empty():
			b.queue_free()
			proyectiles.remove_at(i)
			continue
		b.global_position = siguiente
		if b.global_position.distance_to(jugador.global_position) < 1.1:
			jugador.call("recibir_danio",1,b.global_position,"Esquiva los proyectiles señalizados.")
			b.queue_free()
			proyectiles.remove_at(i)
		elif float(p["t"]) >= 1.0:
			b.queue_free()
			proyectiles.remove_at(i)

func _exit_tree() -> void:
	for p in proyectiles:
		var b: Node = p.get("nodo") as Node
		if is_instance_valid(b):
			b.queue_free()
