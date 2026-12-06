class_name HudM3
extends Node
## Indicadores del Mundo 3 que se agregan al HUD compartido sin editar
## hud_nivel.tscn: barra de FILTRO, oxígeno y cartucho, más un velo gris
## cuando el Guardián respira smog.

const D = preload("res://Scripts/Mundo3/datos_mundo3.gd")

var hud: CanvasLayer
var barra_filtro: ProgressBar
var texto_filtro: Label
var texto_oxigeno: Label
var texto_cartucho: Label
var velo: ColorRect
var velo_niebla: TextureRect
var en_niebla: bool = false
var _estilo_lleno: StyleBoxFlat
var _parpadeo: float = 0.0
var _bajo: bool = false


func configurar(h: CanvasLayer, herramientas: HerramientasM3) -> void:
	hud = h
	name = "HudM3"
	h.add_child(self)
	# Recursos centralizados: LIMPIADOR, SEMILLAS y FILTRO, en ese orden.
	var columna: VBoxContainer = h.get_node("Raiz/PanelEstado/Columna") as VBoxContainer
	h.call("set_semillas", herramientas.semillas, HerramientasM3.SEMILLAS_MAXIMAS)
	# Fila de oxígeno (moneda del Mundo 3).
	var fila_o: HBoxContainer = _fila(columna, "FilaOxigeno")
	columna.move_child(fila_o, columna.get_node("FilaCarga").get_index())
	var icono_o: ColorRect = ColorRect.new()
	icono_o.custom_minimum_size = Vector2(18, 18)
	icono_o.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	icono_o.color = Color(0.55, 0.95, 1.0)
	icono_o.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fila_o.add_child(icono_o)
	texto_oxigeno = _label(fila_o, "Oxígeno 0", 18, Color.WHITE)
	texto_cartucho = _label(fila_o, "", 16, Color(1.0, 0.9, 0.5))
	# Fila del filtro de la máscara.
	var fila_f: HBoxContainer = _fila(columna, "FilaFiltro")
	columna.move_child(fila_f, columna.get_node("FilaSemillas").get_index() + 1)
	var etiqueta_filtro := _label(fila_f, "FILTRO", 16, Color(0.75, 0.9, 1.0))
	etiqueta_filtro.custom_minimum_size = Vector2(94, 0)
	barra_filtro = ProgressBar.new()
	barra_filtro.custom_minimum_size = Vector2(150, 14)
	barra_filtro.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	barra_filtro.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	barra_filtro.show_percentage = false
	barra_filtro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var barra_base := columna.get_node("FilaCarga/BarraCarga") as ProgressBar
	barra_filtro.add_theme_stylebox_override("background", barra_base.get_theme_stylebox("background"))
	_estilo_lleno = StyleBoxFlat.new()
	_estilo_lleno.bg_color = Color(0.75, 0.9, 1.0)
	_estilo_lleno.set_corner_radius_all(4)
	barra_filtro.add_theme_stylebox_override("fill", _estilo_lleno)
	fila_f.add_child(barra_filtro)
	texto_filtro = _label(fila_f, "100 %", 16, Color.WHITE)
	texto_filtro.custom_minimum_size = Vector2(52, 0)
	texto_filtro.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	# Velo gris al respirar smog.
	velo = ColorRect.new()
	velo.name = "VeloSmog"
	velo.color = Color(0.42, 0.38, 0.48, 0.0)
	velo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	velo.set_anchors_preset(Control.PRESET_FULL_RECT)
	var raiz: Control = h.get_node("Raiz") as Control
	raiz.add_child(velo)
	raiz.move_child(velo, 0)
	# Niebla de baja visibilidad (nivel 3-2): bordes oscuros y centro claro
	# para no perder de vista al Guardián ni la flecha guía.
	velo_niebla = TextureRect.new()
	velo_niebla.name = "VeloNiebla"
	var g: Gradient = Gradient.new()
	g.set_color(0, Color(0.45, 0.42, 0.5, 0.0))
	g.set_color(1, Color(0.4, 0.37, 0.45, 0.85))
	g.add_point(0.4, Color(0.45, 0.42, 0.5, 0.35))
	var tx: GradientTexture2D = GradientTexture2D.new()
	tx.gradient = g
	tx.fill = GradientTexture2D.FILL_RADIAL
	tx.fill_from = Vector2(0.5, 0.5)
	tx.fill_to = Vector2(1.05, 0.5)
	velo_niebla.texture = tx
	velo_niebla.stretch_mode = TextureRect.STRETCH_SCALE
	velo_niebla.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	velo_niebla.mouse_filter = Control.MOUSE_FILTER_IGNORE
	velo_niebla.set_anchors_preset(Control.PRESET_FULL_RECT)
	velo_niebla.modulate.a = 0.0
	raiz.add_child(velo_niebla)
	raiz.move_child(velo_niebla, 1)
	herramientas.filtro_cambiado.connect(set_filtro)
	herramientas.cartucho_cambiado.connect(set_cartucho)
	herramientas.respirando_smog.connect(set_smog)
	Progreso.monedas_cambiadas.connect(_al_cambiar_monedas)
	set_oxigeno(Progreso.monedas("oxigeno"))
	set_filtro(herramientas.filtro, D.FILTRO_MAXIMO)
	set_cartucho(herramientas.cartucho)


func _fila(columna: VBoxContainer, nombre: String) -> HBoxContainer:
	var f: HBoxContainer = HBoxContainer.new()
	f.name = nombre
	f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	f.add_theme_constant_override("separation", 8)
	columna.add_child(f)
	return f


func _label(padre: Control, texto: String, tam: int, color: Color) -> Label:
	var l: Label = Label.new()
	l.add_theme_font_override("font", preload("res://Assets/Fonts/Fredoka/Fredoka-Medium.ttf"))
	l.text = texto
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	padre.add_child(l)
	return l


func set_filtro(valor: float, maximo: float) -> void:
	barra_filtro.max_value = maximo
	barra_filtro.value = valor
	texto_filtro.text = "%d %%" % int(round(100.0 * valor / maximo))
	_bajo = valor <= D.FILTRO_BAJO
	if not _bajo:
		_estilo_lleno.bg_color = Color(0.75, 0.9, 1.0)


func set_oxigeno(cantidad: int) -> void:
	texto_oxigeno.text = "Oxígeno %d" % cantidad


func set_cartucho(tiene: bool) -> void:
	texto_cartucho.text = "+ Cartucho" if tiene else ""


func set_smog(dentro: bool, sin_filtro: bool) -> void:
	var alfa: float = 0.0
	if dentro:
		alfa = 0.38 if sin_filtro else 0.16
	var t: Tween = create_tween()
	t.tween_property(velo, "color:a", alfa, 0.4)


## Visibilidad reducida dentro de una zona de niebla.
func set_niebla(dentro: bool) -> void:
	if dentro == en_niebla:
		return
	en_niebla = dentro
	var t: Tween = create_tween()
	t.tween_property(velo_niebla, "modulate:a", 1.0 if dentro else 0.0, 0.8)


func _al_cambiar_monedas(tipo: String, cantidad: int) -> void:
	if tipo == "oxigeno":
		set_oxigeno(cantidad)


func _process(delta: float) -> void:
	if _bajo:
		_parpadeo += delta * 6.0
		_estilo_lleno.bg_color = Color(1.0, 0.45, 0.35).lerp(Color(1.0, 0.85, 0.4), 0.5 + 0.5 * sin(_parpadeo))
