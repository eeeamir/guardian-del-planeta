extends Node
var salida: String
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if not String(ProjectSettings.get_setting("application/config/custom_user_dir", "")).begins_with("GuardianCodexQA/"):
		get_tree().quit(2); return
	salida = OS.get_environment("QA_EVIDENCE_DIR")+"/"
	ejecutar.call_deferred()
func foto(nombre: String) -> void:
	await get_tree().create_timer(0.25).timeout
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(salida+nombre+".png")
func ejecutar() -> void:
	get_tree().current_scene = null
	Configuracion.texto_grande = 0
	var menu: Control = load("res://Scenes/menu_principal.tscn").instantiate()
	get_tree().root.add_child(menu)
	Progreso.nueva_partida()
	await foto("MENU")
	NavegacionGuardian.manual_guardian()
	await foto("D_Manual")
	NavegacionGuardian.mostrar_contenido("TG01",Callable(),true)
	await foto("C_Tutorial")
	NavegacionGuardian.cerrar()
	for i in range(15): Progreso.registrar_resultado("%d-%d"%[i/3+1,i%3+1],[true,false,false],60,{})
	NavegacionGuardian.mostrar_contenido("C02")
	await foto("B_Capitulo")
	NavegacionGuardian.mostrar_contenido("C06")
	await foto("E_Final")
	NavegacionGuardian.creditos()
	await foto("F_Creditos")
	for escala in range(3):
		Configuracion.texto_grande = escala
		NavegacionGuardian.opciones_accesibles()
		await foto("Opciones_texto_"+str(escala))
	Configuracion.texto_grande = 2
	NavegacionGuardian.mostrar_contenido("TE16")
	await foto("Tutorial_muy_grande")
	NavegacionGuardian.cerrar()
	get_tree().paused = false
	NavegacionGuardian.ir(NavegacionGuardian.catalogo.niveles["1-1"].ruta,false)
	await foto("A_Carga")
	var limite: int=Time.get_ticks_msec()+60000
	while NavegacionGuardian.ocupada and Time.get_ticks_msec()<limite: await get_tree().process_frame
	await get_tree().process_frame
	get_tree().quit()
