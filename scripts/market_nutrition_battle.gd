class_name MarketNutritionBattle
extends Control

signal battle_won
signal battle_exit

const HEROES: Dictionary = {
	"brocoli": {
		"name": "Brócoli",
		"path": "res://nivel_2_batallas/heroes/brocoli_heroe.png",
		"cost": 3,
		"hp": 190.0,
		"cadence": 0.0
	},
	"zanahoria": {
		"name": "Zanahoria",
		"path": "res://nivel_2_batallas/heroes/zanahoria_heroe.png",
		"cost": 2,
		"hp": 65.0,
		"cadence": 1.2
	},
	"manzana": {
		"name": "Manzana",
		"path": "res://nivel_2_batallas/heroes/manzana_heroe.png",
		"cost": 3,
		"hp": 80.0,
		"cadence": 3.2
	},
	"agua": {
		"name": "Agua",
		"path": "res://nivel_2_batallas/heroes/agua_heroe.png",
		"cost": 2,
		"hp": 65.0,
		"cadence": 1.5
	}
}

const VILLAINS: Dictionary = {
	"pastel": {
		"name": "Pastel",
		"path": "res://nivel_2_batallas/villanos/pastel_villano.png",
		"hp": 78.0,
		"speed": 25.0,
		"coins": 1
	},
	"dona": {
		"name": "Dona",
		"path": "res://nivel_2_batallas/villanos/dona_villana.png",
		"hp": 52.0,
		"speed": 37.0,
		"coins": 1
	},
	"refresco": {
		"name": "Refresco",
		"path": "res://nivel_2_batallas/villanos/refresco_villano.png",
		"hp": 62.0,
		"speed": 31.0,
		"coins": 1
	},
	"papitas": {
		"name": "Papitas",
		"path": "res://nivel_2_batallas/villanos/papitas_villanas.png",
		"hp": 68.0,
		"speed": 29.0,
		"coins": 1
	}
}

const NORMAL_WAVE: Array[String] = [
	"dona", "pastel", "refresco", "papitas",
	"dona", "refresco", "pastel", "papitas"
]
const LANE_COUNT: int = 3
const STARTING_ENERGY: float = 6.0
const MAX_ENERGY: float = 10.0
const ENERGY_REGEN_PER_SECOND: float = 1.0
const HERO_SLOT_LIMIT: int = 4
const INK := Color("#4c3525")
const PANEL_FILL := Color("#fff9eb")
const PANEL_BORDER := Color("#bd986b")

var _battlefield: Panel
var _status_label: Label
var _wave_label: Label
var _hearts_label: Label
var _energy_label: Label
var _hero_buttons: Dictionary = {}
var _result_layer: Control
var _result_title: Label
var _result_message: Label
var _result_primary_button: Button
var _result_exit_button: Button

var _heroes: Array[Dictionary] = []
var _enemies: Array[Dictionary] = []
var _projectiles: Array[Dictionary] = []
var _effects: Array[Control] = []
var _active_tweens: Array[Tween] = []

var _selected_hero: String = "zanahoria"
var _energy: float = STARTING_ENERGY
var _hearts: int = 3
var _spawn_index: int = 0
var _spawn_elapsed: float = 0.0
var _energy_elapsed: float = 0.0
var _boss_spawned: bool = false
var _battle_state: String = "playing"
var _random := RandomNumberGenerator.new()


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_random.randomize()
	_build_ui()
	_battlefield.gui_input.connect(_on_battlefield_gui_input)
	_battlefield.resized.connect(_on_battlefield_resized)
	call_deferred("_begin_battle")


func _exit_tree() -> void:
	_clear_runtime_objects()


func _process(delta: float) -> void:
	if _battle_state != "playing":
		return
	_energy_elapsed += delta
	if _energy_elapsed >= 1.0:
		var gained_energy: float = floorf(_energy_elapsed)
		_energy_elapsed -= gained_energy
		_energy = minf(MAX_ENERGY, _energy + gained_energy * ENERGY_REGEN_PER_SECOND)
		_update_hero_buttons()
	_update_energy_label()

	_tick_spawner(delta)
	_tick_heroes(delta)
	_tick_projectiles(delta)
	_tick_enemies(delta)
	_check_battle_progress()


