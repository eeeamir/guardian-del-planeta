extends Node
## Identificadores estables. J01–J05 siguen usando las presentaciones internas.
signal contenido_solicitado(id: String)
const GENERALES: Array[String] = ["TG01","TG02","TG03","TG04","TG05","TG06","TG07","TG08","TG09","TG10"]
const POR_NIVEL: Dictionary = {
	"1-1":["TE01"],"1-2":["TE02"],"1-3":["J01","TE03"],
	"2-1":["TE04","TE05"],"2-2":["TE06"],"2-3":["J02","TE07"],
	"3-1":["TE08"],"3-2":["TE09"],"3-3":["J03","TE10"],
	"4-1":["TE11"],"4-2":["TE12"],"4-3":["J04","TE13"],
	"5-1":["TE14"],"5-2":["TE15"],"5-3":["J05","TE16"]}
var pendientes: Dictionary = {}
func solicitar(id: String, origen: Node = null) -> void:
	contenido_solicitado.emit(id)
	if id.begins_with("J"): return
	if Progreso.datos.get("contenidos",{}).has(id) or pendientes.has(id): return
	# Las suites históricas aíslan jugabilidad; QA_UI habilita estas pantallas en su suite.
	if String(ProjectSettings.get_setting("application/config/custom_user_dir","")).begins_with("GuardianCodexQA/") and OS.get_environment("QA_UI") != "1": return
	pendientes[id] = true
	_presentar.call_deferred(id,origen if origen != null else get_tree().current_scene)
func _presentar(id: String, origen: Node) -> void:
	await get_tree().process_frame
	pendientes.erase(id)
	if not is_instance_valid(origen) or origen != get_tree().current_scene: return
	if NavegacionGuardian.ocupada or is_instance_valid(NavegacionGuardian.pantalla) or get_tree().paused: return
	for propiedad in ["en_cinematica","_en_cinematica"]:
		if propiedad in origen and bool(origen.get(propiedad)): return
	if "terminado" in origen and bool(origen.get("terminado")): return
	if "jefe" in origen:
		var jefe: Node = origen.get("jefe")
		if is_instance_valid(jefe) and "en_cinematica" in jefe and bool(jefe.get("en_cinematica")): return
	NavegacionGuardian.mostrar_contenido(id)
func entrada_nivel(id: String, origen: Node = null) -> void:
	NavegacionGuardian.nivel_actual = id
	if id == "1-1": solicitar("TG01",origen)
	else:
		for contenido in POR_NIVEL.get(id,[]):
			if String(contenido).begins_with("TE"):
				solicitar(contenido,origen)
				break
func paso_contextual(paso: String) -> void:
	if NavegacionGuardian.nivel_actual != "1-1": return
	var ids: Dictionary = {"saltar":"TG03","acceso":"TG04","recoger":"TG06","mugrin":"TG08","estacion":"TG07","baliza":"TG09","parque":"TE01","salida":"TG10"}
	if ids.has(paso): solicitar(ids[paso])
func victoria_nivel(id: String) -> void:
	if id == "5-3": NavegacionGuardian.mostrar_contenido("C06")
