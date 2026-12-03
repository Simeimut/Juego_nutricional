extends Node2D

const KitchenUtensilsScript := preload("res://scripts/kitchen_utensils.gd")

const RECIPE_ID := "ensalada_colorida"
const REQUIRED := {
	"lechuga": 1,
	"tomate": 1,
	"zanahoria": 1,
	"maiz": 1
}
const INGREDIENT_NAMES := {
	"lechuga": "Lechuga",
	"tomate": "Tomate",
	"zanahoria": "Zanahoria",
	"maiz": "Maíz"
}
const EXTRA_IDS := [
	"arroz", "frijoles", "brocoli", "avena",
	"manzana", "platano", "naranja", "fresa", "pastel"
]
const EXTRA_NAMES := {
	"arroz": "Arroz",
	"frijoles": "Frijoles",
	"brocoli": "Brócoli",
	"avena": "Avena",
	"manzana": "Manzana",
	"platano": "Plátano",
	"naranja": "Naranja",
	"fresa": "Fresa",
	"pastel": "Pastel"
}
const INGREDIENT_GROUPS := {
	"lechuga": "Verduras",
	"tomate": "Verduras",
	"zanahoria": "Verduras",
	"maiz": "Granos",
	"arroz": "Granos",
	"frijoles": "Legumbres",
	"brocoli": "Verduras",
	"avena": "Granos",
	"manzana": "Frutas",
	"platano": "Frutas",
	"naranja": "Frutas",
	"fresa": "Frutas",
	"pastel": "Panadería"
}
const PLATE_ART_SCALE := 0.62
const PLATE_OFFSETS := [
	Vector2(-74.0, -44.0), Vector2(66.0, -50.0),
	Vector2(-52.0, 58.0), Vector2(70.0, 52.0),
	Vector2(0.0, -8.0), Vector2(-86.0, 14.0),
	Vector2(86.0, 16.0), Vector2(0.0, 78.0)
]
const PLATE_ROTATIONS := [-12.0, 14.0, -8.0, 11.0, 6.0, -16.0, 18.0, -5.0]

const INK := Color("#2D3A2E")
const MUTED_INK := Color("#788679")
const MINT := Color("#dcebd8")
const CREAM := Color("#fffdf8")
const PINK := Color("#f5dce2")
const LEMON := Color("#edf0bd")
const WASH := Color("#dceef2")


class KitchenCard extends Button:
	var controller: Node
	var ingredient_id: String
	var ingredient_name: String
	var font_size: int = 16
	var extra: bool = false

	func _get_drag_data(_at_position: Vector2) -> Variant:
		if disabled or controller == null:
			return null
		var preview := Label.new()
		preview.text = ingredient_name
		preview.add_theme_color_override("font_color", INK)
		preview.add_theme_font_size_override("font_size", font_size)
		set_drag_preview(preview)
		return {"ingredient_id": ingredient_id, "extra": extra}


class IngredientCard extends KitchenCard:
	func _init() -> void:
		font_size = 18
		extra = false


class ExtraCard extends KitchenCard:
	func _init() -> void:
		font_size = 16
		extra = true


class PlateDropArea extends Control:
	var controller: Node

	func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
		if controller == null or typeof(data) != TYPE_DICTIONARY:
			return false
		return bool(controller.call("can_accept_ingredient", data)) or bool(controller.call("can_accept_extra", data))

	func _drop_data(_at_position: Vector2, data: Variant) -> void:
		if controller == null or typeof(data) != TYPE_DICTIONARY:
			return
		var ingredient_id := String(data.get("ingredient_id", ""))
		if bool(controller.call("can_accept_extra", data)):
			controller.call("add_extra_to_plate", ingredient_id)
		else:
			controller.call("add_ingredient_to_plate", ingredient_id)


class DressingOverlay extends Control:
	const MAX_POINTS := 256
	const MIN_POINT_DISTANCE_SQ := 16.0

	var points := PackedVector2Array()
	var drawing := false

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				drawing = true
				points.clear()
				_append_point(event.position)
			elif drawing:
				drawing = false
				queue_redraw()
		elif event is InputEventMouseMotion and drawing:
			_append_point(event.position)
		elif event is InputEventScreenTouch:
			drawing = event.pressed
			if event.pressed:
				points.clear()
				_append_point(event.position)
			else:
				queue_redraw()
		elif event is InputEventScreenDrag and drawing:
			_append_point(event.position)
		if event is InputEventMouseButton or event is InputEventScreenTouch or event is InputEventScreenDrag:
			accept_event()

	func _append_point(point: Vector2) -> void:
		if not points.is_empty() and points[points.size() - 1].distance_squared_to(point) < MIN_POINT_DISTANCE_SQ:
			return
		points.append(point)
		if points.size() > MAX_POINTS:
			points.remove_at(0)
		queue_redraw()

	func _draw() -> void:
		if points.size() > 1:
			draw_polyline(points, Color("#efad69"), 7.0, true)
			for index in range(0, points.size(), 2):
				draw_circle(points[index], 3.0, Color("#ffdf9a"))


@onready var hud: GameHUD = $HUD
@onready var completion_root: Control = $CompletionLayer/CompletionRoot
@onready var plate_center: Node2D = $KitchenArtLayer/PlateCenter
@onready var empty_plate: Sprite2D = $KitchenArtLayer/PlateCenter/EmptyPlate
@onready var ingredient_layer: Node2D = $KitchenArtLayer/PlateCenter/IngredientLayer
@onready var finished_salad: Sprite2D = $KitchenArtLayer/PlateCenter/FinishedSalad
@onready var cutting_board: Sprite2D = $KitchenArtLayer/CuttingBoard
@onready var dressing_bowl: Sprite2D = $KitchenArtLayer/DressingBowl
@onready var tongs: Sprite2D = $KitchenArtLayer/Tongs

