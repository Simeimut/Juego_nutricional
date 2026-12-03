extends AdventureWorld

const TOTAL_INGREDIENTS := 13
const DECOR_FOOD := {
	"CrateFruit": "manzana",
	"CrateFruit2": "platano",
	"CrateVegetable": "brocoli",
	"CrateVegetable2": "tomate",
	"SackGrain": "avena",
	"FruitSignIcon": "manzana",
	"VegetableSignIcon": "brocoli",
	"GrainSignIcon": "avena",
	"BakerySignIcon": "pastel"
}
const PRICES := {
	"manzana": 3, "platano": 2, "naranja": 2, "fresa": 4,
	"tomate": 3, "lechuga": 3, "zanahoria": 2, "brocoli": 4,
	"maiz": 3, "arroz": 2, "avena": 2, "frijoles": 2, "pastel": 6
}
const DISPLAY_ITEMS := [
	{"id": "manzana", "position": Vector2(76.0, 270.0), "scale": 0.24},
	{"id": "fresa", "position": Vector2(130.0, 268.0), "scale": 0.22},
	{"id": "naranja", "position": Vector2(184.0, 270.0), "scale": 0.23},
	{"id": "platano", "position": Vector2(238.0, 267.0), "scale": 0.22},
	{"id": "tomate", "position": Vector2(386.0, 270.0), "scale": 0.23},
	{"id": "lechuga", "position": Vector2(440.0, 268.0), "scale": 0.22},
	{"id": "zanahoria", "position": Vector2(494.0, 270.0), "scale": 0.22},
	{"id": "brocoli", "position": Vector2(548.0, 268.0), "scale": 0.23},
	{"id": "maiz", "position": Vector2(698.0, 270.0), "scale": 0.23},
	{"id": "arroz", "position": Vector2(752.0, 268.0), "scale": 0.22},
	{"id": "avena", "position": Vector2(806.0, 270.0), "scale": 0.22},
	{"id": "frijoles", "position": Vector2(860.0, 268.0), "scale": 0.23},
	{"id": "leche", "position": Vector2(1020.0, 296.0), "scale": 0.24},
	{"id": "queso", "position": Vector2(1080.0, 294.0), "scale": 0.24},
	{"id": "huevo", "position": Vector2(1140.0, 296.0), "scale": 0.23},
	{"id": "pollo", "position": Vector2(1200.0, 294.0), "scale": 0.25}
]
const DRAG_TAP_DISTANCE := 12.0

var _reduce := false
var _time := 0.0
var _basket: MarketBasket
var _sway_nodes: Array = []
var _tooltip: Label
var _hovered: IngredientCollectible
var _drag_pickup: IngredientCollectible
var _drag_start := Vector2.ZERO
var _drag_last := Vector2.ZERO
var _drag_velocity := Vector2.ZERO
var _drag_last_ms := 0
var _drag_moved := 0.0
var _audio_button: Button
var _wallet_label: Label
var _guide_label: Label


func _ready() -> void:
	super._ready()
	_reduce = GameState.reduce_motion_enabled()
	hud.show_inventory = false
	hud.info_text = ""
	var inventory_panel := hud.get_node_or_null("Root/InventoryPanel") as Control
	if inventory_panel != null:
		inventory_panel.visible = false
	var info_panel := hud.get_node_or_null("Root/InfoPanel") as Control
	if info_panel != null:
		info_panel.visible = false
	_decorate_display()
	_build_display_food()
	_basket = find_child("MarketBasket", true, false) as MarketBasket
	if _basket != null:
		_basket.contents_changed.connect(_on_basket_changed)
		_on_basket_changed(_basket.contents_count())
	for node in get_tree().get_nodes_in_group("ingredient_collectibles"):
		if node is IngredientCollectible:
			(node as IngredientCollectible).collected.connect(_on_collected)
	_setup_ambient_motion()
	_setup_tooltip()
	_setup_audio_toggle()
	GameState.progress_changed.connect(_update_market_status)
	_update_market_status()
	AudioManager.start_ambience("market")


func _exit_tree() -> void:
	AudioManager.stop_ambience()
	if GameState.settings_changed.is_connected(_update_audio_button):
		GameState.settings_changed.disconnect(_update_audio_button)
	if GameState.progress_changed.is_connected(_update_market_status):
		GameState.progress_changed.disconnect(_update_market_status)


