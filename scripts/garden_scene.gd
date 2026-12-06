extends AdventureWorld

const TOOL_LABELS := {
	"shovel": "Pala",
	"seeds": "Semillas",
	"watering_can": "Regadera"
}

@onready var equipped_icon: Sprite2D = $EquippedIcon
@onready var toolbar: GardenToolbar = $GardenToolbar

var _selected_tool := ""
var _pressed_plot: GardenPlot
var _time := 0.0
var _garden_intro_text := ""
var _garden_intro_dismissed := false


func _ready() -> void:
	_garden_intro_text = intro_message
	intro_message = ""
	super._ready()
	pointer_interactions = false
	_layout_hud()
	_show_garden_intro()
	for node in get_tree().get_nodes_in_group("garden_plots"):
		if node is GardenPlot:
			(node as GardenPlot).harvested.connect(_on_harvested)
	if toolbar != null:
		toolbar.tool_requested.connect(_on_tool_requested)
		toolbar.set_selected_tool("")

func _show_garden_intro() -> void:
	if _garden_intro_text.is_empty():
		return
	get_tree().create_timer(0.55).timeout.connect(func() -> void:
		if not is_inside_tree() or _garden_intro_dismissed or not is_instance_valid(hud):
			return
		hud.show_message(_garden_intro_text, 2.5)
	)

func _dismiss_garden_intro() -> void:
	if _garden_intro_dismissed:
		return
	_garden_intro_dismissed = true
	var message_label := hud.get_node_or_null("Root/MessagePanel/MessageLabel") as Label
	if message_label != null and message_label.text == _garden_intro_text:
		var message_panel := hud.get_node_or_null("Root/MessagePanel") as Control
		if message_panel != null:
			message_panel.visible = false


func _layout_hud() -> void:
	hud.apply_level_identity("01 · Mi huerto", Color("#4F8A43"), "green")
	hud.set_currency_only(true)
	hud.show_inventory = false
	var inventory_panel := hud.get_node_or_null("Root/InventoryPanel") as Control
	if inventory_panel != null:
		inventory_panel.visible = true
	var bottom_coins := toolbar.get_node_or_null("Root/BottomBar/Columns/Status/CoinsPanel") as Control
	if bottom_coins != null:
		bottom_coins.visible = false
	var prompt_panel := hud.get_node_or_null("Root/PromptPanel") as Control
	if prompt_panel != null:
		prompt_panel.anchor_left = 0.5
		prompt_panel.anchor_top = 0.0
		prompt_panel.anchor_right = 0.5
		prompt_panel.anchor_bottom = 0.0
		prompt_panel.offset_left = -280.0
		prompt_panel.offset_top = 92.0
		prompt_panel.offset_right = 250.0
		prompt_panel.offset_bottom = 142.0
	var info_panel := hud.get_node_or_null("Root/InfoPanel") as Control
	if info_panel != null:
		info_panel.anchor_left = 0.5
		info_panel.anchor_top = 0.0
		info_panel.anchor_right = 0.5
		info_panel.anchor_bottom = 0.0
		info_panel.offset_left = -165.0
		info_panel.offset_right = 265.0
		info_panel.offset_top = 12.0
		info_panel.offset_bottom = 82.0
	var touch_controls := hud.get_node_or_null("Root/TouchControls") as Control
	if touch_controls != null:
		touch_controls.anchor_left = 0.0
		touch_controls.anchor_top = 1.0
		touch_controls.anchor_right = 0.0
		touch_controls.anchor_bottom = 1.0
		touch_controls.offset_left = 14.0
		touch_controls.offset_top = -268.0
		touch_controls.offset_right = 366.0
		touch_controls.offset_bottom = -150.0
		touch_controls.grow_horizontal = 1
		touch_controls.grow_vertical = 0


func _process(delta: float) -> void:
	super._process(delta)
	_time += delta
	if equipped_icon.visible and player != null:
		equipped_icon.position = player.global_position + Vector2(0.0, -62.0 + sin(_time * 3.0) * 2.0)
		equipped_icon.rotation = sin(_time * 2.2) * 0.08


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var key_event := event as InputEventKey
		if key_event.pressed and not key_event.echo and _is_cancel_key(key_event):
			_clear_tool()
			return
	var pointer := _decode_pointer(event)
	if pointer.is_empty():
		return
	var world_position := pointer["world_position"] as Vector2
	if bool(pointer["is_press"]):
		_handle_press(world_position)
	else:
		_handle_release(world_position)
	get_viewport().set_input_as_handled()


func _is_cancel_key(event: InputEventKey) -> bool:
	return event.keycode == KEY_ESCAPE or event.physical_keycode == KEY_ESCAPE


func _handle_press(world_position: Vector2) -> void:
	var plot := _plot_at(world_position)
	if plot != null:
		_dismiss_garden_intro()
	_pressed_plot = plot


func _handle_release(world_position: Vector2) -> void:
	var plot := _plot_at(world_position)
	if plot == null:
		_pressed_plot = null
		return
	if plot.can_harvest():
		plot.interact(player)
	elif _selected_tool != "":
		_apply_tool(plot, _selected_tool)
	elif _pressed_plot == plot:
		_show_plot_hint(plot)
	_pressed_plot = null