var _ingredient_cards: Dictionary = {}
var _extra_buttons: Dictionary = {}
var _dressing_buttons: Dictionary = {}
var _placed_ingredients: Array[String] = []
var _extra_placed: Array[String] = []
var _layout_nodes: Array[Control] = []
var _progress_dots: Array[Control] = []
var _ui_layer: CanvasLayer
var _root_ui: Control
var _plate: PlateDropArea
var _wash_button: Button
var _cut_button: Button
var _eat_button: Button
var _fridge_button: Button
var _step_hint: Label
var _basket_label: Label
var _dressing_overlay: DressingOverlay
var _reward_overlay: ColorRect
var _character: TextureRect
var _reaction_label: Label
var _character_tween: Tween
var _style_cache: Dictionary = {}
var _time: float = 0.0
var _washed := false
var _cut := false
var _eating := false
var _salad_finished := false
var _dressing_mode := ""
var _reduce := false
var _utensils: Control
var _utensils_announced := false
var _board_base_rotation := 0.0
var _tongs_base_rotation := 0.0
var _bowl_base_scale := Vector2.ONE


func _ready() -> void:
	_reduce = GameState.reduce_motion_enabled()
	hud.show_touch_controls = false
	hud.show_inventory = false
	hud.info_text = ""
	var top_bar := hud.get_node("Root/TopBar") as Control
	top_bar.visible = false
	var inventory_panel := hud.get_node("Root/InventoryPanel") as Control
	inventory_panel.visible = false
	var message_panel := hud.get_node("Root/MessagePanel") as Control
	message_panel.anchor_left = 0.0
	message_panel.anchor_top = 0.0
	message_panel.anchor_right = 0.0
	message_panel.anchor_bottom = 0.0
	message_panel.offset_left = 40.0
	message_panel.offset_right = 312.0
	message_panel.offset_top = 78.0
	message_panel.offset_bottom = 142.0
	_connect_kitchen_art()
	_build_flatlay()
	_setup_utensils()
	GameState.progress_changed.connect(_refresh_inventory)
	_refresh_inventory()


func _exit_tree() -> void:
	if _character_tween != null and _character_tween.is_valid():
		_character_tween.kill()
	if GameState.progress_changed.is_connected(_refresh_inventory):
		GameState.progress_changed.disconnect(_refresh_inventory)


func _process(delta: float) -> void:
	_time += delta
	if _reduce:
		return
	if _character != null:
		_character.position.y = sin(_time * 2.3) * 1.2
	if cutting_board != null:
		cutting_board.rotation = _board_base_rotation + sin(_time * 0.7) * 0.015
	if tongs != null:
		tongs.rotation = _tongs_base_rotation + sin(_time * 1.2 + 1.0) * 0.05
	if dressing_bowl != null:
		dressing_bowl.scale = _bowl_base_scale * (1.0 + sin(_time * 1.1) * 0.008)


func _setup_utensils() -> void:
	var layer := CanvasLayer.new()
	layer.name = "UtensilCanvas"
	layer.layer = 3
	add_child(layer)
	_utensils = KitchenUtensilsScript.new()
	_utensils.name = "KitchenUtensils"
	layer.add_child(_utensils)
	_utensils.connect("processed_changed", _on_utensils_processed)


func _on_utensils_processed(count: int, total: int) -> void:
	if hud == null:
		return
	if count >= total and not _utensils_announced:
		_utensils_announced = true
		hud.show_message("¡Ya usaste todos los utensilios! La cocina está viva.", 3.2)
	elif count == 1:
		hud.show_message("¡Bien! Arrastra los utensilios y descubre qué hacen.", 2.6)


func _connect_kitchen_art() -> void:
	_apply_kitchen_sprite(empty_plate, "empty_plate")
	_apply_kitchen_sprite(cutting_board, "cutting_board")
	_apply_kitchen_sprite(dressing_bowl, "dressing_bowl")
	_apply_kitchen_sprite(tongs, "tongs")
	_apply_kitchen_sprite(finished_salad, "finished_salad")
	_board_base_rotation = cutting_board.rotation
	_tongs_base_rotation = tongs.rotation
	_bowl_base_scale = dressing_bowl.scale
	finished_salad.visible = false
	finished_salad.modulate = Color.WHITE
	finished_salad.scale = Vector2.ONE * PLATE_ART_SCALE


func _apply_kitchen_sprite(sprite: Sprite2D, asset_id: String) -> void:
	if sprite == null:
		return
	var texture := ArtAssets.kitchen_texture(asset_id)
	if texture != null:
		sprite.texture = texture
	ArtAssets.add_shadow(sprite, sprite.texture)


func can_accept_ingredient(data: Variant) -> bool:
	if not _washed or _cut or _salad_finished or _eating or _dressing_mode != "" or typeof(data) != TYPE_DICTIONARY:
		return false
	var ingredient_id := String(data.get("ingredient_id", ""))
	return REQUIRED.has(ingredient_id) and not _placed_ingredients.has(ingredient_id) and GameState.ingredient_count(ingredient_id) >= 1


