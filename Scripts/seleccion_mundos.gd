extends Control
## Mantiene las cinco tarjetas originales; solo Mundo 1 abre niveles.

func _ready() -> void:
    $Volver.pressed.connect(_volver)
    for numero in range(1, 6):
        var boton: Button = get_node("ContenedorMundos/Mundo%d/Margen/VBoxContainer/Jugar" % numero)
        if numero == 1:
            boton.pressed.connect(_abrir_mundo_1)
        else:
            boton.pressed.connect(_proximamente.bind(numero))
    if $MusicaMenu.stream is AudioStreamWAV:
        $MusicaMenu.stream.loop_mode = AudioStreamWAV.LOOP_FORWARD

func _abrir_mundo_1() -> void:
    get_tree().change_scene_to_file("res://Scenes/niveles_mundo_1.tscn")

func _proximamente(numero: int) -> void:
    $SonidoBotones.play()
    $AvisoProximamente.dialog_text = "Mundo %d: todavía no hay niveles disponibles.\nPor ahora puedes entrar al Mundo 1." % numero
    $AvisoProximamente.popup_centered()

func _volver() -> void:
    get_tree().change_scene_to_file("res://Scenes/menu_principal.tscn")

func _unhandled_key_input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
        get_viewport().set_input_as_handled()
        if $AvisoProximamente.visible:
            $AvisoProximamente.hide()
        else:
            _volver()

