extends Node
## Comparador reproducible: IA/efectos activos y jugador sin entradas.
## QA_FISICA_ACTIVA=1 mantiene también la física del jugador.
## Sólo perfiles aislados; no representa una partida completa ni FPS sostenidos.
const RUTAS = preload("res://Tests/Definitiva/qa_consolidacion.gd").RUTAS
var muestras: Array = []

func _ready() -> void:
	if not String(ProjectSettings.get_setting("application/config/custom_user_dir", "")).begins_with("GuardianCodexQA/"):
		get_tree().quit(2)
		return
	call_deferred("ejecutar")

func medir(etiqueta: String) -> Dictionary:
	var intervalos: Array[float] = []
	var suma: Dictionary = {"dibujos":0.0,"triangulos":0.0,"objetos":0.0,"cpu_proceso_ms":0.0,"cpu_fisica_ms":0.0,"memoria_estatica":0.0,"memoria_video":0.0}
	var inicio: int = Time.get_ticks_usec()
	var anterior: int = inicio
	var cpu_render: float=0.0
	var gpu_render: float=0.0
	var gpu_muestras: int=0
	var viewport: RID=get_viewport().get_viewport_rid()
	while Time.get_ticks_usec() - inicio < 6000000:
		await get_tree().process_frame
		var ahora: int = Time.get_ticks_usec()
		intervalos.append((ahora-anterior)/1000.0)
		anterior=ahora
		suma.dibujos+=Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
		suma.triangulos+=Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)
		suma.objetos+=Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)
		suma.cpu_proceso_ms+=Performance.get_monitor(Performance.TIME_PROCESS)*1000.0
		suma.cpu_fisica_ms+=Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)*1000.0
		suma.memoria_estatica+=Performance.get_monitor(Performance.MEMORY_STATIC)
		suma.memoria_video+=Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)
		if RenderingServer.has_method("viewport_get_measured_render_time_cpu"):cpu_render+=RenderingServer.viewport_get_measured_render_time_cpu(viewport)
		if RenderingServer.has_method("viewport_get_measured_render_time_gpu"):
			var gpu: float=RenderingServer.viewport_get_measured_render_time_gpu(viewport)
			if gpu>0.0:gpu_render+=gpu;gpu_muestras+=1
	var segundos: float=(Time.get_ticks_usec()-inicio)/1000000.0
	for clave in suma:suma[clave]/=intervalos.size()
	intervalos.sort()
	suma.merge({"caso":etiqueta,"segundos":segundos,"fotogramas":intervalos.size(),"fps":intervalos.size()/segundos,"frame_media_ms":segundos*1000.0/intervalos.size(),"frame_p50_ms":intervalos[intervalos.size()/2],"frame_p95_ms":intervalos[int(intervalos.size()*0.95)],"gpu_ms":null,"gpu":RenderingServer.get_video_adapter_name(),"viewport":str(get_viewport().get_visible_rect().size),"ventana":str(DisplayServer.window_get_size())})
	suma["cpu_render_ms"]=cpu_render/intervalos.size()
	if gpu_muestras>0:suma["gpu_ms"]=gpu_render/gpu_muestras
	return suma

func ejecutar() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	if RenderingServer.has_method("viewport_set_measure_render_time"):RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(),true)
	var seleccion: String=OS.get_environment("QA_BENCHMARK_CASOS")
	var casos: Array = []
	for i in range(15):casos.append([i,false])
	casos.append([11,true]);casos.append([14,true])
	for caso in casos:
		var indice: int=caso[0]
		var etiqueta: String="%d-%d"%[indice/3+1,indice%3+1]+(" arena" if caso[1] else " entrada")
		if not seleccion.is_empty() and etiqueta not in seleccion.split(","):continue
		seed(12345)
		Progreso.nueva_partida()
		var nivel: Node3D=load(RUTAS[indice]).instantiate()
		get_tree().root.add_child(nivel);get_tree().current_scene=nivel
		await get_tree().process_frame
		nivel.get("hud").call("cerrar_mision")
		var actor: CharacterBody3D=nivel.get("jugador")
		actor.set("invulnerable",10000.0)
		if caso[1]:
			var fase: int=3 if indice==11 else 4
			var jefe: Node3D=nivel.get("jefe")
			jefe.set("presentado",true)
			for objetivo in nivel.get("objetivos"):
				if int(objetivo.get("fase"))<fase or String(objetivo.get("codigo"))=="V02":objetivo.call("restaurar",objetivo.call("secuencia").size())
			nivel.set("fase",fase);nivel.call("_aplicar_fase");nivel.call("_actualizar_todo")
			actor.global_position=nivel.get("por_id")["V02"].get("destino") if indice==14 else jefe.global_position+Vector3(0,.94,6)
		if OS.get_environment("QA_FISICA_ACTIVA")!="1":actor.set_physics_process(false)
		await get_tree().create_timer(6.0).timeout
		var inicio_actor: Vector3=actor.global_position
		var muestra: Dictionary=await medir(etiqueta)
		muestra["actor"]=str(actor.global_position);muestra["camara"]=str(nivel.get("camara").global_transform)
		muestra["fisica_actor_activa"]=actor.is_physics_processing()
		muestra["desplazamiento_actor_m"]=inicio_actor.distance_to(actor.global_position)
		muestras.append(muestra)
		var destino: String=OS.get_environment("QA_BENCHMARK_RESULT")
		var archivo=FileAccess.open(destino,FileAccess.WRITE)
		archivo.store_string(JSON.stringify(muestras,"\t"));archivo.close()
		if OS.get_environment("QA_BENCHMARK_CAPTURAS")=="1":
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png(destino.get_base_dir()+"/"+etiqueta.replace(" ","_")+".png")
		print("PERFIL ",etiqueta," fps=",muestra.fps," dibujos=",muestra.dibujos)
		get_tree().paused=false;get_tree().current_scene=self;nivel.queue_free()
		await get_tree().process_frame
		await get_tree().process_frame
	get_tree().quit()
