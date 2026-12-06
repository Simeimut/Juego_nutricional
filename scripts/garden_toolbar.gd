class_name GardenToolbar
extends CanvasLayer

signal tool_requested(tool_id: String)

# Carga directa (no depende del registro de clases del editor).
# Se usa "=" (no ":=") para que Godot no intente inferir el tipo del script.
const PillStyle = preload("res://scripts/pill_style.gd")

const TOOL_ORDER := ["shovel", "seeds", "watering_can"]
const TOOL_INFO := {
	"shovel": {"label": "Pala", "asset": "shovel"},
	"seeds": {"label": "Semillas", "asset": "seeds"},
	"watering_can": {"label": "Regadera", "asset": "watering_can"}
}
const CROP_ORDER := [
	"zanahoria", "tomate", "lechuga", "maiz", "brocoli", "fresa",
	"manzana", "platano", "naranja", "frijoles", "arroz", "avena"
]
const CROP_NAMES := {
	"zanahoria": "Zanahoria",
	"tomate": "Tomate",
	"lechuga": "Lechuga",
	"maiz": "Maíz",
	"brocoli": "Brócoli",
	"fresa": "Fresa",
	"manzana": "Manzana",
	"platano": "Plátano",
	"naranja": "Naranja",
	"frijoles": "Frijol",
	"arroz": "Arroz",
	"avena": "Avena"
}

# Paleta del Nivel 1.
const COLOR_CREAM := Color("#fff9eb")
const COLOR_CREAM_LIGHT := Color("#FFFDF5")
const COLOR_BROWN := Color("#bd986b")
const COLOR_GREEN := Color("#4A7C3A")
const COLOR_GREEN_SOFT := Color("#83B96C")

# Nivel de este toolbar (1 = verde, 2 = naranja, 3 = azul) para PillStyle.
const LEVEL := 1

# Medidas de la barra inferior.
const BAR_HEIGHT := 118.0
const BAR_BOTTOM_GAP := 8.0
const COMPACT_WIDTH := 1200.0

@onready var coin_label: Label = $Root/BottomBar/Columns/Status/CoinsPanel/CoinsRow/CoinLabel
@onready var task_label: Label = $Root/BottomBar/Columns/Status/TaskPanel/TaskRows/TaskLabel
@onready var task_progress: Label = $Root/BottomBar/Columns/Status/TaskPanel/TaskRows/TaskHeader/TaskProgress
@onready var task_bar: ProgressBar = $Root/BottomBar/Columns/Status/TaskPanel/TaskRows/TaskProgressBar
@onready var tool_buttons: HBoxContainer = $Root/BottomBar/Columns/ToolsPanel/ToolsRows/ToolButtons
@onready var harvest_label: Label = $Root/BottomBar/Columns/BasketPanel/BasketRows/BasketHeader/HarvestPill/HarvestLabel
@onready var crop_grid: GridContainer = $Root/BottomBar/Columns/BasketPanel/BasketRows/CropGrid
@onready var root_control: Control = $Root
@onready var bottom_bar: PanelContainer = $Root/BottomBar
@onready var status_panel: Control = $Root/BottomBar/Columns/Status
@onready var tools_panel: Control = $Root/BottomBar/Columns/ToolsPanel
@onready var basket_panel: Control = $Root/BottomBar/Columns/BasketPanel

var _selected_tool := ""
var _tool_buttons: Dictionary = {}
var _slot_panels: Dictionary = {}
var _slot_icons: Dictionary = {}
var _slot_badges: Dictionary = {}
var _slot_counts: Dictionary = {}
var _slot_style_empty: StyleBoxFlat
var _slot_style_owned: StyleBoxFlat
var _bold_font: Font = null


func _ready() -> void:
	_bold_font = _make_bold_font()
	_build_tool_buttons()
	_build_crop_slots()
	GameState.progress_changed.connect(_refresh)
	root_control.resized.connect(_layout_responsive)
	call_deferred("_layout_responsive")
	_refresh()


func _exit_tree() -> void:
	if GameState.progress_changed.is_connected(_refresh):
		GameState.progress_changed.disconnect(_refresh)


func set_selected_tool(tool_id: String) -> void:
	_selected_tool = tool_id
	for id in _tool_buttons:
		var button := _tool_buttons[id] as Button
		if button != null:
			button.set_pressed_no_signal(String(id) == tool_id)
			_update_tool_button_look(button)


