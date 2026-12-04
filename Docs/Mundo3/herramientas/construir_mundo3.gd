extends SceneTree
## Construye las escenas del Mundo 3: objetos (Scenes/Mundo3/Objetos) y niveles.
## Uso: correr.sh construir_mundo3.gd [objetos|1|2|3|mapa|todo]

const VISUAL = preload("res://Scripts/Sistemas/visual_ajustable.gd")
const M3: String = "res://Assets/Mundo 3/"
const OBJ: String = "res://Scenes/Mundo3/Objetos/"

var raiz: Node3D
var _cajas: Dictionary = {}
var rng := RandomNumberGenerator.new()


# =============================================================== utilidades

func _add(n: Node, padre: Node) -> Node:
	padre.add_child(n)
	n.owner = raiz
	return n


func _grupo(nombre: String, padre: Node, pos: Vector3 = Vector3.ZERO) -> Node3D:
	var n := Node3D.new()
	n.name = nombre
	n.position = pos
	return _add(n, padre)


## Caja (sin transformar) de un FBX, en caché.
func _caja_fbx(ruta: String) -> AABB:
	if _cajas.has(ruta):
		return _cajas[ruta]
	var ps: PackedScene = load(ruta)
	var tmp: Node3D = Node3D.new()
	tmp.add_child(ps.instantiate())
	var c: AABB = VISUAL.limites(tmp)
	tmp.free()
	_cajas[ruta] = c
	return c


## Pivote "nombre" con el FBX instanciado (editable en el editor) escalado
## para que su lado mayor mida "tamano" y apoyado en el suelo. Reproduce
## UtilM3.modelo() para que el script reutilice esta vista previa.
func _modelo_preview(padre: Node3D, ruta_rel: String, tamano: float, nombre: String = "Modelo", centrado: bool = false) -> Node3D:
	var ruta: String = M3 + ruta_rel
	var pivote := Node3D.new()
	pivote.name = nombre
	_add(pivote, padre)
	var inst: Node3D = (load(ruta) as PackedScene).instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
	_add(inst, pivote)
	var caja: AABB = VISUAL.limites(pivote)
	var lado: float = maxf(caja.size.x, maxf(caja.size.y, caja.size.z))
	VISUAL.ajustar(pivote, caja.size * (tamano / lado), centrado, true)
	return pivote


## FBX de escenario con escala uniforme "escala"; "apoyo" coloca su base en y.
func _fbx(padre: Node, ruta_rel: String, pos: Vector3, escala: float, rot_y: float = 0.0, nombre: String = "") -> Node3D:
	var ruta: String = M3 + ruta_rel
	var caja: AABB = _caja_fbx(ruta)
	var pivote := Node3D.new()
	pivote.name = nombre if nombre != "" else ruta_rel.get_file().get_basename()
	pivote.position = pos
	pivote.rotation.y = rot_y
	_add(pivote, padre)
	var inst: Node3D = (load(ruta) as PackedScene).instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
	inst.scale = Vector3.ONE * escala
	var centro: Vector3 = caja.get_center()
	inst.position = Vector3(-centro.x, -caja.position.y, -centro.z) * escala
	_add(inst, pivote)
	return pivote


func _alto_fbx(ruta_rel: String, escala: float) -> float:
	return _caja_fbx(M3 + ruta_rel).size.y * escala


## Baldosa de piso de 10 m con la cara superior en y = 0.
func _piso(padre: Node, ruta_rel: String, x: float, z: float, rot_y: float = 0.0) -> void:
	var caja: AABB = _caja_fbx(M3 + ruta_rel)
	var esc: float = 10.0 / maxf(caja.size.x, caja.size.z)
	_fbx(padre, ruta_rel, Vector3(x, -caja.size.y * esc, z), esc, rot_y, "%s_%d_%d" % [ruta_rel.get_file().get_basename().left(3), int(x), int(z)])


## Prop con colisión de caja (cuerpo "CuerpoPrincipal": la cámara lo transparenta).
func _prop(padre: Node, ruta_rel: String, pos: Vector3, escala: float, rot_y: float = 0.0, solido: bool = true, nombre: String = "") -> Node3D:
	var p: Node3D = _fbx(padre, ruta_rel, pos, escala, rot_y, nombre)
	if solido:
		var caja: AABB = _caja_fbx(M3 + ruta_rel)
		var cuerpo := StaticBody3D.new()
		cuerpo.name = "CuerpoPrincipal"
		_add(cuerpo, p)
		var c := CollisionShape3D.new()
		var b := BoxShape3D.new()
		b.size = Vector3(caja.size.x * escala * 0.9, caja.size.y * escala, caja.size.z * escala * 0.9)
		c.shape = b
		c.position.y = caja.size.y * escala * 0.5
		_add(c, cuerpo)
	return p


func _caja_colision(nombre: String, centro: Vector3, tam: Vector3, padre: Node) -> StaticBody3D:
	var b := StaticBody3D.new()
	b.name = nombre
	b.position = centro
	_add(b, padre)
	b.add_to_group("no_transparentar", true)
	var c := CollisionShape3D.new()
	var s := BoxShape3D.new()
	s.size = tam
	c.shape = s
	_add(c, b)
	return b


func _inst(archivo: String, nombre: String, padre: Node, pos: Vector3, props: Dictionary = {}, rot_y: float = 0.0) -> Node3D:
	var n: Node3D = (load(archivo) as PackedScene).instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
	n.name = nombre
	n.position = pos
	n.rotation.y = rot_y
	for k in props:
		n.set(k, props[k])
	return _add(n, padre)


func _o(archivo: String, nombre: String, padre: Node, pos: Vector3, props: Dictionary = {}, rot_y: float = 0.0) -> Node3D:
	return _inst(OBJ + archivo, nombre, padre, pos, props, rot_y)


func _s(arr: Array) -> Array:
	return Array(arr, TYPE_STRING, "", null)


