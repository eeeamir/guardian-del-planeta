extends "res://Tests/Integracion/qa_mundos45.gd"
## Demostración audiovisual de escenarios preparados. No es una partida completa.
func _ejecutar() -> void:
	Progreso.nueva_partida()
	var mundo: int=int(OS.get_cmdline_user_args()[0])
	await cargar(RUTAS[2 if mundo==4 else 5])
	await esperar(.3)
	var jefe: Node3D=nivel.get("jefe")
	actor.set("invulnerable",1000.0)
	for obj in nivel.get("objetivos"):
		var preparar: bool=String(obj.get("codigo")) in ["ACCESO","AX01","AX02"] if mundo==4 else int(obj.get("fase"))<4 or String(obj.get("codigo")) in ["N02","N03","V02"]
		if preparar:obj.call("restaurar",obj.call("secuencia").size())
	if mundo==5:nivel.set("fase",4)
	nivel.call("_aplicar_fase")
	nivel.call("_actualizar_todo")
	if mundo==4:jefe.set("presentado",true)
	actor.position=jefe.position+Vector3(0,.94,5.2 if mundo==4 else 4.8)
	actor.velocity=Vector3.ZERO
	if mundo==4:
		await esperar(.2) # Las botas crean el apoyo físico antes de comenzar la toma.
		jefe.set("presentado",false)
	await esperar(5)
	await captura(str(mundo)+"-3_presentacion_video")
	await esperar(9)
	verificar(bool(jefe.get("presentado")),str(mundo)+"-3 presentación funcional grabada")
	if mundo==4:
		for codigo in ["B01","B02","B03"]:
			var obj: Node3D=nivel.get("por_id")[codigo]
			obj.call("restaurar",obj.call("secuencia").size())
		nivel.set("fase",2)
		nivel.call("_aplicar_fase")
		nivel.call("_actualizar_todo")
		await esperar(2)
	for obj in nivel.get("objetivos"):
		if not bool(obj.get("transito")):obj.call("restaurar",obj.call("secuencia").size())
	nivel.call("_actualizar_todo")
	await esperar(5)
	await captura(str(mundo)+"-3_cierre_video")
	verificar(bool(jefe.get("cierre")),str(mundo)+"-3 cierre funcional grabado")
	var f:=FileAccess.open(EVIDENCIAS+str(mundo)+"-3_video.json",FileAccess.WRITE)
	f.store_string(JSON.stringify({"registros":registros,"alcance":"Escenarios preparados de animación y cámara; invulnerabilidad para grabación. No acredita partida ni combate completo."},"\t"))
	await descargar()
	get_tree().quit(0 if fallos==0 else 1)