func add_ingredient_to_plate(ingredient_id: String) -> void:
	if not can_accept_ingredient({"ingredient_id": ingredient_id}):
		return
	_placed_ingredients.append(ingredient_id)
	AudioManager.play_pop()
	_add_plate_icon(ingredient_id)
	_react("¡Bien!")
	_update_steps()
	_refresh_inventory()


func can_accept_extra(data: Variant) -> bool:
	if _cut or _salad_finished or _eating or _dressing_mode != "" or typeof(data) != TYPE_DICTIONARY:
		return false
	var ingredient_id := String(data.get("ingredient_id", ""))
	return EXTRA_IDS.has(ingredient_id) and not _extra_placed.has(ingredient_id) and GameState.ingredient_count(ingredient_id) >= 1


func add_extra_to_plate(ingredient_id: String) -> void:
	if not can_accept_extra({"ingredient_id": ingredient_id}):
		return
	if not GameState.use_ingredients({ingredient_id: 1}):
		return
	_extra_placed.append(ingredient_id)
	AudioManager.play_pop()
	_add_plate_icon(ingredient_id, true)
	_react("¡Bien!")
	hud.show_message("¡Qué rico toque de %s!" % String(EXTRA_NAMES[ingredient_id]).to_lower(), 2.6)
	_update_steps()
	_refresh_inventory()


func _build_flatlay() -> void:
	_ui_layer = CanvasLayer.new()
	_ui_layer.name = "FlatlayCanvas"
	_ui_layer.layer = 1
	add_child(_ui_layer)

	_root_ui = Control.new()
	_root_ui.name = "FlatlayUI"
	_root_ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui_layer.add_child(_root_ui)

	var table_shadow := Panel.new()
	table_shadow.position = Vector2(350.0, 152.0)
	table_shadow.size = Vector2(580.0, 408.0)
	var shadow_style := StyleBoxFlat.new()
	shadow_style.bg_color = Color(0.40, 0.27, 0.17, 0.16)
	shadow_style.set_corner_radius_all(40)
	table_shadow.add_theme_stylebox_override("panel", shadow_style)
	table_shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root_ui.add_child(table_shadow)

	var table_frame := Panel.new()
	table_frame.name = "TableFrame"
	table_frame.position = Vector2(360.0, 164.0)
	table_frame.size = Vector2(560.0, 388.0)
	table_frame.add_theme_stylebox_override("panel", _panel_style(Color("#C78B56"), Color("#9B643F"), 32))
	table_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root_ui.add_child(table_frame)

	var table_rim := Panel.new()
	table_rim.name = "TableRim"
	table_rim.position = Vector2(366.0, 170.0)
	table_rim.size = Vector2(548.0, 376.0)
	var rim_style := StyleBoxFlat.new()
	rim_style.bg_color = Color("#D9A06B")
	rim_style.border_color = Color("#B98556")
	rim_style.set_border_width_all(2)
	rim_style.set_corner_radius_all(27)
	table_rim.add_theme_stylebox_override("panel", rim_style)
	table_rim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root_ui.add_child(table_rim)

	var background := ColorRect.new()
	background.name = "GinghamTablecloth"
	background.position = Vector2(372.0, 174.0)
	background.size = Vector2(536.0, 362.0)
	var gingham := ShaderMaterial.new()
	gingham.shader = ArtAssets.shader("res://assets/ui/gingham.gdshader")
	gingham.set_shader_parameter("checks", Vector2(17.0, 11.0))
	gingham.set_shader_parameter("base_color", Color("#FFF6E8"))
	gingham.set_shader_parameter("check_color", Color("#F7DDE0"))
	gingham.set_shader_parameter("stripe_color", Color("#EBC9CE"))
	background.material = gingham
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root_ui.add_child(background)

	_build_top_bar()
	_build_left_column()
	_build_plate()
	_build_right_column()
	_build_bottom_bar()
	_build_reward_card()


func _register_layout(node: Control, node_name: String) -> void:
	node.name = node_name
	_layout_nodes.append(node)
	var desired_size := node.size
	if node.has_meta("desired_size"):
		desired_size = node.get_meta("desired_size")
	_root_ui.add_child(node)
	if node is TextureRect:
		node.set_deferred("custom_minimum_size", Vector2.ZERO)
		node.set_deferred("size", desired_size)


