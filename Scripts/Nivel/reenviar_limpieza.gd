extends StaticBody3D
## Pasa los chorros que recibe este cuerpo a su nodo padre (por ejemplo, al jefe).

func recibir_limpieza(potencia: float, punto: Vector3) -> void:
	var padre: Node = get_parent()
	if padre != null and padre.has_method("recibir_limpieza"):
		padre.call("recibir_limpieza", potencia, punto)
