extends Node
## Pruebas de contratos, escenarios preparados y carga; no simulan una partida humana.
const RUTAS: Array[String] = [
	"res://Scenes/Mundo1/nivel_1_comunidad.tscn", "res://Scenes/Mundo1/nivel_2_aire.tscn", "res://Scenes/Mundo1/nivel_3_rey_basuron.tscn",
	"res://Scenes/Mundo2/nivel_1_raices.tscn", "res://Scenes/Mundo2/nivel_2_incendios.tscn", "res://Scenes/Mundo2/nivel_3_tronchador.tscn",
	"res://Scenes/Mundo3/nivel_3_1_ciudad_humo.tscn", "res://Scenes/Mundo3/nivel_3_2_filtros.tscn", "res://Scenes/Mundo3/nivel_3_3_senor_smog.tscn",
	"res://Scenes/Mundo4/nivel_1_costa.tscn", "res://Scenes/Mundo4/nivel_2_amenazas.tscn", "res://Scenes/Mundo4/nivel_3_kraken.tscn",
	"res://Scenes/Mundo5/nivel_1_vuelo.tscn", "res://Scenes/Mundo5/nivel_2_escudos.tscn", "res://Scenes/Mundo5/nivel_3_solaris.tscn"]
var fallos: int = 0
var pruebas: int = 0
var resultados: Array = []

func verificar(ok: bool, texto: String) -> void:
	pruebas += 1
	if not ok: fallos += 1
	print(("PASS | " if ok else "FAIL | ") + texto)
	resultados.append({"caso":texto, "aprobado":ok})

func _ready() -> void:
	if not String(ProjectSettings.get_setting("application/config/custom_user_dir", "")).begins_with("GuardianCodexQA/"):
		get_tree().quit(2)
		return
	call_deferred("ejecutar")

func probar_geometria() -> void:
	for mundo in [4,5]:
		var modelo: Node3D = load("res://Scenes/Mundo%d/jefe_visual.tscn" % mundo).instantiate()
		get_tree().root.add_child(modelo)
		var mallas: Array = modelo.find_children("*","MeshInstance3D",true,false)
		var triangulos: int = 0
		for malla in mallas:
			for i in range(malla.mesh.get_surface_count()): triangulos += malla.mesh.surface_get_array_index_len(i)/3 if malla.mesh.surface_get_array_index_len(i)>0 else malla.mesh.surface_get_array_len(i)/3
		var reduccion: int = preload("res://Scripts/Sistemas/Render/superficies_cubicas.gd").aplicar(modelo)
		var despues: int = 0
		for malla in mallas:
			for i in range(malla.mesh.get_surface_count()): despues += malla.mesh.surface_get_array_index_len(i)/3 if malla.mesh.surface_get_array_index_len(i)>0 else malla.mesh.surface_get_array_len(i)/3
		verificar(despues==triangulos,"M"+str(mundo)+" optimización conserva todos los triángulos")
		verificar(reduccion>0,"M"+str(mundo)+" superficies reducidas: "+str(reduccion))
		modelo.free()