func _build_ui() -> void:
	var background := ColorRect.new()
	background.color = Color("#283c31")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)

	var header := PanelContainer.new()
	header.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	header.offset_left = 28.0
	header.offset_top = 18.0
	header.offset_right = -28.0
	header.offset_bottom = -620.0
	header.add_theme_stylebox_override("panel", _panel_style(PANEL_FILL, PANEL_BORDER, 18))
	add_child(header)
	var header_row := HBoxContainer.new()
	header_row.add_theme_constant_override("separation", 20)
	header.add_child(header_row)
	var title := _make_label("Comida Saludable vs. Comida Chatarra", 25)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_row.add_child(title)
	_wave_label = _make_label("Preparando la batalla", 17)
	header_row.add_child(_wave_label)
	_hearts_label = _make_label("", 20)
	header_row.add_child(_hearts_label)
	_energy_label = _make_label("", 17)
	header_row.add_child(_energy_label)

	_battlefield = Panel.new()
	_battlefield.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_battlefield.anchor_left = 0.035
	_battlefield.anchor_top = 0.16
	_battlefield.anchor_right = 0.965
	_battlefield.anchor_bottom = 0.78
	_battlefield.offset_left = 0.0
	_battlefield.offset_top = 0.0
	_battlefield.offset_right = 0.0
	_battlefield.offset_bottom = 0.0
	_battlefield.mouse_filter = Control.MOUSE_FILTER_STOP
	_battlefield.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_battlefield.clip_contents = true
	_battlefield.add_theme_stylebox_override("panel", _panel_style(Color("#9bbd7b"), Color("#e8d8ae"), 20))
	add_child(_battlefield)

	for lane_index in LANE_COUNT:
		var lane := ColorRect.new()
		lane.anchor_left = 0.0
		lane.anchor_right = 1.0
		lane.anchor_top = float(lane_index) / float(LANE_COUNT)
		lane.anchor_bottom = float(lane_index + 1) / float(LANE_COUNT)
		lane.offset_left = 0.0
		lane.offset_right = 0.0
		lane.offset_top = 0.0
		lane.offset_bottom = 0.0
		lane.color = Color("#b7cf91") if lane_index % 2 == 0 else Color("#a9c582")
		lane.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_battlefield.add_child(lane)
		if lane_index > 0:
			var divider := ColorRect.new()
			divider.anchor_left = 0.0
			divider.anchor_right = 1.0
			divider.anchor_top = float(lane_index) / float(LANE_COUNT)
			divider.anchor_bottom = divider.anchor_top
			divider.offset_top = -2.0
			divider.offset_bottom = 2.0
			divider.color = Color("#78935e")
			divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_battlefield.add_child(divider)
		var lane_label := _make_label("CARRIL %d" % (lane_index + 1), 12)
		lane_label.name = "LaneLabel%d" % lane_index
		lane_label.position = Vector2(10.0, 9.0)
		lane_label.add_theme_color_override("font_color", Color("#42623a"))
		lane_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_battlefield.add_child(lane_label)

	_status_label = _make_label("Elige un héroe y toca un carril para colocarlo.", 15)
	_status_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_status_label.anchor_left = 0.035
	_status_label.anchor_top = 0.785
	_status_label.anchor_right = 0.965
	_status_label.anchor_bottom = 0.82
	_status_label.offset_left = 0.0
	_status_label.offset_top = 0.0
	_status_label.offset_right = 0.0
	_status_label.offset_bottom = 0.0
	_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_status_label.add_theme_color_override("font_color", Color("#fff9eb"))
	add_child(_status_label)

	var deck := HBoxContainer.new()
	deck.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	deck.anchor_left = 0.035
	deck.anchor_top = 0.825
	deck.anchor_right = 0.965
	deck.anchor_bottom = 0.985
	deck.offset_left = 0.0
	deck.offset_top = 0.0
	deck.offset_right = 0.0
	deck.offset_bottom = 0.0
	deck.add_theme_constant_override("separation", 12)
	deck.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(deck)
	for hero_id_variant in HEROES.keys():
		var hero_id := String(hero_id_variant)
		var hero: Dictionary = HEROES[hero_id]
		var button := Button.new()
		button.name = "HeroButton_%s" % hero_id
		button.custom_minimum_size = Vector2(205.0, 82.0)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.focus_mode = Control.FOCUS_NONE
		button.add_theme_stylebox_override("normal", _panel_style(Color("#e8f1dc"), Color("#91ad79"), 16))
		button.add_theme_stylebox_override("hover", _panel_style(Color("#f5f8ee"), Color("#779863"), 16))
		button.pressed.connect(_select_hero.bind(hero_id))
		var button_row := HBoxContainer.new()
		button_row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		button_row.alignment = BoxContainer.ALIGNMENT_CENTER
		button_row.add_theme_constant_override("separation", 8)
		button_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(button_row)
		var portrait := TextureRect.new()
		portrait.custom_minimum_size = Vector2(58.0, 58.0)
		portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		portrait.texture = _load_texture(String(hero["path"]))
		portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button_row.add_child(portrait)
		var hero_text := _make_label("%s\n%d energía" % [String(hero["name"]), int(hero["cost"])], 15)
		hero_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		hero_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button_row.add_child(hero_text)
		deck.add_child(button)
		_hero_buttons[hero_id] = button

	_build_result_layer()
	_update_hud()