func _decorate_display() -> void:
	for node_name in DECOR_FOOD.keys():
		var sprite := find_child(node_name, true, false) as Sprite2D
		if sprite == null:
			continue
		var texture := ArtAssets.food_texture(String(DECOR_FOOD[node_name]))
		if texture == null:
			continue
		sprite.texture = texture
		ArtAssets.add_shadow(sprite, texture)


func _build_display_food() -> void:
	var root := get_node_or_null("DisplayFood") as Node2D
	if root == null:
		root = Node2D.new()
		root.name = "DisplayFood"
		root.z_index = 3
		add_child(root)
	for entry in DISPLAY_ITEMS:
		var ingredient_id := String(entry.get("id", ""))
		var texture := ArtAssets.food_texture(ingredient_id)
		if texture == null:
			continue
		var sprite := Sprite2D.new()
		sprite.name = "Display_%s_%d" % [ingredient_id, root.get_child_count()]
		sprite.texture = texture
		sprite.position = entry.get("position", Vector2.ZERO)
		sprite.scale = Vector2.ONE * float(entry.get("scale", 0.22))
		root.add_child(sprite)
		ArtAssets.add_shadow(sprite, texture)


func _setup_ambient_motion() -> void:
	var groups := {
		"Stalls": {"rot": 0.006, "y": 0.9, "x": 0.6, "scale": 0.004, "depth": 0.35},
		"People": {"rot": 0.012, "y": 1.8, "x": 1.0, "scale": 0.008, "depth": 0.55},
		"Props": {"rot": 0.004, "y": 0.5, "x": 0.4, "scale": 0.002, "depth": 0.2}
	}
	for group_name in groups.keys():
		var parent := get_node_or_null(group_name)
		if parent == null:
			continue
		var config: Dictionary = groups[group_name]
		for child in parent.get_children():
			if not child is Sprite2D:
				continue
			var sprite := child as Sprite2D
			_sway_nodes.append({
				"node": sprite,
				"base_pos": sprite.position,
				"base_rot": sprite.rotation,
				"base_scale": sprite.scale,
				"phase": randf() * TAU,
				"rot": float(config["rot"]),
				"y": float(config["y"]),
				"x": float(config["x"]),
				"scale": float(config["scale"]),
				"depth": float(config["depth"])
			})


func _setup_tooltip() -> void:
	_tooltip = Label.new()
	_tooltip.visible = false
	_tooltip.z_index = 50
	_tooltip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tooltip.size = Vector2(220.0, 34.0)
	_tooltip.custom_minimum_size = Vector2(220.0, 34.0)
	_tooltip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_tooltip.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_tooltip.add_theme_font_size_override("font_size", 22)
	_tooltip.add_theme_color_override("font_color", Color("#FFF6E5"))
	_tooltip.add_theme_color_override("font_outline_color", Color(0.18, 0.13, 0.09, 0.9))
	_tooltip.add_theme_constant_override("outline_size", 8)
	add_child(_tooltip)