func ejecutar() -> void:
	probar_geometria()
	Progreso.nueva_partida()
	verificar(Progreso.nivel_desbloqueado("1-1"), "partida nueva abre 1.1")
	for i in range(1,15):
		var id: String = "%d-%d" % [i/3+1, i%3+1]
		verificar(not Progreso.nivel_desbloqueado(id), "partida nueva bloquea " + id)
	Progreso.dar_xp("qa/xp",99999)
	verificar(not Progreso.nivel_desbloqueado("1-2"), "XP no salta objetivos")
	for i in range(15):
		var id: String = "%d-%d" % [i/3+1, i%3+1]
		verificar(Progreso.nivel_desbloqueado(id), "avance secuencial " + id)
		Progreso.registrar_resultado(id,[true,false,false],60,{})
	Progreso.cargar()
	verificar(Progreso.nivel_desbloqueado("5-3"), "progresión persiste tras recarga")
	for i in range(RUTAS.size()):
		print("CARGA ", RUTAS[i])
		var escena := load(RUTAS[i]) as PackedScene
		verificar(escena != null, "recurso " + RUTAS[i])
		if escena == null: continue
		var nivel: Node3D = escena.instantiate()
		get_tree().root.add_child(nivel)
		get_tree().current_scene = nivel
		await get_tree().process_frame
		await get_tree().physics_frame
		await get_tree().process_frame
		var actor: CharacterBody3D = nivel.get("jugador")
		var id: String = nivel.call("id_nivel")
		verificar(actor != null and int(actor.get("vida_maxima")) == 5,id+" jugador y cinco corazones")
		verificar((nivel.get("balizas") as Array).size() == 1,id+" una baliza física")
		var esperadas: Array = ["Limpieza"] if i < 3 else (["Limpieza","Sembrador"] if i < 6 else ["Limpieza","Purificador"])
		if i >= 9:
			esperadas = []
			for indice in actor.get("modos_disponibles"): esperadas.append(actor.get("MODOS_LOCAL")[indice])
		var visibles: Array = []
		var orden_ui: Array = ["Limpieza","Sembrador","Purificador","Red","Estabilizador"]
		var uniformes: bool = true
		var tarjetas: Array = nivel.get("hud").get_node("%Herramientas").get_children()
		for indice in range(tarjetas.size()):
			if tarjetas[indice].visible:
				visibles.append(orden_ui[indice])
				uniformes = uniformes and tarjetas[indice].custom_minimum_size == Vector2(112,112) and not tarjetas[indice].disabled
		esperadas.sort()
		visibles.sort()
		verificar(esperadas==visibles,id+" HUD solo muestra herramientas disponibles")
		verificar(uniformes,id+" botones de tamaño común de M1")
		nivel.get("hud").call("cerrar_mision")
		actor.set("bloqueado",true)
		actor.set_physics_process(false)
		if i in [5,8,11]: verificar(not String(nivel.call("siguiente_nivel")).is_empty() or i==11,id+" transición definida")
		if i in [6,7,8]:
			var h: Node = nivel.get("herramientas")
			verificar(h.get("obtenidas") == ["limpieza", "purificador"],id+" sin sembrador")
			h.call("restaurar",{"modo":"sembrador"})
			verificar(String(h.get("modo")) == "limpieza", id+" herramienta antigua recuperada")
		if i == 8: await probar_smog(nivel,actor)
		if i >= 9: await probar_avanzado(nivel,actor,id)
		get_tree().paused = false
		get_tree().current_scene = self
		nivel.queue_free()
		await get_tree().process_frame
		await get_tree().process_frame
	await probar_transiciones()
	var destino: String = OS.get_environment("QA_RESULT")
	if not destino.is_empty():
		var f := FileAccess.open(destino,FileAccess.WRITE)
		f.store_string(JSON.stringify({"pruebas":pruebas,"fallos":fallos,"casos":resultados,"alcance":"Carga y contratos instrumentales; no aceptación manual ni rendimiento gráfico."},"\t"))
	print("RESULTADO CONSOLIDACION ",pruebas-fallos,"/",pruebas," fallos=",fallos)
	get_tree().quit(0 if fallos==0 else 1)

