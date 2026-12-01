class_name AdventureWorld
extends Node2D

const INTERACTABLE_SCAN_INTERVAL := 0.08

@export_multiline var intro_message: String = ""
@export var board_size: Vector2 = Vector2(1280.0, 720.0)
@export var pointer_interactions: bool = true

@onready var player: PlayerCharacter = $Player
@onready var hud: GameHUD = $HUD

var _nearby: Interactable
var _pressed: Interactable
var _interactables: Array[Interactable] = []
var _scan_elapsed := INTERACTABLE_SCAN_INTERVAL


func _ready() -> void:
	_ensure_camera()
	_apply_shadows(self)
	_refresh_interactables()
	player.interact_requested.connect(_on_interact)
	player.action_performed.connect(_on_player_action)
	player.carry_changed.connect(_on_carry_changed)
	hud.interact_pressed.connect(_on_interact_pressed)
	hud.left_changed.connect(player.set_touch_left)
	hud.right_changed.connect(player.set_touch_right)
	hud.up_changed.connect(player.set_touch_up)
	hud.down_changed.connect(player.set_touch_down)
	hud.run_changed.connect(player.set_touch_run)
	hud.jump_pressed.connect(player.request_jump)
	hud.grab_pressed.connect(player.request_grab)
	if not GameState.tutorial_completed():
		hud.start_tutorial(_tutorial_steps())
	if intro_message != "":
		get_tree().create_timer(0.55).timeout.connect(func() -> void:
			if is_instance_valid(hud):
				hud.show_message(intro_message, 4.5)
		)


func _ensure_camera() -> void:
	var camera := get_viewport().get_camera_2d()
	if camera == null:
		camera = Camera2D.new()
		camera.name = "BoardCamera"
		add_child(camera)
	camera.enabled = true
	camera.ignore_rotation = true
	camera.position = board_size * 0.5
	camera.zoom = Vector2.ONE
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = int(board_size.x)
	camera.limit_bottom = int(board_size.y)


func _apply_shadows(node: Node) -> void:
	for child in node.get_children():
		if child is Sprite2D and child.texture != null:
			ArtAssets.add_shadow(child, child.texture)
		_apply_shadows(child)


func _process(delta: float) -> void:
	_scan_elapsed += delta
	if _scan_elapsed >= INTERACTABLE_SCAN_INTERVAL:
		_scan_elapsed = 0.0
		_update_nearby()


func _refresh_interactables() -> void:
	_interactables.clear()
	for node in get_tree().get_nodes_in_group("interactable"):
		if not node is Interactable:
			continue
		var candidate := node as Interactable
		_interactables.append(candidate)
		if not candidate.interacted.is_connected(_on_interactable_changed):
			candidate.interacted.connect(_on_interactable_changed)
		if candidate is IngredientCollectible:
			var pickup := candidate as IngredientCollectible
			if not pickup.collected.is_connected(_on_interactable_collected):
				pickup.collected.connect(_on_interactable_collected)


func _on_interactable_changed(_actor: Node2D) -> void:
	_refresh_interactables()


func _on_interactable_collected(_display_name: String) -> void:
	call_deferred("_refresh_interactables")


func _on_player_action(action: String) -> void:
	if hud != null:
		hud.notify_tutorial_action(action)


func _on_carry_changed(_item: Node2D) -> void:
	call_deferred("_update_nearby")


func _on_interact_pressed() -> void:
	_on_interact()


func _tutorial_steps() -> Array:
	return [
		{
			"action": "move",
			"title": "Muévete",
			"text": "Usa WASD, las flechas o los botones de dirección para caminar."
		},
		{
			"action": "run",
			"title": "Corre",
			"text": "Mantén Shift o pulsa Correr para avanzar más rápido."
		},
		{
			"action": "jump",
			"title": "Salta",
			"text": "Pulsa Espacio o el botón Saltar para dar un salto."
		},
		{
			"action": "interact",
			"title": "Interactúa",
			"text": "Acércate a un objeto y pulsa E o el botón Usar."
		},
		{
			"action": "grab",
			"title": "Coge y suelta",
			"text": "Pulsa G o Coger para tomar un alimento; vuelve a pulsar para soltarlo."
		}
	]


func _update_nearby() -> void:
	for index in range(_interactables.size() - 1, -1, -1):
		var candidate := _interactables[index]
		var is_usable := is_instance_valid(candidate) and candidate.is_inside_tree()
		if is_usable and not candidate.is_in_group("interactable"):
			is_usable = false
		if not is_usable:
			_interactables.remove_at(index)

	var best: Interactable = null
	var best_distance := 9999.0
	for candidate in _interactables:
		if player != null and player.carried_item == candidate:
			continue
		if not candidate.can_interact(player):
			continue
		var distance: float = candidate.global_position.distance_to(player.global_position)
		if distance < best_distance:
			best_distance = distance
			best = candidate

	var prompt := ""
	if best != null:
		prompt = best.get_prompt()
	if best != _nearby:
		if _nearby != null and is_instance_valid(_nearby):
			_nearby.set_highlight(false)
		_nearby = best
		if _nearby != null:
			_nearby.set_highlight(true)
	hud.set_prompt(prompt)


func _decode_pointer(event: InputEvent) -> Dictionary:
	var screen_position := Vector2.ZERO
	var is_press := false
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		screen_position = event.position
		is_press = event.pressed
	elif event is InputEventScreenTouch:
		screen_position = event.position
		is_press = event.pressed
	else:
		return {}
	return {
		"world_position": get_viewport().get_canvas_transform().affine_inverse() * screen_position,
		"is_press": is_press
	}


func _unhandled_input(event: InputEvent) -> void:
	if not pointer_interactions:
		return
	var pointer := _decode_pointer(event)
	if pointer.is_empty():
		return
	var world_position := pointer["world_position"] as Vector2
	var is_press := bool(pointer["is_press"])
	if is_press:
		_pressed = _interactable_at(world_position)
	else:
		var target := _interactable_at(world_position)
		if target != null and target == _pressed:
			_activate(target)
		_pressed = null
	get_viewport().set_input_as_handled()


func _interactable_at(world_position: Vector2) -> Interactable:
	var best: Interactable = null
	var best_distance := 9999.0
	for candidate in _interactables:
		if not is_instance_valid(candidate) or not candidate.is_visible_in_tree():
			continue
		if player != null and player.carried_item == candidate:
			continue
		if not candidate.contains_point(world_position):
			continue
		var distance := candidate.global_position.distance_to(world_position)
		if distance < best_distance:
			best_distance = distance
			best = candidate
	return best


func _activate(target: Interactable) -> void:
	if target is InfoPoint:
		AudioManager.play_click()
		hud.show_message((target as InfoPoint).message, 4.0)
	else:
		target.interact(player)
	_update_nearby()


func _on_interact() -> void:
	_update_nearby()
	if _nearby == null or not is_instance_valid(_nearby):
		return
	_activate(_nearby)
	if hud != null:
		hud.notify_tutorial_action("interact")
