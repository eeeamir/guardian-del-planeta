extends Node3D
## Canje temático con reserva de emergencia para evitar bloqueos.
var radio_interaccion: float = 1.0
var espera: float = 0.0
@export var recursos: PackedStringArray = []

func _entrega(recurso: String) -> bool:
	return recursos.is_empty() or recurso in recursos

func _ready() -> void:
	add_to_group("interactuable")
	add_to_group("recarga_avanzada")

func _process(delta: float) -> void:
	espera = maxf(0.0, espera - delta)

func puede_interactuar(_j: Node) -> bool:
	return true

func texto_interaccion(_j: Node) -> String:
	var nombres: PackedStringArray = []
	for r in recursos:
		nombres.append({"criogenia":"hielo", "estabilizacion":"estabilizador", "energia":"energía"}.get(r, r))
	return "Suministros · " + (", ".join(nombres) if not nombres.is_empty() else "herramientas") + " · reserva esencial gratuita"

func resaltar(_a: bool) -> void:
	pass

func interactuar(j: Node) -> void:
	if espera > 0.0:
		j.emit_signal("mensaje", "Preparando suministros. Espera unos segundos.")
		return
	var entrega: Array[String] = []
	if bool(j.get("volando")): return
	if _entrega("criogenia") and float(j.get("criogenia")) < 100.0:
		if Progreso.gastar_monedas("calor", 2):
			j.set("criogenia", 100.0)
			entrega.append("hielo")
		elif float(j.get("criogenia")) < 15.0:
			j.set("criogenia", 45.0)
			entrega.append("reserva de hielo")
	if _entrega("filtro") and float(j.get("filtro")) < 100.0:
		if Progreso.gastar_monedas("oxigeno", 2):
			j.set("filtro", 100.0)
			entrega.append("filtro")
		elif float(j.get("filtro")) < 10.0:
			j.set("filtro", 30.0)
			entrega.append("reserva de filtro")
	if _entrega("red") and float(j.get("red")) < 100.0:
		j.set("red", 100.0)
		entrega.append("red")
	if _entrega("estabilizacion") and float(j.get("estabilizacion")) < 100.0:
		j.set("estabilizacion", 100.0)
		entrega.append("estabilizador")
	if _entrega("semillas") and int(j.get("semillas")) < int(j.get("semillas_maximas")):
		j.call("recargar_semillas", int(j.get("semillas_maximas")))
		entrega.append("semillas")
	if _entrega("energia") and float(j.get("energia")) < 30.0:
		j.set("energia", float(j.get("energia_maxima")))
		j.emit_signal("energia_cambiada", float(j.get("energia")), float(j.get("energia_maxima")))
		entrega.append("energía")
	if entrega.is_empty():
		j.emit_signal("mensaje", "Suministros completos o fichas insuficientes.")
		return
	espera = 3.0
	Progreso.guardar()
	j.emit_signal("mensaje", "Recarga: " + ", ".join(entrega))
