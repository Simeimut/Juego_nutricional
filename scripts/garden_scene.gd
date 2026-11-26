extends AdventureWorld

const TOOL_LABELS := {
	"shovel": "Pala",
	"seeds": "Semillas",
	"watering_can": "Regadera"
}

@onready var equipped_icon: Sprite2D = $EquippedIcon

var _selected_tool := ""
var _selected_tool_node: BoardTool
var _pressed_plot: GardenPlot
var _time := 0.0


func _ready() -> void:
	super._ready()
	pointer_interactions = false
	var info_panel := hud.get_node("Root/InfoPanel") as Control
	if info_panel != null:
		info_panel.anchor_left = 1.0
		info_panel.anchor_right = 1.0
		info_panel.offset_left = -380.0
		info_panel.offset_right = -40.0
		info_panel.offset_top = 68.0
		info_panel.offset_bottom = 178.0
	for node in get_tree().get_nodes_in_group("garden_plots"):
		if node is GardenPlot:
			(node as GardenPlot).harvested.connect(_on_harvested)


func _process(delta: float) -> void:
	super._process(delta)
	_time += delta
	if equipped_icon.visible and player != null:
		equipped_icon.position = player.global_position + Vector2(0.0, -62.0 + sin(_time * 3.0) * 2.0)
		equipped_icon.rotation = sin(_time * 2.2) * 0.08


func _unhandled_input(event: InputEvent) -> void:
	var screen_position := Vector2.ZERO
	var is_press := false
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		screen_position = event.position
		is_press = event.pressed
	elif event is InputEventScreenTouch:
		screen_position = event.position
		is_press = event.pressed
	else:
		return

	var world_position := get_viewport().get_canvas_transform().affine_inverse() * screen_position
	if is_press:
		_handle_press(world_position)
	else:
		_handle_release(world_position)
	get_viewport().set_input_as_handled()


func _handle_press(world_position: Vector2) -> void:
	var tool := _tool_at(world_position)
	if tool != null:
		_select_tool(tool)
		_pressed_plot = null
		return
	var plot := _plot_at(world_position)
	if plot != null:
		_pressed_plot = plot
		return
	_pressed_plot = null
	_clear_tool()


func _handle_release(world_position: Vector2) -> void:
	var plot := _plot_at(world_position)
	if plot == null:
		_pressed_plot = null
		return
	if _selected_tool != "" and _selected_tool_node != null:
		_apply_tool(plot, _selected_tool_node, true)
	elif _pressed_plot == plot:
		if plot.can_harvest():
			plot.interact(player)
		else:
			_show_plot_hint(plot)
	_pressed_plot = null


func _on_interact() -> void:
	if _nearby is BoardTool:
		_select_tool(_nearby as BoardTool)
		return
	if _nearby is GardenPlot:
		var plot := _nearby as GardenPlot
		if _selected_tool != "" and _selected_tool_node != null:
			_apply_tool(plot, _selected_tool_node, false)
		elif plot.can_harvest():
			plot.interact(player)
		else:
			_show_plot_hint(plot)
		return
	super._on_interact()


func _tool_at(world_position: Vector2) -> BoardTool:
	for node in get_tree().get_nodes_in_group("garden_tools"):
		if node is BoardTool and node.contains_point(world_position):
			return node as BoardTool
	return null


func _plot_at(world_position: Vector2) -> GardenPlot:
	for node in get_tree().get_nodes_in_group("garden_plots"):
		if node is GardenPlot and node.contains_point(world_position):
			return node as GardenPlot
	return null


func _select_tool(tool: BoardTool) -> void:
	_clear_tool()
	_selected_tool = tool.tool_id
	_selected_tool_node = tool
	tool.set_equipped(true)
	var texture := tool.icon.texture
	if texture != null:
		equipped_icon.texture = texture
		ArtAssets.add_shadow(equipped_icon, texture)
		equipped_icon.visible = true
	AudioManager.play_click()
	hud.show_message("%s equipada: toca una parcela o arrastra hasta ella." % String(TOOL_LABELS.get(tool.tool_id, tool.tool_name)), 2.4)


func _clear_tool() -> void:
	if _selected_tool_node != null and is_instance_valid(_selected_tool_node):
		_selected_tool_node.set_equipped(false)
	_selected_tool = ""
	_selected_tool_node = null
	equipped_icon.visible = false


func _apply_tool(plot: GardenPlot, tool: BoardTool, clear_after: bool) -> void:
	if plot == null or tool == null:
		return
	if plot.use_tool(tool.tool_id, player):
		_animate_tool(tool, plot)
		_spawn_tool_particles(tool.tool_id, plot)
	else:
		AudioManager.play_error()
		hud.show_message(_rejection_message(plot, tool.tool_id), 3.0)
	if clear_after:
		_clear_tool()


func _animate_tool(tool: BoardTool, plot: GardenPlot) -> void:
	var icon := tool.icon
	if icon == null:
		return
	var origin := icon.global_position
	var target := plot.global_position + Vector2(0.0, -18.0)
	var base_scale := icon.scale
	var base_rotation := icon.rotation
	var tilt := -22.0
	if tool.tool_id == "watering_can":
		tilt = -34.0
	elif tool.tool_id == "seeds":
		tilt = 12.0
	var tween := create_tween()
	tween.tween_property(icon, "global_position", target, 0.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(icon, "scale", base_scale * 1.22, 0.22)
	tween.chain().tween_property(icon, "rotation", deg_to_rad(tilt), 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.chain().tween_property(icon, "rotation", deg_to_rad(tilt * 0.35), 0.14)
	tween.chain().tween_property(icon, "global_position", origin, 0.28).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	tween.parallel().tween_property(icon, "scale", base_scale, 0.28)
	tween.parallel().tween_property(icon, "rotation", base_rotation, 0.28)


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
	var message := "Elige una herramienta para trabajar la tierra"
	match state:
		"empty":
			message = "Toca la pala para preparar la tierra"
		"prepared":
			message = "Ahora toca el saco de semillas"
		"planted":
			message = "Faltan %d riegos con la regadera" % (3 - plot.get_water())
	hud.show_message(message, 2.8)


func _on_harvested(crop_name: String, _crop_id: String) -> void:
	hud.show_message("Cosechaste %s. Ya está en tu canasta." % crop_name, 3.0)
