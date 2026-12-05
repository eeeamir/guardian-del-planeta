extends Node
## Punto único para la futura producción audiovisual. Ningún recurso anterior se carga.
## Con false no hay pantalla, espera, bloqueo, audio ni reproducción.
const HABILITADAS: bool = false
signal contenido_solicitado(id: String)
const GENERALES: Array[String] = ["TG01","TG02","TG03","TG04","TG05","TG06","TG07","TG08","TG09","TG10"]
const POR_NIVEL: Dictionary = {
	"1-1": ["TG01","TG02","TG03","TG04","TG05","TG06","TG07","TG08","TG09","TG10","TE01"],
	"1-2": ["TE02"], "1-3": ["J01","TE03"],
	"2-1": ["C02","TE04","TE05"], "2-2": ["TE06"], "2-3": ["J02","TE07"],
	"3-1": ["C03","TE08"], "3-2": ["TE09"], "3-3": ["J03","TE10"],
	"4-1": ["C04","TE11"], "4-2": ["TE12"], "4-3": ["J04","TE13"],
	"5-1": ["C05","TE14"], "5-2": ["TE15"], "5-3": ["J05","TE16"]
}

func solicitar(id: String) -> void:
	if HABILITADAS:
		contenido_solicitado.emit(id)

func entrada_nivel(id: String) -> void:
	for contenido in POR_NIVEL.get(id, []):
		solicitar(String(contenido))

func victoria_nivel(id: String) -> void:
	if id == "5-3":
		solicitar("C06")
