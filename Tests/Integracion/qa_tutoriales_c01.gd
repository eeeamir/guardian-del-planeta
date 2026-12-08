extends Node
## Comprobación focalizada: 26 láminas y navegación/video; no carga niveles.
var casos: Array = []
var fallos: int = 0
var salida: String
func comprobar(ok: bool, caso: String) -> void:
	casos.append({"caso":caso,"ok":ok})
	if not ok: fallos += 1
	print(("PASS | " if ok else "FAIL | ")+caso)
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if not String(ProjectSettings.get_setting("application/config/custom_user_dir","")).begins_with("GuardianCodexQA/"):
		get_tree().quit(2); return
	salida = OS.get_environment("QA_CIERRE_DIR").trim_suffix("/")+"/"
	if "--solo-audio" in OS.get_cmdline_user_args(): comprobar_audio.call_deferred()
	else: ejecutar.call_deferred()
func fotograma(nombre: String) -> void:
	await get_tree().create_timer(.2).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(salida+nombre+".png")
func pulsar(texto: String) -> void:
	for b in NavegacionGuardian.pantalla.acciones.get_children():
		if b.text == texto and not b.disabled:
			b.pressed.emit()
			return
	comprobar(false,"botón disponible: "+texto)
func ejecutar() -> void:
	var menu: Control = load("res://Scenes/menu_principal.tscn").instantiate()
	get_tree().root.add_child(menu)
	get_tree().current_scene = menu
	Progreso.nueva_partida()
	for mundo in range(1,6):
		for numero in range(1,4): Progreso.registrar_resultado("%d-%d"%[mundo,numero],[true,false,false],60,{})
	var cantidad: int = 0
	for id in NavegacionGuardian.catalogo.contenidos:
		if not String(id).begins_with("T"): continue
		cantidad += 1
		var d: Dictionary = NavegacionGuardian.catalogo.contenidos[id]
		var imagen := load(d.lamina) as Texture2D
		comprobar(imagen!=null and imagen.get_size()==Vector2(1920,1080),id+" lámina final 16:9")
		NavegacionGuardian.mostrar_contenido(id,Callable(),true)
		await get_tree().process_frame
		await get_tree().process_frame
		var p = NavegacionGuardian.pantalla
		var dentro: bool = true
		for b in p.acciones.get_children():
			var rect: Rect2 = b.get_global_rect()
			var inferior: float = p.lamina.global_position.y+1080*p.lamina.scale.y
			var inicio: float = p.lamina.global_position.y+936*p.lamina.scale.y
			dentro = dentro and rect.position.y>=inicio-1 and rect.end.y<=inferior+1
		comprobar(dentro,id+" botones dentro de franja segura")
	comprobar(cantidad==26,"catálogo de 26 tutoriales")
	NavegacionGuardian.mostrar_contenido("TG01",Callable(),true)
	await get_tree().process_frame
	await get_tree().process_frame
	comprobar(get_viewport().gui_get_focus_owner()!=null,"foco de teclado en botón habilitado")
	await fotograma("Tutorial_TG01")
	pulsar("Siguiente")
	comprobar(NavegacionGuardian.contenido_actual=="TG02","Siguiente conserva secuencia")
	pulsar("Anterior")
	comprobar(NavegacionGuardian.contenido_actual=="TG01","Anterior conserva secuencia")
	Configuracion.texto_grande=2
	pulsar("Instrucciones")
	comprobar(not is_instance_valid(NavegacionGuardian.pantalla.lamina),"instrucciones nativas accesibles")
	await fotograma("Instrucciones_grandes")
	pulsar("Volver")
	comprobar(NavegacionGuardian.manual_categoria=="General","regreso a categoría del manual")
	await fotograma("Manual_tarjetas")
	NavegacionGuardian.cerrar()
	get_tree().paused=true
	NavegacionGuardian.mostrar_contenido("TE16",Callable(),true)
	await fotograma("Tutorial_TE16")
	pulsar("Omitir")
	NavegacionGuardian.cerrar()
	comprobar(get_tree().paused,"consultar/omitir conserva pausa previa")
	Progreso.cargar()
	comprobar(Progreso.datos.contenidos.get("TE16")=="omitido","persistencia de omisión")
	get_tree().paused=false
	Configuracion.texto_grande=0
	var callback: Array = [false]
	NavegacionGuardian.mostrar_contenido("C01",func():callback[0]=true)
	await get_tree().create_timer(1.0).timeout
	comprobar(is_instance_valid(NavegacionGuardian.reproductor) and NavegacionGuardian.reproductor.stream_position>0,"C01 decodifica y avanza")
	comprobar(not menu.get_node("MusicaMenu").playing or menu.get_node("MusicaMenu").stream_paused,"C01 impide música del menú simultánea")
	await fotograma("Video_C01")
	pulsar("Omitir")
	comprobar(callback[0] and NavegacionGuardian.reproductor==null,"omitir libera video y devuelve flujo")
	comprobar(not menu.get_node("MusicaMenu").stream_paused and not get_tree().paused,"omitir restaura música y pausa")
	callback[0]=false
	NavegacionGuardian.mostrar_contenido("C01",func():callback[0]=true)
	var limite: int=Time.get_ticks_msec()+90000
	while not callback[0] and is_instance_valid(NavegacionGuardian.reproductor) and Time.get_ticks_msec()<limite:
		await get_tree().process_frame
	comprobar(callback[0],"C01 termina naturalmente y devuelve flujo")
	NavegacionGuardian.mostrar_contenido("C01")
	NavegacionGuardian._error_video()
	comprobar(NavegacionGuardian.reproductor==null,"fallo de reproducción libera el recurso")
	pulsar("Continuar")
	NavegacionGuardian.creditos()
	await fotograma("Creditos")
	NavegacionGuardian.cerrar()
	NavegacionGuardian.opciones_accesibles()
	await fotograma("Opciones")
	NavegacionGuardian.cerrar()
	var f:=FileAccess.open(salida+"resultado.json",FileAccess.WRITE)
	f.store_string(JSON.stringify({"pruebas":casos.size(),"fallos":fallos,"casos":casos},"\t"));f.close()
	print("RESULTADO CIERRE ",casos.size()-fallos,"/",casos.size())
	get_tree().quit(0 if fallos==0 else 1)

