extends RefCounted
const MODOS: Array[String] = ["Limpieza", "Sembrador", "Riego", "Desarmador"]

static func completo(tipo: String, estado: int) -> bool:
	return estado >= (2 if tipo in ["plantar", "cortadora", "incendiaria", "brazo", "lanzador"] else 1)

static func herramienta(tipo: String, estado: int) -> String:
	match tipo:
		"plantar": return "Sembrador" if estado == 0 else "Riego"
		"fuego", "joven": return "Riego"
		"cortadora", "incendiaria", "brazo", "lanzador": return "Riego" if estado == 0 else "Desarmador"
		"nucleo": return "Desarmador"
	return ""

static func aplicar(tipo: String, estado: int, modo: String, activo: bool, dependencias: bool) -> Dictionary:
	if not activo or completo(tipo, estado):
		return {"ok": false, "estado": estado, "texto": "Objetivo no disponible."}
	if not dependencias:
		return {"ok": false, "estado": estado, "texto": "Completa primero las tareas señaladas."}
	var requerido: String = herramienta(tipo, estado)
	if requerido.is_empty() or modo != requerido:
		return {"ok": false, "estado": estado, "texto": "Usa " + requerido + "."}
	var nuevo: int = estado + 1
	return {"ok": true, "estado": nuevo, "texto": "¡Objetivo restaurado!" if completo(tipo, nuevo) else ("Semilla plantada. Ahora riega." if tipo == "plantar" else "Máquina fría. Usa desarmador.")}