func _v(arr: Array) -> Array:
	return Array(arr, TYPE_VECTOR3, "", null)


func _guardar(nodo: Node, ruta: String) -> void:
	var ps := PackedScene.new()
	var e: int = ps.pack(nodo)
	var r: int = ResourceSaver.save(ps, ruta)
	print("guardado ", ruta, " pack=", e, " save=", r)
	nodo.free()


# =============================================================== objetos

func _objeto(nombre_escena: String, tipo: String, script: String, props: Dictionary, preview: Array = []) -> void:
	var n: Node3D
	if tipo == "CharacterBody3D":
		n = CharacterBody3D.new()
	else:
		n = Node3D.new()
	n.name = nombre_escena.to_pascal_case()
	n.set_script(load(script))
	raiz = n
	for k in props:
		n.set(k, props[k])
	# preview = [subnodo, ruta, tamano, centrado]
	if not preview.is_empty():
		var padre: Node3D = n
		if preview[0] != "":
			padre = Node3D.new()
			padre.name = preview[0]
			_add(padre, n)
		_modelo_preview(padre, preview[1], preview[2], "Modelo", preview[3])
	_guardar(n, OBJ + nombre_escena + ".tscn")


func objetos() -> void:
	var S: String = "res://Scripts/Mundo3/"
	_objeto("nube_smog_ligera", "Node3D", S + "nube_smog.gd", {"tipo": "ligera", "radio": 3.0, "golpes_necesarios": 2}, ["Cuerpo", "Contaminacion/N35_Nube_smog_ligera.fbx", 3.0 * 1.05, true])
	_objeto("nube_smog_media", "Node3D", S + "nube_smog.gd", {"tipo": "media", "radio": 3.5, "golpes_necesarios": 2}, ["Cuerpo", "Contaminacion/O05_Nube_de_smog.fbx", 3.5 * 1.05, true])
	_objeto("nube_smog_densa", "Node3D", S + "nube_smog.gd", {"tipo": "densa", "radio": 4.5, "golpes_necesarios": 4, "altura_nube": 3.2}, ["Cuerpo", "Contaminacion/N34_Nube_smog_densa.fbx", 4.5 * 1.05, true])
	_objeto("emisor_chimenea", "Node3D", S + "emisor_smog.gd", {"modelo_emisor": "chimenea", "tamano": 6.0}, ["", "Contaminacion/O04_Chimenea_contaminante.fbx", 6.0, false])
	_objeto("emisor_pequeno", "Node3D", S + "emisor_smog.gd", {"modelo_emisor": "pequeno", "tamano": 4.0, "posicion_terminal": Vector3(2.4, 0, 1.4)}, ["", "Contaminacion/N32_Emisor_de_smog_pequeno.fbx", 4.0, false])
	_objeto("emisor_grande", "Node3D", S + "emisor_smog.gd", {"modelo_emisor": "grande", "tamano": 6.5}, ["", "Contaminacion/N33_Emisor_de_smog_grande.fbx", 6.5, false])
	_objeto("robot_emisor", "CharacterBody3D", S + "robot_emisor.gd", {}, ["Cuerpo", "Enemigos/O16_Robot_emisor_terrestre.fbx", 2.6, false])
	_objeto("robot_saboteador", "Node3D", S + "robot_saboteador.gd", {}, ["Cuerpo", "Enemigos/O17_Robot_saboteador_volador.fbx", 2.4, true])
	_objeto("purificador_calle", "Node3D", S + "purificador_calle.gd", {"saboteable": true, "tamano": 3.0}, ["", "Funcionales/O12_Purificador_de_aire.fbx", 3.0, false])
	_objeto("rack_cartuchos", "Node3D", S + "rack_cartuchos.gd", {"saboteable": true, "tamano": 2.2}, ["", "Funcionales/N28_Rack_de_cartuchos.fbx", 2.2, false])
	_objeto("dispensador_filtros", "Node3D", S + "dispensador_filtros.gd", {"saboteable": true, "tamano": 2.8}, ["", "Funcionales/O13_Dispensador_de_filtros.fbx", 2.8, false])
	_objeto("estacion_filtrado", "Node3D", S + "estacion_filtrado.gd", {"tamano": 2.4}, ["", "Funcionales/N27_Estacion_de_filtrado.fbx", 2.4, false])
	_objeto("torre_aire", "Node3D", S + "torre_aire.gd", {"tamano": 5.0}, ["", "Funcionales/N50_Purificador_de_arena.fbx", 5.0, false])
	_objeto("generador_jefe", "Node3D", S + "generador_jefe.gd", {}, ["", "Funcionales/N52_Generador_de_smog_del_jefe.fbx", 3.6, false])
	_objeto("filtro_suelto", "Node3D", S + "filtro_suelto.gd", {})
	_objeto("senor_smog", "Node3D", S + "senor_smog.gd", {})
	_objeto("niebla_zona", "Node3D", S + "niebla_zona.gd", {})
	# Cubo de oxígeno: moneda del Mundo 3 con el recolectable del Mundo 1.
	var o := Node3D.new()
	o.name = "CuboOxigeno"
	o.set_script(load("res://Scripts/Nivel/recolectable.gd"))
	o.set("clase", "moneda")
	o.set("tipo_moneda", "oxigeno")
	raiz = o
	var vis := Node3D.new()
	vis.name = "Visual"
	vis.position.y = 0.6
	_add(vis, o)
	_modelo_preview(vis, "Funcionales/O14_Cubo_de_aire_limpio.fbx", 0.9, "Modelo", true)
	var zona := Area3D.new()
	zona.name = "Zona"
	zona.position.y = 0.8
	_add(zona, o)
	var f := CollisionShape3D.new()
	f.name = "Forma"
	var s := SphereShape3D.new()
	s.radius = 0.9
	f.shape = s
	_add(f, zona)
	_guardar(o, OBJ + "cubo_oxigeno.tscn")


