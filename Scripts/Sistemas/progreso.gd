extends Node
## Singleton de progreso (Autoload "Progreso").
## Guarda XP, desbloqueos, EcoMedallas, EcoDatos, monedas y la baliza vigente
## en un archivo local (user://), como pide el GDD en 4.5.

const RUTA_GUARDADO: String = "user://progreso_guardian.json"

## XP necesaria para abrir cada nivel del Mundo 1 (GDD 4.4).
const XP_REQUERIDA: Dictionary = {
	"1-1": 0,
	"1-2": 120,
	"1-3": 270,
}

## Escala de XP inicial del GDD (tabla 4.4).
const XP: Dictionary = {
	"foco": 20,
	"mugrin": 10,
	"ala_sucia": 15,
	"clasificar": 5,
	"baliza": 15,
	"nivel": 50,
	"nivel_jefe": 100,
	"zona_opcional": 10,
}

signal xp_cambiada(total: int)
signal monedas_cambiadas(tipo: String, cantidad: int)

var datos: Dictionary = {}
## Indica si al entrar al nivel se debe restaurar la baliza guardada.
var reanudar_desde_baliza: bool = false


func _ready() -> void:
	cargar()


func _datos_vacios() -> Dictionary:
	return {
		"version": 1,
		"contenidos": {},
		"xp": 0,
		"recompensas": [],          # ids de objetivos que ya dieron XP (una sola vez)
		"niveles": {},              # "1-1": {completado, medallas, restauracion, materiales}
		"ecodatos": [],             # ids de EcoDatos encontrados
		"monedas": {"nitrogeno": 0, "oxigeno": 0, "calor": 0},
		"checkpoint": {},           # {nivel, baliza, estado}
	}


func cargar() -> void:
	datos = _datos_vacios()
	if not FileAccess.file_exists(RUTA_GUARDADO):
		return
	var archivo: FileAccess = FileAccess.open(RUTA_GUARDADO, FileAccess.READ)
	if archivo == null:
		return
	var leido: Variant = JSON.parse_string(archivo.get_as_text())
	if leido is Dictionary and leido.get("niveles",{}) is Dictionary:
		for clave in leido.keys():
			datos[clave] = leido[clave]

	for clave in ["niveles","monedas","checkpoint","contenidos"]:
		if not datos.get(clave) is Dictionary: datos[clave] = _datos_vacios()[clave]
	for clave in ["recompensas","ecodatos"]:
		if not datos.get(clave) is Array: datos[clave] = []


func guardar() -> void:
	# En navegador se guarda en IndexedDB; en incógnito puede no persistir (GDD 11.4).
	var archivo: FileAccess = FileAccess.open(RUTA_GUARDADO, FileAccess.WRITE)
	if archivo == null:
		push_warning("No se pudo guardar el progreso: " + str(FileAccess.get_open_error()))
		return
	archivo.store_string(JSON.stringify(datos, "\t"))


func existe_partida() -> bool:
	if not FileAccess.file_exists(RUTA_GUARDADO): return false
	var guardado: Variant = JSON.parse_string(FileAccess.get_file_as_string(RUTA_GUARDADO))
	return guardado is Dictionary and guardado.get("niveles") is Dictionary and (guardado.get("xp") is float or guardado.get("xp") is int)


func nueva_partida() -> void:
	reanudar_desde_baliza = false
	datos = _datos_vacios()
	guardar()


# ---------------------------------------------------------------- XP

func xp_total() -> int:
	return int(datos.get("xp", 0))


## Da XP una sola vez por objetivo persistente. Devuelve la XP realmente sumada.
func dar_xp(id_objetivo: String, cantidad: int) -> int:
	var recompensas: Array = datos["recompensas"]
	if id_objetivo in recompensas:
		return 0
	recompensas.append(id_objetivo)
	datos["xp"] = xp_total() + cantidad
	xp_cambiada.emit(xp_total())
	return cantidad


func ya_recompensado(id_objetivo: String) -> bool:
	return id_objetivo in datos["recompensas"]


func mundo_2_desbloqueado() -> bool:
	# La victoria sobre el jefe se registra en el guardado, no solo por XP.
	return bool(info_nivel("1-3").get("completado", false))


func nivel_desbloqueado(nivel: String) -> bool:
	if nivel == "1-1": return true
	var partes: PackedStringArray = nivel.split("-")
	if partes.size() != 2 or not partes[0].is_valid_int() or not partes[1].is_valid_int(): return false
	var mundo: int = int(partes[0])
	var numero: int = int(partes[1])
	if mundo < 1 or mundo > 5 or numero < 1 or numero > 3: return false
	var previo: String = "%d-%d" % [mundo if numero > 1 else mundo - 1, numero - 1 if numero > 1 else 3]
	return bool(info_nivel(nivel).get("completado", false)) or bool(info_nivel(previo).get("completado", false))

func xp_faltante(_nivel: String) -> int:
	return 0

# ---------------------------------------------------------------- Monedas

func monedas(tipo: String) -> int:
	return int(datos["monedas"].get(tipo, 0))


func sumar_monedas(tipo: String, cantidad: int) -> void:
	datos["monedas"][tipo] = maxi(0, monedas(tipo) + cantidad)
	monedas_cambiadas.emit(tipo, monedas(tipo))


func gastar_monedas(tipo: String, cantidad: int) -> bool:
	if monedas(tipo) < cantidad:
		return false
	sumar_monedas(tipo, -cantidad)
	return true


# ---------------------------------------------------------------- EcoDatos

func tiene_ecodato(id: String) -> bool:
	return id in datos["ecodatos"]


func registrar_ecodato(id: String) -> void:
	if not tiene_ecodato(id):
		datos["ecodatos"].append(id)
	guardar()


# ---------------------------------------------------------------- Niveles

func info_nivel(nivel: String) -> Dictionary:
	return datos["niveles"].get(nivel, {})


## Guarda el resultado conservando siempre lo mejor conseguido.
func registrar_resultado(nivel: String, medallas: Array, restauracion: int, materiales: Dictionary) -> void:
	var previo: Dictionary = info_nivel(nivel)
	var medallas_previas: Array = previo.get("medallas", [false, false, false])
	var combinadas: Array = []
	for i in range(3):
		combinadas.append(bool(medallas[i]) or bool(medallas_previas[i]))
	datos["niveles"][nivel] = {
		"completado": true,
		"medallas": combinadas,
		"restauracion": maxi(restauracion, int(previo.get("restauracion", 0))),
		"materiales": materiales,
	}
	borrar_checkpoint(nivel)
	guardar()


# ---------------------------------------------------------------- Baliza

func guardar_checkpoint(nivel: String, baliza: String, estado: Dictionary) -> void:
	datos["checkpoint"] = {"nivel": nivel, "baliza": baliza, "estado": estado}
	guardar()


func checkpoint_de(nivel: String) -> Dictionary:
	var cp: Dictionary = datos.get("checkpoint", {})
	if cp.get("nivel", "") == nivel:
		return cp
	return {}


func borrar_checkpoint(nivel: String) -> void:
	if checkpoint_de(nivel).is_empty():
		return
	datos["checkpoint"] = {}
