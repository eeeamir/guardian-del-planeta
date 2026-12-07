extends "res://Tests/Integracion/qa_mundos45.gd"
## Partida instrumental por entradas: no modifica salud, recursos, fases ni enemigos.
var mapa := AStarGrid2D.new()
var destino: Node3D
var camino := PackedVector2Array()
var recalcular: float = 0.0
var disparo: float = 0.0
var reloj: float = 0.0
var ultimo: String = ""
var muestras: Array = []
var puntos: Array = []
var riesgos: Array = []
var paneles_ui: Array[Rect2] = []

func _ejecutar() -> void:
	print("PARTIDA: iniciando carga")
	Progreso.nueva_partida()
	for id in OS.get_cmdline_user_args():
		await _partida(id)
	get_tree().quit(0 if fallos==0 else 1)

func _partida(id: String) -> void:
	destino=null;camino.clear();recalcular=0;disparo=0;reloj=0;ultimo="";muestras.clear();puntos.clear();riesgos.clear()
	await cargar(RUTAS[(int(id[0])-4)*3+int(id[2])-1])
	await esperar(4.2)
	actor.connect("mensaje",func(s): print("JUGADOR ",s))
	for n in nivel.find_children("*","Node3D",true,false):
		if n.get_script()!=null and n.get_script().resource_path.ends_with("riesgo_ambiental.gd"): riesgos.append(n)
	print("PARTIDA: carga lista, bloqueado=",actor.get("bloqueado")," pausa=",get_tree().paused)
	if nivel.get("hud").get_node("%PanelMision").visible:
		await accion("interactuar")
	mapa.region=Rect2i(-13,-35,27,40)
	mapa.cell_size=Vector2.ONE
	mapa.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	mapa.update()
	while reloj < (420.0 if id.ends_with("-3") else 240.0) and not bool(actor.get("muerto")) and not bool(nivel.get("terminado")):
		await get_tree().process_frame
		var dt: float = get_process_delta_time()
		reloj+=dt; recalcular-=dt; disparo-=dt
		_soltar()
		var hud: Node = nivel.get("hud")
		if hud.get_node("%Clasificacion").visible:
			var inv: Array=actor.get("inventario")
			if inv.is_empty(): hud.get_node("%CerrarClasificacion").pressed.emit()
			elif disparo<=0:
				hud.get_node("%Compartimiento_"+CatalogoResiduos.categoria_de(String(inv[0]["tipo"]))).pressed.emit()
				disparo=.3
			continue
		if bool(actor.get("bloqueado")) or bool(actor.get("volando")): continue
		var guia: Node3D=nivel.call("_objetivo_guia")
		if int(actor.get("vida"))<=3:
			var curas: Array=[]
			for b in nivel.get("balizas"):
				if not bool(b.get("activa")) and int(nivel.call("_sector",b.position))==int(nivel.call("_sector",actor.position)): curas.append(b)
			if not curas.is_empty(): guia=nivel.call("mas_cercano",curas)
		if guia==null:
			if int(reloj*10)%100==0: print("SIN GUIA fase=",nivel.get("fase")," bloqueado=",actor.get("bloqueado"))
			continue
		if guia!=destino or recalcular<=0:
			destino=guia
			_construir_mapa()
			camino=_ruta(destino)
			recalcular=1.2
			var clave: String=String(destino.name)+(String(destino.call("modo_requerido")) if destino.has_method("modo_requerido") else "")
			if clave!=ultimo:
				ultimo=clave
				print("RUTA ",snappedf(reloj,.1)," ",ultimo," vida=",actor.get("vida")," hielo=",actor.get("criogenia")," posicion=",actor.position," pasos=",camino.size())
				puntos.append({"segundo":reloj,"objetivo":ultimo,"vida":actor.get("vida"),"criogenia":actor.get("criogenia")})
		if int(reloj*60)%120==0: muestras.append(Engine.get_frames_per_second())
		var peligro: Vector3=_esquiva()
		if peligro!=Vector3.ZERO:
			_mover(peligro)
			continue
		var objetivo_herramienta: bool=destino.has_method("modo_requerido") and String(destino.call("modo_requerido")) not in ["Hielo","Botas","Recoger","Vuelo","Clasificar",""]
		var cam: Camera3D=actor.get("camara")
		var en_pantalla: bool=not cam.is_position_behind(destino.global_position) and _cursor_libre(cam.unproject_position(destino.call("punto_de_mira") if objetivo_herramienta else destino.global_position))
		if objetivo_herramienta and en_pantalla and _linea(destino) and bool(destino.call("apuntable")) and actor.global_position.distance_to(destino.global_position)<7.5:
			if disparo<=0 and not bool(actor.get("accion_disparo")):
				var modo: String=destino.call("modo_requerido")
				if String(actor.get("MODOS_LOCAL")[actor.get("modo_local")])!=modo:
					await accion("cambiar_modo")
					disparo=.12
				else:
					var pos: Vector2=(actor.get("camara") as Camera3D).unproject_position(destino.call("punto_de_mira"))
					var pantalla: Vector2=get_viewport().get_final_transform()*pos
					for presionado in [true,false]:
						var clic:=InputEventMouseButton.new()
						clic.button_index=MOUSE_BUTTON_LEFT;clic.position=pantalla;clic.global_position=pantalla;clic.pressed=presionado
						Input.parse_input_event(clic)
						await get_tree().process_frame
					disparo=1.2
			continue
		if actor.get("interactuable_actual")==destino and actor.global_position.distance_to(destino.global_position)<3.1 and not objetivo_herramienta:
			if disparo<=0: await accion("interactuar");disparo=.5
			continue
		while not camino.is_empty() and Vector2(actor.position.x,actor.position.z).distance_to(camino[0])<.55: camino.remove_at(0)
		if not camino.is_empty(): _mover(Vector3(camino[0].x,actor.position.y,camino[0].y)-actor.position)
	_soltar()
	await captura(id+"_partida_resultado")
	verificar(not bool(actor.get("muerto")),id+" partida con ataques activos: supervivencia")
	verificar(bool(nivel.get("terminado")),id+" partida con entradas: salida alcanzada")
	verificar(int(nivel.call("_porcentaje_restauracion"))==100,id+" partida con entradas: 100 % de restauración")
	var f:=FileAccess.open(EVIDENCIAS+id+"_partida.json",FileAccess.WRITE)
	f.store_string(JSON.stringify({"segundos":reloj,"registros":registros,"recorrido":puntos,"renderizado":visual,"fps":muestras if visual else [],"limite":"Agente instrumental; no sustituye evaluación humana. Sin teletransporte ni recargas artificiales. En modo sin ventana no mide rendimiento gráfico."},"\t"))
	await descargar()