# =============================================================== base de nivel

func _base_nivel(nombre: String, script: String, inicio: Vector3) -> void:
	raiz = Node3D.new()
	raiz.name = nombre
	raiz.set_script(load(script))
	# Sol y ambiente del Mundo 1 (continuidad visual), con cielo más gris.
	var n2: Node = (load("res://Scenes/Mundo1/nivel_2_aire.tscn") as PackedScene).instantiate()
	for nodo in ["Ambiente", "Sol"]:
		var original: Node = n2.get_node_or_null(nodo)
		var copia: Node = original.duplicate()
		if copia is WorldEnvironment:
			var env: Environment = (original as WorldEnvironment).environment.duplicate(true)
			env.fog_enabled = true
			env.fog_light_color = Color(0.55, 0.5, 0.6)
			env.fog_density = 0.02
			env.adjustment_enabled = true
			env.adjustment_saturation = 0.6
			(copia as WorldEnvironment).environment = env
		if copia is DirectionalLight3D:
			(copia as DirectionalLight3D).light_energy = 0.55
		_add(copia, raiz)
	n2.free()
	var j: Node3D = (load("res://Scenes/Personajes/guardian.tscn") as PackedScene).instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
	j.name = "JugadorGuia"
	j.position = inicio
	_add(j, raiz)
	var hud: Node = (load("res://Scenes/Interfaz/hud_nivel.tscn") as PackedScene).instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
	hud.name = "HUD"
	_add(hud, raiz)
	var musica := AudioStreamPlayer.new()
	musica.name = "MusicaNivel"
	musica.stream = load("res://Audio/musica_menu.wav")
	musica.bus = &"Musica"
	musica.volume_db = -10.0
	musica.editor_description = "Provisional: reemplazar por la música del Mundo 3."
	_add(musica, raiz)


## Calle principal norte-sur (x = 0) y aceras de baldosas a los lados, de z0 a z1.
## La calzada es una franja plana de asfalto (como en el Mundo 1); las
## baldosas FBX con bordillos altos no se usan porque a esta escala quedarían
## escalones que el Guardián atravesaría.
func _calles(esc: Node3D, z0: float, z1: float, cruces: Array = [], cerrar_norte: bool = true) -> void:
	var pisos := _grupo("Pisos", esc)
	var largo_total: float = z0 - z1 + 10.0
	var asfalto := MeshInstance3D.new()
	asfalto.name = "Asfalto"
	var bm := BoxMesh.new()
	bm.size = Vector3(10, 0.1, largo_total)
	var ma := StandardMaterial3D.new()
	ma.albedo_color = Color(0.27, 0.27, 0.3)
	ma.roughness = 0.95
	bm.material = ma
	asfalto.mesh = bm
	asfalto.position = Vector3(0, -0.04, (z0 + z1) * 0.5)
	_add(asfalto, pisos)
	var mr := StandardMaterial3D.new()
	mr.albedo_color = Color(0.95, 0.85, 0.35)
	var z: float = z0 + 3.0
	var k: int = 0
	while z >= z1 - 3.0:
		var raya := MeshInstance3D.new()
		raya.name = "Raya_%d" % k
		var rm := BoxMesh.new()
		rm.size = Vector3(0.3, 0.04, 2.4)
		rm.material = mr
		raya.mesh = rm
		raya.position = Vector3(0, 0.02, z)
		_add(raya, pisos)
		z -= 6.0
		k += 1
	z = z0
	while z >= z1:
		for x in [-10.0, 10.0]:
			var r: String = "Pisos modulares/N10_Hormigon_limpio.fbx"
			var h: float = absf(sin(z * 0.37 + x))
			if h > 0.8:
				r = "Pisos modulares/N11_Suelo_manchas_smog.fbx"
			elif h > 0.6:
				r = "Pisos modulares/N12_Suelo_contaminado_danado.fbx"
			elif h < 0.2:
				r = "Pisos modulares/N08_Plataforma_hormigon.fbx"
			_piso(pisos, r, x, z)
		z -= 10.0
	# Colisión del suelo y límites invisibles.
	var largo: float = z0 - z1 + 10.0
	var cz: float = (z0 + z1) * 0.5
	_caja_colision("Suelo", Vector3(0, -0.5, cz), Vector3(60, 1, largo + 20), esc)
	_caja_colision("LimiteOeste", Vector3(-15.5, 3, cz), Vector3(1, 8, largo + 20), esc)
	_caja_colision("LimiteEste", Vector3(15.5, 3, cz), Vector3(1, 8, largo + 20), esc)
	_caja_colision("LimiteSur", Vector3(0, 3, z0 + 5.5), Vector3(32, 8, 1), esc)
	if not cerrar_norte:
		return
	_caja_colision("LimiteNorte", Vector3(0, 3, z1 - 5.5), Vector3(32, 8, 1), esc)
	# Bordes industriales visibles en los extremos.
	for x in [-12.0, -6.0, 0.0, 6.0, 12.0]:
		_fbx(esc, "Obstaculos/N48_Barrera_de_hormigon.fbx", Vector3(x, 0, z1 - 5.6), 2.8, PI, "BarreraNorte_%d" % int(x))