func _setup_audio_toggle() -> void:
	var layer := CanvasLayer.new()
	layer.name = "MarketOverlay"
	layer.layer = 50
	add_child(layer)
	var holder := Control.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(holder)
	holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_audio_button = Button.new()
	_audio_button.focus_mode = Control.FOCUS_ALL
	_audio_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_audio_button.add_theme_font_size_override("font_size", 15)
	_audio_button.add_theme_color_override("font_color", Color("#2D3A2E"))
	_audio_button.add_theme_color_override("font_hover_color", Color("#2D3A2E"))
	_audio_button.add_theme_color_override("font_pressed_color", Color("#2D3A2E"))
	_audio_button.add_theme_stylebox_override("normal", _button_style(Color(1.0, 0.97, 0.91, 0.94), Color("#C4573F")))
	_audio_button.add_theme_stylebox_override("hover", _button_style(Color(1.0, 0.99, 0.95, 1.0), Color("#E8836F")))
	_audio_button.add_theme_stylebox_override("pressed", _button_style(Color(0.96, 0.91, 0.84, 1.0), Color("#C4573F")))
	_audio_button.add_theme_stylebox_override("focus", _button_style(Color(1.0, 0.99, 0.95, 1.0), Color("#8DB36A")))
	holder.add_child(_audio_button)
	_audio_button.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_audio_button.offset_left = -92.0
	_audio_button.offset_top = 18.0
	_audio_button.offset_right = 92.0
	_audio_button.offset_bottom = 56.0
	_audio_button.pressed.connect(_toggle_audio)

	var wallet := Panel.new()
	wallet.name = "MarketWallet"
	wallet.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	wallet.offset_left = -260.0
	wallet.offset_top = 18.0
	wallet.offset_right = -18.0
	wallet.offset_bottom = 62.0
	wallet.add_theme_stylebox_override("panel", _button_style(Color(1.0, 0.97, 0.91, 0.96), Color("#C4573F")))
	wallet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(wallet)
	_wallet_label = Label.new()
	_wallet_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_wallet_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_wallet_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_wallet_label.add_theme_font_size_override("font_size", 14)
	_wallet_label.add_theme_color_override("font_color", Color("#2D3A2E"))
	_wallet_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wallet.add_child(_wallet_label)

	var guide := Panel.new()
	guide.name = "NutritionGuide"
	guide.position = Vector2(18.0, 620.0)
	guide.size = Vector2(334.0, 82.0)
	guide.add_theme_stylebox_override("panel", _button_style(Color(1.0, 0.98, 0.93, 0.92), Color("#8DB36A")))
	guide.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(guide)
	_guide_label = Label.new()
	_guide_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_guide_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_guide_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_guide_label.add_theme_font_size_override("font_size", 13)
	_guide_label.add_theme_color_override("font_color", Color("#3F5948"))
	_guide_label.add_theme_constant_override("line_spacing", 2)
	_guide_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	guide.add_child(_guide_label)

	GameState.settings_changed.connect(_update_audio_button)
	_update_audio_button()