func _soltar() -> void:
	for a in ["mover_arriba","mover_abajo","mover_izquierda","mover_derecha"]: Input.action_release(a)

func _mover(d: Vector3) -> void:
	var cam: Camera3D=actor.get("camara")
	var x:=cam.global_basis.x;x.y=0;x=x.normalized()
	var z:=cam.global_basis.z;z.y=0;z=z.normalized()
	var entrada:=Vector2(d.dot(x),d.dot(z)).normalized()
	if entrada.x<-.1: Input.action_press("mover_izquierda",-entrada.x)
	if entrada.x>.1: Input.action_press("mover_derecha",entrada.x)
	if entrada.y<-.1: Input.action_press("mover_arriba",-entrada.y)
	if entrada.y>.1: Input.action_press("mover_abajo",entrada.y)

func _linea(n: Node3D) -> bool:
	var q:=PhysicsRayQueryParameters3D.create(actor.position+Vector3.UP*.5,n.call("punto_de_mira"),3)
	q.exclude=[actor.get_rid()]
	var h:=actor.get_world_3d().direct_space_state.intersect_ray(q)
	var col: Node=h.get("collider")
	return col!=null and (col==n or n.is_ancestor_of(col))

func _construir_mapa() -> void:
	paneles_ui.clear()
	for control in nivel.get("hud").find_children("*","Control",true,false):
		if control.is_visible_in_tree() and control.mouse_filter==Control.MOUSE_FILTER_STOP:paneles_ui.append(control.get_global_rect())
	var espacio:=actor.get_world_3d().direct_space_state
	# Match the whole character capsule, including low coastal borders at foot height.
	var forma:=CapsuleShape3D.new();forma.radius=.55;forma.height=1.65
	var consulta:=PhysicsShapeQueryParameters3D.new();consulta.shape=forma;consulta.collision_mask=1;consulta.exclude=[actor.get_rid()]
	for x in range(-13,14):
		for z in range(-35,5):
			var p:=Vector3(x,.94,z)
			var q:=PhysicsRayQueryParameters3D.create(p+Vector3.UP,p-Vector3.UP*1.8,1);q.exclude=[actor.get_rid()]
			var hit:=espacio.intersect_ray(q)
			var suelo: bool=not hit.is_empty() and (hit["position"] as Vector3).y<.3
			consulta.transform=Transform3D(Basis.IDENTITY,p)
			var bloqueado: bool=not espacio.intersect_shape(consulta,1).is_empty()
			var agua: bool=int(nivel.get("MUNDO"))==4 and bool(nivel.call("puede_congelar_agua",p)) and float(actor.get("criogenia"))>=3
			mapa.set_point_solid(Vector2i(x,z),bloqueado or not(suelo or agua))
			mapa.set_point_weight_scale(Vector2i(x,z),1.0 if suelo else 3.5)