## Hileras de edificios fuera de los límites, a ambos lados.
func _edificios(z0: float, z1: float, borde: float = 16.2, nombre_grupo: String = "05_Edificios") -> void:
	var eds: Node3D = raiz.get_node_or_null(nombre_grupo)
	if eds == null:
		eds = _grupo(nombre_grupo, raiz)
	var lista: Array = [
		["Edificios/O03_Edificio_urbano_pisos.fbx", 3.0],
		["Edificios/N24_Almacen_industrial.fbx", 3.4],
		["Edificios/O02_Fabrica_chimeneas_tuberias.fbx", 3.0],
		["Edificios/N23_Edificio_urbano_contaminado.fbx", 3.2],
		["Edificios/N21_Fabrica_alternativa1.fbx", 3.0],
		["Edificios/N22_Fabrica_alternativa2.fbx", 3.4],
	]
	var i: int = 0
	var z: float = z0
	while z >= z1:
		for lado in [-1.0, 1.0]:
			var e: Array = lista[(i + (0 if lado < 0 else 3)) % lista.size()]
			var caja: AABB = _caja_fbx(M3 + String(e[0]))
			var prof: float = caja.size.z * float(e[1])
			var x: float = lado * (borde + prof * 0.5)
			_fbx(eds, String(e[0]), Vector3(x, 0, z), float(e[1]), -lado * PI / 2, "Edificio_%s_%d" % ["O" if lado < 0 else "E", int(-z)])
		z -= 11.0
		i += 1


## Farolas a los lados de la calle.
func _farolas(padre: Node, z0: float, z1: float) -> void:
	var g := _grupo("Farolas", padre)
	var z: float = z0 - 4.0
	var k: int = 0
	while z >= z1:
		var x: float = -5.6 if k % 2 == 0 else 5.6
		var f: Node3D = _prop(g, "Funcionales/O09_Farola_industrial_contaminada.fbx", Vector3(x, 0, z), 2.2, PI / 2 if x < 0 else -PI / 2, true, "Farola_%d" % k)
		var luz := OmniLight3D.new()
		luz.light_color = Color(1.0, 0.85, 0.55)
		luz.light_energy = 0.8
		luz.omni_range = 7.0
		luz.position = Vector3(0, 5.8, 0)
		_add(luz, f)
		z -= 14.0
		k += 1


func _deco(padre: Node, lista: Array) -> void:
	# lista: [ruta, pos, escala, rot, solido]
	var g := _grupo("Decoracion", padre)
	var i: int = 0
	for d in lista:
		_prop(g, String(d[0]), d[1], float(d[2]), float(d[3]) if d.size() > 3 else 0.0, bool(d[4]) if d.size() > 4 else true, "%s_%d" % [String(d[0]).get_file().get_basename().left(3), i])
		i += 1


func _ecodato(padre: Node, nombre: String, pos: Vector3, id: String, titulo: String, texto: String) -> void:
	_inst("res://Scenes/Objetos/ecodato.tscn", nombre, padre, pos, {"clase": "ecodato", "id_objeto": id, "titulo": titulo, "texto": texto})


# =============================================================== nivel 3-1