func _make_bold_font() -> Font:
	var base: Font = bottom_bar.get_theme_default_font()
	if base == null:
		return null
	var variation := FontVariation.new()
	variation.base_font = base
	variation.variation_embolden = 0.7
	return variation


func _layout_responsive() -> void:
	var viewport_size := root_control.size
	if viewport_size.x <= 0.0:
		return
	var compact := viewport_size.x < COMPACT_WIDTH
	bottom_bar.offset_left = 14.0 if compact else 18.0
	bottom_bar.offset_right = -14.0 if compact else -18.0
	bottom_bar.offset_top = -(BAR_HEIGHT + BAR_BOTTOM_GAP)
	bottom_bar.offset_bottom = -BAR_BOTTOM_GAP

	# Las tres tarjetas comparten la misma altura (la da el HBox "Columns").
	# El panel de objetos absorbe el ancho sobrante (SIZE_EXPAND_FILL en el .tscn).
	status_panel.custom_minimum_size.x = 250.0 if compact else 330.0
	tools_panel.custom_minimum_size.x = 340.0 if compact else 400.0
	basket_panel.custom_minimum_size.x = 340.0

	tool_buttons.add_theme_constant_override("separation", 8 if compact else 12)
	crop_grid.add_theme_constant_override("h_separation", 6)
	crop_grid.add_theme_constant_override("v_separation", 4)
	for button in tool_buttons.get_children():
		if button is Button:
			(button as Button).custom_minimum_size = (
				Vector2(96.0, 50.0)
				if compact
				else Vector2(112.0, 50.0)
			)


func _refresh() -> void:
	if coin_label == null:
		return

	coin_label.text = str(GameState.coin_count())
	harvest_label.text = "Cosechados: %d" % GameState.harvest_count()

	var actionable := _actionable_plot_counts()

	if not _selected_tool.is_empty() and int(actionable.get(_selected_tool, 0)) == 0:
		_selected_tool = ""
		tool_requested.emit("")

	for tool_id in TOOL_ORDER:
		var button := _tool_buttons.get(tool_id) as Button
		if button == null:
			continue

		button.disabled = int(actionable.get(tool_id, 0)) == 0
		button.tooltip_text = (
			"No hay parcelas disponibles para esta herramienta."
			if button.disabled
			else "%s: %d parcela(s) disponible(s)" % [
				String(TOOL_INFO[tool_id]["label"]),
				int(actionable[tool_id])
			]
		)

	# Actualizar cantidades de ingredientes.
	for crop_id in _slot_icons:
		var count := GameState.ingredient_count(String(crop_id))
		var icon := _slot_icons[crop_id] as TextureRect
		var count_label := _slot_counts[crop_id] as Label
		var badge := _slot_badges[crop_id] as PanelContainer
		var slot := _slot_panels[crop_id] as PanelContainer

		if icon != null:
			icon.modulate = Color.WHITE if count > 0 else Color(1.0, 1.0, 1.0, 0.30)

		if count_label != null:
			count_label.text = str(count) if count < 100 else "99+"

		if badge != null:
			badge.visible = count > 0

		if slot != null:
			slot.add_theme_stylebox_override(
				"panel",
				_slot_style_owned if count > 0 else _slot_style_empty
			)
			slot.tooltip_text = "%s: %d" % [
				String(CROP_NAMES.get(crop_id, crop_id)),
				count
			]

	_refresh_task()


func _actionable_plot_counts() -> Dictionary:
	var counts := {"shovel": 0, "seeds": 0, "watering_can": 0}
	for index in range(GameState.GARDEN_PLOTS):
		var plot: Dictionary = GameState.get_plot(index)
		var state := String(plot.get("state", "empty"))
		if state == "empty":
			counts["shovel"] = int(counts["shovel"]) + 1
		elif state == "prepared":
			counts["seeds"] = int(counts["seeds"]) + 1
		elif state == "planted" and int(plot.get("water", 0)) < 3:
			counts["watering_can"] = int(counts["watering_can"]) + 1
	return counts