func _build_result_layer() -> void:
	_result_layer = Control.new()
	_result_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_result_layer.visible = false
	_result_layer.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_result_layer)

	var shade := ColorRect.new()
	shade.color = Color(0.10, 0.09, 0.08, 0.72)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_result_layer.add_child(shade)

	var panel := PanelContainer.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	panel.position = Vector2(-310.0, -150.0)
	panel.custom_minimum_size = Vector2(620.0, 300.0)
	panel.add_theme_stylebox_override("panel", _panel_style(PANEL_FILL, PANEL_BORDER, 24))
	_result_layer.add_child(panel)
	var layout := VBoxContainer.new()
	layout.alignment = BoxContainer.ALIGNMENT_CENTER
	layout.add_theme_constant_override("separation", 16)
	panel.add_child(layout)
	_result_title = _make_label("", 30)
	_result_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(_result_title)
	_result_message = _make_label("", 18)
	_result_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_result_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(_result_message)
	var actions := HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	actions.add_theme_constant_override("separation", 12)
	layout.add_child(actions)
	_result_primary_button = _make_action_button("Reintentar", Color("#e8f1dc"))
	_result_primary_button.pressed.connect(_on_result_primary_pressed)
	actions.add_child(_result_primary_button)
	_result_exit_button = _make_action_button("Volver al mercado", Color("#f5e1dc"))
	_result_exit_button.pressed.connect(_on_result_exit_pressed)
	actions.add_child(_result_exit_button)


func _begin_battle() -> void:
	await get_tree().process_frame
	if not is_inside_tree():
		return
	_on_battlefield_resized()
	_spawn_elapsed = 1.0
	_battle_state = "playing"
	set_process(true)
	_update_hud()


func _on_battlefield_resized() -> void:
	if _battlefield == null:
		return
	for index in range(_battlefield.get_child_count()):
		var child := _battlefield.get_child(index)
		if child is Label and String(child.name).begins_with("LaneLabel"):
			var lane_label := child as Label
			var lane_index := String(lane_label.name).substr(9).to_int()
			lane_label.position.y = 9.0 + _battlefield.size.y * float(lane_index) / float(LANE_COUNT)


func _on_battlefield_gui_input(event: InputEvent) -> void:
	if _battle_state != "playing":
		return
	var local_position: Vector2
	if event is InputEventMouseButton:
		var mouse_event := event as InputEventMouseButton
		if not mouse_event.pressed or mouse_event.button_index != MOUSE_BUTTON_LEFT:
			return
		local_position = _battlefield.get_local_mouse_position()
	elif event is InputEventScreenTouch:
		var touch_event := event as InputEventScreenTouch
		if not touch_event.pressed:
			return
		local_position = _battlefield.get_global_transform_with_canvas().affine_inverse() * touch_event.position
	else:
		return
	var lane_index := clampi(int(local_position.y / maxf(_battlefield.size.y / float(LANE_COUNT), 1.0)), 0, LANE_COUNT - 1)
	_place_selected_hero(lane_index)
	_battlefield.accept_event()


func _select_hero(hero_id: String) -> void:
	if _battle_state != "playing" or not HEROES.has(hero_id):
		return
	_selected_hero = hero_id
	_update_hero_buttons()
	var hero: Dictionary = HEROES[hero_id]
	_status_label.text = "Seleccionaste %s. Toca uno de los 3 carriles para colocarlo." % String(hero["name"])


func _place_selected_hero(lane_index: int) -> void:
	var hero: Dictionary = HEROES[_selected_hero]
	var cost := int(hero["cost"])
	if _energy < float(cost):
		_status_label.text = "Necesitas %d puntos de energía; se recargan automáticamente." % cost
		AudioManager.play_wrong()
		return
	var lane_hero_count := 0
	for hero_state: Dictionary in _heroes:
		if int(hero_state["lane"]) == lane_index:
			lane_hero_count += 1
	if lane_hero_count >= HERO_SLOT_LIMIT:
		_status_label.text = "Ese carril está lleno. Prueba otro."
		AudioManager.play_wrong()
		return

	_energy -= float(cost)
	var hero_state := _create_hero(_selected_hero, lane_index, lane_hero_count)
	if hero_state.is_empty():
		_energy += float(cost)
		return
	_heroes.append(hero_state)
	_status_label.text = "%s se colocó en el carril %d." % [String(hero["name"]), lane_index + 1]
	AudioManager.play_pop()
	_update_hud()


