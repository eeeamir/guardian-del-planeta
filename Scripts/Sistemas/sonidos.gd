extends Node
## Singleton "Sonidos": reproduce efectos cortos en el bus Efectos.
## Los WAV de Audio/Efectos son provisionales; basta con reemplazar el archivo
## manteniendo el mismo nombre para que el juego use el sonido definitivo.

const CARPETA: String = "res://Audio/Efectos/"
const VOCES: int = 10

var _reproductores: Array[AudioStreamPlayer] = []
var _cache: Dictionary = {}
var _siguiente: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in range(VOCES):
		var r: AudioStreamPlayer = AudioStreamPlayer.new()
		r.bus = &"Efectos"
		add_child(r)
		_reproductores.append(r)


func reproducir(nombre: String, volumen_db: float = 0.0, tono: float = 1.0) -> void:
	var flujo: AudioStream = _cargar(nombre)
	if flujo == null:
		return
	var r: AudioStreamPlayer = _reproductores[_siguiente]
	_siguiente = (_siguiente + 1) % VOCES
	r.stream = flujo
	r.volume_db = volumen_db
	r.pitch_scale = tono
	r.play()


func _cargar(nombre: String) -> AudioStream:
	if _cache.has(nombre):
		return _cache[nombre]
	var ruta: String = CARPETA + nombre + ".wav"
	var flujo: AudioStream = null
	if ResourceLoader.exists(ruta):
		flujo = load(ruta) as AudioStream
	_cache[nombre] = flujo
	return flujo
