extends Node3D
## Vidrio roto en el suelo: peligro de contacto (GDD 3.1.2 y 9.3).
## Quita un segmento de vida al pisarlo; hay que rodearlo o saltarlo.

@export var largo: float = 2.0
@export var ancho: float = 1.4

var _jugador_dentro: Node3D


func _ready() -> void:
	add_to_group("peligro")
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = hash(name)
	var mat: StandardMaterial3D = Resaltado.material_plano(Color(0.65, 0.95, 0.9, 0.75), 0.25)
	for i in range(int(largo * ancho * 5.0)):
		var trozo: MeshInstance3D = MeshInstance3D.new()
		var p: PrismMesh = PrismMesh.new()
		p.size = Vector3(rng.randf_range(0.12, 0.3), rng.randf_range(0.12, 0.28), 0.03)
		p.material = mat
		trozo.mesh = p
		trozo.position = Vector3(rng.randf_range(-largo, largo) * 0.5, 0.08, rng.randf_range(-ancho, ancho) * 0.5)
		trozo.rotation = Vector3(rng.randf_range(-0.6, 0.6), rng.randf() * TAU, rng.randf_range(-0.4, 0.4))
		add_child(trozo)
	var borde: MeshInstance3D = MeshInstance3D.new()
	var b: BoxMesh = BoxMesh.new()
	b.size = Vector3(largo, 0.02, ancho)
	b.material = Resaltado.material_plano(Color(0.9, 0.3, 0.2, 0.35))
	borde.mesh = b
	borde.position.y = 0.03
	add_child(borde)
	var aviso: Label3D = Label3D.new()
	aviso.font = preload("res://Assets/Fonts/Fredoka/Fredoka-Bold.ttf")
	aviso.text = "¡VIDRIO!"
	aviso.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	aviso.font_size = 40
	aviso.outline_size = 10
	aviso.pixel_size = 0.007
	aviso.modulate = Color(1, 0.6, 0.5)
	aviso.position = Vector3(0, 1.1, 0)
	add_child(aviso)
	var zona: Area3D = Area3D.new()
	zona.name = "Zona"
	var forma: CollisionShape3D = CollisionShape3D.new()
	var caja: BoxShape3D = BoxShape3D.new()
	caja.size = Vector3(largo, 0.8, ancho)
	forma.shape = caja
	forma.position.y = 0.4
	zona.add_child(forma)
	add_child(zona)
	zona.body_entered.connect(_al_entrar)
	zona.body_exited.connect(_al_salir)


func _al_entrar(cuerpo: Node3D) -> void:
	if cuerpo.is_in_group("jugador"):
		_jugador_dentro = cuerpo


func _al_salir(cuerpo: Node3D) -> void:
	if cuerpo == _jugador_dentro:
		_jugador_dentro = null


func _physics_process(_delta: float) -> void:
	# Mientras esté encima recibe daño (el segundo de invulnerabilidad lo espacia).
	if _jugador_dentro != null and is_instance_valid(_jugador_dentro):
		_jugador_dentro.call("recibir_danio", 1, global_position, "¡Vidrio roto! Rodéalo o sáltalo.")