func _create_hero(hero_id: String, lane_index: int, slot: int) -> Dictionary:
	var hero: Dictionary = HEROES[hero_id]
	var max_hp := float(hero["hp"])
	var actor := _create_actor(String(hero["path"]), 64.0, 68.0, max_hp, Color("#6fa756"))
	if actor.is_empty():
		return {}
	var node := actor["node"] as Control
	node.position = Vector2(24.0 + float(slot) * 70.0, _lane_center(lane_index) - node.size.y * 0.5)
	if hero_id == "brocoli":
		var shield := Panel.new()
		shield.position = Vector2(-7.0, 7.0)
		shield.size = Vector2(node.size.x + 14.0, node.size.y - 5.0)
		shield.mouse_filter = Control.MOUSE_FILTER_IGNORE
		shield.z_index = -1
		shield.add_theme_stylebox_override("panel", _outline_style(Color("#9de18b"), 3, 24))
		node.add_child(shield)
	var state: Dictionary = {
		"id": hero_id,
		"lane": lane_index,
		"node": node,
		"bar": actor["bar"],
		"hp": max_hp,
		"max_hp": max_hp,
		"attack_timer": 0.35,
		"pulse_timer": 0.65
	}
	_start_hero_animation(state)
	return state


func _start_hero_animation(hero: Dictionary) -> void:
	var node := hero["node"] as Control
	var initial_scale := node.scale
	var tween := create_tween().set_loops()
	tween.tween_property(node, "scale", Vector2(initial_scale.x * 1.04, initial_scale.y * 0.96), 0.42).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(node, "scale", initial_scale, 0.42).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_track_tween(tween, false)


func _create_actor(path: String, width: float, height: float, max_hp: float, bar_color: Color) -> Dictionary:
	var texture := _load_texture(path)
	if texture == null:
		return {}
	var actor := Control.new()
	actor.custom_minimum_size = Vector2(width, height + 13.0)
	actor.size = actor.custom_minimum_size
	actor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	actor.z_index = 2
	_battlefield.add_child(actor)

	var health_bar := ProgressBar.new()
	health_bar.name = "HealthBar"
	health_bar.position = Vector2(0.0, 0.0)
	health_bar.size = Vector2(width, 9.0)
	health_bar.min_value = 0.0
	health_bar.max_value = max_hp
	health_bar.value = max_hp
	health_bar.show_percentage = false
	health_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	health_bar.add_theme_stylebox_override("background", _flat_style(Color("#603f37"), 4))
	health_bar.add_theme_stylebox_override("fill", _flat_style(bar_color, 4))
	actor.add_child(health_bar)

	var portrait := TextureRect.new()
	portrait.name = "Portrait"
	portrait.position = Vector2(2.0, 12.0)
	portrait.size = Vector2(width - 4.0, height - 2.0)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.texture = texture
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	actor.add_child(portrait)
	return {"node": actor, "bar": health_bar}


func _tick_spawner(delta: float) -> void:
	_spawn_elapsed += delta
	if _spawn_index < NORMAL_WAVE.size():
		if _spawn_elapsed >= 2.65:
			_spawn_elapsed = 0.0
			if _spawn_enemy(NORMAL_WAVE[_spawn_index], false):
				_spawn_index += 1
		return
	if _enemies.is_empty() and not _boss_spawned:
		if _spawn_enemy("pastel", true):
			_boss_spawned = true
			_status_label.text = "¡Apareció el Pastel Jefe! Une fuerzas en los carriles."


func _spawn_enemy(villain_id: String, boss: bool) -> bool:
	var villain: Dictionary = VILLAINS[villain_id]
	var max_hp := 280.0 if boss else float(villain["hp"])
	var size := 92.0 if boss else 62.0
	var actor := _create_actor(
		String(villain["path"]),
		size,
		size,
		max_hp,
		Color("#c95746") if boss else Color("#df7657")
	)
	if actor.is_empty():
		_status_label.text = "No se pudo cargar el sprite de %s." % String(villain["name"])
		return false
	var lane_index := _random.randi_range(0, LANE_COUNT - 1)
	var node := actor["node"] as Control
	node.position = Vector2(_battlefield.size.x - size - 12.0, _lane_center(lane_index) - node.size.y * 0.5)
	node.z_index = 3 if boss else 2
	var state: Dictionary = {
		"id": villain_id,
		"name": "Pastel Jefe" if boss else String(villain["name"]),
		"lane": lane_index,
		"node": node,
		"bar": actor["bar"],
		"hp": max_hp,
		"max_hp": max_hp,
		"speed": 15.0 if boss else float(villain["speed"]),
		"attack_timer": 0.0,
		"slow_remaining": 0.0,
		"boss": boss,
		"dead": false,
		"stunned": false
	}
	_enemies.append(state)
	_start_enemy_animation(node)
	if boss:
		_wave_label.text = "JEFE FINAL"
	else:
		_wave_label.text = "Oleada %d/%d" % [
			min(_spawn_index + 1, NORMAL_WAVE.size()),
			NORMAL_WAVE.size()
		]
	AudioManager.play_pop()
	return true