func _refresh_task() -> void:
	var prepared := 0
	var growing := 0
	var ready := 0
	for index in range(GameState.GARDEN_PLOTS):
		var plot: Dictionary = GameState.get_plot(index)
		match String(plot.get("state", "empty")):
			"prepared":
				prepared += 1
			"planted":
				if int(plot.get("water", 0)) >= 3:
					ready += 1
				else:
					growing += 1
	task_progress.text = "%d/%d listos" % [ready, GameState.GARDEN_PLOTS]
	task_bar.max_value = float(GameState.GARDEN_PLOTS)
	task_bar.value = float(ready)
	if ready > 0:
		task_label.text = "¡Hay %d cultivo%s listo%s! Tócalo%s para cosechar y ganar monedas." % [
			ready,
			"" if ready == 1 else "s",
			"" if ready == 1 else "s",
			"" if ready == 1 else "s"
		]
	elif growing > 0:
		task_label.text = "Cuida tus cultivos: usa la regadera hasta completar sus 3 riegos."
	elif prepared > 0:
		task_label.text = "Siembra semillas en %d parcela%s preparada%s." % [
			prepared,
			"" if prepared == 1 else "s",
			"" if prepared == 1 else "s"
		]
	else:
		task_label.text = "Prepara la tierra con la pala, siembra y riega. ¡Tu granja te espera!"


func _build_tool_buttons() -> void:
	for child in tool_buttons.get_children():
		child.queue_free()
	_tool_buttons.clear()

	var colors: Dictionary = PillStyle.palette(LEVEL)

	# Reposo: crema limpia con borde inferior grueso café (4 px) para dar volumen.
	var normal := _pill_button_style(Color("#FFFDF7"), COLOR_BROWN, 4, 4)
	var hover := _pill_button_style(Color("#FFF3D6"), COLOR_BROWN, 4, 4)
	# Seleccionada: píldora verde 3D "apretada" (borde inferior de 2 px).
	var pressed := _pill_button_style(
		colors["pressed"] as Color, colors["border"] as Color, 2, 4
	)
	var disabled := _pill_button_style(Color("#EAE6DC"), Color("#CFC6B4"), 4, 4)

	for tool_id in TOOL_ORDER:
		var info: Dictionary = TOOL_INFO[tool_id]
		var button := Button.new()

		button.name = "Tool_" + String(tool_id)
		button.custom_minimum_size = Vector2(112.0, 50.0)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.size_flags_vertical = Control.SIZE_SHRINK_CENTER

		button.focus_mode = Control.FOCUS_NONE
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		button.toggle_mode = true
		button.text = String(info["label"])
		button.icon = ArtAssets.garden_texture(String(info["asset"]))
		button.expand_icon = true

		# Ícono arriba, texto abajo: nunca se encima.
		button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		button.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		button.alignment = HORIZONTAL_ALIGNMENT_CENTER
		button.add_theme_constant_override("icon_max_width", 28)
		button.add_theme_constant_override("h_separation", 0)
		button.add_theme_font_size_override("font_size", 13)
		if _bold_font != null:
			button.add_theme_font_override("font", _bold_font)

		# Reposo: texto oscuro. Seleccionada: texto blanco con contorno.
		button.add_theme_color_override("font_color", Color("#40533A"))
		button.add_theme_color_override("font_hover_color", Color("#34482F"))
		button.add_theme_color_override("font_pressed_color", PillStyle.TEXT_COLOR)
		button.add_theme_color_override("font_hover_pressed_color", PillStyle.TEXT_COLOR)
		button.add_theme_color_override("font_disabled_color", Color("#999184"))
		button.add_theme_color_override("font_outline_color", PillStyle.OUTLINE_COLOR)
		button.add_theme_constant_override("outline_size", 0)
		button.add_theme_color_override("icon_disabled_color", Color(1.0, 1.0, 1.0, 0.45))

		button.add_theme_stylebox_override("normal", normal)
		button.add_theme_stylebox_override("hover", hover)
		button.add_theme_stylebox_override("pressed", pressed)
		button.add_theme_stylebox_override("hover_pressed", pressed)
		button.add_theme_stylebox_override("disabled", disabled)
		button.add_theme_stylebox_override("focus", normal)

		button.pressed.connect(_on_tool_pressed.bind(String(tool_id)))
		button.toggled.connect(func(_on: bool) -> void: _update_tool_button_look(button))

		tool_buttons.add_child(button)
		_tool_buttons[String(tool_id)] = button


