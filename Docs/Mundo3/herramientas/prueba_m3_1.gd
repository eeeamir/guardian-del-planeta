#COMUN

func _ready() -> void:
	prefijo = "m31"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Progreso.RUTA_GUARDADO))
	Progreso.nueva_partida()
	await cargar_nivel("res://Scenes/Mundo3/nivel_3_1_ciudad_humo.tscn")
	ok(not hud.get_node("%PanelMision").visible and not get_tree().paused, "el nivel 3-1 comienza sin pantalla de misión")
	ok(not get_tree().paused, "el nivel sigue activo")
	await esperar(1.0)
	print("   focos %d, emisores %d, enemigos %d, estaciones filtro %d, ecodatos %d" % [nivel.focos.size(), nivel.emisores.size(), nivel.enemigos.size(), nivel.estaciones_filtro.size(), nivel.ecodatos.size()])
	ok(nivel.emisores.size() == 3 and nivel.enemigos.size() == 2, "3 emisores y 2 robots emisores")
	ok(nivel.focos_obligatorios().size() == 6, "6 nubes obligatorias (+1 opcional)")
	ok(is_equal_approx(h.filtro, 45.0), "la máscara empieza al 45 %%")
	ok(nivel.paso_id() == "purificador", "paso 1: cambiar al purificador")
	ok(hud.get_node("%Herramientas/Modo3").disabled == false and hud.get_node("%Herramientas/Modo4").disabled, "Purificador desbloqueado; Red bloqueada")
	await cap("inicio")

	print("== A. Herramienta incorrecta y purificador")
	var a1: Node3D = nivel.nube_tutorial
	await cerca(a1, 5.0)
	var carga0: float = j.carga
	await disparar_a(a1, 2)
	ok(not a1.call("esta_limpio") and int(a1.get("golpes")) == 0, "el agua no absorbe el smog")
	await tecla_q()
	ok(HerramientasM3.modo == "purificador", "Q cambia al purificador")
	ok(nivel.paso_id() == "nube", "paso 2: absorber la nube (%s)" % nivel.paso_id())
	j.carga = 0.0
	var carga1: float = j.carga
	await disparar_a(a1, 5)
	ok(a1.call("esta_limpio"), "el purificador absorbe la nube A1")
	ok(is_equal_approx(j.carga, carga1), "el purificador no gasta carga del EcoBláster (%.0f -> %.0f)" % [carga1, j.carga])
	ok(h.filtro < 45.0, "el purificador gasta filtro (%.0f %%)" % h.filtro)
	j.recargar(j.carga_maxima)
	await esperar(0.6)
	ok(nivel.paso_id() == "filtro", "paso 3: oxígeno y dispensador (%s)" % nivel.paso_id())
	await cap("nube_absorbida")

	print("== B. Oxígeno, dispensador y estación")
	var df1: Node3D = nivel.get_node("07_Juego/SectorB_PlazaFiltros/Dispensador_DF1")
	await usar(df1, Vector3(-1.8, 0, 0))
	ok(Progreso.monedas("oxigeno") == 0 and h.filtro < 100.0, "sin oxígeno el dispensador no entrega filtro ni deja saldo negativo")
	for nombre in ["SectorA_Entrada/Oxigeno_01", "SectorA_Entrada/Oxigeno_02"]:
		var o: Node3D = nivel.get_node("07_Juego/" + nombre)
		await ir(o.global_position)
		await esperar(0.3)
	ok(Progreso.monedas("oxigeno") == 2, "se recogen 2 cubos de oxígeno (%d)" % Progreso.monedas("oxigeno"))
	var xp_antes: int = Progreso.xp_total()
	await usar(df1, Vector3(-1.8, 0, 0))
	ok(is_equal_approx(h.filtro, 100.0) and Progreso.monedas("oxigeno") == 0, "dispensador: 2 oxígeno -> filtro 100 %%")
	ok(Progreso.xp_total() == xp_antes, "el oxígeno no da XP")
	await esperar(0.3)
	ok(nivel.paso_id() == "plaza", "paso 4: plaza (%s)" % nivel.paso_id())
	# Respirar smog gasta filtro; sin filtro, lento pero sin daño.
	var b1: Node3D = nivel.get_node("07_Juego/SectorB_PlazaFiltros/Nube_B1")
	h.filtro = 4.0
	var vida0: int = j.vida
	await ir(b1.global_position)
	await esperar(1.5)
	ok(h.filtro <= 0.0, "respirar smog agota el filtro")
	ok(j.vida == vida0, "sin filtro no se pierde vida")
	Input.action_press("mover_derecha")
	await esperar(0.6)
	var v_sin: float = Vector2(j.velocity.x, j.velocity.z).length()
	Input.action_release("mover_derecha")
	ok(v_sin < 5.0, "sin filtro el Guardián camina más lento (%.1f m/s)" % v_sin)
	await cap("sin_filtro")
	await clic_en(b1.call("punto_de_mira"))
	await esperar(0.6)
	ok(int(b1.get("golpes")) == 0, "con el filtro vacío el purificador no funciona")
	var ef1: Node3D = nivel.get_node("07_Juego/SectorB_PlazaFiltros/Estacion_EF1")
	await usar(ef1, Vector3(1.8, 0, 0))
	ok(is_equal_approx(h.filtro, 60.0), "la estación de filtrado recarga gratis al 60 %% (%.0f)" % h.filtro)
	await cerca(b1, 5.0)
	await disparar_a(b1, 8)
	var b2: Node3D = nivel.get_node("07_Juego/SectorB_PlazaFiltros/Nube_B2")
	await cerca(b2, 5.0)
	await disparar_a(b2, 6)
	ok(b1.call("esta_limpio") and b2.call("esta_limpio"), "nubes B1 (densa) y B2 absorbidas")
	await esperar(0.3)
	ok(nivel.paso_id() == "emisor", "paso 5: emisor (%s)" % nivel.paso_id())

	print("== C. Emisor y robot")
	var e1: Node3D = nivel.emisor_tutorial
	await esperar(0.1)
	await usar(e1.call("terminal"), Vector3(0, 0, 1.5))
	ok(e1.call("esta_apagado"), "E en la terminal apaga el emisor E1")
	var n_e1: int = e1.nubes.size()
	await esperar(8.0)
	ok(e1.nubes.size() <= n_e1, "el emisor apagado ya no crea nubes")
	ok(nivel.paso_id() == "robot", "paso 6: robot (%s)" % nivel.paso_id())
	var re1: Node3D = nivel.robot_tutorial
	h.recargar_filtro(100.0)
	await modo("limpieza")
	await cerca(re1, 5.0)
	await disparar_a(re1, 2)
	ok(int(re1.get("impactos")) == 0, "el agua no desactiva al robot emisor")
	await modo("purificador")
	j.set("invulnerable", 9999.0)
	await disparar_a(re1, 8)
	ok(re1.call("esta_neutralizado"), "el purificador desactiva al robot RE1")
	await cap("robot")
	await esperar(0.5)

	print("== D. Baliza y resto")
	var b: Node3D = nivel.balizas[0]
	j.carga = 10.0
	h.filtro = 10.0
	h.semillas = 0
	await usar(b, Vector3(0, 0, 1.5))
	ok(is_equal_approx(j.carga, j.carga_maxima) and h.filtro >= 99.0 and h.semillas == HerramientasM3.SEMILLAS_MAXIMAS, "baliza recarga limpiador, semillas y filtro")
	j.carga = 5.0
	h.filtro = 10.0
	b.call("interactuar", j)
	ok(is_equal_approx(j.carga, 5.0) and is_equal_approx(h.filtro, 10.0) and not b.call("puede_interactuar", j), "baliza activa no vuelve a recargar")
	ok(b.get("activa"), "baliza P01 activada")
	ok(not Progreso.checkpoint_de("3-1").is_empty(), "checkpoint guardado")
	print("== Baliza: restaurar")
	nivel.queue_free()
	await esperar(0.4)
	Progreso.reanudar_desde_baliza = true
	await cargar_nivel("res://Scenes/Mundo3/nivel_3_1_ciudad_humo.tscn")
	ok(not get_tree().paused, "desde la baliza no se muestra la misión")
	ok(nivel.emisor_tutorial.call("esta_apagado") and nivel.robot_tutorial.call("esta_neutralizado"), "se restauran emisor E1 y robot RE1")
	ok(nivel.nube_tutorial.call("esta_limpio"), "se restaura la nube A1 absorbida")
	ok(j.global_position.distance_to(nivel.balizas[0].call("punto_reaparicion")) < 1.5, "empieza en la baliza")
	ok(not nivel.balizas[0].call("puede_interactuar", j) and not nivel.balizas[0].is_in_group("interactuable"), "baliza restaurada sigue bloqueada")
	var xp0: int = Progreso.xp_total()
	await esperar(0.5)
	ok(Progreso.xp_total() == xp0, "restaurar no duplica XP")
	j.set("invulnerable", 9999.0)
	await modo("purificador")
	var guard := 0
	while not nivel._obligatorios_cumplidos() and guard < 20:
		guard += 1
		h.recargar_filtro(100.0)
		var t: Node3D = nivel.objetivo_tareas()
		if t == null:
			print("   (sin tarea)")
			break
		print("   tarea ", t.name, " filtro ", h.filtro, " ", nivel._texto_progreso(), " modo ", HerramientasM3.modo, " bloq ", j.get("bloqueado"), " acc ", j.get("accion_disparo"), " est ", t.get("estado"), " imp ", t.get("impactos"), " pos ", t.global_position)

		if t is TerminalM3:
			await usar(t, Vector3(0, 0, 1.5))
		elif t.has_method("esta_neutralizado"):
			await modo("purificador")
			await cerca(t, 5.0, guard)
			await disparar_a(t, 8)
		else:
			await modo("purificador")
			await cerca(t, 5.0, guard)
			await disparar_a(t, 8)
		await esperar(0.2)
	print("   ", nivel._texto_progreso())
	ok(nivel._obligatorios_cumplidos(), "objetivos obligatorios cumplidos")
	await cap("ciudad")
	await esperar(0.5)
	ok(nivel.salida.activa, "la salida se activa")
	ok(nivel.paso_id() == "salida", "paso final: salida (%s)" % nivel.paso_id())
	# EcoDatos
	for e in nivel.ecodatos:
		await ir(e.global_position)
		await esperar(0.3)
	ok(nivel._ecodatos_encontrados() == 3, "3 EcoDatos")
	print("== E. Salida")
	await ir(nivel.salida.global_position)
	await esperar(4.0)
	ok(nivel.terminado, "termina el nivel 3-1")
	ok(hud.get_node("%PantallaVictoria").visible, "pantalla de victoria")
	ok(Progreso.info_nivel("3-1").get("completado", false), "resultado guardado")
	ok(DatosMundo3.nivel_desbloqueado("3-2"), "se desbloquea el nivel 3-2")
	print("   XP del nivel: %d   restauración %d %%" % [nivel.xp_nivel, nivel._porcentaje_restauracion()])
	await cap("victoria")

	resumen("NIVEL 3-1")
	get_tree().quit()