func _start_enemy_animation(node: Control) -> void:
	var initial_y: float = node.position.y
	var initial_scale := node.scale
	var tween := create_tween().set_loops()
	tween.tween_property(node, "position:y", initial_y - 5.0, 0.30).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.parallel().tween_property(node, "scale", Vector2(initial_scale.x * 1.04, initial_scale.y * 0.93), 0.30).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(node, "position:y", initial_y, 0.30).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.parallel().tween_property(node, "scale", initial_scale, 0.30).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_track_tween(tween, false)


func _tick_heroes(delta: float) -> void:
	for index in range(_heroes.size() - 1, -1, -1):
		var hero: Dictionary = _heroes[index]
		var node := hero["node"] as Control
		if not is_instance_valid(node):
			_heroes.remove_at(index)
			continue
		var hero_id := String(hero["id"])
		match hero_id:
			"zanahoria", "agua":
				hero["attack_timer"] = float(hero["attack_timer"]) - delta
				if float(hero["attack_timer"]) <= 0.0:
					hero["attack_timer"] = float(HEROES[hero_id]["cadence"])
					_spawn_projectile(hero)
			"manzana":
				hero["pulse_timer"] = float(hero["pulse_timer"]) - delta
				if float(hero["pulse_timer"]) <= 0.0:
					hero["pulse_timer"] = float(HEROES[hero_id]["cadence"])
					_apple_pulse(hero)


func _spawn_projectile(hero: Dictionary) -> void:
	var hero_id := String(hero["id"])
	var is_water := hero_id == "agua"
	var projectile := Panel.new()
	projectile.size = Vector2(22.0, 14.0) if is_water else Vector2(19.0, 15.0)
	projectile.mouse_filter = Control.MOUSE_FILTER_IGNORE
	projectile.z_index = 5
	projectile.add_theme_stylebox_override(
		"panel",
		_flat_style(Color("#52bde8") if is_water else Color("#f6a33b"), 8)
	)
	_battlefield.add_child(projectile)
	var hero_node := hero["node"] as Control
	projectile.position = Vector2(
		hero_node.position.x + hero_node.size.x - 4.0,
		hero_node.position.y + hero_node.size.y * 0.5 - projectile.size.y * 0.5
	)
	_projectiles.append({
		"node": projectile,
		"lane": int(hero["lane"]),
		"speed": 430.0 if is_water else 500.0,
		"damage": 17.0 if is_water else 24.0,
		"slow": 2.2 if is_water else 0.0
	})


func _apple_pulse(hero: Dictionary) -> void:
	var hero_node := hero["node"] as Control
	var hero_center_x: float = hero_node.position.x + hero_node.size.x * 0.5
	var lane_index := int(hero["lane"])
	for ally: Dictionary in _heroes:
		if int(ally["lane"]) != lane_index:
			continue
		var ally_node := ally["node"] as Control
		var ally_center_x: float = ally_node.position.x + ally_node.size.x * 0.5
		if absf(ally_center_x - hero_center_x) <= 210.0:
			ally["hp"] = minf(float(ally["max_hp"]), float(ally["hp"]) + 24.0)
			_update_health_bar(ally)
	for enemy: Dictionary in _enemies:
		if bool(enemy["dead"]) or int(enemy["lane"]) != lane_index:
			continue
		var enemy_node := enemy["node"] as Control
		if absf(enemy_node.position.x - hero_center_x) <= 165.0:
			_damage_enemy(enemy, 15.0, 0.0)
	_spawn_pulse_ring(hero_node.position + hero_node.size * 0.5)


func _spawn_pulse_ring(center: Vector2) -> void:
	var ring := Panel.new()
	ring.position = center - Vector2(15.0, 15.0)
	ring.size = Vector2(30.0, 30.0)
	ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ring.z_index = 4
	ring.add_theme_stylebox_override("panel", _outline_style(Color("#e95d54"), 3, 18))
	_battlefield.add_child(ring)
	_effects.append(ring)
	var tween := create_tween()
	tween.tween_property(ring, "position", center - Vector2(80.0, 80.0), 0.28)
	tween.parallel().tween_property(ring, "size", Vector2(160.0, 160.0), 0.28)
	tween.parallel().tween_property(ring, "modulate", Color(1.0, 1.0, 1.0, 0.0), 0.28)
	tween.finished.connect(func() -> void:
		_effects.erase(ring)
		if is_instance_valid(ring):
			ring.queue_free()
	)
	_track_tween(tween)


