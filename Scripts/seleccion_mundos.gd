extends Control
## Mantiene las cinco tarjetas originales y el desbloqueo del bosque.

func _ready() -> void:
    $Volver.pressed.connect(_volver)
    for numero in range(1, 6):
        var boton: Button = get_node("ContenedorMundos/Mundo%d/Margen/VBoxContainer/Jugar" % numero)
        if numero == 1:
            boton.pressed.connect(_abrir_mundo_1)
        elif numero == 2:
            boton.disabled = not Progreso.mundo_2_desbloqueado()
            if boton.disabled:
                boton.text = "BLOQUEADO"
                var titulo: Label = boton.get_parent().get_node("Titulo")
                titulo.text = "MUNDO 2\nEl bosque en peligro\nDerrota al Rey Basurón"
                titulo.add_theme_font_size_override("font_size", 20)
                boton.tooltip_text = "Derrota al Rey Basurón para desbloquear el Mundo 2."
            boton.pressed.connect(_abrir_mundo_2)
        elif numero == 3:
            boton.disabled = not Progreso.nivel_desbloqueado("3-1")
            boton.pressed.connect(_abrir_mundo_3)
        else:
            boton.disabled = not Progreso.nivel_desbloqueado("%d-1" % numero)
            boton.text = "BLOQUEADO" if boton.disabled else "JUGAR"
            boton.tooltip_text = "Explorar los tres niveles del mundo."
            boton.pressed.connect(_abrir_mundo_avanzado.bind(numero))
        if numero > 2 and boton.disabled:
            boton.text = "BLOQUEADO"
            boton.tooltip_text = "Completa el mundo anterior para continuar."
    if $MusicaMenu.stream is AudioStreamWAV:
        $MusicaMenu.stream.loop_mode = AudioStreamWAV.LOOP_FORWARD

func _abrir_mundo_1() -> void:
    get_tree().change_scene_to_file("res://Scenes/niveles_mundo_1.tscn")

func _abrir_mundo_2() -> void:
    if Progreso.mundo_2_desbloqueado():
        get_tree().change_scene_to_file("res://Scenes/Mundo2/seleccion_bosque_desarrollo.tscn")

func _abrir_mundo_3() -> void:
    if Progreso.nivel_desbloqueado("3-1"):
        get_tree().change_scene_to_file("res://Scenes/Mundo3/niveles_mundo_3.tscn")

func _abrir_mundo_avanzado(numero: int) -> void:
    if Progreso.nivel_desbloqueado("%d-1" % numero):
        get_tree().change_scene_to_file("res://Scenes/Mundo%d/seleccion_desarrollo.tscn" % numero)

func _proximamente(numero: int) -> void:
    $SonidoBotones.play()
    $AvisoProximamente.dialog_text = "Mundo %d: todavía no hay niveles disponibles.\nPor ahora puedes entrar a los Mundos 1, 2 (tras derrotar al Rey Basurón) y 3." % numero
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