func nivel_1() -> void:
	_base_nivel("Nivel31CiudadHumo", "res://Scripts/Mundo3/nivel_3_1_ciudad_humo.gd", Vector3(0, 1.1, 1))
	var esc := _grupo("01_Escenario", raiz)
	_calles(esc, 0.0, -100.0, [-50.0])
	_edificios(2.0, -104.0)
	_farolas(esc, 0.0, -100.0)
	_deco(esc, [
		["Obstaculos/N45_Barril_industrial.fbx", Vector3(-12.5, 0, -3), 1.6],
		["Obstaculos/N45_Barril_industrial.fbx", Vector3(-11.4, 0, -4.2), 1.6],
		["Obstaculos/N44_Caja_industrial.fbx", Vector3(12.0, 0, -6.0), 1.8, 0.3],
		["Obstaculos/N47_Cerca_industrial.fbx", Vector3(-12.0, 0, -16.0), 2.2, PI / 2],
		["Funcionales/N20_Tuberia_elevada.fbx", Vector3(12.5, 0, -20.0), 2.4, PI / 2],
		["Funcionales/O10_Aire_acondicionado_industrial.fbx", Vector3(-12.5, 0, -38.0), 2.0, PI / 2],
		["Obstaculos/N49_Escombros_industriales.fbx", Vector3(4.0, 0, -44.0), 1.8, 0.0, false],
		["Obstaculos/N46_Deposito_quimico.fbx", Vector3(12.5, 0, -46.0), 1.8],
		["Obstaculos/N45_Barril_industrial.fbx", Vector3(13.0, 0, -58.0), 1.6],
		["Funcionales/O07_Tuberia_en_arco_con_valvula.fbx", Vector3(-12.6, 0, -60.0), 2.2, PI / 2],
		["Edificios/N25_Tanque_silo.fbx", Vector3(12.5, 0, -70.0), 2.6],
		["Obstaculos/N44_Caja_industrial.fbx", Vector3(-12.8, 0, -90.0), 1.8],
		["Obstaculos/N48_Barrera_de_hormigon.fbx", Vector3(-6.0, 0, -97.0), 3.0, 0.2],
		["Funcionales/O08_Medidor_de_emisiones.fbx", Vector3(5.8, 0, -8.0), 2.0, -PI / 2],
	])
	var juego := _grupo("07_Juego", raiz)
	# ---- A. Entrada: purificador y primera nube
	var a := _grupo("SectorA_Entrada", juego)
	_o("nube_smog_media.tscn", "Nube_A1", a, Vector3(0, 0, -12), {"id_foco": "A1"})
	_o("cubo_oxigeno.tscn", "Oxigeno_01", a, Vector3(-6, 0, -6), {"id_objeto": "3-1/O01"})
	_o("cubo_oxigeno.tscn", "Oxigeno_02", a, Vector3(6.5, 0, -15), {"id_objeto": "3-1/O02"})
	_ecodato(a, "EcoDato_1", Vector3(12, 0, -12), "3-1/ED1", "El smog", "El smog es una mezcla de humo y gases que flota sobre las ciudades. Hace que el cielo se vea gris y cuesta respirar.")
	# ---- B. Plaza de filtros
	var b := _grupo("SectorB_PlazaFiltros", juego)
	_o("dispensador_filtros.tscn", "Dispensador_DF1", b, Vector3(8.5, 0, -24), {"id_maquina": "DF1"}, -PI / 2)
	_o("estacion_filtrado.tscn", "Estacion_EF1", b, Vector3(-8.5, 0, -24), {"id_maquina": "EF1"}, PI / 2)
	_o("nube_smog_densa.tscn", "Nube_B1", b, Vector3(-2, 0, -33), {"id_foco": "B1"})
	_o("nube_smog_media.tscn", "Nube_B2", b, Vector3(6, 0, -38), {"id_foco": "B2"})
	_o("filtro_suelto.tscn", "Filtro_F1", b, Vector3(-11, 0, -34), {"id_objeto": "3-1/F1"})
	_o("cubo_oxigeno.tscn", "Oxigeno_03", b, Vector3(11, 0, -32), {"id_objeto": "3-1/O03"})
	# ---- C. Primer emisor y robot
	var c := _grupo("SectorC_Emisor", juego)
	_o("emisor_chimenea.tscn", "Emisor_E1", c, Vector3(-10.5, 0, -50), {"id_emisor": "E1", "posicion_terminal": Vector3(4.0, 0, 1.5)})
	_o("robot_emisor.tscn", "RobotEmisor_RE1", c, Vector3(2, 0.1, -56), {"id_robot": "RE1", "puntos_patrulla": _v([Vector3(-4, 0, 0), Vector3(4, 0, 0)])})
	_o("cubo_oxigeno.tscn", "Oxigeno_04", c, Vector3(10, 0, -52), {"id_objeto": "3-1/O04"})
	_ecodato(c, "EcoDato_2", Vector3(-13, 0, -44), "3-1/ED2", "Chimeneas y salud", "El humo de las fábricas lleva partículas muy pequeñas que entran a los pulmones. Por eso se usan filtros en las chimeneas.")
	_inst("res://Scenes/Objetos/capsula_reparacion.tscn", "Capsula_1", c, Vector3(-4, 0, -61), {"id_objeto": "3-1/CR1"})
	# ---- D. Sector principal
	var d := _grupo("SectorD_Principal", juego)
	_inst("res://Scenes/Objetos/baliza.tscn", "Baliza_P01", d, Vector3(6.5, 0, -64), {"id_baliza": "P01"})
	_o("estacion_filtrado.tscn", "Estacion_EF2", d, Vector3(-9, 0, -66), {"id_maquina": "EF2"}, PI / 2)
	_o("dispensador_filtros.tscn", "Dispensador_DF2", d, Vector3(-9, 0, -71), {"id_maquina": "DF2"}, PI / 2)
	_o("emisor_grande.tscn", "Emisor_E2", d, Vector3(10.5, 0, -78), {"id_emisor": "E2", "posicion_terminal": Vector3(-3.4, 0, 1.5)})
	_o("emisor_pequeno.tscn", "Emisor_E3", d, Vector3(-10.5, 0, -86), {"id_emisor": "E3", "posicion_terminal": Vector3(3.2, 0, 1.2)})
	_o("robot_emisor.tscn", "RobotEmisor_RE2", d, Vector3(0, 0.1, -82), {"id_robot": "RE2", "puntos_patrulla": _v([Vector3(0, 0, -4), Vector3(0, 0, 5)])})
	_o("nube_smog_media.tscn", "Nube_D1", d, Vector3(-5, 0, -74), {"id_foco": "D1"})
	_o("nube_smog_densa.tscn", "Nube_D2", d, Vector3(5, 0, -90), {"id_foco": "D2"})
	_o("nube_smog_media.tscn", "Nube_D3", d, Vector3(-3, 0, -95), {"id_foco": "D3"})
	_o("nube_smog_ligera.tscn", "Nube_Opcional", d, Vector3(12, 0, -95), {"id_foco": "OP1", "es_opcional": true})
	_o("filtro_suelto.tscn", "Filtro_F2", d, Vector3(12, 0, -84), {"id_objeto": "3-1/F2"})
	for k in range(3):
		_o("cubo_oxigeno.tscn", "Oxigeno_%02d" % (k + 5), d, Vector3(-2 + k * 3.0, 0, -68), {"id_objeto": "3-1/O%02d" % (k + 5)})
	_ecodato(d, "EcoDato_3", Vector3(-13, 0, -95), "3-1/ED3", "Menos humo", "Caminar, ir en bici o compartir el transporte hace que salga menos humo de los carros y el aire de la ciudad mejora.")
	# ---- E. Salida
	var e := _grupo("SectorE_Salida", juego)
	_inst("res://Scenes/Objetos/salida_nivel.tscn", "Salida", e, Vector3(0, 0.05, -102))
	_guardar(raiz, "res://Scenes/Mundo3/nivel_3_1_ciudad_humo.tscn")


# =============================================================== nivel 3-2