func _tick_projectiles(delta: float) -> void:
	for index in range(_projectiles.size() - 1, -1, -1):
		var projectile: Dictionary = _projectiles[index]
		var node := projectile["node"] as Control
		if not is_instance_valid(node):
			_projectiles.remove_at(index)
			continue
		node.position.x += float(projectile["speed"]) * delta
		var hit_enemy: Dictionary = {}
		for enemy: Dictionary in _enemies:
			if bool(enemy["dead"]) or int(enemy["lane"]) != int(projectile["lane"]):
				continue
			var enemy_node := enemy["node"] as Control
			if node.position.x + node.size.x >= enemy_node.position.x and node.position.x <= enemy_node.position.x + enemy_node.size.x:
				hit_enemy = enemy
				break
		if not hit_enemy.is_empty():
			_damage_enemy(hit_enemy, float(projectile["damage"]), float(projectile["slow"]))
			node.queue_free()
			_projectiles.remove_at(index)
		elif node.position.x > _battlefield.size.x + node.size.x:
			node.queue_free()
			_projectiles.remove_at(index)


func _tick_enemies(delta: float) -> void:
	for index in range(_enemies.size() - 1, -1, -1):
		var enemy: Dictionary = _enemies[index]
		if bool(enemy["dead"]):
			_enemies.remove_at(index)
			continue
		var node := enemy["node"] as Control
		if not is_instance_valid(node):
			_enemies.remove_at(index)
			continue
		if bool(enemy["stunned"]):
			continue
		var blocker := _find_blocking_hero(enemy)
		if not blocker.is_empty():
			enemy["attack_timer"] = float(enemy["attack_timer"]) - delta
			if float(enemy["attack_timer"]) <= 0.0:
				enemy["attack_timer"] = 0.8
				_damage_hero(blocker, 21.0 if bool(enemy["boss"]) else 15.0)
			continue
		var slow_remaining := float(enemy["slow_remaining"])
		var speed_factor := 1.0
		if slow_remaining > 0.0:
			slow_remaining = maxf(0.0, slow_remaining - delta)
			speed_factor = 0.48
			enemy["slow_remaining"] = slow_remaining
		node.position.x -= float(enemy["speed"]) * speed_factor * delta
		if node.position.x <= 4.0:
			node.queue_free()
			_enemies.remove_at(index)
			_hearts -= 1
			AudioManager.play_wrong()
			_update_hud()
			_status_label.text = "¡Un villano llegó al final del carril!"
			if _hearts <= 0:
				_finish_battle(false)
				return


func _find_blocking_hero(enemy: Dictionary) -> Dictionary:
	var enemy_node := enemy["node"] as Control
	var enemy_x: float = enemy_node.position.x
	var lane_index := int(enemy["lane"])
	var closest: Dictionary = {}
	var closest_x: float = -INF
	for hero: Dictionary in _heroes:
		if String(hero["id"]) != "brocoli" or int(hero["lane"]) != lane_index:
			continue
		var hero_node := hero["node"] as Control
		var hero_x: float = hero_node.position.x
		if hero_x < enemy_x and enemy_x <= hero_x + hero_node.size.x and hero_x > closest_x:
			closest = hero
			closest_x = hero_x
	return closest


func _damage_hero(hero: Dictionary, damage: float) -> void:
	hero["hp"] = maxf(0.0, float(hero["hp"]) - damage)
	_update_health_bar(hero)
	var node := hero["node"] as Control
	if is_instance_valid(node):
		var tween := create_tween()
		tween.tween_property(node, "modulate", Color("#ffaaa1"), 0.08)
		tween.tween_property(node, "modulate", Color.WHITE, 0.12)
		_track_tween(tween)
	if float(hero["hp"]) <= 0.0:
		if is_instance_valid(node):
			node.queue_free()
		_heroes.erase(hero)
		_status_label.text = "¡Un héroe cayó! Coloca otro en el carril."


func _damage_enemy(enemy: Dictionary, damage: float, slow_seconds: float) -> void:
	if bool(enemy["dead"]):
		return
	enemy["hp"] = maxf(0.0, float(enemy["hp"]) - damage)
	if slow_seconds > 0.0:
		enemy["slow_remaining"] = maxf(float(enemy["slow_remaining"]), slow_seconds)
	_update_health_bar(enemy)
	_play_enemy_hit(enemy)
	if float(enemy["hp"]) <= 0.0:
		enemy["dead"] = true
		var node := enemy["node"] as Control
		var reward := 5 if bool(enemy["boss"]) else int(VILLAINS[String(enemy["id"])]["coins"])
		var death_center := node.position + node.size * 0.5
		_spawn_death_burst(death_center)
		_spawn_coin_popup(death_center, reward)
		GameState.add_coins(reward)
		if is_instance_valid(node):
			node.queue_free()
		AudioManager.play_correct()


