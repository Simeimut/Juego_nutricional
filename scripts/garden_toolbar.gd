class_name GardenToolbar
extends CanvasLayer

signal tool_requested(tool_id: String)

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

@onready var coin_label: Label = $Root/BottomBar/Columns/Status/CoinsPanel/CoinsRow/CoinLabel
@onready var task_label: Label = $Root/BottomBar/Columns/Status/TaskPanel/TaskRows/TaskLabel
@onready var task_progress: Label = $Root/BottomBar/Columns/Status/TaskPanel/TaskRows/TaskHeader/TaskProgress
@onready var tool_buttons: HBoxContainer = $Root/BottomBar/Columns/ToolsPanel/ToolsRows/ToolButtons
@onready var basket_label: Label = $Root/BottomBar/Columns/BasketPanel/BasketRows/BasketHeader/BasketLabel
@onready var crop_grid: GridContainer = $Root/BottomBar/Columns/BasketPanel/BasketRows/CropGrid

var _selected_tool := ""
var _tool_buttons: Dictionary = {}
var _slot_icons: Dictionary = {}
var _slot_counts: Dictionary = {}


func _ready() -> void:
	_build_tool_buttons()
	_build_crop_slots()
	GameState.progress_changed.connect(_refresh)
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


func _refresh() -> void:
	if coin_label == null:
		return
	coin_label.text = str(GameState.coin_count())
	basket_label.text = "Canasta: %d" % GameState.total_ingredients_collected()
	for crop_id in _slot_icons:
		var count := GameState.ingredient_count(String(crop_id))
		var icon := _slot_icons[crop_id] as TextureRect
		var count_label := _slot_counts[crop_id] as Label
		if icon != null:
			icon.modulate = Color.WHITE if count > 0 else Color(1.0, 1.0, 1.0, 0.30)
		if count_label != null:
			count_label.text = str(count) if count > 0 else ""
	_refresh_task()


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
	var normal := _button_style(Color("#FFFDF7"), Color("#E3CBA2"))
	var hover := _button_style(Color("#FFF2CA"), Color("#E6B65A"))
	var pressed := _button_style(Color("#F7DD9D"), Color("#D79A38"))
	for tool_id in TOOL_ORDER:
		var info: Dictionary = TOOL_INFO[tool_id]
		var button := Button.new()
		button.name = "Tool_" + String(tool_id)
		button.custom_minimum_size = Vector2(104.0, 54.0)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.focus_mode = Control.FOCUS_NONE
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		button.toggle_mode = true
		button.text = String(info["label"])
		button.icon = ArtAssets.garden_texture(String(info["asset"]))
		button.expand_icon = true
		button.add_theme_constant_override("icon_max_width", 34)
		button.alignment = HORIZONTAL_ALIGNMENT_CENTER
		button.add_theme_font_size_override("font_size", 13)
		button.add_theme_color_override("font_color", Color("#3D4D35"))
		button.add_theme_color_override("font_hover_color", Color("#2E3C29"))
		button.add_theme_color_override("font_pressed_color", Color("#2E3C29"))
		button.add_theme_stylebox_override("normal", normal)
		button.add_theme_stylebox_override("hover", hover)
		button.add_theme_stylebox_override("pressed", pressed)
		button.add_theme_stylebox_override("focus", normal)
		button.pressed.connect(_on_tool_pressed.bind(String(tool_id)))
		tool_buttons.add_child(button)
		_tool_buttons[String(tool_id)] = button


func _build_crop_slots() -> void:
	for child in crop_grid.get_children():
		child.queue_free()
	for crop_id in CROP_ORDER:
		var slot := PanelContainer.new()
		slot.name = "Crop_" + String(crop_id)
		slot.custom_minimum_size = Vector2(42.0, 38.0)
		slot.tooltip_text = String(CROP_NAMES.get(crop_id, crop_id))
		slot.mouse_filter = Control.MOUSE_FILTER_PASS
		var style := StyleBoxFlat.new()
		style.bg_color = Color(1.0, 1.0, 1.0, 0.72)
		style.border_width_left = 1
		style.border_width_top = 1
		style.border_width_right = 1
		style.border_width_bottom = 1
		style.border_color = Color("#E8D8C2")
		style.corner_radius_top_left = 11
		style.corner_radius_top_right = 11
		style.corner_radius_bottom_right = 11
		style.corner_radius_bottom_left = 11
		slot.add_theme_stylebox_override("panel", style)
		var wrapper := Control.new()
		wrapper.custom_minimum_size = Vector2(38.0, 34.0)
		wrapper.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.add_child(wrapper)
		var icon := TextureRect.new()
		icon.texture = ArtAssets.food_texture(String(crop_id))
		icon.position = Vector2(3.0, 2.0)
		icon.size = Vector2(32.0, 28.0)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		wrapper.add_child(icon)
		var count_label := Label.new()
		count_label.position = Vector2(20.0, 17.0)
		count_label.size = Vector2(18.0, 17.0)
		count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		count_label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
		count_label.add_theme_color_override("font_color", Color("#3D4D35"))
		count_label.add_theme_color_override("font_outline_color", Color("#FFF9E8"))
		count_label.add_theme_constant_override("outline_size", 3)
		count_label.add_theme_font_size_override("font_size", 11)
		count_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		wrapper.add_child(count_label)
		crop_grid.add_child(slot)
		_slot_icons[String(crop_id)] = icon
		_slot_counts[String(crop_id)] = count_label


func _button_style(fill: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_width_left = 2
	style.border_width_top = 2
	style.border_width_right = 2
	style.border_width_bottom = 2
	style.border_color = border
	style.corner_radius_top_left = 14
	style.corner_radius_top_right = 14
	style.corner_radius_bottom_right = 14
	style.corner_radius_bottom_left = 14
	style.content_margin_left = 8.0
	style.content_margin_top = 5.0
	style.content_margin_right = 8.0
	style.content_margin_bottom = 5.0
	return style


func _on_tool_pressed(tool_id: String) -> void:
	if _selected_tool == tool_id:
		tool_requested.emit("")
	else:
		tool_requested.emit(tool_id)