func nivel_2() -> void:
	_base_nivel("Nivel32Filtros", "res://Scripts/Mundo3/nivel_3_2_filtros.gd", Vector3(0, 1.1, 1))
	var esc := _grupo("01_Escenario", raiz)
	_calles(esc, 0.0, -110.0)
	_edificios(2.0, -114.0)
	_farolas(esc, 0.0, -110.0)
	_deco(esc, [
		["Obstaculos/N44_Caja_industrial.fbx", Vector3(-12.5, 0, -3), 1.8, 0.4],
		["Obstaculos/N45_Barril_industrial.fbx", Vector3(12.6, 0, -4.0), 1.6],
		["Funcionales/O08_Medidor_de_emisiones.fbx", Vector3(-5.8, 0, -22.0), 2.0, PI / 2],
		["Obstaculos/N47_Cerca_industrial.fbx", Vector3(12.5, 0, -22.0), 2.2, PI / 2],
		["Funcionales/N20_Tuberia_elevada.fbx", Vector3(-12.8, 0, -34.0), 2.4, PI / 2],
		["Obstaculos/N46_Deposito_quimico.fbx", Vector3(12.8, 0, -52.0), 1.8],
		["Obstaculos/N49_Escombros_industriales.fbx", Vector3(-3.5, 0, -63.0), 1.8, 0.0, false],
		["Edificios/N25_Tanque_silo.fbx", Vector3(-12.8, 0, -66.0), 2.6],
		["Funcionales/O07_Tuberia_en_arco_con_valvula.fbx", Vector3(12.8, 0, -79.0), 2.2, PI / 2],
		["Obstaculos/N45_Barril_industrial.fbx", Vector3(-12.6, 0, -90.0), 1.6],
		["Obstaculos/N44_Caja_industrial.fbx", Vector3(12.8, 0, -104.0), 1.8],
		["Funcionales/O10_Aire_acondicionado_industrial.fbx", Vector3(-12.8, 0, -106.0), 2.0, PI / 2],
	])
	var juego := _grupo("07_Juego", raiz)
	# ---- A. Entrada: el primer saboteador va por el dispensador
	var a := _grupo("SectorA_Entrada", juego)
	_o("dispensador_filtros.tscn", "Dispensador_DF1", a, Vector3(8.5, 0, -12), {"id_maquina": "DF1"}, -PI / 2)
	_o("estacion_filtrado.tscn", "Estacion_EF1", a, Vector3(-8.5, 0, -9), {"id_maquina": "EF1"}, PI / 2)
	_o("robot_saboteador.tscn", "Saboteador_RS1", a, Vector3(5, 0, -15), {"id_robot": "RS1", "alcance_busqueda": 14.0, "pausa_entre_sabotajes": 6.0, "radio_vuelo": 4.0})
	_o("cubo_oxigeno.tscn", "Oxigeno_01", a, Vector3(-4, 0, -6), {"id_objeto": "3-2/O01"})
	_o("cubo_oxigeno.tscn", "Oxigeno_02", a, Vector3(3, 0, -18), {"id_objeto": "3-2/O02"})
	_o("nube_smog_ligera.tscn", "Nube_A1", a, Vector3(-3, 0, -19), {"id_foco": "A1"})
	_ecodato(a, "EcoDato_1", Vector3(-12.5, 0, -15), "3-2/ED1", "Filtros de aire", "Un filtro atrapa el polvo y las partículas del humo. Cuando se llena hay que cambiarlo, por eso los purificadores usan cartuchos.")
	# ---- B. Calle de purificadores
	var b := _grupo("SectorB_Purificadores", juego)
	_o("rack_cartuchos.tscn", "Rack_RC1", b, Vector3(-9, 0, -27), {"id_maquina": "RC1"}, PI / 2)
	_o("purificador_calle.tscn", "Purificador_PC1", b, Vector3(8.5, 0, -30), {"id_maquina": "PC1"}, -PI / 2)
	_o("nube_smog_media.tscn", "Nube_B1", b, Vector3(3.5, 0, -34), {"id_foco": "B1"})
	_o("robot_saboteador.tscn", "Saboteador_RS2", b, Vector3(-2, 0, -36), {"id_robot": "RS2", "alcance_busqueda": 16.0})
	_o("purificador_calle.tscn", "Purificador_PC2", b, Vector3(-8.5, 0, -42), {"id_maquina": "PC2"}, PI / 2)
	_o("nube_smog_densa.tscn", "Nube_B2", b, Vector3(-2, 0, -46), {"id_foco": "B2"})
	_o("estacion_filtrado.tscn", "Estacion_EF2", b, Vector3(8.5, 0, -44), {"id_maquina": "EF2"}, -PI / 2)
	_o("cubo_oxigeno.tscn", "Oxigeno_03", b, Vector3(11, 0, -38), {"id_objeto": "3-2/O03"})
	_ecodato(b, "EcoDato_2", Vector3(12.5, 0, -25), "3-2/ED2", "Aire limpio en la calle", "Los purificadores de aire ayudan en lugares muy contaminados, pero no reemplazan reducir el humo de carros y fábricas.")
	# ---- C. Sector de niebla
	var c := _grupo("SectorC_Niebla", juego)
	_inst("res://Scenes/Objetos/baliza.tscn", "Baliza_P01", c, Vector3(6.5, 0, -50), {"id_baliza": "P01"})
	_o("estacion_filtrado.tscn", "Estacion_EF3", c, Vector3(-9, 0, -51), {"id_maquina": "EF3"}, PI / 2)
	_inst("res://Scenes/Objetos/capsula_reparacion.tscn", "Capsula_1", c, Vector3(-4, 0, -52), {"id_objeto": "3-2/CR1"})
	_o("niebla_zona.tscn", "Niebla_N1", c, Vector3(0, 0, -66), {"id_zona": "N1", "tamano": Vector3(30, 5, 24), "emisores_ids": _s(["E1", "E2"])})
	_o("emisor_chimenea.tscn", "Emisor_E1", c, Vector3(-10.5, 0, -60), {"id_emisor": "E1", "posicion_terminal": Vector3(4.0, 0, 1.5)})
	_o("emisor_pequeno.tscn", "Emisor_E2", c, Vector3(10.5, 0, -73), {"id_emisor": "E2", "posicion_terminal": Vector3(-3.2, 0, 1.2)})
	_o("robot_emisor.tscn", "RobotEmisor_RE1", c, Vector3(0, 0.1, -66), {"id_robot": "RE1", "puntos_patrulla": _v([Vector3(-4, 0, 0), Vector3(4, 0, 0)])})
	_o("nube_smog_media.tscn", "Nube_C1", c, Vector3(-4, 0, -58), {"id_foco": "C1"})
	_o("nube_smog_media.tscn", "Nube_C2", c, Vector3(5, 0, -75), {"id_foco": "C2"})
	_o("filtro_suelto.tscn", "Filtro_F1", c, Vector3(-12, 0, -71), {"id_objeto": "3-2/F1"})
	_ecodato(c, "EcoDato_3", Vector3(12.5, 0, -62), "3-2/ED3", "Ver a través del smog", "Cuando hay mucho smog cuesta ver los edificios lejanos. Esa niebla gris avisa que el aire está sucio.")
	# ---- D. Fábrica
	var d := _grupo("SectorD_Fabrica", juego)
	_o("rack_cartuchos.tscn", "Rack_RC2", d, Vector3(-9, 0, -84), {"id_maquina": "RC2"}, PI / 2)
	_o("dispensador_filtros.tscn", "Dispensador_DF2", d, Vector3(9, 0, -86), {"id_maquina": "DF2"}, -PI / 2)
	_o("robot_saboteador.tscn", "Saboteador_RS3", d, Vector3(0, 0, -90), {"id_robot": "RS3", "alcance_busqueda": 16.0})
	_o("purificador_calle.tscn", "Purificador_PC3", d, Vector3(8.5, 0, -97), {"id_maquina": "PC3"}, -PI / 2)
	_o("nube_smog_densa.tscn", "Nube_D1", d, Vector3(3.5, 0, -101), {"id_foco": "D1"})
	_o("nube_smog_media.tscn", "Nube_D2", d, Vector3(-5, 0, -94), {"id_foco": "D2"})
	_o("emisor_grande.tscn", "Emisor_E3", d, Vector3(-10.5, 0, -101), {"id_emisor": "E3", "posicion_terminal": Vector3(4.0, 0, 1.5)})
	_o("nube_smog_ligera.tscn", "Nube_Opcional", d, Vector3(12, 0, -106), {"id_foco": "OP1", "es_opcional": true})
	for k in range(3):
		_o("cubo_oxigeno.tscn", "Oxigeno_%02d" % (k + 4), d, Vector3(-2 + k * 3.0, 0, -81), {"id_objeto": "3-2/O%02d" % (k + 4)})
	# ---- E. Salida
	var e := _grupo("SectorE_Salida", juego)
	_inst("res://Scenes/Objetos/salida_nivel.tscn", "Salida", e, Vector3(0, 0.05, -110))
	_guardar(raiz, "res://Scenes/Mundo3/nivel_3_2_filtros.tscn")