func _play_enemy_hit(enemy: Dictionary) -> void:
	if bool(enemy["stunned"]) or bool(enemy["dead"]):
		return
	var node := enemy["node"] as Control
	if not is_instance_valid(node):
		return
	enemy["stunned"] = true
	var original_x: float = node.position.x
	var tween := create_tween()
	tween.tween_property(node, "modulate", Color("#fff3c4"), 0.06)
	tween.parallel().tween_property(node, "position:x", original_x + 11.0, 0.06)
	tween.tween_property(node, "modulate", Color.WHITE, 0.09)
	tween.parallel().tween_property(node, "position:x", original_x, 0.09)
	tween.finished.connect(func() -> void:
		enemy["stunned"] = false
	)
	_track_tween(tween)


func _spawn_coin_popup(position: Vector2, amount: int) -> void:
	var popup := _make_label("+%d monedas" % amount, 15)
	popup.position = position
	popup.z_index = 8
	popup.add_theme_color_override("font_color", Color("#fff1a8"))
	popup.add_theme_color_override("font_shadow_color", Color("#604a24"))
	popup.add_theme_constant_override("shadow_offset_x", 2)
	popup.add_theme_constant_override("shadow_offset_y", 2)
	popup.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_battlefield.add_child(popup)
	_effects.append(popup)
	var tween := create_tween()
	tween.tween_property(popup, "position:y", position.y - 34.0, 0.65)
	tween.parallel().tween_property(popup, "modulate", Color(1.0, 1.0, 1.0, 0.0), 0.65)
	tween.finished.connect(func() -> void:
		_effects.erase(popup)
		if is_instance_valid(popup):
			popup.queue_free()
	)
	_track_tween(tween)


func _spawn_death_burst(center: Vector2) -> void:
	var burst := Panel.new()
	burst.position = center - Vector2(12.0, 12.0)
	burst.size = Vector2(24.0, 24.0)
	burst.mouse_filter = Control.MOUSE_FILTER_IGNORE
	burst.z_index = 7
	burst.add_theme_stylebox_override("panel", _outline_style(Color("#ffe27a"), 4, 24))
	_battlefield.add_child(burst)
	_effects.append(burst)
	var tween := create_tween()
	tween.tween_property(burst, "position", center - Vector2(43.0, 43.0), 0.24)
	tween.parallel().tween_property(burst, "size", Vector2(86.0, 86.0), 0.24)
	tween.parallel().tween_property(burst, "modulate", Color(1.0, 1.0, 1.0, 0.0), 0.24)
	tween.finished.connect(func() -> void:
		_effects.erase(burst)
		if is_instance_valid(burst):
			burst.queue_free()
	)
	_track_tween(tween)


func _update_health_bar(actor: Dictionary) -> void:
	var bar := actor["bar"] as ProgressBar
	if is_instance_valid(bar):
		bar.value = float(actor["hp"])


func _check_battle_progress() -> void:
	if _battle_state != "playing" or not _enemies.is_empty():
		return
	if _spawn_index >= NORMAL_WAVE.size() and not _boss_spawned:
		if _spawn_enemy("pastel", true):
			_boss_spawned = true
			_wave_label.text = "JEFE FINAL"
			_status_label.text = "¡Apareció el Pastel Jefe! Une fuerzas en los carriles."
	elif _boss_spawned:
		_finish_battle(true)


func _finish_battle(victory: bool) -> void:
	if _battle_state != "playing":
		return
	_battle_state = "victory" if victory else "defeat"
	set_process(false)
	_clear_runtime_objects()
	_result_layer.visible = true
	if victory:
		_result_title.text = "¡Victoria saludable!"
		_result_message.text = "¡Derrotaste al Pastel Jefe! Recoge la recompensa: +25 monedas, 1 brócoli y la medalla."
		_result_primary_button.text = "Recibir recompensa"
		_result_primary_button.visible = true
		_result_exit_button.visible = false
	else:
		_result_title.text = "¡Se acabó la energía!"
		_result_message.text = "Los villanos llegaron al final. Puedes intentarlo otra vez o volver al mercado."
		_result_primary_button.text = "Reintentar"
		_result_primary_button.visible = true
		_result_exit_button.visible = true


func _on_result_primary_pressed() -> void:
	if _battle_state == "victory":
		battle_won.emit()
	elif _battle_state == "defeat":
		_restart_battle()


