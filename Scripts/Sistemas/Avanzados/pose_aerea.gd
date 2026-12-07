extends Node3D
## Poses aditivas sobre el esqueleto original, después de AnimationPlayer.
## No cambia la cápsula, la trayectoria ni las animaciones de los mundos 1–4.
var actor: CharacterBody3D
var rig: Skeleton3D
var estado_visual: String = "suelo"
var mezcla: float = 0.0
var aterrizaje: float = 0.0
var era_aereo: bool = false
var fase_efecto: float = 0.0
var bases: Dictionary = {}
var huesos: Dictionary = {}
var chorros: Array[MeshInstance3D] = []
var estela: CPUParticles3D

func _ready() -> void:
	process_priority=100
	rig=actor.get("esqueleto") as Skeleton3D
	if rig==null: return
	for nombre in ["Spine","Spine1","LeftArm","RightArm","LeftForeArm","RightForeArm","LeftUpLeg","RightUpLeg","LeftLeg","RightLeg","LeftFoot","RightFoot"]:
		var real: String=actor.call("_resolver_hueso",nombre)
		if not real.is_empty(): huesos[nombre]=rig.find_bone(real)
	for i in range(2):
		var chorro:=MeshInstance3D.new();var m:=CylinderMesh.new();m.top_radius=.07;m.bottom_radius=.015;m.height=.55;m.radial_segments=6
		var mat:=StandardMaterial3D.new();mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED;mat.albedo_color=Color(.17,.8,1,.75);mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA;m.material=mat;chorro.mesh=m;chorro.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(chorro);chorro.top_level=true;chorro.hide();chorros.append(chorro)
	estela=CPUParticles3D.new();estela.amount=22;estela.lifetime=.38;estela.local_coords=false;estela.direction=Vector3.DOWN;estela.spread=14;estela.initial_velocity_min=1.2;estela.initial_velocity_max=2.5;estela.gravity=Vector3.ZERO;estela.scale_amount_min=.025;estela.scale_amount_max=.06
	var punto:=SphereMesh.new();punto.radius=.5;punto.height=1;punto.radial_segments=4;punto.rings=2
	var mat:=StandardMaterial3D.new();mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED;mat.albedo_color=Color(.4,.9,1,.5);mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA;punto.material=mat;estela.mesh=punto;estela.emitting=false;estela.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;add_child(estela)

func _process(delta: float) -> void:
	if rig==null or not is_instance_valid(actor): return
	fase_efecto+=delta
	var vuelo: bool=bool(actor.get("volando"))
	var aire: bool=vuelo or not actor.is_on_floor()
	if era_aereo and not aire: aterrizaje=.42
	era_aereo=aire
	aterrizaje=maxf(0.0,aterrizaje-delta)
	var activo: bool=(aire or aterrizaje>0) and not bool(actor.get("muerto")) and not bool(actor.get("bloqueado"))
	mezcla=move_toward(mezcla,1.0 if activo else 0.0,delta*7)
	if activo and bases.is_empty():
		for nombre in huesos: bases[nombre]=rig.get_bone_pose_rotation(huesos[nombre])
	var torso: float=0.0;var brazos: float=.0;var rodilla: float=0.0;var muslo: float=0.0
	if vuelo:
		var t: float=actor.get("vuelo_t")
		if t<.17: estado_visual="despegue";torso=.32;rodilla=1.0;muslo=-.50;brazos=.25
		elif t<.34: estado_visual="impulso";torso=.72;rodilla=1.15;muslo=-.65;brazos=.55
		elif t<.74: estado_visual="vuelo";torso=.85;rodilla=.85;muslo=-.45;brazos=.65
		elif t<.91: estado_visual="planeo";torso=.65;rodilla=.45;muslo=-.25;brazos=.90
		else: estado_visual="aterrizaje";torso=.12;rodilla=.85;muslo=-.5;brazos=.35
	elif aire:
		if bool(actor.get("frenando")):estado_visual="planeo";torso=.23;rodilla=.32;muslo=-.17;brazos=.85
		elif actor.velocity.y>0:estado_visual="impulso";torso=.18;rodilla=.8;muslo=-.35;brazos=.25
		else:estado_visual="caida";torso=.08;rodilla=.45;muslo=-.15;brazos=.55
	elif aterrizaje>0:estado_visual="aterrizaje";torso=.20*aterrizaje/.42;rodilla=.90*aterrizaje/.42;muslo=-rodilla*.5;brazos=.22
	else: estado_visual="suelo"
	var pivote:=actor.get("pivote_visual") as Node3D
	pivote.rotation.x=lerpf(pivote.rotation.x,torso*mezcla,minf(1,delta*9))
	pivote.rotation.z=lerpf(pivote.rotation.z,(sin(fase_efecto*2.2)*.045 if vuelo else 0.0)*mezcla,minf(1,delta*8))
	if mezcla>0 and not bases.is_empty():
		for nombre in huesos:
			var angulo:=Vector3.ZERO
			if nombre in ["Spine","Spine1"]:angulo.x=torso*.20
			elif nombre in ["LeftUpLeg","RightUpLeg"]:angulo.x=muslo+(sin(fase_efecto*3.1)*.06 if vuelo else 0.0)
			elif nombre in ["LeftLeg","RightLeg"]:angulo.x=rodilla
			elif nombre in ["LeftArm","RightArm"]:angulo=Vector3(-.25,0,-brazos if nombre.begins_with("Left") else brazos)
			elif nombre in ["LeftForeArm","RightForeArm"]:angulo.x=-.25
			elif nombre in ["LeftFoot","RightFoot"]:angulo.x=-.18
			var i: int=huesos[nombre];var q: Quaternion=bases[nombre]*Quaternion.from_euler(angulo)
			rig.set_bone_pose_rotation(i,rig.get_bone_pose_rotation(i).slerp(q,mezcla))
	elif not activo: bases.clear()
	var propulsando: bool=activo and (vuelo or bool(actor.get("frenando")))
	for i in range(chorros.size()):
		var nombre: String="LeftFoot" if i==0 else "RightFoot"
		chorros[i].visible=propulsando
		if propulsando and huesos.has(nombre):
			var punto: Vector3=(rig.global_transform*rig.get_bone_global_pose(huesos[nombre])).origin
			var longitud: float=.8 if estado_visual in ["despegue","impulso"] else .45
			chorros[i].global_position=punto+Vector3.DOWN*longitud*.55
			chorros[i].scale.y=longitud/.55*(1.0+sin(fase_efecto*42+i)*.12)
	if estela!=null:
		estela.emitting=propulsando
		estela.global_position=actor.global_position+Vector3.DOWN*.6
