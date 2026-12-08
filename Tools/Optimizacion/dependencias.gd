extends SceneTree
## Grafo real de recursos importados para comprobar limpieza y exportación.
func _initialize() -> void:call_deferred("ejecutar")
func ejecutar() -> void:
	if not String(ProjectSettings.get_setting("application/config/custom_user_dir", "")).begins_with("GuardianCodexQA/"):
		quit(2);return
	var lista: Array=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("QA_RECURSOS_LISTA")))
	var grafo: Dictionary={}
	for ruta in lista:
		var dependencias: Array=[]
		for entrada in ResourceLoader.get_dependencies("res://"+ruta):
			var posicion: int=String(entrada).find("res://")
			if posicion>=0:dependencias.append(String(entrada).substr(posicion))
			elif String(entrada).begins_with("uid://"):
				var identificador: int=ResourceUID.text_to_id(String(entrada).split("::")[0])
				if ResourceUID.has_id(identificador):dependencias.append(ResourceUID.get_id_path(identificador))
		grafo[ruta]=dependencias
	var f=FileAccess.open(OS.get_environment("QA_RECURSOS_GRAFO"),FileAccess.WRITE)
	f.store_string(JSON.stringify(grafo,"\t"));f.close()
	quit()