func _on_result_exit_pressed() -> void:
	if _battle_state != "defeat":
		return
	_clear_runtime_objects()
	battle_exit.emit()


func _restart_battle() -> void:
	_clear_runtime_objects()
	_energy = STARTING_ENERGY
	_hearts = 3
	_spawn_index = 0
	_spawn_elapsed = 1.0
	_energy_elapsed = 0.0
	_boss_spawned = false
	_battle_state = "playing"
	_result_layer.visible = false
	_status_label.text = "Elige un héroe y toca un carril para colocarlo."
	_wave_label.text = "Preparando la batalla"
	_update_hud()
	set_process(true)


func _clear_runtime_objects() -> void:
	while not _active_tweens.is_empty():
		var tween: Tween = _active_tweens.pop_back()
		if is_instance_valid(tween) and tween.is_valid():
			tween.kill()
	for actor_state: Dictionary in _heroes:
		var node := actor_state.get("node") as Control
		if is_instance_valid(node):
			node.queue_free()
	for actor_state: Dictionary in _enemies:
		var node := actor_state.get("node") as Control
		if is_instance_valid(node):
			node.queue_free()
	for projectile_state: Dictionary in _projectiles:
		var node := projectile_state.get("node") as Control
		if is_instance_valid(node):
			node.queue_free()
	for effect: Control in _effects:
		if is_instance_valid(effect):
			effect.queue_free()
	_heroes.clear()
	_enemies.clear()
	_projectiles.clear()
	_effects.clear()


func _track_tween(tween: Tween, remove_on_finish: bool = true) -> void:
	_active_tweens.append(tween)
	if remove_on_finish:
		tween.finished.connect(func() -> void:
			_active_tweens.erase(tween)
		)


func _update_hud() -> void:
	if _hearts_label != null:
		_hearts_label.text = "Energía: %s" % "♥".repeat(_hearts)
	_update_energy_label()
	_update_hero_buttons()


func _update_energy_label() -> void:
	if _energy_label != null:
		_energy_label.text = "Puntos: %d / %d" % [int(floorf(_energy)), int(MAX_ENERGY)]


func _update_hero_buttons() -> void:
	for hero_id_variant in _hero_buttons.keys():
		var hero_id := String(hero_id_variant)
		var button := _hero_buttons[hero_id] as Button
		var hero: Dictionary = HEROES[hero_id]
		var can_afford := _energy >= float(hero["cost"])
		button.disabled = not can_afford
		var fill := Color("#d3e6bf") if hero_id == _selected_hero else Color("#e8f1dc")
		var border := Color("#557e46") if hero_id == _selected_hero else Color("#91ad79")
		button.add_theme_stylebox_override("normal", _panel_style(fill, border, 16))
		button.add_theme_stylebox_override("hover", _panel_style(fill.lightened(0.05), border.lightened(0.08), 16))
		if not can_afford:
			button.add_theme_stylebox_override("disabled", _panel_style(Color("#d1d0c8"), Color("#96958d"), 16))


func _lane_center(lane_index: int) -> float:
	return _battlefield.size.y * (float(lane_index) + 0.5) / float(LANE_COUNT)


func _load_texture(path: String) -> Texture2D:
	if not ResourceLoader.exists(path):
		push_warning("No se encontró el recurso de batalla: %s" % path)
		return null
	var texture := load(path) as Texture2D
	if texture == null:
		push_warning("No se pudo cargar como textura el recurso de batalla: %s" % path)
	return texture


func _make_label(text: String, font_size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", INK)
	return label


func _make_action_button(text: String, fill: Color) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(230.0, 50.0)
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 17)
	button.add_theme_color_override("font_color", INK)
	button.add_theme_stylebox_override("normal", _panel_style(fill, PANEL_BORDER, 16))
	button.add_theme_stylebox_override("hover", _panel_style(fill.lightened(0.06), PANEL_BORDER, 16))
	return button


func _panel_style(fill: Color, border: Color, radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(3)
	style.set_corner_radius_all(radius)
	style.content_margin_left = 14.0
	style.content_margin_top = 12.0
	style.content_margin_right = 14.0
	style.content_margin_bottom = 12.0
	style.shadow_color = Color(0.18, 0.13, 0.08, 0.22)
	style.shadow_size = 8
	style.shadow_offset = Vector2(0.0, 4.0)
	return style


func _flat_style(fill: Color, radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.set_corner_radius_all(radius)
	return style


func _outline_style(border: Color, width: int, radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(1.0, 1.0, 1.0, 0.0)
	style.border_color = border
	style.set_border_width_all(width)
	style.set_corner_radius_all(radius)
	return style