func _ruta(n: Node3D) -> PackedVector2Array:
	var desde:=Vector2i(roundi(actor.position.x),roundi(actor.position.z))
	if not mapa.is_in_boundsv(desde): return PackedVector2Array()
	mapa.set_point_solid(desde,false)
	var centro:=Vector2i(roundi(n.position.x),roundi(n.position.z))
	var mejores:=PackedVector2Array();var costo: float=INF
	var herramienta: bool=n.has_method("modo_requerido") and String(n.call("modo_requerido")) not in ["Hielo","Botas","Recoger","Vuelo","Clasificar",""]
	var recogible: bool=n.is_in_group("ecodato") or n==nivel.get("salida")
	var radio: int=5 if herramienta else (1 if recogible else 3)
	for x in range(centro.x-radio,centro.x+radio+1):
		for z in range(centro.y-radio,centro.y+radio+1):
			var hasta:=Vector2i(x,z)
			if not mapa.is_in_boundsv(hasta) or mapa.is_point_solid(hasta): continue
			if Vector2(x,z).distance_to(Vector2(n.position.x,n.position.z))>(5.5 if herramienta else (.7 if recogible else 2.8)): continue
			if herramienta:
				var cam: Camera3D=actor.get("camara")
				var simulado: Vector3=n.call("punto_de_mira")+actor.position-Vector3(x,actor.position.y,z)
				if cam.is_position_behind(simulado) or not _cursor_libre(cam.unproject_position(simulado),64):continue
				var q:=PhysicsRayQueryParameters3D.create(Vector3(x,1.35,z),n.call("punto_de_mira"),3)
				q.exclude=[actor.get_rid()]
				var h:=actor.get_world_3d().direct_space_state.intersect_ray(q)
				var c: Node=h.get("collider")
				if c==null or not(c==n or n.is_ancestor_of(c)): continue
			var ruta:=mapa.get_point_path(desde,hasta)
			if ruta.is_empty(): continue
			var valor: float=ruta.size()+Vector2(x,z).distance_to(Vector2(n.position.x,n.position.z))*.05
			if valor<costo: costo=valor;mejores=ruta
	if mejores.is_empty():
		var texto: String=""
		for z in range(-35,5):
			for x in range(-13,14):texto+="X" if mapa.is_point_solid(Vector2i(x,z)) else "."
			texto+="\n"
		FileAccess.open(EVIDENCIAS+"navegacion_"+String(n.name)+".txt",FileAccess.WRITE).store_string("Desde "+str(desde)+" hasta "+str(centro)+"\n"+texto)
	return mejores

func _cursor_libre(p: Vector2, margen: float=8.0) -> bool:
	if not get_viewport().get_visible_rect().grow(-45-margen).has_point(p):return false
	for rect in paneles_ui:
		if rect.grow(margen).has_point(p):return false
	return true

func _esquiva() -> Vector3:
	var zonas: Array=[]
	for o in nivel.get("objetivos"):
		if bool(o.get("advertencia")): zonas.append([o.get("impacto_centro"),float(o.get("radio_ataque"))+.7])
		if o.is_in_group("enemigo_auxiliar") and String(o.get("etapa"))=="aviso": zonas.append([o.get("objetivo_fijado"),2.8])
	for r in riesgos:
		if bool(r.get("preparando")): zonas.append([r.get("fijado"),float(r.get("radio"))+.7])
	var dentro: bool=false
	for zona in zonas:
		if Vector2(actor.position.x,actor.position.z).distance_to(Vector2(zona[0].x,zona[0].z))<zona[1]: dentro=true
	if not dentro: return Vector3.ZERO
	for longitud in [3.0,4.5,5.5]:
		for dir in [Vector3.RIGHT,Vector3.LEFT,Vector3.FORWARD,Vector3.BACK]:
			var p: Vector3=actor.position+dir*longitud
			var celda:=Vector2i(roundi(p.x),roundi(p.z))
			if not mapa.is_in_boundsv(celda) or mapa.is_point_solid(celda): continue
			var seguro: bool=true
			for zona in zonas:
				if Vector2(p.x,p.z).distance_to(Vector2(zona[0].x,zona[0].z))<zona[1]:seguro=false
			if seguro: return dir
	return Vector3.ZERO
