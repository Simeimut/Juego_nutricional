extends AdventureWorld

const PillStyle = preload("res://scripts/pill_style.gd")

const TOOL_LABELS := {
	"shovel": "Pala",
	"seeds": "Semillas",
	"watering_can": "Regadera"
}

# Barra superior unificada (una sola fila de 48 px).
const DEFAULT_PILL_TEXT := "Toca una herramienta de la barra y luego una parcela."
const PILL_BG := Color("#FFFDF7")
const PILL_BORDER_GREEN := Color("#66C446")
const PILL_BORDER_GOLD := Color("#E3B73B")
const PILL_TEXT := Color("#40533A")
const TOP_BAR_TOP := 12.0
const TOP_BAR_HEIGHT := 48.0
const TOP_BAR_SIDE := 18.0
const COINS_WIDTH := 206.0
const PILL_LEFT := 340.0

@onready var equipped_icon: Sprite2D = $EquippedIcon
@onready var toolbar: GardenToolbar = $GardenToolbar

var _selected_tool := ""
var _pressed_plot: GardenPlot
var _time := 0.0

# Referencias a la pill central y a los paneles originales del HUD.
var _pill_label: Label = null
var _hud_message_panel: Control = null
var _hud_message_label: Label = null
var _hud_prompt_panel: Control = null
var _hud_prompt_label: Label = null
var _hud_info_label: Label = null


func _ready() -> void:
	# Sin cartel de bienvenida: esa guía vive en "TAREA DEL HUERTO" (barra inferior).
	intro_message = ""
	super._ready()
	# Música de fondo en bucle (autoload LevelMusic, no se reinicia entre niveles).
	LevelMusic.play()
	pointer_interactions = false
	_layout_hud()
	for node in get_tree().get_nodes_in_group("garden_plots"):
		if node is GardenPlot:
			(node as GardenPlot).harvested.connect(_on_harvested)
	if toolbar != null:
		toolbar.tool_requested.connect(_on_tool_requested)
		toolbar.set_selected_tool("")


