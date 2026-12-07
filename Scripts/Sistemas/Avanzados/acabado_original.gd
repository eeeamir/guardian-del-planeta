@tool
extends Node3D
@export var mundo: int = 4
func _ready() -> void:
	if mundo!=4: return
	for nodo in find_children("*","MeshInstance3D",true,false):
		var m:=nodo as MeshInstance3D
		for i in range(m.mesh.get_surface_count()):
			var original:=m.get_active_material(i) as StandardMaterial3D
			if original==null: continue
			if original.resource_name in ["rojo_luz","metal","metal_oscuro","acero"]:
				var mat:=original.duplicate() as StandardMaterial3D
				if original.resource_name=="rojo_luz":
					mat.albedo_color=Color("ffca55");mat.emission_enabled=true;mat.emission=Color("ffc049")
				else:
					mat.albedo_color=Color("55656d") if original.resource_name!="metal_oscuro" else Color("29363f")
					mat.roughness=.95
				m.set_surface_override_material(i,mat)
