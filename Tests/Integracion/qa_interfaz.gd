extends Node
var casos: Array = []
var fallos: int = 0
var salida: String
func verificar(ok: bool, caso: String) -> void:
	casos.append({"caso":caso,"aprobado":ok})
	if not ok: fallos += 1
	print(("PASS | " if ok else "FAIL | ")+caso)
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if not String(ProjectSettings.get_setting("application/config/custom_user_dir", "")).begins_with("GuardianCodexQA/"):
		get_tree().quit(2)
		return
	salida = OS.get_environment("QA_UI_RESULT")
	ejecutar.call_deferred()
func esperar_carga() -> void:
	var limite: int = Time.get_ticks_msec()+60000
	while NavegacionGuardian.ocupada and Time.get_ticks_msec()<limite: await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
func ejecutar() -> void:
	get_tree().current_scene = null
	Progreso.nueva_partida()
	var cat: Dictionary = NavegacionGuardian.catalogo.contenidos
	verificar(cat.size()==32,"seis capítulos y 26 tutoriales sin duplicados")
	for id in cat:
		verificar(not String(cat[id].texto).is_empty(),id+" tiene contenido")
		if String(id).begins_with("TG"): verificar(NavegacionGuardian.disponible(id),id+" consulta libre")
	verificar(not NavegacionGuardian.disponible("C02") and not NavegacionGuardian.disponible("TE16"),"sin spoilers de mundos bloqueados")
	var guardar_config: int = Configuracion.texto_grande
	Configuracion.texto_grande = 2
	Configuracion.guardar()
	Progreso.nueva_partida()
	Configuracion.cargar()
	verificar(Configuracion.texto_grande==2,"Nueva partida conserva accesibilidad")
	get_tree().paused = true
	NavegacionGuardian.manual_guardian()
	verificar(get_tree().paused,"manual mantiene pausa anterior")
	NavegacionGuardian.mostrar_contenido("TG01",Callable(),true)
	NavegacionGuardian._terminar_contenido("omitido")
	NavegacionGuardian.cerrar()
	verificar(get_tree().paused,"volver del manual conserva pausa")
	get_tree().paused = false
	NavegacionGuardian.mostrar_contenido("TG03")
	NavegacionGuardian._terminar_contenido("visto")
	verificar(not get_tree().paused,"tutorial devuelve estado activo")
	Progreso.cargar()
	verificar(Progreso.datos.contenidos.get("TG01")=="omitido" and Progreso.datos.contenidos.get("TG03")=="visto","vistos y omitidos persisten")
	verificar(not bool(Progreso.info_nivel("1-1").get("completado",false)),"omitir no completa objetivos")
	var antiguo: Dictionary = Progreso._datos_vacios()
	antiguo.erase("contenidos")
	antiguo.xp = 12
	var f := FileAccess.open(Progreso.RUTA_GUARDADO,FileAccess.WRITE)
	f.store_string(JSON.stringify(antiguo)); f.close()
	Progreso.cargar()
	verificar(Progreso.xp_total()==12 and Progreso.datos.contenidos.is_empty(),"guardado anterior migra sin perder XP")
	NavegacionGuardian.ir("res://no_existe.tscn",false)
	await esperar_carga()
	verificar(not NavegacionGuardian.ocupada and is_instance_valid(NavegacionGuardian.pantalla),"fallo de carga ofrece salida segura")
	NavegacionGuardian.cerrar()
	get_tree().paused = false
	for i in range(15):
		var id: String = "%d-%d" % [i/3+1,i%3+1]
		Progreso.registrar_resultado(id,[true,false,false],60,{})
	verificar(NavegacionGuardian.disponible("C06"),"final desbloqueado por victoria real registrada")
	verificar(NavegacionGuardian.resumen().contains("15/15") and NavegacionGuardian.resumen().contains("15/45"),"resultados distinguen niveles y medallas")
	for i in range(15):
		var id: String = "%d-%d" % [i/3+1,i%3+1]
		NavegacionGuardian.ir(NavegacionGuardian.catalogo.niveles[id].ruta,false)
		await esperar_carga()
		verificar(get_tree().current_scene != null and get_tree().current_scene.scene_file_path==NavegacionGuardian.catalogo.niveles[id].ruta,"cargador real abre "+id)
		var nivel: Node = get_tree().current_scene
		if nivel != self:
			get_tree().current_scene = null
			nivel.queue_free()
		await get_tree().process_frame
		get_tree().paused = false
	Configuracion.texto_grande = guardar_config
	Configuracion.guardar()
	if not salida.is_empty():
		var archivo := FileAccess.open(salida,FileAccess.WRITE)
		archivo.store_string(JSON.stringify({"pruebas":casos.size(),"fallos":fallos,"casos":casos},"\t"))
	print("RESULTADO UI ",casos.size()-fallos,"/",casos.size())
	get_tree().quit(0 if fallos==0 else 1)