func _build_top_bar() -> void:
	var back_button := _make_button("Volver | Cocina saludable", CREAM)
	_register_layout(back_button, "Layout_BackPill")
	back_button.position = Vector2(40.0, 24.0)
	back_button.size = Vector2(250.0, 44.0)
	back_button.pressed.connect(func() -> void:
		AudioManager.play_click()
		SceneManager.go("res://scenes/main_menu.tscn")
	)

	var board := Panel.new()
	_register_layout(board, "Layout_RecipeBoard")
	board.position = Vector2(520.0, 16.0)
	board.size = Vector2(240.0, 85.0)
	board.add_theme_stylebox_override("panel", _panel_style(Color("#3F5A49"), Color("#b9cdb3"), 16))
	board.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var column := VBoxContainer.new()
	column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	column.offset_left = 12.0
	column.offset_top = 8.0
	column.offset_right = -12.0
	column.offset_bottom = -8.0
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation", 2)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board.add_child(column)

	var title := _make_label("Ensalada colorida", 20, Color("#FFFDF2"))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)

	var dots_row := HBoxContainer.new()
	dots_row.alignment = BoxContainer.ALIGNMENT_CENTER
	dots_row.add_theme_constant_override("separation", 10)
	dots_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(dots_row)
	for index in range(4):
		var dot := Panel.new()
		dot.custom_minimum_size = Vector2(12.0, 12.0)
		dot.add_theme_stylebox_override("panel", _panel_style(Color.WHITE, Color("#b9cdb3"), 6))
		dot.modulate = Color("#dbe7d6")
		dots_row.add_child(dot)
		_progress_dots.append(dot)

	var basket := Panel.new()
	_register_layout(basket, "Layout_BasketPill")
	basket.position = Vector2(1030.0, 24.0)
	basket.size = Vector2(210.0, 42.0)
	basket.add_theme_stylebox_override("panel", _panel_style(CREAM, Color("#e5dfd3"), 21))
	basket.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_basket_label = _make_label("Canasta: 0", 18, INK)
	_basket_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_basket_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_basket_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	basket.add_child(_basket_label)

	_fridge_button = _make_button("Refrigerador", MINT)
	_register_layout(_fridge_button, "Layout_FridgeButton")
	_fridge_button.position = Vector2(1030.0, 74.0)
	_fridge_button.size = Vector2(210.0, 38.0)
	_fridge_button.pressed.connect(_take_from_fridge)


func _build_left_column() -> void:
	var sink_texture := ArtAssets.texture("res://assets/kitchen/sink.svg")
	var sink_icon := _make_texture_rect(sink_texture, Vector2(95.0, 150.0), Vector2(130.0, 76.0))
	sink_icon.custom_minimum_size = Vector2.ZERO
	sink_icon.size = Vector2(130.0, 76.0)
	_register_layout(sink_icon, "Layout_SinkIcon")

	var sink_label := _make_label("Fregadero", 14, MUTED_INK)
	_register_layout(sink_label, "Layout_SinkLabel")
	sink_label.position = Vector2(40.0, 230.0)
	sink_label.size = Vector2(200.0, 26.0)
	sink_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	for index in range(2):
		var ingredient_id: String = String(["lechuga", "tomate"][index])
		var card := _make_ingredient_card(ingredient_id)
		_register_layout(card, "Layout_Card_%s" % ingredient_id)
		card.position = Vector2(40.0, 280.0 + float(index) * 140.0)


func _build_plate() -> void:
	_plate = PlateDropArea.new()
	_plate.controller = self
	_register_layout(_plate, "Layout_Plate")
	_plate.position = Vector2(490.0, 200.0)
	_plate.size = Vector2(300.0, 300.0)
	_plate.mouse_filter = Control.MOUSE_FILTER_STOP

	_dressing_overlay = DressingOverlay.new()
	_dressing_overlay.position = Vector2(-150.0, -150.0)
	_dressing_overlay.size = Vector2(300.0, 300.0)
	_dressing_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plate_center.add_child(_dressing_overlay)


func _build_right_column() -> void:
	for index in range(2):
		var ingredient_id: String = String(["zanahoria", "maiz"][index])
		var card := _make_ingredient_card(ingredient_id)
		_register_layout(card, "Layout_Card_%s" % ingredient_id)
		card.position = Vector2(1040.0, 280.0 + float(index) * 140.0)

	var character_id := GameState.selected_character()
	if character_id == "":
		character_id = "nina"
	var frame := Panel.new()
	_register_layout(frame, "Layout_CharacterFrame")
	frame.position = Vector2(1150.0, 120.0)
	frame.size = Vector2(70.0, 70.0)
	frame.add_theme_stylebox_override("panel", _panel_style(Color.WHITE, Color("#e8c5ce"), 35))
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE

	_character = TextureRect.new()
	_character.name = "CharacterReaction"
	_character.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_character.texture = ArtAssets.character_texture(character_id)
	_character.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_character.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_character.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var circle_shader := ArtAssets.shader("res://assets/ui/circle_mask.gdshader")
	if circle_shader != null:
		var circle_material := ShaderMaterial.new()
		circle_material.shader = circle_shader
		_character.material = circle_material
	frame.add_child(_character)

	_reaction_label = _make_label("", 16, INK)
	_register_layout(_reaction_label, "Layout_ReactionLabel")
	_reaction_label.position = Vector2(950.0, 126.0)
	_reaction_label.size = Vector2(180.0, 42.0)
	_reaction_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_reaction_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_reaction_label.visible = false
	_reaction_label.mouse_filter = Control.MOUSE_FILTER_IGNORE


func _build_bottom_bar() -> void:
	_build_extra_tray()
	var hint_panel := Panel.new()
	_register_layout(hint_panel, "Layout_Instruction")
	hint_panel.position = Vector2(390.0, 566.0)
	hint_panel.size = Vector2(500.0, 34.0)
	hint_panel.add_theme_stylebox_override("panel", _panel_style(CREAM, Color("#e5dfd3"), 17))
	hint_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_step_hint = _make_label("Coloca los cuatro ingredientes en el plato", 17, INK)
	_step_hint.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_step_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_step_hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hint_panel.add_child(_step_hint)

	var definitions := [
		["Layout_Button_Lemon", "Trazar Limón", LEMON],
		["Layout_Button_Wash", "Lavar", WASH],
		["Layout_Button_Cut", "Cortar", PINK],
		["Layout_Button_Eat", "Comer", MINT]
	]
	for index in range(definitions.size()):
		var definition: Array = definitions[index]
		var button := _make_button(String(definition[1]), definition[2] as Color)
		_register_layout(button, String(definition[0]))
		button.position = Vector2(362.0 + float(index) * 142.0, 630.0)
		button.size = Vector2(130.0, 46.0)
		match index:
			0:
				button.pressed.connect(_select_dressing.bind("lemon"))
				_dressing_buttons["lemon"] = button
			1:
				_wash_button = button
				button.pressed.connect(_wash_ingredients)
			2:
				_cut_button = button
				button.pressed.connect(_cut_ingredients)
			3:
				_eat_button = button
				button.pressed.connect(_eat_salad)