func probar_smog(nivel: Node,actor: Node) -> void:
	actor.set("bloqueado",false)
	actor.set_physics_process(true)
	var agua: float = actor.get("carga")
	var filtro: float = nivel.get("herramientas").get("filtro")
	var posicion: Vector3 = actor.global_position
	nivel.call("_presentar_jefe")
	verificar(bool(nivel.get("en_cinematica")) and not actor.is_physics_processing(),"Smog bloquea control y física")
	actor.call("recibir_danio",1,posicion,"qa")
	await get_tree().create_timer(3.8).timeout
	verificar(not bool(nivel.get("en_cinematica")) and actor.is_physics_processing() and not bool(actor.get("bloqueado")),"Smog restaura controles")
	verificar(actor.get("camara").current,"Smog restaura cámara")
	verificar(float(actor.get("carga")) == agua and float(nivel.get("herramientas").get("filtro")) == filtro,"Smog conserva recursos durante presentación")
	verificar(int(actor.get("vida")) == 5,"Smog evita daño de presentación")
	nivel.get("balizas")[0].call("interactuar",actor)
	var jefe: Node = nivel.get("jefe")
	for i in range(8):
		var nube: Node = preload("res://Scripts/Mundo3/nube_smog.gd").new()
		nube.set("vida",18.0)
		jefe.call("_al_absorber_nube",nube)
		nube.free()
	verificar(int(jefe.get("fase")) == 2,"Smog fase 1 termina al absorber ocho nubes")
	verificar(int(Progreso.checkpoint_de("3-3").get("estado",{}).get("extra",{}).get("nivel",{}).get("fase",0)) == 2,"Smog guarda fase 2")
	for generador in nivel.get("generadores"): generador.call("apagar",true)
	verificar(int(jefe.get("fase")) == 3,"Smog generadores abren fase 3")
	for torre in nivel.get("torres"): torre.call("encender",true)
	verificar(bool(jefe.call("nucleo_expuesto")),"Smog tres torres exponen núcleo")
	nivel.get("herramientas").call("cambiar_modo","purificador",false)
	for i in range(6): jefe.call("recibir_limpieza",0.0,jefe.call("punto_de_mira"))
	verificar(int(jefe.get("fase")) == 4 and bool(nivel.get("en_cinematica")),"Smog derrota espera desintegración")
	await get_tree().create_timer(4.1).timeout
	verificar(not bool(nivel.get("en_cinematica")) and actor.get("camara").current,"Smog derrota restaura cámara y controles")
	actor.set("bloqueado",true)
	actor.set_physics_process(false)

func probar_transiciones() -> void:
	for indice in [2,5,8,11]:
		var origen: Node3D = load(RUTAS[indice]).instantiate()
		get_tree().root.add_child(origen)
		get_tree().current_scene = origen
		await get_tree().process_frame
		origen.call("_ir_siguiente")
		var limite_carga: int = Time.get_ticks_msec()+60000
		while NavegacionGuardian.ocupada and Time.get_ticks_msec()<limite_carga: await get_tree().process_frame
		await get_tree().process_frame
		await get_tree().process_frame
		verificar(get_tree().current_scene.scene_file_path == RUTAS[indice+1],"botón de avance "+str(indice/3+1)+" al mundo siguiente")
		var destino: Node = get_tree().current_scene
		get_tree().current_scene = self
		destino.queue_free()
		await get_tree().process_frame
		await get_tree().process_frame

func clasificar(nivel: Node,actor: Node) -> void:
	while not (actor.get("inventario") as Array).is_empty():
		var item: Dictionary = actor.call("quitar_residuo",0)
		nivel.call("_al_clasificar",item,true)

