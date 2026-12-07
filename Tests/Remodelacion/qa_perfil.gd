extends "res://Tests/Integracion/qa_mundos45.gd"
var muestras: Array[Dictionary] = []
func medir(etiqueta: String, duracion: float = 10.0) -> void:
	await esperar(2)
	var inicio: int = Time.get_ticks_msec()
	var anterior: int = Time.get_ticks_usec()
	var cuadros: Array[float] = []
	while Time.get_ticks_msec()-inicio < duracion*1000.0:
		await get_tree().process_frame
		var ahora: int = Time.get_ticks_usec()
		cuadros.append(float(ahora-anterior)/1000.0)
		anterior=ahora
	var segundos: float = float(Time.get_ticks_msec()-inicio)/1000.0
	cuadros.sort()
	muestras.append({"caso":etiqueta,"fps_promedio":float(cuadros.size())/segundos,"frame_mediana_ms":cuadros[cuadros.size()/2],"frame_p95_ms":cuadros[int(cuadros.size()*0.95)],"segundos":segundos,"cuadros":cuadros.size(),"draw_calls":Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),"triangulos":Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)})
	print(muestras[-1])
func _ejecutar() -> void:
	Progreso.nueva_partida()
	await cargar(RUTAS[5])
	await esperar(4.2)
	var jefe: Node3D = nivel.get("jefe")
	jefe.set("presentado",true)
	actor.set("invulnerable",1000.0)
	for obj in nivel.get("objetivos"):
		if int(obj.get("fase")) < 4 or String(obj.get("codigo")) in ["N02","N03"]:
			obj.call("restaurar",(obj.call("secuencia") as Array).size())
	nivel.set("fase",4)
	nivel.call("_aplicar_fase")
	nivel.call("_actualizar_todo")
	actor.global_position=jefe.global_position+Vector3(0,.94,6)
	RenderingServer.directional_shadow_atlas_set_size(4096,true)
	await esperar(5)
	await medir("Solaris fase 4 con HUD y sombras principales; control 4096")
	if RenderingServer.has_method("directional_shadow_atlas_set_size"):
		RenderingServer.call("directional_shadow_atlas_set_size",1024,true)
		await medir("Solaris fase 4 con atlas de sombras 1024")
	nivel.get("hud").get_node("Raiz").hide()
	await medir("Solaris sin HUD")
	nivel.get_node("Sol").shadow_enabled=false
	await medir("Solaris sin sombras")
	jefe.set_process(false)
	await medir("Solaris sin animar jefe")
	nivel.get_node("Decoracion").hide()
	await medir("Solaris sin decoración")
	var f:=FileAccess.open(EVIDENCIAS+"perfil_solaris.json",FileAccess.WRITE)
	f.store_string(JSON.stringify({"muestras":muestras,"limite":"Comparativa breve; no certifica rendimiento sostenido"},"\t"))
	await descargar()
	get_tree().quit()