func _build_extra_tray() -> void:
	var tray := Panel.new()
	_register_layout(tray, "Layout_ExtraTray")
	tray.position = Vector2(300.0, 510.0)
	tray.size = Vector2(680.0, 48.0)
	tray.add_theme_stylebox_override("panel", _panel_style(CREAM, Color("#e5dfd3"), 19))
	tray.mouse_filter = Control.MOUSE_FILTER_STOP

	var title := _make_label("Más ingredientes", 14, INK)
	title.position = Vector2(10.0, 12.0)
	title.size = Vector2(94.0, 24.0)
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tray.add_child(title)

	var scroll := ScrollContainer.new()
	scroll.position = Vector2(108.0, 5.0)
	scroll.size = Vector2(564.0, 38.0)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_ALWAYS
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	tray.add_child(scroll)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	scroll.add_child(row)
	for ingredient_id in EXTRA_IDS:
		var card := _make_extra_card(String(ingredient_id))
		row.add_child(card)


func _make_texture_rect(texture: Texture2D, position: Vector2, size: Vector2) -> TextureRect:
	var rect := TextureRect.new()
	rect.texture = texture
	rect.custom_minimum_size = Vector2.ZERO
	rect.position = position
	rect.size = size
	rect.set_meta("desired_size", size)
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if texture != null:
		ArtAssets.add_shadow(rect, texture)
	return rect


func _make_ingredient_card(ingredient_id: String) -> IngredientCard:
	var card := IngredientCard.new()
	card.controller = self
	card.ingredient_id = ingredient_id
	card.ingredient_name = String(INGREDIENT_NAMES[ingredient_id])
	card.custom_minimum_size = Vector2(200.0, 90.0)
	card.size = Vector2(200.0, 90.0)
	card.focus_mode = Control.FOCUS_NONE
	card.add_theme_stylebox_override("normal", _panel_style(CREAM, Color("#e5dfd3"), 18))
	card.add_theme_stylebox_override("hover", _panel_style(Color("#f4f8ed"), Color("#bdd3b2"), 18))
	card.add_theme_stylebox_override("pressed", _panel_style(Color("#e8f0df"), Color("#a9c59e"), 18))
	card.add_theme_stylebox_override("disabled", _panel_style(Color("#eeeae3"), Color("#e5dfd3"), 18))

	var row := HBoxContainer.new()
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 8.0
	row.offset_top = 6.0
	row.offset_right = -8.0
	row.offset_bottom = -6.0
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 8)
	card.add_child(row)

	var icon := TextureRect.new()
	icon.texture = ArtAssets.food_texture(ingredient_id)
	icon.custom_minimum_size = Vector2(54.0, 54.0)
	icon.size = Vector2(54.0, 54.0)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(icon)
	ArtAssets.add_shadow(icon, icon.texture)

	var text_column := VBoxContainer.new()
	text_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_column.alignment = BoxContainer.ALIGNMENT_CENTER
	text_column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(text_column)
	var name_label := _make_label(card.ingredient_name, 16, INK)
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	text_column.add_child(name_label)
	var group_label := _make_label(String(INGREDIENT_GROUPS.get(ingredient_id, "Alimentos")), 10, Color("#67845A"))
	group_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	text_column.add_child(group_label)
	var quantity_label := _make_label("0 disponibles", 12, MUTED_INK)
	quantity_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	text_column.add_child(quantity_label)
	_ingredient_cards[ingredient_id] = {"button": card, "quantity": quantity_label}
	card.pressed.connect(add_ingredient_to_plate.bind(ingredient_id))
	return card


func _make_extra_card(ingredient_id: String) -> ExtraCard:
	var card := ExtraCard.new()
	card.name = "Extra_%s" % ingredient_id
	card.controller = self
	card.ingredient_id = ingredient_id
	card.ingredient_name = String(EXTRA_NAMES[ingredient_id])
	card.custom_minimum_size = Vector2(94.0, 34.0)
	card.focus_mode = Control.FOCUS_NONE
	card.add_theme_font_size_override("font_size", 13)
	card.add_theme_color_override("font_color", INK)
	card.add_theme_color_override("font_hover_color", INK)
	card.add_theme_color_override("font_pressed_color", INK)
	card.add_theme_color_override("font_disabled_color", MUTED_INK)
	card.add_theme_stylebox_override("normal", _panel_style(CREAM, Color("#e5dfd3"), 12))
	card.add_theme_stylebox_override("hover", _panel_style(Color("#f4f8ed"), Color("#bdd3b2"), 12))
	card.add_theme_stylebox_override("pressed", _panel_style(Color("#e8f0df"), Color("#a9c59e"), 12))
	card.add_theme_stylebox_override("disabled", _panel_style(Color("#eeeae3"), Color("#e5dfd3"), 12))
	var texture := ArtAssets.food_texture(ingredient_id)
	card.icon = texture
	card.expand_icon = true
	card.text = card.ingredient_name
	_extra_buttons[ingredient_id] = card
	card.pressed.connect(add_extra_to_plate.bind(ingredient_id))
	return card