func _update_tool_button_look(button: Button) -> void:
	# El contorno oscuro solo se ve cuando el botón está seleccionado.
	button.add_theme_constant_override(
		"outline_size", PillStyle.OUTLINE_SIZE if button.button_pressed else 0
	)


func _build_crop_slots() -> void:
	for child in crop_grid.get_children():
		child.queue_free()
	_slot_panels.clear()
	_slot_icons.clear()
	_slot_badges.clear()
	_slot_counts.clear()

	_slot_style_empty = _slot_style(COLOR_CREAM, COLOR_BROWN)
	_slot_style_owned = _slot_style(COLOR_CREAM_LIGHT, COLOR_GREEN_SOFT)

	var badge_style := StyleBoxFlat.new()
	badge_style.bg_color = COLOR_GREEN
	badge_style.set_border_width_all(1)
	badge_style.border_color = COLOR_CREAM
	badge_style.set_corner_radius_all(8)
	badge_style.content_margin_left = 5.0
	badge_style.content_margin_right = 5.0
	badge_style.content_margin_top = 0.0
	badge_style.content_margin_bottom = 1.0

	for crop_id in CROP_ORDER:
		var slot := PanelContainer.new()
		slot.name = "Crop_" + String(crop_id)
		slot.custom_minimum_size = Vector2(44.0, 34.0)
		slot.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		slot.size_flags_vertical = Control.SIZE_EXPAND_FILL
		slot.tooltip_text = String(CROP_NAMES.get(crop_id, crop_id))
		slot.mouse_filter = Control.MOUSE_FILTER_PASS
		slot.add_theme_stylebox_override("panel", _slot_style_empty)

		var content := Control.new()
		content.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.add_child(content)

		# Ícono de 26x26 centrado.
		var center := CenterContainer.new()
		center.mouse_filter = Control.MOUSE_FILTER_IGNORE
		content.add_child(center)
		center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

		var icon := TextureRect.new()
		icon.texture = ArtAssets.food_texture(String(crop_id))
		icon.custom_minimum_size = Vector2(26.0, 26.0)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		center.add_child(icon)

		# Pastilla con la cantidad, esquina inferior derecha.
		var badge := PanelContainer.new()
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		badge.add_theme_stylebox_override("panel", badge_style)
		badge.visible = false
		content.add_child(badge)
		badge.anchor_left = 1.0
		badge.anchor_top = 1.0
		badge.anchor_right = 1.0
		badge.anchor_bottom = 1.0
		badge.offset_left = 3.0
		badge.offset_top = 3.0
		badge.offset_right = 3.0
		badge.offset_bottom = 3.0
		badge.grow_horizontal = Control.GROW_DIRECTION_BEGIN
		badge.grow_vertical = Control.GROW_DIRECTION_BEGIN

		var count_label := Label.new()
		count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		count_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		count_label.add_theme_color_override("font_color", COLOR_CREAM_LIGHT)
		count_label.add_theme_font_size_override("font_size", 10)
		if _bold_font != null:
			count_label.add_theme_font_override("font", _bold_font)
		count_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		badge.add_child(count_label)

		crop_grid.add_child(slot)
		_slot_panels[String(crop_id)] = slot
		_slot_icons[String(crop_id)] = icon
		_slot_badges[String(crop_id)] = badge
		_slot_counts[String(crop_id)] = count_label


func _slot_style(fill: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.set_border_width_all(2)
	style.border_color = border
	style.set_corner_radius_all(10)
	style.content_margin_left = 3.0
	style.content_margin_top = 3.0
	style.content_margin_right = 3.0
	style.content_margin_bottom = 3.0
	return style


## Helper reutilizable: píldora 3D (ver pill_style.gd). Igual para Nivel 2 y 3,
## solo cambia LEVEL / la paleta.
func _pill_button_style(
	fill: Color,
	border: Color,
	bottom_width: int = PillStyle.RAISED_BOTTOM,
	raised_bottom: int = PillStyle.RAISED_BOTTOM
) -> StyleBoxFlat:
	return PillStyle.button_style(fill, border, bottom_width, raised_bottom, 8.0, 2.0)


func _on_tool_pressed(tool_id: String) -> void:
	if _selected_tool == tool_id:
		tool_requested.emit("")
	else:
		tool_requested.emit(tool_id)