func _layout_hud() -> void:
	hud.apply_level_identity("01 · Mi huerto", Color("#4F8A43"), "green")
	hud.set_currency_only(true)
	hud.show_inventory = false

	var hud_root := hud.get_node_or_null("Root") as Control
	var bold_font: Font = _make_bold_font()

	# --- Monedas (derecha): pill crema con borde dorado y moneda ---
	var inventory_panel := hud.get_node_or_null("Root/InventoryPanel") as Control
	if inventory_panel != null:
		inventory_panel.visible = true
		inventory_panel.anchor_left = 1.0
		inventory_panel.anchor_right = 1.0
		inventory_panel.anchor_top = 0.0
		inventory_panel.anchor_bottom = 0.0
		inventory_panel.offset_left = -(TOP_BAR_SIDE + COINS_WIDTH)
		inventory_panel.offset_right = -TOP_BAR_SIDE
		inventory_panel.offset_top = TOP_BAR_TOP
		inventory_panel.offset_bottom = TOP_BAR_TOP + TOP_BAR_HEIGHT
		inventory_panel.add_theme_stylebox_override(
			"panel", _top_pill_style(PILL_BORDER_GOLD, 12.0)
		)
		var coins_label := inventory_panel.get_node_or_null("InventoryLabel") as Label
		if coins_label != null:
			coins_label.add_theme_font_size_override("font_size", 17)
			coins_label.add_theme_color_override("font_color", PILL_TEXT)
			if bold_font != null:
				coins_label.add_theme_font_override("font", bold_font)
		if inventory_panel.get_node_or_null("CoinIcon") == null:
			inventory_panel.add_child(_make_coin_icon())

	var bottom_coins := toolbar.get_node_or_null("Root/BottomBar/Columns/Status/CoinsPanel") as Control
	if bottom_coins != null:
		bottom_coins.visible = false

	# --- Volver + título (izquierda) ---
	var top_bar := hud.get_node_or_null("Root/TopBar") as Control
	if top_bar != null:
		top_bar.offset_left = TOP_BAR_SIDE
		top_bar.offset_top = TOP_BAR_TOP
		top_bar.offset_right = PILL_LEFT - 10.0
		top_bar.offset_bottom = TOP_BAR_TOP + TOP_BAR_HEIGHT
		top_bar.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	var top_row := hud.get_node_or_null("Root/TopBar/TopRow") as HBoxContainer
	if top_row != null:
		top_row.add_theme_constant_override("separation", 10)
	var title_label := hud.get_node_or_null("Root/TopBar/TopRow/TitleLabel") as Label
	if title_label != null:
		title_label.custom_minimum_size = Vector2(0.0, 0.0)
		title_label.add_theme_font_size_override("font_size", 19)
		title_label.add_theme_color_override("font_color", Color("#2F6040"))
		title_label.add_theme_color_override("font_outline_color", PILL_BG)
		title_label.add_theme_constant_override("outline_size", 5)
		if bold_font != null:
			title_label.add_theme_font_override("font", bold_font)
	var back_button := hud.get_node_or_null("Root/TopBar/TopRow/BackButton") as Button
	if back_button != null:
		PillStyle.apply_pill_button(back_button, 1, 16, bold_font)
		back_button.custom_minimum_size = Vector2(96.0, TOP_BAR_HEIGHT)

	# --- Pill central única ---
	if hud_root != null:
		_build_top_pill(hud_root, bold_font)

	# --- Paneles originales del HUD: se dejan activos (para que el HUD siga
	# manejando sus tiempos) pero invisibles. Su texto se muestra en la pill. ---
	_hud_message_panel = hud.get_node_or_null("Root/MessagePanel") as Control
	_hud_message_label = hud.get_node_or_null("Root/MessagePanel/MessageLabel") as Label
	_hud_prompt_panel = hud.get_node_or_null("Root/PromptPanel") as Control
	_hud_prompt_label = hud.get_node_or_null("Root/PromptPanel/PromptLabel") as Label
	var info_panel := hud.get_node_or_null("Root/InfoPanel") as Control
	_hud_info_label = hud.get_node_or_null("Root/InfoPanel/InfoLabel") as Label
	for panel in [_hud_message_panel, _hud_prompt_panel, info_panel]:
		if panel != null:
			(panel as Control).modulate.a = 0.0
			(panel as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE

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

	_update_top_pill()


func _build_top_pill(hud_root: Control, bold_font: Font) -> void:
	var pill := PanelContainer.new()
	pill.name = "TopHintPill"
	pill.anchor_left = 0.0
	pill.anchor_right = 1.0
	pill.anchor_top = 0.0
	pill.anchor_bottom = 0.0
	pill.offset_left = PILL_LEFT
	pill.offset_right = -(TOP_BAR_SIDE + COINS_WIDTH + 10.0)
	pill.offset_top = TOP_BAR_TOP
	pill.offset_bottom = TOP_BAR_TOP + TOP_BAR_HEIGHT
	pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pill.add_theme_stylebox_override("panel", _top_pill_style(PILL_BORDER_GREEN, 18.0))
	hud_root.add_child(pill)

	_pill_label = Label.new()
	_pill_label.text = DEFAULT_PILL_TEXT
	_pill_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_pill_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_pill_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	_pill_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_pill_label.clip_text = true
	_pill_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_pill_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_pill_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pill_label.add_theme_font_size_override("font_size", 16)
	_pill_label.add_theme_color_override("font_color", PILL_TEXT)
	if bold_font != null:
		_pill_label.add_theme_font_override("font", bold_font)
	pill.add_child(_pill_label)


func _top_pill_style(border: Color, margin_h: float) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = PILL_BG
	# Godot solo admite bordes en píxeles enteros: 3 px es lo más cercano a 2.5.
	style.set_border_width_all(3)
	style.border_color = border
	style.set_corner_radius_all(24)
	style.content_margin_left = margin_h
	style.content_margin_right = margin_h
	style.content_margin_top = 0.0
	style.content_margin_bottom = 0.0
	style.shadow_color = Color(0.15, 0.25, 0.10, 0.22)
	style.shadow_size = 4
	style.shadow_offset = Vector2(0, 2)
	return style


func _make_coin_icon() -> Control:
	var coin := Panel.new()
	coin.name = "CoinIcon"
	coin.custom_minimum_size = Vector2(26.0, 26.0)
	coin.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	coin.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	coin.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var style := StyleBoxFlat.new()
	style.bg_color = Color("#FFD34D")
	style.set_border_width_all(3)
	style.border_color = Color("#D9A21B")
	style.set_corner_radius_all(13)
	coin.add_theme_stylebox_override("panel", style)

	var mark := Label.new()
	mark.text = "$"
	mark.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mark.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mark.add_theme_font_size_override("font_size", 14)
	mark.add_theme_color_override("font_color", Color("#A8730A"))
	coin.add_child(mark)
	mark.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return coin


func _make_bold_font() -> Font:
	var back_button := hud.get_node_or_null("Root/TopBar/TopRow/BackButton") as Control
	if back_button == null:
		return null
	var base: Font = back_button.get_theme_default_font()
	if base == null:
		return null
	var variation := FontVariation.new()
	variation.base_font = base
	variation.variation_embolden = 0.7
	return variation


## Decide qué texto muestra la pill central:
## 1) mensaje temporal del HUD, 2) aviso "Sembrar X" de la parcela cercana,
## 3) texto de ayuda fijo.
func _update_top_pill() -> void:
	if _pill_label == null:
		return
	var text := DEFAULT_PILL_TEXT
	if (
		_hud_message_panel != null
		and _hud_message_label != null
		and _hud_message_panel.is_visible_in_tree()
		and not _hud_message_label.text.strip_edges().is_empty()
	):
		text = _hud_message_label.text
	elif (
		_hud_prompt_panel != null
		and _hud_prompt_label != null
		and _hud_prompt_panel.is_visible_in_tree()
		and not _hud_prompt_label.text.strip_edges().is_empty()
	):
		text = _hud_prompt_label.text
	elif _hud_info_label != null and not _hud_info_label.text.strip_edges().is_empty():
		text = _hud_info_label.text
	if _pill_label.text != text:
		_pill_label.text = text
		_pill_label.tooltip_text = text


## Todos los avisos del huerto pasan por aquí (se muestran en la pill central).
func _say(text: String, duration: float = 2.8) -> void:
	hud.show_message(text, duration)


func _process(delta: float) -> void:
	super._process(delta)
	_time += delta
	_update_top_pill()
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
	_pressed_plot = _plot_at(world_position)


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
	_say("%s lista: toca una parcela o acércate y pulsa Usar." % String(TOOL_LABELS.get(tool_id, "Herramienta")), 2.4)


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
		_say(_rejection_message(plot, tool_id), 3.0)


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
	_say(message, 2.8)


func _on_harvested(crop_name: String, _crop_id: String) -> void:
	_say("Cosechaste %s. +%d monedas para comprar en el mercado." % [crop_name, GardenPlot.HARVEST_COINS], 3.0)