func probar_avanzado(nivel: Node,actor: Node,id: String) -> void:
	var mundo: int = nivel.get("MUNDO")
	var modos: Array = actor.get("MODOS_LOCAL")
	verificar(modos == (["Limpieza","Red"] if mundo==4 else ["Limpieza","Estabilizador","Sembrador","Purificador"]),id+" distribución de herramientas")
	verificar((actor.get("botas_criogenicas") != null) == (mundo == 4),id+" botas exclusivas")
	for obj in nivel.get("objetivos"):
		for modo in obj.call("secuencia"):
			verificar(modo in modos or modo in ["Recoger","Clasificar","Vuelo","Botas"],id+" dependencia válida "+String(obj.get("codigo"))+" "+modo)
		if mundo == 5 and not String(obj.get("residuo_tipo")).is_empty():
			var apoyo: Dictionary = obj.call("_suelo_material",obj.get("apoyo_material"))
			verificar(not apoyo.is_empty(),id+" residuo con apoyo "+String(obj.get("codigo")))
	# Old integer modes and objective completion migrate without duplicate loot.
	var inicial: Dictionary = nivel.call("_estado_extra")
	for indice in [2,3,5,6]:
		nivel.call("_restaurar_extra",{"modo":indice,"objetivos":{},"fase":1})
		verificar(int(actor.get("modo_local")) in actor.get("modos_disponibles"), id+" modo legado válido "+str(indice))
	nivel.call("_restaurar_extra",inicial)
	var guardado_lleno: bool = false
	for intento in range(100):
		if bool(nivel.call("_obligatorios_cumplidos")): break
		var avance: bool = false
		for obj in nivel.get("objetivos"):
			if not bool(obj.get("habilitado")) or bool(obj.get("transito")) or bool(obj.call("completo")) or not bool(nivel.call("_dependencias",obj)): continue
			var modo: String = obj.call("modo_requerido")
			var antes: int = obj.get("estado")
			if modo == "Clasificar":
				clasificar(nivel,actor)
			elif modo == "Vuelo":
				obj.call("_al_aterrizar")
			elif modo == "Recoger":
				if not guardado_lleno:
					clasificar(nivel,actor)
					for k in range(int(actor.get("capacidad_inventario"))): actor.call("agregar_residuo","lata","qa/"+str(k))
					obj.call("interactuar",actor)
					verificar(int(obj.get("estado")) == antes,id+" inventario lleno conserva residuo")
					(actor.get("inventario") as Array).clear()
					guardado_lleno = true
				if bool(actor.call("inventario_lleno")): clasificar(nivel,actor)
				obj.call("interactuar",actor)
			else:
				if bool(actor.call("inventario_lleno")): clasificar(nivel,actor)
				var cantidad: int = (actor.get("inventario") as Array).size()
				var r: Dictionary = obj.call("recibir_modo",modo,actor)
				verificar(bool(r.get("ok",false)),id+" acción "+String(obj.get("codigo"))+" "+modo)
				if modo not in ["Red"]: verificar((actor.get("inventario") as Array).size()==cantidad,id+" combate no entrega inventario")
			avance = avance or int(obj.get("estado")) != antes
		await get_tree().process_frame
		await get_tree().process_frame
		if not avance:
			verificar(false,id+" objetivos sin bloqueo en fase "+str(nivel.get("fase")))
			break
	verificar(bool(nivel.call("_obligatorios_cumplidos")),id+" obligatorios alcanzables por secuencias")
	clasificar(nivel,actor)
	var estado: Dictionary = nivel.call("_estado_extra")
	var xp: int = Progreso.xp_total()
	nivel.call("_restaurar_extra",estado)
	verificar(bool(nivel.call("_obligatorios_cumplidos")) and xp==Progreso.xp_total(),id+" restaurar sin duplicar recompensas")
	for recurso in (["Limpieza","Hielo"] if mundo==4 else ["Limpieza","Estabilizador"]):
		var recarga: Node = nivel.call("_recarga_local",recurso)
		verificar(recarga != null and not recarga.is_in_group("baliza"),id+" guía hacia recarga renovable "+recurso)
	# Every sector retains a supply with a renewable reserve, including water.
	for suministro in get_tree().get_nodes_in_group("recarga_avanzada"):
		if not nivel.is_ancestor_of(suministro): continue
		actor.set("carga",0.0)
		actor.set("criogenia",0.0)
		actor.set("energia",0.0)
		suministro.call("interactuar",actor)
		verificar(float(actor.get("carga"))>0,id+" suministro de agua renovable "+String(suministro.name))
		if mundo==4: verificar(float(actor.get("criogenia"))>=60,id+" reserva criogénica de ida y vuelta")
