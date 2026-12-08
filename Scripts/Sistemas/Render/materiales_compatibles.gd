extends RefCounted
## Firma completa de propiedades almacenadas. Nunca equipara materiales sólo
## por color: transparencia, emisión, texturas, pases y parámetros se conservan.
## Godot cambia PROPERTY_USAGE_STORAGE según las opciones del material.
## También se relee la lista: reutilizar la de un material sin iluminación
## omitiría roughness al comparar después dos materiales iluminados.
## Los consumidores guardan esta descripción sólo durante una operación.
static func describir(material: StandardMaterial3D) -> Dictionary:
	var completa: Array=[]
	var colores: Array=[]
	var sin_texturas: bool=true
	for propiedad in material.get_property_list():
		var nombre: String = propiedad["name"]
		if (int(propiedad["usage"]) & PROPERTY_USAGE_STORAGE) == 0 or nombre in ["resource_name", "resource_path", "resource_local_to_scene"]:
			continue
		var valor: Variant=material.get(nombre)
		completa.append([nombre, valor])
		if nombre not in ["albedo_color","vertex_color_use_as_albedo","vertex_color_is_srgb"]:colores.append([nombre, valor])
		if valor is Texture2D or nombre=="next_pass" and valor!=null:sin_texturas=false
	# La representación de Color con str() redondea componentes. La firma
	# binaria conserva también diferencias pequeñas de emisión y parámetros.
	return {"firma":var_to_bytes(completa).hex_encode(),"colores":var_to_bytes(colores).hex_encode(),"sin_texturas":sin_texturas,"opaco":material.transparency==BaseMaterial3D.TRANSPARENCY_DISABLED}

static func firma(material: Material, hornear_color: bool = false) -> String:
	if material == null: return "sin_material"
	if not material is StandardMaterial3D or material.get_script()!=null: return str(material.get_instance_id())
	return describir(material)["colores" if hornear_color else "firma"]