func _make_label(value: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


func _make_button(value: String, color: Color) -> Button:
	var button := Button.new()
	button.text = value
	button.custom_minimum_size = Vector2(0.0, 38.0)
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 16)
	button.add_theme_color_override("font_color", INK)
	button.add_theme_color_override("font_hover_color", INK)
	button.add_theme_color_override("font_pressed_color", INK)
	button.add_theme_color_override("font_disabled_color", MUTED_INK)
	button.add_theme_stylebox_override("normal", _panel_style(color, color.darkened(0.06), 16))
	button.add_theme_stylebox_override("hover", _panel_style(color.lightened(0.05), color.darkened(0.03), 16))
	button.add_theme_stylebox_override("pressed", _panel_style(color.darkened(0.05), color.darkened(0.10), 16))
	button.add_theme_stylebox_override("disabled", _panel_style(Color("#eceae3"), Color("#e1ddd3"), 16))
	return button


func _panel_style(fill: Color, outline: Color, radius: int = 20) -> StyleBoxFlat:
	var key := "%s|%s|%d" % [fill.to_html(true), outline.to_html(true), radius]
	if _style_cache.has(key):
		return _style_cache[key] as StyleBoxFlat
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = outline
	style.set_border_width_all(3)
	style.set_corner_radius_all(radius)
	style.content_margin_left = 11.0
	style.content_margin_top = 7.0
	style.content_margin_right = 11.0
	style.content_margin_bottom = 7.0
	style.shadow_color = Color(0.19, 0.23, 0.19, 0.18)
	style.shadow_size = 7
	style.shadow_offset = Vector2(0.0, 4.0)
	_style_cache[key] = style
	return style


func _refresh_inventory() -> void:
	for ingredient_id in _ingredient_cards.keys():
		var entry: Dictionary = _ingredient_cards[ingredient_id]
		var amount := GameState.ingredient_count(String(ingredient_id))
		var placed := _placed_ingredients.has(String(ingredient_id))
		var card := entry["button"] as IngredientCard
		var quantity := entry["quantity"] as Label
		quantity.text = "%d disponible%s" % [amount, "" if amount == 1 else "s"]
		card.disabled = amount < 1 or placed or not _washed or _cut or _salad_finished or _eating or _dressing_mode != ""
		if placed:
			quantity.text = "Ya está en el plato"
	for ingredient_id in EXTRA_IDS:
		var button := _extra_buttons.get(ingredient_id) as ExtraCard
		if button == null:
			continue
		var amount := GameState.ingredient_count(ingredient_id)
		button.disabled = amount < 1 or _extra_placed.has(ingredient_id) or _cut or _salad_finished or _eating or _dressing_mode != ""
		button.text = String(EXTRA_NAMES[ingredient_id]) if amount > 0 else "%s (0)" % String(EXTRA_NAMES[ingredient_id])
	if _fridge_button != null:
		_fridge_button.disabled = _first_missing_ingredient() == ""
	if _basket_label != null:
		_basket_label.text = "Canasta: %d" % GameState.total_ingredients_collected()
	_update_steps()


func _first_missing_ingredient() -> String:
	for ingredient_id in REQUIRED:
		if GameState.ingredient_count(String(ingredient_id)) < int(REQUIRED[ingredient_id]):
			return String(ingredient_id)
	return ""


func _take_from_fridge() -> void:
	var ingredient_id := _first_missing_ingredient()
	if ingredient_id == "":
		AudioManager.play_click()
		hud.show_message("Ya tienes todos los ingredientes de la receta.", 2.8)
		return
	GameState.add_ingredient(ingredient_id, 1)
	AudioManager.play_correct()
	_react("¡Aquí está!")
	hud.show_message("Tomaste %s del refrigerador." % String(INGREDIENT_NAMES[ingredient_id]).to_lower(), 2.4)
	_refresh_inventory()


func _wash_ingredients() -> void:
	if _washed:
		return
	_washed = true
	AudioManager.play_pop()
	_react("¡A lavar!")
	_refresh_inventory()