# =============================================================== nivel 3-3

## Plaza abierta para el jefe: piso, límites y barreras.
func _arena(esc: Node3D, z0: float, z1: float, ancho: float) -> void:
	var pisos := _grupo("PisosArena", esc)
	# Plaza de asfalto oscuro (contraste con el humo) con un borde de baldosas.
	var asf := MeshInstance3D.new()
	asf.name = "AsfaltoArena"
	var bm := BoxMesh.new()
	bm.size = Vector3(ancho - 20.0, 0.1, z0 - z1)
	var ma := StandardMaterial3D.new()
	ma.albedo_color = Color(0.3, 0.3, 0.34)
	ma.roughness = 0.95
	bm.material = ma
	asf.mesh = bm
	asf.position = Vector3(0, -0.04, (z0 + z1) * 0.5)
	_add(asf, pisos)
	# Círculo central de la arena.
	var circ := MeshInstance3D.new()
	circ.name = "CirculoJefe"
	var cm := CylinderMesh.new()
	cm.top_radius = 9.0
	cm.bottom_radius = 9.0
	cm.height = 0.02
	cm.radial_segments = 48
	var mc := StandardMaterial3D.new()
	mc.albedo_color = Color(0.42, 0.36, 0.48)
	cm.material = mc
	circ.mesh = cm
	circ.position = Vector3(0, 0.02, -66)
	_add(circ, pisos)
	for x in [-ancho * 0.5 + 5.0, ancho * 0.5 - 5.0]:
		var z: float = z0 - 5.0
		while z >= z1 + 5.0 - 0.1:
			var h: float = absf(sin(z * 0.29 + x * 0.17))
			var r: String = "Pisos modulares/N10_Hormigon_limpio.fbx"
			if h > 0.75:
				r = "Pisos modulares/N11_Suelo_manchas_smog.fbx"
			elif h < 0.25:
				r = "Pisos modulares/N12_Suelo_contaminado_danado.fbx"
			_piso(pisos, r, x, z)
			z -= 10.0
	var cz: float = (z0 + z1) * 0.5
	var largo: float = z0 - z1
	_caja_colision("SueloArena", Vector3(0, -0.5, cz), Vector3(ancho + 20, 1, largo + 10), esc)
	_caja_colision("ArenaOeste", Vector3(-ancho * 0.5 - 0.5, 3, cz), Vector3(1, 8, largo), esc)
	_caja_colision("ArenaEste", Vector3(ancho * 0.5 + 0.5, 3, cz), Vector3(1, 8, largo), esc)
	_caja_colision("ArenaNorte", Vector3(0, 3, z1 - 0.5), Vector3(ancho + 2, 8, 1), esc)
	# Esquinas de la entrada (la calle mide 31 m).
	for lado in [-1.0, 1.0]:
		var w: float = ancho * 0.5 - 15.5
		_caja_colision("ArenaSur_%s" % ("O" if lado < 0 else "E"), Vector3(lado * (15.5 + w * 0.5), 3, z0 + 0.5), Vector3(w, 8, 1), esc)
	var g := _grupo("BordeArena", esc)
	var k := 0
	var bx: float = -ancho * 0.5 + 3.0
	while bx <= ancho * 0.5 - 3.0:
		_fbx(g, "Obstaculos/N48_Barrera_de_hormigon.fbx", Vector3(bx, 0, z1 + 0.6), 2.8, PI, "BarreraN_%d" % k)
		bx += 6.0
		k += 1