func _button_style(fill: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(2)
	style.set_corner_radius_all(18)
	style.content_margin_left = 12.0
	style.content_margin_right = 12.0
	style.shadow_color = Color(0.12, 0.09, 0.06, 0.18)
	style.shadow_size = 5
	style.shadow_offset = Vector2(0.0, 3.0)
	return style


func _toggle_audio() -> void:
	var enabled := not GameState.music_enabled()
	GameState.set_music_enabled(enabled)
	GameState.set_sfx_enabled(enabled)
	if enabled:
		AudioManager.unlock_audio()
		AudioManager.play_click()


func _update_audio_button() -> void:
	if _audio_button == null:
		return
	_audio_button.text = "Sonido: activado" if GameState.music_enabled() else "Sonido: silenciado"


func _update_market_status() -> void:
	if _wallet_label == null:
		return
	var count := 0
	for key in GameState.data["collected_ingredients"].keys():
		if String(key).begins_with("market_"):
			count += 1
	_wallet_label.text = "Monedas %d  ·  Canasta %d/%d" % [GameState.coin_count(), count, TOTAL_INGREDIENTS]
	_guide_label.text = "Clasifica los alimentos\nFrutas · Verduras · Granos\nPanadería · Lácteos · Proteínas"


func _process(delta: float) -> void:
	super._process(delta)
	if _drag_pickup == null:
		_update_tooltip()
	if _reduce:
		return
	_time += delta
	var mouse := get_global_mouse_position()
	var parallax := Vector2(
		clampf(mouse.x / 1280.0 - 0.5, -0.5, 0.5),
		clampf(mouse.y / 720.0 - 0.5, -0.5, 0.5)
	) * Vector2(-10.0, -6.0)
	for entry in _sway_nodes:
		var node: Sprite2D = entry["node"]
		if not is_instance_valid(node):
			continue
		var phase := float(entry["phase"])
		var sway := sin(_time * 0.9 + phase)
		var bob := cos(_time * 1.15 + phase)
		node.rotation = float(entry["base_rot"]) + sway * float(entry["rot"])
		node.position = Vector2(entry["base_pos"]) + Vector2(
			sway * float(entry["x"]),
			bob * float(entry["y"])
		) + parallax * float(entry["depth"])
		node.scale = Vector2(entry["base_scale"]) * (1.0 + sin(_time * 1.4 + phase) * float(entry["scale"]))


func _update_tooltip() -> void:
	if _tooltip == null:
		return
	var world := get_global_mouse_position()
	var candidate := _interactable_at(world)
	if candidate is IngredientCollectible:
		var pickup := candidate as IngredientCollectible
		if pickup.visible and not pickup.is_carried():
			_hovered = pickup
			var label := pickup.display_name if pickup.display_name != "" else pickup.ingredient_id
			var price := int(PRICES.get(pickup.ingredient_id, 2))
			_tooltip.text = "%s · $%d" % [label.capitalize(), price]
			_tooltip.global_position = pickup.global_position + Vector2(-110.0, -84.0)
			_tooltip.visible = true
			return
	_hovered = null
	_tooltip.visible = false


func _input(event: InputEvent) -> void:
	if _drag_pickup != null:
		_handle_drag_event(event)


func _unhandled_input(event: InputEvent) -> void:
	if _drag_pickup != null:
		return
	if pointer_interactions and _try_start_drag(event):
		return
	super._unhandled_input(event)


func _try_start_drag(event: InputEvent) -> bool:
	var pointer := _decode_pointer(event)
	if pointer.is_empty() or not bool(pointer["is_press"]):
		return false
	var world := pointer["world_position"] as Vector2
	var target := _interactable_at(world)
	if not target is IngredientCollectible:
		return false
	var pickup := target as IngredientCollectible
	if not pickup.visible or pickup.is_carried():
		return false
	_drag_pickup = pickup
	_drag_start = world
	_drag_last = world
	_drag_velocity = Vector2.ZERO
	_drag_last_ms = Time.get_ticks_msec()
	_drag_moved = 0.0
	pickup.begin_drag()
	if _tooltip != null:
		_tooltip.visible = false
	AudioManager.play_bubble()
	get_viewport().set_input_as_handled()
	return true


func _handle_drag_event(event: InputEvent) -> void:
	if event is InputEventMouseMotion or event is InputEventScreenDrag:
		var world := _screen_to_world(event.position)
		var now := Time.get_ticks_msec()
		var dt := clampf(float(now - _drag_last_ms) / 1000.0, 0.008, 0.05)
		var step := world - _drag_last
		_drag_velocity = _drag_velocity.lerp(step / dt, 0.35)
		_drag_moved += step.length()
		_drag_last = world
		_drag_last_ms = now
		if is_instance_valid(_drag_pickup):
			_drag_pickup.drag_to(world)
		get_viewport().set_input_as_handled()
		return
	var pointer := _decode_pointer(event)
	if pointer.is_empty() or bool(pointer["is_press"]):
		return
	var release_world := pointer["world_position"] as Vector2
	_finish_drag(release_world)
	get_viewport().set_input_as_handled()


func _finish_drag(world: Vector2) -> void:
	var pickup := _drag_pickup
	_drag_pickup = null
	if pickup == null or not is_instance_valid(pickup):
		return
	if _drag_moved < DRAG_TAP_DISTANCE:
		pickup.cancel_drag()
		if world.distance_to(pickup.global_position) < 70.0:
			pickup.interact(player)
		return
	if _basket != null and _basket.contains_point(world):
		_basket.nudge(1.0)
		pickup.interact(player)
		return
	pickup.end_drag(_drag_velocity)
	AudioManager.play_bubble()


func _screen_to_world(screen_position: Vector2) -> Vector2:
	return get_viewport().get_canvas_transform().affine_inverse() * screen_position


func _on_basket_changed(_count: int) -> void:
	_update_market_status()


func _on_collected(display_name: String) -> void:
	if player != null:
		player.play_action_pose()
	hud.show_message("Guardaste %s en tu canasta." % display_name, 2.6)
	var collected := 0
	for key in GameState.data["collected_ingredients"].keys():
		if String(key).begins_with("market_"):
			collected += 1
	if collected >= TOTAL_INGREDIENTS:
		get_tree().create_timer(1.0).timeout.connect(func() -> void:
			if is_instance_valid(hud):
				hud.show_message("¡Canasta llena! Ya puedes preparar tu ensalada.", 4.0)
		)
