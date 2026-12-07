extends "res://Scripts/Sistemas/Avanzados/objetivo.gd"
## IA de estados de la misma familia que Mugrín: patrulla, aviso, ejecución,
## recuperación y neutralización. Conserva inventario, modos, XP y checkpoint.
@export_enum("costero","marino","aereo","tormenta") var familia: String = "costero"
@export var herramientas: PackedStringArray = ["Limpieza","Limpieza"]
var etapa: String = "patrulla"
var reloj_ia: float = 0.0
var reloj_pose: float = 0.0
var enfriamiento: float = 2.5
var objetivo_fijado: Vector3
var origen_ataque: Vector3
var rumbo_ataque: Vector3
var golpe_dado: bool = false
var segunda_bala: float = -1.0
var articuladas: Array[Dictionary] = []
var neutralizado_animado: bool = false
var viga: MeshInstance3D
var nivel_aux: Node

func secuencia_original() -> Array:
	return Array(herramientas)

func secuencia() -> Array:
	if not pasos_actuales.is_empty(): return pasos_actuales
	var pasos: Array = ["Estabilizador", "Limpieza"] if MUNDO == 5 and "Estabilizador" in herramientas else ["Limpieza", "Limpieza"]
	if not residuo_tipo.is_empty(): pasos.append("Red" if recogida_marina else "Recoger")
	pasos_actuales = pasos
	return pasos_actuales

func nombre_jugable() -> String:
	return {"costero":"Cangrejo de chatarra","marino":"Dron contaminante marino","aereo":"Dron atmosférico","tormenta":"Dron de tormenta"}.get(familia,"Contaminante")
func _ready() -> void:
	nivel_aux = get_parent().get_parent().get_parent()
	MUNDO = int(nivel_aux.get("MUNDO"))
	super._ready()
	amenaza = true
	_crear_aviso()
	add_to_group("enemigo_auxiliar")
	enfriamiento = 2.0 + float(abs(hash(codigo))%13)*0.09

func refrescar() -> void:
	if visual == null: return
	if preparando_material():
		if not neutralizado_animado and not visual.get_children().is_empty():
			neutralizado_animado = true
			var restos := visual.duplicate() as Node3D
			add_child(restos)
			var t: Tween = create_tween()
			t.tween_property(restos,"scale",Vector3(1.2,0.15,1.2),0.45)
			t.parallel().tween_property(restos,"rotation:z",0.35,0.45)
			t.tween_callback(restos.queue_free)
		super.refrescar()
		forma.set_deferred("disabled",modo_requerido() != "Red")
		return
	if completo():
		forma.set_deferred("disabled",true)
		rotulo.hide()
		if anillo != null: anillo.hide()
		if not neutralizado_animado:
			neutralizado_animado = true
			etapa = "neutralizado"
			var t := create_tween().set_trans(Tween.TRANS_QUAD)
			t.tween_property(visual,"position:y",0.22,0.18)
			t.parallel().tween_property(visual,"rotation:z",0.22,0.18)
			t.tween_property(visual,"scale",Vector3(1.15,0.12,1.15),0.45)
			t.parallel().tween_property(visual,"position:y",0.0,0.45)
			t.tween_callback(visual.hide)
		return
	super.refrescar()
	neutralizado_animado = false
	articuladas.clear()
	for nodo in visual.find_children("*","Node3D",true,false):
		if String(nodo.name).begins_with("Pata_") or String(nodo.name).begins_with("Pinza_") or String(nodo.name).begins_with("Ala_"):
			articuladas.append({"nodo":nodo,"base":nodo.rotation})
	(forma.get_parent() as CollisionObject3D).set_deferred("collision_layer",3)

func recibir_modo(modo: String,actor: Node) -> Dictionary:
	var r: Dictionary = super.recibir_modo(modo,actor)
	if bool(r.get("ok",false)) and not completo():
		etapa = "danio"
		reloj_ia = 0.45
		visual.scale = Vector3(1.15,0.82,1.15)
		if anillo != null: anillo.hide()
	return r