func comprobar_audio() -> void:
	var menu: Control = load("res://Scenes/menu_principal.tscn").instantiate()
	get_tree().root.add_child(menu)
	get_tree().current_scene = menu
	get_tree().paused = false
	menu.get_node("MusicaMenu").play()
	await get_tree().process_frame
	print("AUDIO ANTES driver=",AudioServer.get_driver_name()," stream=",menu.get_node("MusicaMenu").stream," length=",menu.get_node("MusicaMenu").stream.get_length()," paused_tree=",get_tree().paused)
	NavegacionGuardian.mostrar_contenido("C01")
	await get_tree().create_timer(.8).timeout
	print("AUDIO bus=",menu.get_node("MusicaMenu").bus," playing=",menu.get_node("MusicaMenu").playing," paused=",menu.get_node("MusicaMenu").stream_paused," registrados=",NavegacionGuardian.audio_suspendido.size())
	comprobar(not menu.get_node("MusicaMenu").playing or menu.get_node("MusicaMenu").stream_paused,"música del menú no suena simultáneamente con C01")
	await fotograma("Video_C01_proporcion_corregida")
	pulsar("Omitir")
	comprobar(not menu.get_node("MusicaMenu").stream_paused,"música restaurada al omitir")
	comprobar(NavegacionGuardian.reproductor==null and not get_tree().paused,"video liberado y pausa restaurada")
	if "--video-completo" in OS.get_cmdline_user_args():
		var terminado: Array = [false]
		NavegacionGuardian.mostrar_contenido("C01",func():terminado[0]=true)
		var limite: int = Time.get_ticks_msec()+90000
		while not terminado[0] and Time.get_ticks_msec()<limite: await get_tree().process_frame
		comprobar(terminado[0],"archivo final termina naturalmente y devuelve el flujo")
	var f:=FileAccess.open(salida+"audio_resultado.json",FileAccess.WRITE)
	f.store_string(JSON.stringify({"pruebas":casos.size(),"fallos":fallos,"casos":casos}));f.close()
	get_tree().quit(0 if fallos==0 else 1)
