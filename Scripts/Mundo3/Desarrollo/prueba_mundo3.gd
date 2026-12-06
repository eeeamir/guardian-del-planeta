extends Control
## SOLO DESARROLLO: abrir esta escena con F6 en el editor.
## Lanza cualquier nivel del Mundo 3 sin pasar por el mapa ni por los
## desbloqueos. No se enlaza desde la campaña (no hay bypass en el juego).
## Para no ensuciar el guardado real, al entrar hace una copia del archivo
## de progreso y el botón "Restaurar guardado" lo deja como estaba.

const D = preload("res://Scripts/Mundo3/datos_mundo3.gd")
const RESPALDO: String = "user://progreso_guardian_respaldo_dev_m3.json"

@onready var lista: VBoxContainer = $Panel/Lista
@onready var estado: Label = $Panel/Estado


func _ready() -> void:
	if not OS.is_debug_build():
		get_tree().change_scene_to_file("res://Scenes/menu_principal.tscn")
		return
	if not FileAccess.file_exists(RESPALDO) and FileAccess.file_exists(Progreso.RUTA_GUARDADO):
		DirAccess.copy_absolute(ProjectSettings.globalize_path(Progreso.RUTA_GUARDADO), ProjectSettings.globalize_path(RESPALDO))
	for id in D.ESCENAS:
		var b: Button = Button.new()
		b.add_theme_font_override("font", preload("res://Assets/Fonts/Fredoka/Fredoka-SemiBold.ttf"))
		b.text = "Nivel %s" % id
		b.custom_minimum_size = Vector2(320, 44)
		b.pressed.connect(_jugar.bind(id, false))
		lista.add_child(b)
		var bb: Button = Button.new()
		bb.add_theme_font_override("font", preload("res://Assets/Fonts/Fredoka/Fredoka-SemiBold.ttf"))
		bb.text = "   %s desde su baliza" % id
		bb.pressed.connect(_jugar.bind(id, true))
		lista.add_child(bb)
	var nueva: Button = Button.new()
	nueva.add_theme_font_override("font", preload("res://Assets/Fonts/Fredoka/Fredoka-SemiBold.ttf"))
	nueva.text = "Partida nueva de prueba (borra el progreso)"
	nueva.pressed.connect(_nueva)
	lista.add_child(nueva)
	var rest: Button = Button.new()
	rest.add_theme_font_override("font", preload("res://Assets/Fonts/Fredoka/Fredoka-SemiBold.ttf"))
	rest.text = "Restaurar guardado anterior"
	rest.pressed.connect(_restaurar)
	lista.add_child(rest)
	var mapa: Button = Button.new()
	mapa.add_theme_font_override("font", preload("res://Assets/Fonts/Fredoka/Fredoka-SemiBold.ttf"))
	mapa.text = "Abrir el mapa del Mundo 3"
	mapa.pressed.connect(func(): get_tree().change_scene_to_file(D.MAPA))
	lista.add_child(mapa)
	_mostrar()


func _mostrar() -> void:
	var t: String = "XP: %d" % Progreso.xp_total()
	for id in D.ESCENAS:
		var info: Dictionary = Progreso.info_nivel(id)
		t += "   |   %s: %s%s" % [id, "completado" if info.get("completado", false) else "-", " (baliza)" if not Progreso.checkpoint_de(id).is_empty() else ""]
	t += "\nRespaldo: %s" % ("sí" if FileAccess.file_exists(RESPALDO) else "no")
	estado.text = t


func _jugar(id: String, desde_baliza: bool) -> void:
	Progreso.reanudar_desde_baliza = desde_baliza and not Progreso.checkpoint_de(id).is_empty()
	get_tree().change_scene_to_file(String(D.ESCENAS[id]))


func _nueva() -> void:
	Progreso.nueva_partida()
	Progreso.guardar()
	_mostrar()


func _restaurar() -> void:
	if not FileAccess.file_exists(RESPALDO):
		return
	DirAccess.copy_absolute(ProjectSettings.globalize_path(RESPALDO), ProjectSettings.globalize_path(Progreso.RUTA_GUARDADO))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(RESPALDO))
	Progreso.cargar()
	_mostrar()
