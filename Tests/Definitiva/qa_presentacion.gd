extends "res://Tests/Integracion/qa_mundos45.gd"
## Capturas y muestras gráficas breves en escenarios preparados.
## No certifica rendimiento sostenido ni dificultad de una partida completa.
func _ejecutar() -> void:
	if not visual:
		get_tree().quit(2)
		return
	var muestras: Array = []
	Progreso.nueva_partida()
	for ruta in RUTAS:
		await cargar(ruta)
		actor.set("invulnerable",1000.0)
		nivel.get("hud").call("cerrar_mision")
		await esperar(4.2)
		var id: String = nivel.call("id_nivel")
		actor.get("modelo_guardian").show()
		await captura(id+"_entrada")
		var anterior: int = Time.get_ticks_usec()
		var inicio: int = anterior
		var cuadros: Array[float] = []
		while Time.get_ticks_usec()-inicio < 10000000:
			await get_tree().process_frame
			var ahora: int = Time.get_ticks_usec()
			cuadros.append(float(ahora-anterior)/1000.0)
			anterior = ahora
		cuadros.sort()
		var segundos: float = float(Time.get_ticks_usec()-inicio)/1000000.0
		var medida: Dictionary = {"nivel":id,"fps_promedio":cuadros.size()/segundos,"p95_ms":cuadros[int(cuadros.size()*0.95)],"segundos":segundos,"muestras":cuadros.size(),"gpu":RenderingServer.get_video_adapter_name(),"triangulos":Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME),"draw_calls":Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)}
		print("RENDIMIENTO ",medida)
		muestras.append(medida)
		if id == "5-3":
			for fase in [2,3,4]:
				for obj in nivel.get("objetivos"):
					if int(obj.get("fase")) < fase: obj.call("restaurar",obj.call("secuencia").size())
				nivel.set("fase",fase)
				nivel.call("_aplicar_fase")
				nivel.call("_actualizar_todo")
				await esperar(0.3)
				actor.get("modelo_guardian").show()
				await captura("5-3_herramientas_fase_"+str(fase))
		await descargar()
	var f := FileAccess.open(EVIDENCIAS+"rendimiento.json",FileAccess.WRITE)
	f.store_string(JSON.stringify({"muestras":muestras,"alcance":"Muestras de 10 segundos por entrada; HUD e IA activos; invulnerabilidad solo para benchmark. No hay comparación antes/después ni certificación sostenida."},"\t"))
	get_tree().quit()
