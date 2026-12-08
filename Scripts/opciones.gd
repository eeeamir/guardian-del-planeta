extends Control
## Solo lógica; el diseño y los controles son nodos de opciones.tscn.
## Los cambios se ven al instante y quedan guardados (autoload Configuracion).
## APLICAR guarda también los volúmenes y vuelve a aplicar la pantalla.

@onready var general: HSlider = $PanelOpciones/VolumenGeneral
@onready var musica: HSlider = $PanelOpciones/VolumenMusica
@onready var efectos: HSlider = $PanelOpciones/VolumenEfectos
@onready var resolucion: OptionButton = $PanelOpciones/Resolucion
@onready var pantalla_completa: CheckButton = $PanelOpciones/PantallaCompleta

func _ready() -> void:
    $Volver.pressed.connect(_volver)
    $Aplicar.pressed.connect(_aplicar)
    _cargar()
    var acceso := Button.new()
    acceso.text = "Accesibilidad y calidad"
    acceso.position = Vector2(80,760)
    acceso.custom_minimum_size = Vector2(360,60)
    add_child(acceso)
    acceso.pressed.connect(NavegacionGuardian.opciones_accesibles)
    Configuracion.aplicar_texto(self)
    general.value_changed.connect(_actualizar_audio)
    musica.value_changed.connect(_actualizar_audio)
    efectos.value_changed.connect(_actualizar_audio)
    pantalla_completa.toggled.connect(_al_cambiar_pantalla_completa)
    resolucion.item_selected.connect(_al_cambiar_resolucion)
    Configuracion.pantalla_cambiada.connect(_al_cambiar_modo_ventana)
    _actualizar_audio(0.0)
    if OS.has_feature("web"):
        # En navegador la resolución la decide la ventana del navegador.
        resolucion.disabled = true
        resolucion.tooltip_text = "En la versión web el juego se adapta a la ventana del navegador."
    if $MusicaMenu.stream is AudioStreamWAV:
        $MusicaMenu.stream.loop_begin = 0
        $MusicaMenu.stream.loop_end = int($MusicaMenu.stream.get_length()*$MusicaMenu.stream.mix_rate)
        $MusicaMenu.stream.loop_mode = AudioStreamWAV.LOOP_FORWARD

func _cargar() -> void:
    general.set_value_no_signal(Configuracion.volumenes["general"])
    musica.set_value_no_signal(Configuracion.volumenes["musica"])
    efectos.set_value_no_signal(Configuracion.volumenes["efectos"])
    resolucion.select(Configuracion.resolucion)
    # Refleja el estado real de la ventana (también si se cambió con F11).
    pantalla_completa.set_pressed_no_signal(Configuracion.esta_en_pantalla_completa() or Configuracion.pantalla_completa)
    resolucion.disabled = pantalla_completa.button_pressed

func _actualizar_audio(_valor: float) -> void:
    $PanelOpciones/ValorGeneral.text = "%d %%" % int(general.value)
    $PanelOpciones/ValorMusica.text = "%d %%" % int(musica.value)
    $PanelOpciones/ValorEfectos.text = "%d %%" % int(efectos.value)
    Configuracion.cambiar_volumen("general", general.value)
    Configuracion.cambiar_volumen("musica", musica.value)
    Configuracion.cambiar_volumen("efectos", efectos.value)

func _al_cambiar_pantalla_completa(activa: bool) -> void:
    $SonidoBotones.play()
    resolucion.disabled = activa or OS.has_feature("web")
    Configuracion.cambiar_pantalla_completa(activa)

func _al_cambiar_resolucion(indice: int) -> void:
    Configuracion.cambiar_resolucion(indice)

func _al_cambiar_modo_ventana(completa: bool) -> void:
    pantalla_completa.set_pressed_no_signal(completa)
    resolucion.disabled = completa or OS.has_feature("web")

func _aplicar() -> void:
    $SonidoBotones.play()
    Configuracion.resolucion = resolucion.selected
    Configuracion.pantalla_completa = pantalla_completa.button_pressed
    Configuracion.guardar()
    Configuracion.aplicar_pantalla()

func _volver() -> void:
    # Los volúmenes se guardan al salir aunque no se pulse APLICAR.
    Configuracion.guardar()
    NavegacionGuardian.ir("res://Scenes/menu_principal.tscn")

func _unhandled_key_input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
        get_viewport().set_input_as_handled()
        _volver()

