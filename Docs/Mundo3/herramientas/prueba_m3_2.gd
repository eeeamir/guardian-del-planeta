#COMUN

const SABOTEANDO: int = 3


func usar_maquina(m: Node3D) -> void:
	var x: float = m.global_position.x
	await usar(m, Vector3(-signf(x) * 1.9 if absf(x) > 1.0 else 0.0, 0, 0 if absf(x) > 1.0 else 1.8))


func esperar_sabotaje(rs: Node3D, maximo: float = 25.0) -> bool:
	var t: float = 0.0
	while int(rs.get("estado")) != SABOTEANDO and t < maximo:
		await esperar(0.25)
		t += 0.25
	return int(rs.get("estado")) == SABOTEANDO


func mojar_saboteador(rs: Node3D, intentos: int = 6) -> void:
	await modo("limpieza")
	var obj: Node3D = rs.get("objetivo")
	if obj == null:
		return
	await ir(obj.global_position + Vector3(2.5, 0, 2.5))
	await esperar(0.8)
	await disparar_a(rs, intentos)


func _ready() -> void:
	prefijo = "m32"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Progreso.RUTA_GUARDADO))
	Progreso.nueva_partida()
	await cargar_nivel("res://Scenes/Mundo3/nivel_3_2_filtros.tscn")
	ok(hud.get_node("%PanelMision").visible and get_tree().paused, "se muestra la misión del nivel 3-2")
	await cap("mision")
	await cerrar_mision()
	await esperar(0.5)
	var sab: Array = nivel._saboteadores()
	print("   focos obl %d, emisores %d, enemigos %d (saboteadores %d), purificadores %d, racks %d, nieblas %d, ecodatos %d" % [nivel.focos_obligatorios().size(), nivel.emisores.size(), nivel.enemigos.size(), sab.size(), nivel.purificadores.size(), nivel.racks.size(), nivel.nieblas.size(), nivel.ecodatos.size()])
	ok(sab.size() == 3 and nivel.enemigos.size() == 4, "3 saboteadores y 1 robot emisor")
	ok(nivel.emisores.size() == 3 and nivel.purificadores.size() == 3 and nivel.racks.size() == 2, "3 emisores, 3 purificadores de calle y 2 racks")
	ok(nivel.focos_obligatorios().size() == 7 and nivel.ecodatos.size() == 3, "7 nubes obligatorias (+1 opcional) y 3 EcoDatos")
	ok(is_equal_approx(h.filtro, 50.0), "la máscara empieza al 50 %%")
	ok(nivel.paso_id() == "saboteador", "paso 1: saboteador (%s)" % nivel.paso_id())

	print("== A. Primer saboteador")
	var rs1: Node3D = nivel.saboteador_tutorial
	var df1: Node3D = nivel.dispensador_tutorial
	for nombre in ["Oxigeno_01", "Oxigeno_02"]:
		await ir(nivel.get_node("07_Juego/SectorA_Entrada/" + nombre).global_position)
		await esperar(0.3)
	ok(Progreso.monedas("oxigeno") == 2, "2 cubos de oxígeno recogidos")
	ok(await esperar_sabotaje(rs1), "el saboteador avisa, baja y sabotea")
	ok(rs1.get("objetivo") == df1 and bool(df1.get("saboteada")), "la máquina saboteada es el dispensador DF1")
	await cap("sabotaje")
	var f0: float = h.filtro
	await usar_maquina(df1)
	ok(Progreso.monedas("oxigeno") == 2 and is_equal_approx(h.filtro, f0), "con el saboteador encima el dispensador no entrega filtro ni cobra oxígeno")
	h.filtro = 20.0
	await usar_maquina(nivel.get_node("07_Juego/SectorA_Entrada/Estacion_EF1"))
	ok(is_equal_approx(h.filtro, 60.0), "alternativa: la estación gratis sigue funcionando (%.0f)" % h.filtro)
	ok(nivel.paso_id() == "saboteador", "la estación no salta el paso del saboteador")
	await modo("purificador")
	var obj: Node3D = rs1.get("objetivo")
	await ir(obj.global_position + Vector3(2.5, 0, 2.5))
	await esperar(0.8)
	await disparar_a(rs1, 2)
	ok(int(rs1.get("impactos")) == 0, "el purificador no detiene al saboteador (herramienta incorrecta)")
	if int(rs1.get("estado")) != SABOTEANDO:
		await esperar_sabotaje(rs1)
	await mojar_saboteador(rs1)
	ok(rs1.call("esta_neutralizado"), "el agua neutraliza al saboteador RS1")
	ok(not bool(df1.get("saboteada")), "neutralizarlo devuelve el dispensador")
	await esperar(0.3)
	ok(nivel.paso_id() == "dispensador", "paso 2: recuperar filtros (%s)" % nivel.paso_id())
	await usar_maquina(df1)
	ok(is_equal_approx(h.filtro, 100.0) and Progreso.monedas("oxigeno") == 0, "dispensador recuperado: 2 oxígeno -> filtro 100 %%")
	await esperar(0.3)
	ok(nivel.paso_id() == "cartucho", "paso 3: cartucho (%s)" % nivel.paso_id())

	print("== B. Cartuchos y purificadores")
	var pc1: Node3D = nivel.purificador_tutorial
	var rc1: Node3D = nivel.get_node("07_Juego/SectorB_Purificadores/Rack_RC1")
	var rs2: Node3D = nivel.get_node("07_Juego/SectorB_Purificadores/Saboteador_RS2")
	await usar_maquina(pc1)
	ok(not pc1.call("esta_reparado"), "sin cartucho el purificador no se repara")
	if bool(rc1.get("saboteada")):
		print("   (el rack ya estaba saboteado)")
		if int(rs2.get("estado")) == SABOTEANDO:
			await mojar_saboteador(rs2)
		else:
			await usar_maquina(rc1)
	await usar_maquina(rc1)
	ok(h.cartucho, "el rack entrega un cartucho")
	ok(not rc1.call("puede_interactuar", j), "solo se lleva un cartucho a la vez")
	await esperar(0.2)
	ok(nivel.paso_id() == "purificador", "paso 4: purificador (%s)" % nivel.paso_id())
	await usar_maquina(pc1)
	ok(pc1.call("esta_reparado") and not h.cartucho, "el cartucho repara el purificador PC1")
	var b1: Node3D = nivel.get_node("07_Juego/SectorB_Purificadores/Nube_B1")
	var t := 0.0
	while not b1.call("esta_limpio") and t < 8.0:
		await esperar(0.5)
		t += 0.5
	ok(b1.call("esta_limpio"), "el purificador encendido absorbe la nube B1 solo")
	await cap("purificador")
	# Saboteador que se va sin ser detenido: la máquina se repara con E.
	if not rs2.call("esta_neutralizado"):
		if await esperar_sabotaje(rs2):
			var victima: Node3D = rs2.get("objetivo")
			var g := 0.0
			while int(rs2.get("estado")) == SABOTEANDO and g < 15.0:
				await esperar(0.5)
				g += 0.5
			ok(bool(victima.get("saboteada")), "si el saboteador se va, la máquina queda averiada (%s)" % victima.name)
			await usar_maquina(victima)
			ok(not bool(victima.get("saboteada")), "una máquina averiada se repara con E")
			await esperar_sabotaje(rs2)
			await mojar_saboteador(rs2)
	ok(rs2.call("esta_neutralizado"), "saboteador RS2 neutralizado")
	await esperar(0.3)
	ok(nivel.paso_id() == "baliza", "paso 5: baliza (%s)" % nivel.paso_id())

	print("== C. Baliza y niebla")
	var b: Node3D = nivel.balizas[0]
	await usar(b, Vector3(0, 0, 1.5))
	ok(b.get("activa") and not Progreso.checkpoint_de("3-2").is_empty(), "baliza P01 guarda el progreso")
	var xp_b: int = Progreso.xp_total()
	nivel.queue_free()
	await esperar(0.4)
	Progreso.reanudar_desde_baliza = true
	await cargar_nivel("res://Scenes/Mundo3/nivel_3_2_filtros.tscn")
	ok(not get_tree().paused, "desde la baliza no se muestra la misión")
	ok(nivel.saboteador_tutorial.call("esta_neutralizado") and nivel.get_node("07_Juego/SectorB_Purificadores/Saboteador_RS2").call("esta_neutralizado"), "se restauran RS1 y RS2 neutralizados")
	ok(nivel.purificador_tutorial.call("esta_reparado") and not bool(nivel.dispensador_tutorial.get("saboteada")), "se restauran PC1 reparado y DF1 funcionando")
	await esperar(0.5)
	ok(Progreso.xp_total() == xp_b, "restaurar no duplica XP")
	ok(nivel.paso_id() == "niebla", "paso 6: niebla (%s)" % nivel.paso_id())
	j.set("invulnerable", 9999.0)
	var n1: Node3D = nivel.niebla_tutorial
	await ir(Vector3(0, 0, -66))
	await esperar(1.0)
	ok(nivel.hud_m3.en_niebla, "dentro de la niebla baja la visibilidad")
	ok(nivel._objetivo_guia() != null, "la flecha guía sigue apuntando dentro de la niebla")
	await cap("niebla")
	for id in ["E1", "E2"]:
		for e in nivel.emisores:
			if String(e.get("id_emisor")) == id:
				await usar(e.call("terminal"), Vector3(0, 0, 1.5))
	await esperar(0.5)
	ok(n1.call("esta_limpia"), "al apagar E1 y E2 la niebla se despeja")
	await ir(Vector3(0, 0, -66))
	await esperar(1.0)
	ok(not nivel.hud_m3.en_niebla, "sin niebla se recupera la visibilidad")
	await cap("niebla_despejada")
	ok(nivel.paso_id() == "fabrica", "paso 7: fábrica (%s)" % nivel.paso_id())

	print("== D. Resto del barrio")
	var guard := 0
	while not nivel._obligatorios_cumplidos() and guard < 30:
		guard += 1
		h.recargar_filtro(100.0)
		var tarea: Node3D = nivel._guia_tareas()
		if tarea == null:
			print("   (sin tarea)")
			break
		print("   tarea ", tarea.name, " | ", nivel._texto_progreso())
		if tarea is RobotSaboteador:
			if int(tarea.get("estado")) != SABOTEANDO:
				await esperar_sabotaje(tarea)
			await mojar_saboteador(tarea)
		elif tarea is MaquinaAire:
			if bool(tarea.get("saboteada")) and bool(tarea.get("reservada")):
				for s in nivel._saboteadores():
					if s.get("objetivo") == tarea:
						await mojar_saboteador(s)
			await usar_maquina(tarea)
		elif tarea is TerminalM3:
			await usar(tarea, Vector3(0, 0, 1.5))
		else:
			await modo("purificador")
			await cerca(tarea, 5.0, guard)
			await disparar_a(tarea, 8)
		await esperar(0.2)
	print("   ", nivel._texto_progreso())
	ok(nivel._obligatorios_cumplidos(), "objetivos obligatorios cumplidos")
	await cap("barrio")
	await esperar(0.5)
	ok(nivel.salida.activa, "la salida se activa")
	ok(nivel.paso_id() == "salida", "paso final: salida (%s)" % nivel.paso_id())
	for e in nivel.ecodatos:
		await ir(e.global_position)
		await esperar(0.3)
	ok(nivel._ecodatos_encontrados() == 3, "3 EcoDatos")
	print("== E. Salida")
	await ir(nivel.salida.global_position)
	await esperar(4.0)
	ok(nivel.terminado, "termina el nivel 3-2")
	ok(hud.get_node("%PantallaVictoria").visible, "pantalla de victoria")
	ok(Progreso.info_nivel("3-2").get("completado", false), "resultado guardado")
	ok(DatosMundo3.nivel_desbloqueado("3-3"), "se desbloquea el nivel 3-3")
	print("   XP del nivel: %d   restauración %d %%" % [nivel.xp_nivel, nivel._porcentaje_restauracion()])
	await cap("victoria")
	resumen("NIVEL 3-2")
	get_tree().quit()
