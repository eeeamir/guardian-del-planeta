extends RefCounted
const AGUA: String = "Limpieza y riego"
const SEMBRADOR: String = "Sembrador"
const MODOS: Array[String] = [AGUA, SEMBRADOR]

# Los checkpoints anteriores tenían cuatro índices: agua, semilla, riego, desarmador.
# Los modos eliminados vuelven al agua, sin cambiar el progreso de los objetivos.
static func restaurar_modo(indice: int) -> int:
	return 1 if indice == 1 else 0

static func completo(tipo: String, estado: int) -> bool:
	return estado >= impactos_necesarios(tipo)

static func impactos_necesarios(tipo: String) -> int:
	if tipo in ["cortadora", "arbol_incendio", "nucleo_generador"]:
		return 3
	return 2 if tipo in ["plantar", "incendiaria", "brazo", "lanzador"] else 1

static func herramienta(tipo: String, estado: int) -> String:
	match tipo:
		"plantar": return SEMBRADOR if estado == 0 else AGUA
		"arbol_incendio": return SEMBRADOR if estado == 1 else AGUA
		"fuego", "joven", "cortadora", "incendiaria", "brazo", "lanzador", "nucleo", "nucleo_generador": return AGUA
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
	var texto: String = "¡Objetivo restaurado!"
	if tipo == "cortadora":
		texto = "¡Talador destruido! Recoge el metal." if completo(tipo, nuevo) else "Talador: %d/3 de vida." % (3 - nuevo)
	elif tipo in ["incendiaria", "brazo", "lanzador"]:
		texto = "¡Máquina destruida! Recoge el metal." if completo(tipo, nuevo) else "Máquina enfriada. Otro chorro de agua la destruirá."
	elif tipo == "arbol_incendio":
		texto = ["", "Fuego apagado. Ahora siembra.", "Semilla plantada. Ahora riega.", "¡Árbol recuperado!"][nuevo]
	elif tipo == "nucleo_generador":
		texto = ["", "Generador mojado: ya no produce bichitos.", "Generador dañado: falta un impacto.", "¡Generador destruido! Recoge el metal."][nuevo]
	elif tipo == "nucleo":
		texto = "¡Núcleo desactivado!"
	elif tipo == "plantar" and not completo(tipo, nuevo):
		texto = "Semilla plantada. Ahora riega."
	return {"ok": true, "estado": nuevo, "texto": texto}
