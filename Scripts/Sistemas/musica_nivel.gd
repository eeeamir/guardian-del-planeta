extends AudioStreamPlayer
## Banda sonora por nivel. El reproductor pertenece a la escena y usa el bus Musica.
@export var tema_combate: AudioStreamOggVorbis
var _combate_activo: bool = false
var _transicion: Tween
var _volumen_base: float

func iniciar() -> void:
	_volumen_base = volume_db
	if tema_combate != null and bool(get_parent().get("presentado")):
		stream = tema_combate
		_combate_activo = true
	_repetir()
	play()

func _repetir() -> void:
	if stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = true

func activar_combate() -> void:
	if tema_combate == null or _combate_activo:
		return
	_combate_activo = true
	if _transicion != null and _transicion.is_valid():
		_transicion.kill()
	_transicion = create_tween()
	_transicion.tween_property(self, "volume_db", -45.0, 0.45)
	_transicion.tween_callback(_cambiar_a_combate)
	_transicion.tween_property(self, "volume_db", _volumen_base, 0.65)

func _cambiar_a_combate() -> void:
	stop()
	stream = tema_combate
	_repetir()
	play()
