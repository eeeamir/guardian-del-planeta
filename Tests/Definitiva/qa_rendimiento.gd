extends "res://Tests/Remodelacion/qa_perfil.gd"
## Benchmark con IA activa y escenarios preparados; invulnerabilidad solo para medir.
func _ejecutar() -> void:
	Progreso.nueva_partida()
	for ruta in RUTAS:
		await cargar(ruta)
		actor.set("invulnerable",1000.0)
		await esperar(4.2)
		var id: String=nivel.call("id_nivel")
		await medir(id+" entrada · IA y HUD activos",30)
		if id.ends_with("-3"):
			var mundo: int=nivel.get("MUNDO")
			var jefe: Node3D=nivel.get("jefe")
			jefe.set("presentado",true)
			for obj in nivel.get("objetivos"):
				var preparar: bool=String(obj.get("codigo")) in ["ACCESO","AX01","AX02"] if mundo==4 else int(obj.get("fase"))<4 or String(obj.get("codigo")) in ["V02","N02","N03"]
				if preparar:obj.call("restaurar",obj.call("secuencia").size())
			if mundo==5:nivel.set("fase",4)
			nivel.call("_aplicar_fase")
			nivel.call("_actualizar_todo")
			actor.position=jefe.position+Vector3(0,.94,8 if mundo==4 else 4.8)
			actor.velocity=Vector3.ZERO
			await medir(id+" arena · ataques y animación activos",30)
		await descargar()
	var f:=FileAccess.open(EVIDENCIAS+"rendimiento_definitiva.json",FileAccess.WRITE)
	f.store_string(JSON.stringify({"muestras":muestras,"alcance":"30 segundos por escenario, tras calentamiento. IA y HUD activos, personaje invulnerable para benchmark. No certifica 20 minutos de partida ni sustituye combate por controles."},"\t"))
	get_tree().quit()