func nivel_3() -> void:
	_base_nivel("Nivel33SenorSmog", "res://Scripts/Mundo3/nivel_3_3_senor_smog.gd", Vector3(0, 1.1, 1))
	var esc := _grupo("01_Escenario", raiz)
	_calles(esc, 0.0, -30.0, [], false)
	_arena(esc, -35.0, -95.0, 44.0)
	_edificios(2.0, -30.0)
	_edificios(-38.0, -92.0, 22.7)
	_farolas(esc, 0.0, -30.0)
	_deco(esc, [
		["Obstaculos/N45_Barril_industrial.fbx", Vector3(-12.5, 0, -4), 1.6],
		["Funcionales/O08_Medidor_de_emisiones.fbx", Vector3(12.5, 0, -6.0), 2.0, -PI / 2],
		["Obstaculos/N47_Cerca_industrial.fbx", Vector3(-12.8, 0, -24.0), 2.2, PI / 2],
		["Obstaculos/N46_Deposito_quimico.fbx", Vector3(-19.5, 0, -38.0), 1.8],
		["Edificios/N25_Tanque_silo.fbx", Vector3(19.5, 0, -90.0), 2.6],
		["Edificios/N25_Tanque_silo.fbx", Vector3(-19.5, 0, -90.0), 2.6],
		["Obstaculos/N49_Escombros_industriales.fbx", Vector3(-6.0, 0, -84.0), 1.8, 0.0, false],
		["Obstaculos/N49_Escombros_industriales.fbx", Vector3(9.0, 0, -42.0), 1.6, 1.0, false],
	])
	var juego := _grupo("07_Juego", raiz)
	# ---- A. Calle de repaso
	var a := _grupo("SectorA_Repaso", juego)
	_o("nube_smog_media.tscn", "Nube_A1", a, Vector3(-3, 0, -10), {"id_foco": "A1"})
	_o("nube_smog_ligera.tscn", "Nube_A2", a, Vector3(4, 0, -18), {"id_foco": "A2"})
	_o("emisor_pequeno.tscn", "Emisor_E1", a, Vector3(-10.5, 0, -16), {"id_emisor": "E1", "posicion_terminal": Vector3(3.2, 0, 1.2)})
	_o("estacion_filtrado.tscn", "Estacion_EF1", a, Vector3(8.5, 0, -8), {"id_maquina": "EF1"}, -PI / 2)
	_o("dispensador_filtros.tscn", "Dispensador_DF1", a, Vector3(-8.5, 0, -24), {"id_maquina": "DF1"}, PI / 2)
	_o("cubo_oxigeno.tscn", "Oxigeno_01", a, Vector3(2, 0, -5), {"id_objeto": "3-3/O01"})
	_o("cubo_oxigeno.tscn", "Oxigeno_02", a, Vector3(-5, 0, -20), {"id_objeto": "3-3/O02"})
	_inst("res://Scenes/Objetos/baliza.tscn", "Baliza_P01", a, Vector3(6.5, 0, -27), {"id_baliza": "P01"})
	_inst("res://Scenes/Objetos/capsula_reparacion.tscn", "Capsula_1", a, Vector3(-3, 0, -28), {"id_objeto": "3-3/CR1"})
	_ecodato(a, "EcoDato_1", Vector3(12.5, 0, -20), "3-3/ED1", "¿Qué es la calidad del aire?", "La calidad del aire mide cuánto humo, polvo y gases hay. Muchas ciudades publican un índice para avisar cuándo es mejor no hacer ejercicio afuera.")
	# ---- B. Arena del Señor Smog
	var b := _grupo("SectorB_Arena", juego)
	_o("senor_smog.tscn", "SenorSmog", b, Vector3(0, 0, -66))
	_o("generador_jefe.tscn", "Generador_G1", b, Vector3(-13, 0, -52), {"id_generador": "G1"})
	_o("generador_jefe.tscn", "Generador_G2", b, Vector3(13, 0, -52), {"id_generador": "G2"})
	_o("generador_jefe.tscn", "Generador_G3", b, Vector3(0, 0, -84), {"id_generador": "G3"})
	_o("torre_aire.tscn", "Torre_A", b, Vector3(-16, 0, -72), {"id_maquina": "A"})
	_o("torre_aire.tscn", "Torre_B", b, Vector3(16, 0, -72), {"id_maquina": "B"})
	_o("torre_aire.tscn", "Torre_C", b, Vector3(0, 0, -44), {"id_maquina": "C"})
	_o("estacion_filtrado.tscn", "Estacion_EF2", b, Vector3(-18, 0, -42), {"id_maquina": "EF2"}, PI / 2)
	_o("estacion_filtrado.tscn", "Estacion_EF3", b, Vector3(18, 0, -84), {"id_maquina": "EF3"}, -PI / 2)
	_o("dispensador_filtros.tscn", "Dispensador_DF2", b, Vector3(18, 0, -42), {"id_maquina": "DF2"}, -PI / 2)
	for k in range(4):
		_o("cubo_oxigeno.tscn", "Oxigeno_%02d" % (k + 3), b, Vector3([-19.0, 19.0, -19.0, 8.0][k], 0, [-60.0, -60.0, -86.0, -90.0][k]), {"id_objeto": "3-3/O%02d" % (k + 3)})
	_ecodato(b, "EcoDato_2", Vector3(-20, 0, -92), "3-3/ED2", "Torres de aire limpio", "Algunas ciudades prueban torres que filtran el aire, pero solo limpian un área pequeña. Lo que más ayuda es producir menos humo.")
	_ecodato(b, "EcoDato_3", Vector3(20, 0, -92), "3-3/ED3", "El cielo azul vuelve", "Cuando bajan las emisiones de fábricas y carros, el smog se reduce en pocos días y el cielo vuelve a verse azul.")
	_inst("res://Scenes/Objetos/salida_nivel.tscn", "Salida", b, Vector3(0, 0.05, -91))
	_guardar(raiz, "res://Scenes/Mundo3/nivel_3_3_senor_smog.tscn")


func _init() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var que: String = args[0] if args.size() > 0 else "todo"
	if que in ["objetos", "todo"]:
		objetos()
	if que in ["1", "todo"]:
		nivel_1()
	if que in ["2", "todo"]:
		nivel_2()
	if que in ["3", "todo"]:
		nivel_3()
	quit()
