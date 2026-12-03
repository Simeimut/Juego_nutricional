extends AdventureWorld

const TOTAL_INGREDIENTS := 17
const PRICES := {
	"manzana": 3, "platano": 2, "naranja": 2, "fresa": 4,
	"tomate": 3, "lechuga": 3, "zanahoria": 2, "brocoli": 4,
	"maiz": 3, "arroz": 2, "avena": 2, "frijoles": 2, "pastel": 6,
	"leche": 3, "queso": 4, "huevo": 2, "pollo": 5
}
const DISPLAY_ITEMS := [
	{"id": "manzana", "position": Vector2(72.0, 322.0), "scale": 0.22},
	{"id": "fresa", "position": Vector2(128.0, 320.0), "scale": 0.21},
	{"id": "naranja", "position": Vector2(184.0, 322.0), "scale": 0.22},
	{"id": "platano", "position": Vector2(240.0, 320.0), "scale": 0.21},
	{"id": "tomate", "position": Vector2(420.0, 240.0), "scale": 0.22},
	{"id": "lechuga", "position": Vector2(486.0, 240.0), "scale": 0.21},
	{"id": "zanahoria", "position": Vector2(420.0, 458.0), "scale": 0.21},
	{"id": "brocoli", "position": Vector2(486.0, 458.0), "scale": 0.22},
	{"id": "maiz", "position": Vector2(592.0, 240.0), "scale": 0.22},
	{"id": "arroz", "position": Vector2(658.0, 240.0), "scale": 0.21},
	{"id": "avena", "position": Vector2(592.0, 458.0), "scale": 0.21},
	{"id": "frijoles", "position": Vector2(658.0, 458.0), "scale": 0.22}
]
const DRAG_TAP_DISTANCE := 12.0

var _basket: MarketBasket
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
	hud.show_inventory = false
	hud.info_text = ""
	var inventory_panel := hud.get_node_or_null("Root/InventoryPanel") as Control
	if inventory_panel != null:
		inventory_panel.visible = false
	var info_panel := hud.get_node_or_null("Root/InfoPanel") as Control
	if info_panel != null:
		info_panel.visible = false
	_build_display_food()
	_basket = find_child("MarketBasket", true, false) as MarketBasket
	if _basket != null:
		_basket.contents_changed.connect(_on_basket_changed)
		_on_basket_changed(_basket.contents_count())
	for node in get_tree().get_nodes_in_group("ingredient_collectibles"):
		var pickup := node as IngredientCollectible
		if pickup == null:
			continue
		pickup.price = int(PRICES.get(pickup.ingredient_id, 0))
		pickup.collected.connect(_on_collected)
		pickup.purchased.connect(_on_purchased)
		pickup.purchase_failed.connect(_on_purchase_failed)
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
	_guide_label.text = "Compra con monedas\nAbre el refrigerador\nSiéntate a comer: fruta = salud"


func _process(delta: float) -> void:
	super._process(delta)
	if _drag_pickup == null:
		_update_tooltip()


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


func show_toast(message: String, duration: float = 3.0) -> void:
	if hud != null:
		hud.show_message(message, duration)


func _market_collected_count() -> int:
	var collected := 0
	for key in GameState.data["collected_ingredients"].keys():
		if String(key).begins_with("market_"):
			collected += 1
	return collected


func _on_basket_changed(_count: int) -> void:
	_update_market_status()


func _on_purchased(display_name: String, price: int) -> void:
	if player != null:
		player.play_action_pose()
	hud.show_message("Compraste %s por $%d." % [display_name.capitalize(), price], 2.6)
	call_deferred("_refresh_interactables")
	_update_market_status()
	if _market_collected_count() >= TOTAL_INGREDIENTS:
		get_tree().create_timer(1.0).timeout.connect(func() -> void:
			if is_instance_valid(hud):
				hud.show_message("¡Canasta completa! Ya puedes ir a la cocina.", 4.0)
		)


func _on_purchase_failed(display_name: String, price: int) -> void:
	hud.show_message("Te faltan monedas para %s ($%d). Cosecha en el huerto." % [display_name.capitalize(), price], 3.4)


func _on_collected(display_name: String) -> void:
	if player != null:
		player.play_action_pose()
	hud.show_message("Guardaste %s en tu canasta." % display_name, 2.6)
	if _market_collected_count() >= TOTAL_INGREDIENTS:
		get_tree().create_timer(1.0).timeout.connect(func() -> void:
			if is_instance_valid(hud):
				hud.show_message("¡Canasta completa! Ya puedes ir a la cocina.", 4.0)
		)
