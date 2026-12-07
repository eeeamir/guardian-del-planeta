extends Node3D
const VISUAL = preload("res://Scripts/Sistemas/visual_ajustable.gd")
var MUNDO: int = 4
const SECUENCIAS: Dictionary = {
	"residuo": ["Red"], "residuo_limpio": ["Limpieza", "Red"], "brazo": ["Red", "Red"],
	"fauna": ["Red"], "barco": ["Red", "Desarmador"], "submarino": ["Red", "Desarmador"],
	"nucleo_agua": ["Red", "Clasificar"], "hielo": ["Hielo"],
	"nodo": ["Estabilizador"], "escudo": ["Estabilizador", "Estabilizador"],
	"vegetacion": ["Sembrador", "Riego"], "smog": ["Purificador"],
	"agua": ["Red"], "emisor": ["Purificador", "Desarmador"], "volador": ["Estabilizador", "Desarmador"],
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
		_crear_hielo()
	if tipo in ["vuelo", "hielo"]:
		add_to_group("interactuable")
	if amenaza:
		_crear_aviso()
	if tipo in ["brazo", "nucleo_agua", "solar", "nodo", "escudo"]:
		_crear_punto_debil()
	habilitado = transito
	refrescar()

func secuencia() -> Array:
	return SECUENCIAS.get(tipo, [])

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
		"agua": return "Agua contaminada"
		"emisor": return "Emisor contaminante"
		"volador": return "Enemigo volador"
		"solar": return "Núcleo de Solaris"
		_: return "Objetivo ambiental"

func modo_requerido() -> String:
	if tipo == "hielo":
		return "Hielo"
	if tipo == "vuelo":
		return "Vuelo"
	if completo():
		return ""
	return String(secuencia()[estado])

func apuntable() -> bool:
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
	if tipo == "hielo":
		hielo_t = duracion_hielo
		hielo_col.set_deferred("disabled", false)
		hielo_visual.show()
		estado = 1
		refrescar()
		cambiado.emit(self)
		return {"ok":true, "texto":"Ruta de hielo activa durante %d s. Puedes renovarla." % int(duracion_hielo)}
	var es_recogida: bool = modo == "Red" and not residuo_tipo.is_empty() and (estado == secuencia().size() - 1 or String(secuencia()[-1]) == "Clasificar" and estado == secuencia().size() - 2)
	if es_recogida and not _entregar_material(actor):
		return {"ok":false, "texto":"Inventario lleno. Clasifica antes de recoger."}
	if modo != "Red" and not residuo_tipo.is_empty() and estado == secuencia().size() - 1:
		if not _entregar_material(actor):
			return {"ok":false, "texto":"Libera un espacio del inventario antes de desactivar."}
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
	return tipo in ["vuelo", "hielo"] and (habilitado or completo()) and (not permiso.is_valid() or bool(permiso.call(self)))

func texto_interaccion(_actor: Node) -> String:
	return "Crear o renovar hielo (15 suministros)" if tipo == "hielo" else "Volar a la plataforma (30 de energía)"

func resaltar(_activo: bool) -> void:
	pass

func interactuar(actor: Node) -> void:
	if not puede_interactuar(actor):
		return
	if tipo == "hielo":
		if float(actor.get("criogenia")) < 15.0:
			actor.emit_signal("mensaje","Necesitas suministros criogénicos.")
			return
		var resultado: Dictionary = recibir_modo("Hielo", actor)
		if bool(resultado.get("ok",false)):
			actor.set("criogenia", maxf(0.0,float(actor.get("criogenia"))-15.0))
		actor.emit_signal("mensaje",String(resultado.get("texto","")))
	else:
		actor.call("iniciar_vuelo", destino, _al_aterrizar)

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
		hielo_visual.hide()
		hielo_col.set_deferred("disabled", true)
	refrescar()

func establecer_fase(activo: bool) -> void:
	habilitado = activo or transito
	refrescar()

func refrescar() -> void:
	if visual == null:
		return
	visible = true # Los sectores futuros se ven, pero no aceptan herramientas ni atacan antes de su fase.
	if punto_debil != null:
		punto_debil.visible = habilitado and not completo() and modo_requerido() != "Clasificar"
		mat_debil.albedo_color = Color(0.20, 0.95, 1.0) if estado > 0 else Color(1, 0.32, 0.09)
		mat_debil.emission = mat_debil.albedo_color
	if anillo != null:
		anillo.hide()
	if tipo != "hielo":
		forma.set_deferred("disabled", not habilitado or completo() or modo_requerido() == "Clasificar")
		var cuerpo := forma.get_parent() as CollisionObject3D
		cuerpo.set_deferred("collision_layer", 3 if tipo in ["barco", "submarino", "emisor", "escudo", "solar", "nodo", "brazo"] else 2)
	for h in visual.get_children():
		visual.remove_child(h)
		h.queue_free()
	visual.rotation = Vector3.ZERO
	var escena: PackedScene = modelo_restaurado if completo() and modelo_restaurado != null else modelo
	if visual_integrado:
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
		forma.set_deferred("disabled", not visible)
		rotulo.text = "Ruta de hielo · Hielo"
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

func _crear_hielo() -> void:
	placa = StaticBody3D.new()
	add_child(placa)
	placa.position = centro_hielo
	hielo_col = CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(4.5, 0.28, longitud_hielo)
	hielo_col.shape = shape
	hielo_col.disabled = true
	placa.add_child(hielo_col)
	placa.add_to_group("no_transparentar")
	hielo_visual = Node3D.new()
	placa.add_child(hielo_visual)
	_caja(hielo_visual, shape.size, Color(0.48, 0.85, 0.97, 1.0), Vector3.ZERO)
	var f := load("res://Assets/Mundo 4/Pisos modulares/N16_Hielo_temporal.fbx") as PackedScene
	if f != null:
		var piv: Node3D = VISUAL.instalar(hielo_visual, f, Vector3(4.5, 0.15, longitud_hielo))
		VISUAL.ajustar(piv, Vector3(4.5, 0.15, longitud_hielo), false, true)
	hielo_visual.hide()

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
	if jugador != null:
		rotulo.visible = habilitado and not completo() and not bool(jugador.get("bloqueado")) and (advertencia or jugador.global_position.distance_to(global_position) < 7.0)
	_actualizar_proyectiles(delta)
	if punto_debil != null:
		pulso_visual = maxf(0.0, pulso_visual - delta)
		punto_debil.scale = Vector3.ONE * (1.0 + 0.14 * sin(Time.get_ticks_msec() * 0.008) + pulso_visual)
		if permiso.is_valid():
			punto_debil.visible = habilitado and not completo() and modo_requerido() != "Clasificar" and bool(permiso.call(self))
	if tipo == "hielo" and hielo_t > 0.0 and (jugador == null or not bool(jugador.get("bloqueado"))):
		hielo_t = maxf(0.0, hielo_t - delta)
		rotulo.text = ("¡Hielo por derretirse! %d s" if hielo_t <= 5.0 else "Hielo: %d s · renovar") % ceili(hielo_t)
		if hielo_t <= 0.0:
			hielo_col.set_deferred("disabled", true)
			hielo_visual.hide()
			rotulo.text = "Hielo derretido · vuelve a congelar"
	if not habilitado or completo() or not amenaza or jugador == null or bool(jugador.get("muerto")) or bool(jugador.get("bloqueado")) or (permiso.is_valid() and not bool(permiso.call(self))):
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
