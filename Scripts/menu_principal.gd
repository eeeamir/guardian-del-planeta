extends Control
## La interfaz permanece construida con nodos editables en la escena.
## Este script solo conecta los botones del menú principal.

func _ready() -> void:
    $VBoxContainer/Jugar.pressed.connect(_jugar)
    $VBoxContainer/Opciones.pressed.connect(_opciones)
    $VBoxContainer/Salir.pressed.connect(_salir)
    _repetir_musica()
    _restaurar_volumen_guardado()
    # En navegador no se puede cerrar la pestaña desde el juego.
    if OS.has_feature("web"):
        $VBoxContainer/Salir.visible = false
    $VBoxContainer/Jugar.grab_focus()

func _repetir_musica() -> void:
    if $MusicaMenu.stream is AudioStreamWAV:
        $MusicaMenu.stream.loop_mode = AudioStreamWAV.LOOP_FORWARD

func _restaurar_volumen_guardado() -> void:
    # Los volúmenes y la pantalla los aplica el autoload Configuracion al arrancar.
    Configuracion.aplicar_audio()

func _jugar() -> void:
    var continuar := func(): get_tree().change_scene_to_file("res://Scenes/seleccion_mundos.tscn")
    if Cinematicas.play("C01", true, continuar):
        return
    get_tree().change_scene_to_file("res://Scenes/seleccion_mundos.tscn")

func _opciones() -> void:
    get_tree().change_scene_to_file("res://Scenes/opciones.tscn")

func _salir() -> void:
    get_tree().quit()