func _physics_process(delta: float) -> void:
	_actualizar_proyectiles(delta)
	if jugador == null or visual == null: return
	rotulo.visible = habilitado and not completo() and not bool(jugador.get("bloqueado")) and global_position.distance_to(jugador.global_position)<6.0
	if completo() or preparando_material() or not habilitado or not amenaza or bool(jugador.get("muerto")) or bool(jugador.get("bloqueado")) or (permiso.is_valid() and not bool(permiso.call(self))):
		if anillo != null: anillo.hide()
		if viga != null: viga.hide()
		if not completo():
			etapa="patrulla"
			enfriamiento=maxf(enfriamiento,2.5)
			segunda_bala=-1.0
		return
	reloj_pose += delta
	var d: Vector3 = jugador.global_position-global_position
	var distancia: float = Vector2(d.x,d.z).length()
	if familia != "costero": position.y = punto_base.y + sin(reloj_pose*2.2)*0.18
	visual.scale = visual.scale.lerp(Vector3.ONE,minf(1.0,delta*7))
	visual.position.y = sin(reloj_pose*3.0)*0.025 if familia=="costero" else sin(reloj_pose*1.7)*0.055
	for i in range(articuladas.size()):
		var a: Dictionary = articuladas[i]
		var movimiento: float = sin(reloj_pose*(7.0 if etapa=="patrulla" else 3.0)+i*PI)*0.20
		(a["nodo"] as Node3D).rotation = a["base"]+Vector3(movimiento,0,(0.25 if etapa=="aviso" else 0.06)*sin(reloj_pose*2+i))
	if distancia<10.0: visual.rotation.y = lerp_angle(visual.rotation.y,atan2(d.x,d.z),minf(1.0,delta*4))
	if segunda_bala>=0:
		segunda_bala-=delta
		if segunda_bala<0: _lanzar_residuo(objetivo_fijado)
	match etapa:
		"patrulla":
			var destino := Vector3(punto_base.x+sin(reloj_pose*.8)*amplitud,position.y,punto_base.z+sin(reloj_pose*.45)*.45)
			var q := PhysicsRayQueryParameters3D.create(global_position+Vector3.UP*.5,destino+Vector3.UP*.5,1)
			q.exclude=[(forma.get_parent() as CollisionObject3D).get_rid()]
			if get_world_3d().direct_space_state.intersect_ray(q).is_empty(): position = position.move_toward(destino,delta*1.6)
			enfriamiento-=delta
			if distancia < 9 and enfriamiento<=0 and not bool(jugador.get("volando")):
				if bool(nivel_aux.call("reservar_ataque",3.2 if familia=="tormenta" else 2.7)):
					etapa="aviso";reloj_ia=1.35;golpe_dado=false
					objetivo_fijado=jugador.global_position;objetivo_fijado.y=.05
					origen_ataque=global_position;rumbo_ataque=(objetivo_fijado-global_position);rumbo_ataque.y=0;rumbo_ataque=rumbo_ataque.normalized()
					anillo.global_position=objetivo_fijado;anillo.scale=Vector3.ONE*(0.42 if familia=="costero" else 0.65);anillo.show()
					if familia=="tormenta": _preparar_viga()
					Sonidos.reproducir("aviso_mugrin",-12)
		"aviso":
			reloj_ia-=delta
			visual.rotation.z=sin(reloj_pose*24)*.06
			if reloj_ia<=0:
				etapa="ataque";reloj_ia=.65;anillo.hide()
				if familia in ["aereo","marino"]:
					_lanzar_residuo(objetivo_fijado)
					if familia=="marino": segunda_bala=.32
				if familia=="tormenta": _golpe_lineal()
		"ataque":
			reloj_ia-=delta
			if familia=="costero":
				var final := origen_ataque+rumbo_ataque*minf(4.5,origen_ataque.distance_to(objetivo_fijado))
				position=position.move_toward(final,delta*6.5)
				if not golpe_dado and Vector2(d.x,d.z).length()<1.25 and absf(d.y)<1.8:
					golpe_dado=true;jugador.call("recibir_danio",1,global_position,"Esquiva lateralmente la embestida.")
			if reloj_ia<=0:
				etapa="recuperacion";reloj_ia=1.4
				if viga!=null: viga.hide()
		"recuperacion", "danio":
			reloj_ia-=delta;visual.rotation.z=lerpf(visual.rotation.z,0,delta*5)
			if reloj_ia<=0: etapa="patrulla";enfriamiento=intervalo-2.0

func _preparar_viga() -> void:
	if viga==null:
		viga=MeshInstance3D.new();var m:=BoxMesh.new();m.size=Vector3(1.7,.025,8)
		var mat:=StandardMaterial3D.new();mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED;mat.albedo_color=Color(1,.55,.13,.32);mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA;m.material=mat;viga.mesh=m;add_child(viga);viga.top_level=true;viga.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	viga.global_position=origen_ataque+rumbo_ataque*4;viga.global_position.y=.05
	viga.look_at(viga.global_position+rumbo_ataque);viga.show()
func _golpe_lineal() -> void:
	var p: Vector3 = jugador.global_position-origen_ataque
	var longitud: float=clampf(Vector2(p.x,p.z).dot(Vector2(rumbo_ataque.x,rumbo_ataque.z)),0,8)
	var lateral: Vector3=p-rumbo_ataque*longitud
	if Vector2(lateral.x,lateral.z).length()<.85 and absf(p.y)<3:
		jugador.call("recibir_danio",1,origen_ataque,"Sal de la franja marcada antes del pulso.")