func _on_interact() -> void:
	if _nearby is GardenPlot:
		_dismiss_garden_intro()
		var plot := _nearby as GardenPlot
		if plot.can_harvest():
			plot.interact(player)
		elif _selected_tool != "":
			_apply_tool(plot, _selected_tool)
		else:
			_show_plot_hint(plot)
		return
	super._on_interact()


func _plot_at(world_position: Vector2) -> GardenPlot:
	for node in get_tree().get_nodes_in_group("garden_plots"):
		if node is GardenPlot and node.contains_point(world_position):
			return node as GardenPlot
	return null


func _on_tool_requested(tool_id: String) -> void:
	if tool_id == "" or tool_id == _selected_tool:
		_clear_tool()
		return
	_select_tool(tool_id)


func _select_tool(tool_id: String) -> void:
	_selected_tool = tool_id
	if toolbar != null:
		toolbar.set_selected_tool(tool_id)
	var texture := ArtAssets.garden_texture(tool_id)
	if texture != null:
		equipped_icon.texture = texture
		ArtAssets.add_shadow(equipped_icon, texture)
		equipped_icon.visible = true
	AudioManager.play_click()
	hud.show_message("%s lista: toca una parcela o acércate y pulsa Usar." % String(TOOL_LABELS.get(tool_id, "Herramienta")), 2.4)


func _clear_tool() -> void:
	_selected_tool = ""
	equipped_icon.visible = false
	if toolbar != null:
		toolbar.set_selected_tool("")


func _apply_tool(plot: GardenPlot, tool_id: String) -> void:
	if plot == null:
		return
	if plot.use_tool(tool_id, player):
		_animate_tool(tool_id, plot)
		_spawn_tool_particles(tool_id, plot)
	else:
		AudioManager.play_error()
		hud.show_message(_rejection_message(plot, tool_id), 3.0)


func _animate_tool(tool_id: String, plot: GardenPlot) -> void:
	var texture := ArtAssets.garden_texture(tool_id)
	if texture == null or player == null:
		return
	var sprite := Sprite2D.new()
	sprite.texture = texture
	ArtAssets.fit_sprite(sprite, texture, 74.0)
	sprite.global_position = player.global_position + Vector2(0.0, -62.0)
	sprite.z_index = 40
	ArtAssets.add_shadow(sprite, texture)
	add_child(sprite)
	var base_scale := sprite.scale
	var target := plot.global_position + Vector2(0.0, -18.0)
	var tilt := -20.0
	if tool_id == "watering_can":
		tilt = -34.0
	elif tool_id == "seeds":
		tilt = 12.0
	var tween := create_tween()
	tween.tween_property(sprite, "global_position", target, 0.20).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(sprite, "scale", base_scale * 1.16, 0.20)
	tween.chain().tween_property(sprite, "rotation", deg_to_rad(tilt), 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.chain().tween_property(sprite, "rotation", deg_to_rad(tilt * 0.35), 0.14)
	tween.chain().tween_property(sprite, "modulate:a", 0.0, 0.16)
	tween.tween_callback(sprite.queue_free)


func _spawn_tool_particles(tool_id: String, plot: GardenPlot) -> void:
	var particles := CPUParticles2D.new()
	particles.position = plot.global_position + Vector2(0.0, -12.0)
	particles.emitting = true
	particles.one_shot = true
	particles.amount = 14
	particles.lifetime = 0.55
	particles.direction = Vector2(0.0, -1.0)
	particles.spread = 130.0
	particles.gravity = Vector2(0.0, 150.0)
	particles.initial_velocity_min = 24.0
	particles.initial_velocity_max = 78.0
	particles.scale_amount_min = 2.0
	particles.scale_amount_max = 4.5
	match tool_id:
		"watering_can":
			particles.color = Color("#7ec8e3")
		"seeds":
			particles.color = Color("#a57845")
		_:
			particles.color = Color("#c8b090")
	add_child(particles)
	await get_tree().create_timer(0.8).timeout
	if is_instance_valid(particles):
		particles.queue_free()


func _rejection_message(plot: GardenPlot, tool_id: String) -> String:
	var state := plot.get_state()
	match tool_id:
		"watering_can":
			if state == "empty":
				return "Primero prepara la tierra con la pala"
			if state == "prepared":
				return "Primero planta las semillas"
			if plot.can_harvest():
				return "Ya está regada: toca la parcela para cosechar"
		"seeds":
			if state == "empty":
				return "Primero prepara la tierra con la pala"
			if state == "planted":
				return "Ya hay una semilla: riega con la regadera"
		"shovel":
			if state == "prepared":
				return "La tierra ya está preparada: usa las semillas"
			if state == "planted":
				return "Esta parcela ya tiene un cultivo"
	return "Esa herramienta no funciona aquí"


func _show_plot_hint(plot: GardenPlot) -> void:
	AudioManager.play_error()
	var state := plot.get_state()
	var message := "Elige una herramienta en la barra inferior"
	match state:
		"empty":
			message = "Toca la pala en la barra y prepara la tierra"
		"prepared":
			message = "Ahora elige las semillas para sembrar"
		"planted":
			message = "Faltan %d riegos con la regadera" % (3 - plot.get_water())
	hud.show_message(message, 2.8)


func _on_harvested(crop_name: String, _crop_id: String) -> void:
	hud.show_message("Cosechaste %s. +%d monedas para comprar en el mercado." % [crop_name, GardenPlot.HARVEST_COINS], 3.0)
