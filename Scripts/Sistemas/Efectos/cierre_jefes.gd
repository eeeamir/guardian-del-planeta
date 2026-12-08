extends RefCounted
## Efectos idénticos de cierre de Basurón/Tronchador. El emisor conserva
## propiedad y vida de los Tween; no cambia tiempos, azar ni reglas de combate.
static func sacudir_camara(emisor: Node, cam: Camera3D, intensidad: float, duracion: float) -> Tween:
	var t: Tween=emisor.create_tween()
	var pasos: int=maxi(2,int(ceil(duracion/0.055)))
	for i in range(pasos):
		var f: float=intensidad*(1.0-float(i)/float(pasos))
		t.tween_property(cam,"h_offset",randf_range(-f,f),duracion/float(pasos))
		t.parallel().tween_property(cam,"v_offset",randf_range(-f,f),duracion/float(pasos))
	t.tween_property(cam,"h_offset",0.0,0.07)
	t.parallel().tween_property(cam,"v_offset",0.0,0.07)
	return t

static func onda_final(emisor: Node3D, color: Color, duracion: float) -> void:
	var onda:=MeshInstance3D.new()
	var malla:=TorusMesh.new()
	malla.inner_radius=0.85
	malla.outer_radius=1.0
	malla.rings=32
	malla.ring_segments=6
	var mat:=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color=color
	malla.material=mat
	onda.mesh=malla
	onda.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	emisor.add_child(onda)
	onda.position=Vector3(0,0.12,0)
	var t: Tween=emisor.create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(onda,"scale",Vector3(5.5,0.24,5.5),duracion)
	t.parallel().tween_property(mat,"albedo_color:a",0.0,duracion)
	t.tween_callback(onda.queue_free)
