#COMUN


func cp_fase() -> int:
	var cp: Dictionary = Progreso.checkpoint_de("3-3")
	return int(cp.get("estado", {}).get("extra", {}).get("nivel", {}).get("fase", -1))


func usar_maquina(m: Node3D) -> void:
	var x: float = m.global_position.x
	await usar(m, Vector3(-signf(x) * 1.9 if absf(x) > 1.0 else 0.0, 0, 0 if absf(x) > 1.0 else 2.4))


func apagar_generador(g: Node3D) -> void:
	await modo("purificador")
	h.recargar_filtro(100.0)
	await cerca(g, 6.0)
	var k := 0
	while bool(g.call("escudo_activo")) and k < 10:
		await clic_en(g.call("punto_de_mira"))
		await esperar(0.7)
		k += 1
	await usar(g.get("_terminal"), Vector3(0, 0, 1.5))


func _ready() -> void:
	prefijo = "m33"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Progreso.RUTA_GUARDADO))
	Progreso.nueva_partida()
	await cargar_nivel("res://Scenes/Mundo3/nivel_3_3_senor_smog.tscn")
	ok(hud.get_node("%PanelMision").visible and get_tree().paused, "se muestra la misión del nivel 3-3")
	await cap("mision")
	await cerrar_mision()
	await esperar(0.5)
	j.set("invulnerable", 99999.0)
	print("   generadores %d, torres %d, emisores %d, focos obl %d, ecodatos %d" % [nivel.generadores.size(), nivel.torres.size(), nivel.emisores.size(), nivel.focos_obligatorios().size(), nivel.ecodatos.size()])
	ok(nivel.jefe != null and nivel.generadores.size() == 3 and nivel.torres.size() == 3, "jefe, 3 fuentes de smog y 3 torres (A, B, C)")
	ok(nivel.ecodatos.size() == 3, "3 EcoDatos")
	ok(nivel.paso_id() == "repaso", "paso 1: repaso (%s)" % nivel.paso_id())
	var torre_a: Node3D = nivel.torres[0]
	await usar_maquina(torre_a)
	ok(not torre_a.get("activa"), "una torre no se enciende antes de la fase 3")

	ok(nivel.jefe.fase == 0, "con la calle sin despejar el jefe no empieza")
	await ir(Vector3(0, 0, -28))
	Input.action_press("mover_arriba")
	await esperar(3.0)
	Input.action_release("mover_arriba")
	ok(j.global_position.z > -34.0, "el muro de humo impide entrar a la arena (z %.1f)" % j.global_position.z)
	print("== A. Repaso y baliza")
	await modo("purificador")
	for id in ["Nube_A1", "Nube_A2"]:
		var n: Node3D = nivel.get_node("07_Juego/SectorA_Repaso/" + id)
		for intento in range(4):
			if n.call("esta_limpio"):
				break
			await cerca(n, 5.0, intento)
			await disparar_a(n, 5)
		print("   ", id, " limpio ", n.call("esta_limpio"), " golpes ", n.get("golpes"), " filtro ", h.filtro)
	await usar(nivel.emisores[0].call("terminal"), Vector3(0, 0, 1.5))
	await esperar(0.3)
	ok(nivel._repaso_listo(), "calle de repaso despejada (%s)" % nivel._texto_progreso())
	ok(nivel.paso_id() == "baliza", "paso 2: baliza (%s)" % nivel.paso_id())
	await esperar(1.5)
	ok(nivel._barrera == null, "al despejar la calle se abre el muro de humo")
	await usar(nivel.balizas[0], Vector3(0, 0, 1.5))
	ok(nivel.balizas[0].get("activa"), "baliza P01 activada antes de la arena")
	ok(nivel.paso_id() == "arena", "paso 3: arena (%s)" % nivel.paso_id())

	print("== B. Fase 1")
	await ir(Vector3(0, 0, -42))
	await esperar(1.0)
	var jefe: Node3D = nivel.jefe
	ok(jefe.fase == 1 and hud.get_node("%PanelJefe").visible, "al entrar a la arena empieza la fase 1 y se ve la barra de contaminación")
	ok(cp_fase() == 1, "el inicio de la fase 1 se guarda en la baliza")
	await cap("fase1")
	await disparar_a(jefe, 2)
	ok(jefe.nucleo_golpes == 0 and jefe.fase == 1, "purificar al jefe antes de tiempo no funciona")
	# Filtro agotado: no se absorbe; la estación de la arena lo recupera.
	await esperar(3.0)
	var nube: Node3D = jefe.nube_pendiente()
	if nube != null:
		h.filtro = 0.0
		await cerca(nube, 5.0)
		if is_instance_valid(nube):
			await clic_en(nube.call("punto_de_mira"))
		await esperar(0.6)
		ok(jefe.nubes_absorbidas == 0, "con el filtro vacío no se absorben sus nubes")
	await usar_maquina(nivel.get_node("07_Juego/SectorB_Arena/Estacion_EF2"))
	ok(h.filtro >= 59.0, "la estación de la arena recarga el filtro (%.0f)" % h.filtro)
	var intentos := 0
	while jefe.fase == 1 and intentos < 60:
		intentos += 1
		if h.filtro < 30.0:
			h.recargar_filtro(100.0)
		var n2: Node3D = jefe.nube_pendiente()
		if n2 == null:
			await esperar(0.8)
			continue
		await cerca(n2, 4.5)
		if not is_instance_valid(n2):
			continue
		await clic_en(n2.call("punto_de_mira"))
		await esperar(0.5)
	ok(jefe.fase == 2, "8 nubes absorbidas: pasa a la fase 2 (intentos %d)" % intentos)

	print("== C. Fase 2")
	await esperar(0.5)
	ok(cp_fase() == 2, "el inicio de la fase 2 se guarda")
	ok(nivel.paso_id() == "fase2", "paso: fase 2 (%s)" % nivel.paso_id())
	ok(jefe.refuerzos.size() == 2, "aparecen 2 robots emisores de refuerzo")
	await usar_maquina(torre_a)
	ok(not torre_a.get("activa"), "en la fase 2 las torres siguen sin energía")
	var g1: Node3D = nivel.generadores[0]
	await usar(g1.get("_terminal"), Vector3(0, 0, 1.5))
	ok(not g1.call("esta_apagado"), "con el escudo activo la consola no apaga la fuente")
	await modo("limpieza")
	await cerca(g1, 6.0)
	await clic_en(g1.call("punto_de_mira"))
	await esperar(0.7)
	ok(int(g1.get("golpes_escudo")) == 0, "el agua no absorbe el escudo de smog")
	await apagar_generador(g1)
	ok(g1.call("esta_apagado"), "escudo absorbido + E: fuente G1 apagada")
	var xp_g: int = Progreso.xp_total()
	# Caída durante la fase 2: vuelve a la baliza, la fase sigue y G1 queda apagada.
	nivel._reaparecer()
	await esperar(1.0)
	ok(jefe.fase == 2 and g1.call("esta_apagado"), "al reaparecer en la fase 2 la fuente apagada no se reactiva")
	ok(Progreso.xp_total() == xp_g, "reaparecer no duplica XP")
	for g in nivel.generadores:
		if not g.call("esta_apagado"):
			await apagar_generador(g)
	await esperar(0.5)
	ok(jefe.fase == 3, "3 fuentes apagadas: pasa a la fase 3")

	print("== D. Fase 3 y reapertura desde la baliza")
	await esperar(0.5)
	ok(cp_fase() == 3, "el inicio de la fase 3 se guarda")
	var xp_cp: int = Progreso.xp_total()
	nivel.queue_free()
	await esperar(0.4)
	Progreso.reanudar_desde_baliza = true
	await cargar_nivel("res://Scenes/Mundo3/nivel_3_3_senor_smog.tscn")
	jefe = nivel.jefe
	j.set("invulnerable", 99999.0)
	ok(not get_tree().paused and jefe.fase == 3, "reabrir desde la baliza retoma la fase 3")
	ok(nivel.generadores.all(func(g): return g.call("esta_apagado")), "las fuentes apagadas no reaparecen")
	ok(nivel._repaso_listo(), "la calle de repaso sigue despejada")
	await esperar(0.5)
	ok(Progreso.xp_total() == xp_cp, "reabrir no duplica XP")
	ok(nivel.paso_id() == "fase3", "paso: fase 3 (%s)" % nivel.paso_id())
	await modo("purificador")
	await ir(Vector3(0, 0, -50))
	await esperar(0.8)
	await disparar_a(jefe, 2)
	ok(jefe.nucleo_golpes == 0, "sin las tres torres el núcleo no se puede purificar")
	var ta: Node3D = nivel.torres[0]
	var tb: Node3D = nivel.torres[1]
	var tc: Node3D = nivel.torres[2]
	h.filtro = 10.0
	await usar_maquina(ta)
	ok(not ta.get("activa"), "sin 30 %% de filtro la torre no se enciende")
	h.recargar_filtro(100.0)
	await usar_maquina(ta)
	ok(ta.get("activa") and is_equal_approx(h.filtro, 70.0), "torre A encendida (gasta 30 %% de filtro)")
	var xp_t: int = Progreso.xp_total()
	await usar_maquina(ta)
	ok(Progreso.xp_total() == xp_t, "activar la torre dos veces no da XP de nuevo")
	await cap("torre")
	for t in [tb, tc]:
		h.recargar_filtro(100.0)
		await usar_maquina(t)
	ok(tb.get("activa") and tc.get("activa"), "torres B y C encendidas")
	await esperar(0.3)
	ok(jefe.nucleo_expuesto() and nivel.paso_id() == "nucleo", "con las 3 torres se expone el núcleo (%s)" % nivel.paso_id())

	print("== E. Núcleo y cierre")
	await modo("limpieza")
	await cerca(jefe, 7.0)
	await disparar_a(jefe, 2)
	ok(jefe.nucleo_golpes == 0, "el agua no purifica el núcleo")
	await modo("purificador")
	h.recargar_filtro(100.0)
	var k := 0
	while jefe.fase < 4 and k < 16:
		k += 1
		if h.filtro < 20.0:
			h.recargar_filtro(100.0)
		await clic_en(jefe.call("punto_de_mira"))
		await esperar(0.6)
	ok(jefe.fase == 4, "6 purificaciones del núcleo derrotan al Señor Smog")
	await cap("derrota")
	await esperar(6.0)
	ok(nivel.terminado, "el nivel termina al despejar el cielo")
	ok(hud.get_node("%PantallaVictoria").visible, "pantalla de victoria")
	ok(Progreso.info_nivel("3-3").get("completado", false), "victoria registrada")
	var xp_fin: int = Progreso.xp_total()
	nivel.terminar_nivel()
	await esperar(0.5)
	ok(Progreso.xp_total() == xp_fin, "la victoria se registra una sola vez")
	print("   XP del nivel: %d   restauración %d %%" % [nivel.xp_nivel, nivel._porcentaje_restauracion()])
	await cap("victoria")
	resumen("NIVEL 3-3")
	get_tree().quit()
