extends Control
## Nivel 1, Nivel 2 y Jefe final son tarjetas visuales editables.
## Cada tarjeta muestra su estado (GDD 8.3.3): medallas y restauración
## conseguidas, o la XP que falta para desbloquearla.
## Los tres niveles son jugables; cada uno recuerda su propia baliza.

const NOMBRES = [
    "Primer problema en la comunidad",
    "Basura desde el aire",
    "Rey Basurón"
]
const IDS = ["1-1", "1-2", "1-3"]
const ESCENAS = [
    "res://Scenes/Mundo1/nivel_1_comunidad.tscn",
    "res://Scenes/Mundo1/nivel_2_aire.tscn",
    "res://Scenes/Mundo1/nivel_3_rey_basuron.tscn"
]
const OBJETIVOS = [
    "Objetivo: limpiar, recoger\ny clasificar residuos",
    "Objetivo: azoteas, Ala-Sucias\ny reciclaje de residuos",
    "Objetivo: vencer al\nRey Basurón en 3 fases"
]

var nivel_elegido: int = 1

func _ready() -> void:
    $Volver.pressed.connect(_volver)
    for numero in range(1, 4):
        var boton: Button = get_node("ContenedorNiveles/Nivel%d/Margen/VBoxContainer/Seleccionar" % numero)
        boton.pressed.connect(_seleccionar.bind(numero))
    var dialogo: ConfirmationDialog = $DialogoBaliza
    dialogo.confirmed.connect(_confirmar_baliza)
    dialogo.add_button("Empezar de nuevo", true, "nuevo")
    dialogo.custom_action.connect(_accion_dialogo)
    if $MusicaMenu.stream is AudioStreamWAV:
        $MusicaMenu.stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
    _actualizar_tarjetas()

func _actualizar_tarjetas() -> void:
    $TextoXP.text = "XP total: %d" % Progreso.xp_total()
    for numero in range(1, 4):
        var id: String = IDS[numero - 1]
        var ruta: String = "ContenedorNiveles/Nivel%d/Margen/VBoxContainer/" % numero
        var estado: Label = get_node(ruta + "Estado")
        var boton: Button = get_node(ruta + "Seleccionar")
        if not Progreso.nivel_desbloqueado(id):
            estado.text = "Bloqueado: completa el nivel\nanterior (faltan %d XP)" % Progreso.xp_faltante(id)
            estado.add_theme_color_override("font_color", Color(1, 0.75, 0.6))
            boton.disabled = true
            continue
        boton.disabled = false
        var info: Dictionary = Progreso.info_nivel(id)
        if info.get("completado", false):
            var medallas: int = 0
            for m in info.get("medallas", []):
                if m:
                    medallas += 1
            estado.text = "EcoMedallas %d/3\nRestauración %d %%" % [medallas, int(info.get("restauracion", 0))]
        else:
            estado.text = OBJETIVOS[numero - 1]

func _seleccionar(numero: int) -> void:
    nivel_elegido = numero
    var id: String = IDS[numero - 1]
    if not Progreso.checkpoint_de(id).is_empty():
        $SonidoBotones.play()
        var titulo: String = "JEFE FINAL" if numero == 3 else "NIVEL %d" % numero
        $DialogoBaliza.dialog_text = "%s - %s\n\nTienes una baliza activada en este nivel.\n¿Quieres continuar desde la baliza?" % [titulo, NOMBRES[numero - 1]]
        $DialogoBaliza.popup_centered()
        return
    _entrar_nivel(numero, false)

func _confirmar_baliza() -> void:
    _entrar_nivel(nivel_elegido, true)

func _accion_dialogo(accion: StringName) -> void:
    if accion == &"nuevo":
        $DialogoBaliza.hide()
        Progreso.borrar_checkpoint(IDS[nivel_elegido - 1])
        Progreso.guardar()
        _entrar_nivel(nivel_elegido, false)

func _entrar_nivel(numero: int, desde_baliza: bool) -> void:
    Progreso.reanudar_desde_baliza = desde_baliza
    get_tree().change_scene_to_file(ESCENAS[numero - 1])

func _volver() -> void:
    get_tree().change_scene_to_file("res://Scenes/seleccion_mundos.tscn")

func _unhandled_key_input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
        get_viewport().set_input_as_handled()
        if $AvisoNivel.visible:
            $AvisoNivel.hide()
        elif $DialogoBaliza.visible:
            $DialogoBaliza.hide()
        else:
            _volver()