func _add_plate_icon(ingredient_id: String, extra: bool = false) -> void:
	var texture := ArtAssets.food_texture(ingredient_id)
	if texture == null:
		return
	var icon := Sprite2D.new()
	icon.name = "PlateIngredient_%s" % ingredient_id
	icon.texture = texture
	var index := ingredient_layer.get_child_count()
	var texture_size := texture.get_size()
	var factor := 92.0 / maxf(texture_size.x, texture_size.y)
	var target_scale := Vector2.ONE * factor
	icon.scale = target_scale
	icon.position = PLATE_OFFSETS[index % PLATE_OFFSETS.size()]
	if extra:
		icon.position += Vector2(8.0, -8.0)
	icon.rotation = deg_to_rad(float(PLATE_ROTATIONS[index % PLATE_ROTATIONS.size()]))
	ArtAssets.add_shadow(icon, texture)
	icon.scale = target_scale * 0.7
	icon.modulate.a = 0.0
	ingredient_layer.add_child(icon)
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(icon, "modulate:a", 1.0, 0.2)
	tween.tween_property(icon, "scale", target_scale, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _required_placed() -> bool:
	for ingredient_id in REQUIRED:
		if not _placed_ingredients.has(String(ingredient_id)):
			return false
	return true


func _update_steps() -> void:
	if _step_hint == null:
		return
	var all_placed := _required_placed()
	if not _washed or not all_placed:
		_step_hint.text = "Coloca los cuatro ingredientes en el plato."
	elif not _cut:
		_step_hint.text = "¡Muy bien! Ahora corta las verduras."
	elif not _salad_finished:
		_step_hint.text = "¡Lista! Tu ensalada está terminada."
	else:
		_step_hint.text = "Adereza al gusto y disfruta tu ensalada."
	_cut_button.disabled = not all_placed or _cut
	_eat_button.disabled = not _salad_finished or _eating
	var filled := mini(_placed_ingredients.size(), _progress_dots.size())
	for index in range(_progress_dots.size()):
		var dot := _progress_dots[index] as Control
		dot.modulate = Color("#8FD08A") if index < filled else Color("#dbe7d6")


func _cut_ingredients() -> void:
	if _cut or not _required_placed():
		return
	_cut = true
	AudioManager.play_correct()
	_react("¡Cortadito!")
	for child in ingredient_layer.get_children():
		if not child is Sprite2D:
			continue
		var icon := child as Sprite2D
		var base_scale := icon.scale
		var tween := create_tween()
		tween.tween_property(icon, "scale", base_scale * 0.88, 0.12)
		tween.tween_property(icon, "scale", base_scale, 0.12)
	_finish_salad()
	_refresh_inventory()


func _finish_salad() -> void:
	if _salad_finished:
		return
	_salad_finished = true
	finished_salad.visible = true
	finished_salad.modulate = Color(1.35, 1.35, 1.35, 0.0)
	finished_salad.scale = Vector2.ONE * (PLATE_ART_SCALE * 0.92)
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(finished_salad, "modulate", Color.WHITE, 0.45)
	tween.tween_property(finished_salad, "scale", Vector2.ONE * PLATE_ART_SCALE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.chain().tween_callback(func() -> void:
		for child in ingredient_layer.get_children():
			if child is CanvasItem:
				(child as CanvasItem).visible = false
	)
	_spawn_sparkles()
	_react("¡Ensalada lista!")
	hud.show_message("¡Tu Ensalada Colorida está lista!", 3.0)


func _select_dressing(dressing: String) -> void:
	_dressing_mode = "" if _dressing_mode == dressing else dressing
	for dressing_id in _dressing_buttons:
		var dressing_button: Button = _dressing_buttons[dressing_id]
		dressing_button.text = "Trazar Limón" if dressing_id == "lemon" else dressing_button.text
		if dressing_id == _dressing_mode:
			dressing_button.text = "Terminar trazo"
	_dressing_overlay.mouse_filter = Control.MOUSE_FILTER_STOP if _dressing_mode != "" else Control.MOUSE_FILTER_IGNORE
	if _dressing_mode != "":
		_dressing_overlay.points.clear()
	AudioManager.play_click()
	_refresh_inventory()


func _eat_salad() -> void:
	if _eating or not _salad_finished:
		return
	if not GameState.use_ingredients(REQUIRED):
		AudioManager.play_wrong()
		hud.show_message("Faltan ingredientes. Revisa las tarjetas o el refrigerador.", 3.0)
		return

	_eating = true
	GameState.mark_recipe_cooked(RECIPE_ID)
	AudioManager.play_success()
	_refresh_inventory()
	_wash_button.disabled = true
	_cut_button.disabled = true
	_eat_button.disabled = true
	await _play_eating_animation()
	if not is_instance_valid(self) or not is_inside_tree():
		return
	_show_reward()


func _react(message: String) -> void:
	if _reaction_label == null or _character == null:
		return
	_reaction_label.text = message
	_reaction_label.visible = true
	_reaction_label.modulate.a = 0.0
	if _character_tween != null and _character_tween.is_valid():
		_character_tween.kill()
	_character_tween = create_tween()
	_character_tween.set_parallel(true)
	_character_tween.tween_property(_reaction_label, "modulate:a", 1.0, 0.16)
	_character_tween.tween_property(_character, "scale", Vector2(1.06, 1.06), 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_character_tween.chain().tween_property(_character, "scale", Vector2.ONE, 0.18)
	_character_tween.chain().tween_interval(0.9)
	_character_tween.chain().tween_property(_reaction_label, "modulate:a", 0.0, 0.25)
	_character_tween.chain().tween_callback(func() -> void: _reaction_label.visible = false)


func _play_eating_animation() -> void:
	var mouth := Vector2.ZERO
	if _character != null:
		mouth = _character.get_global_rect().get_center()
	var mouth_local := plate_center.to_local(mouth)
	var bite_ids: Array[String] = []
	for ingredient_id in _placed_ingredients:
		bite_ids.append(ingredient_id)
	for ingredient_id in _extra_placed:
		bite_ids.append(ingredient_id)
	var bite_textures: Array[Texture2D] = []
	for ingredient_id in bite_ids:
		var texture := ArtAssets.food_texture(ingredient_id)
		if texture != null:
			bite_textures.append(texture)
	var reactions := ["Ñam!", "Mmm...", "¡Qué rico!", "¡Delicioso!"]
	for bite in range(4):
		_react(reactions[bite])
		if not bite_textures.is_empty():
			var morsel := _make_texture_rect(
				bite_textures[bite % bite_textures.size()],
				Vector2(randf_range(-110.0, 110.0), randf_range(-90.0, 90.0)),
				Vector2(44.0, 44.0)
			)
			plate_center.add_child(morsel)
			var flight := create_tween()
			flight.tween_property(morsel, "position", mouth_local, 0.42).set_trans(Tween.TRANS_CUBIC)
			flight.parallel().tween_property(morsel, "scale", Vector2(0.2, 0.2), 0.42)
			flight.parallel().tween_property(morsel, "rotation", 2.4, 0.42)
			await flight.finished
			if not is_instance_valid(self) or not is_inside_tree():
				return
			if is_instance_valid(morsel):
				morsel.queue_free()
		_spawn_particles(mouth)
		var factor := 0.84 - float(bite) * 0.13
		var shrink := create_tween()
		shrink.tween_property(finished_salad, "scale", Vector2.ONE * (PLATE_ART_SCALE * factor), 0.3)
		shrink.parallel().tween_property(finished_salad, "modulate:a", 0.82 - float(bite) * 0.18, 0.3)
		shrink.parallel().tween_property(ingredient_layer, "scale", Vector2.ONE * factor, 0.3)
		await shrink.finished
		if not is_instance_valid(self) or not is_inside_tree():
			return
	finished_salad.visible = false
	ingredient_layer.visible = false


func _spawn_particles(target: Vector2) -> void:
	var particles := CPUParticles2D.new()
	particles.position = target
	particles.emitting = true
	particles.one_shot = true
	particles.amount = 18
	particles.lifetime = 0.72
	particles.direction = Vector2(0.0, -1.0)
	particles.spread = 165.0
	particles.gravity = Vector2(0.0, 130.0)
	particles.initial_velocity_min = 36.0
	particles.initial_velocity_max = 110.0
	particles.scale_amount_min = 2.0
	particles.scale_amount_max = 5.0
	particles.color = Color("#f3c46c")
	_root_ui.add_child(particles)
	await get_tree().create_timer(0.9).timeout
	if is_instance_valid(particles):
		particles.queue_free()


func _spawn_sparkles() -> void:
	for index in range(6):
		var sparkle := _make_label("*", 26, Color("#f1bc61"))
		sparkle.position = Vector2(
			randf_range(-120.0, 120.0),
			randf_range(-110.0, 110.0)
		)
		sparkle.size = Vector2(32.0, 32.0)
		sparkle.mouse_filter = Control.MOUSE_FILTER_IGNORE
		plate_center.add_child(sparkle)
		var tween := create_tween()
		tween.set_parallel(true)
		tween.tween_property(sparkle, "position:y", sparkle.position.y - randf_range(24.0, 65.0), 0.65)
		tween.tween_property(sparkle, "modulate:a", 0.0, 0.65)
		tween.chain().tween_callback(sparkle.queue_free)


func _build_reward_card() -> void:
	_reward_overlay = ColorRect.new()
	_reward_overlay.color = Color(0.15, 0.20, 0.16, 0.36)
	_reward_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_reward_overlay.visible = false
	_reward_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	completion_root.add_child(_reward_overlay)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(470.0, 280.0)
	card.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	card.position = Vector2(-235.0, -140.0)
	card.add_theme_stylebox_override("panel", _panel_style(Color("#ffffff"), Color("#e8c5ce"), 28))
	_reward_overlay.add_child(card)

	var column := VBoxContainer.new()
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation", 14)
	card.add_child(column)
	var title := _make_label("¡Qué deliciosa ensalada!", 32, INK)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)
	var reward := _make_label("¡Comiste una Ensalada Colorida!", 21, Color("#738f58"))
	reward.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(reward)
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 10)
	column.add_child(buttons)
	var repeat_button := _make_button("Preparar otra", MINT)
	repeat_button.pressed.connect(_repeat_recipe)
	buttons.add_child(repeat_button)
	var menu_button := _make_button("Volver al menú", PINK)
	menu_button.pressed.connect(func() -> void:
		AudioManager.play_click()
		SceneManager.go("res://scenes/main_menu.tscn")
	)
	buttons.add_child(menu_button)


func _show_reward() -> void:
	empty_plate.visible = false
	if _dressing_overlay != null:
		_dressing_overlay.visible = false
		_dressing_overlay.drawing = false
		_dressing_overlay.points.clear()
		_dressing_overlay.queue_redraw()
	_reward_overlay.visible = true
	_spawn_sparkles()
	var card := _reward_overlay.get_child(0) as Control
	card.scale = Vector2(0.88, 0.88)
	card.modulate.a = 0.0
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(card, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(card, "modulate:a", 1.0, 0.2)


func _repeat_recipe() -> void:
	AudioManager.play_click()
	_reward_overlay.visible = false
	empty_plate.visible = true
	if _dressing_overlay != null:
		_dressing_overlay.visible = true
		_dressing_overlay.drawing = false
		_dressing_overlay.points.clear()
		_dressing_overlay.queue_redraw()
	ingredient_layer.visible = true
	ingredient_layer.modulate = Color.WHITE
	ingredient_layer.scale = Vector2.ONE
	for child in ingredient_layer.get_children():
		child.queue_free()
	finished_salad.visible = false
	finished_salad.modulate = Color.WHITE
	finished_salad.scale = Vector2.ONE * PLATE_ART_SCALE
	_placed_ingredients.clear()
	_extra_placed.clear()
	_washed = false
	_cut = false
	_eating = false
	_salad_finished = false
	_dressing_mode = ""
	_wash_button.disabled = false
	_dressing_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dressing_overlay.points.clear()
	_refresh_inventory()
