class_name AdventureWorld
extends Node2D

@export_multiline var intro_message: String = ""
@export var board_size: Vector2 = Vector2(1280.0, 720.0)
@export var pointer_interactions: bool = true

@onready var player: PlayerCharacter = $Player
@onready var hud: GameHUD = $HUD

var _nearby: Interactable
var _pressed: Interactable


func _ready() -> void:
	_ensure_camera()
	_apply_shadows(self)
	player.interact_requested.connect(_on_interact)
	hud.interact_pressed.connect(_on_interact)
	hud.left_changed.connect(player.set_touch_left)
	hud.right_changed.connect(player.set_touch_right)
	hud.up_changed.connect(player.set_touch_up)
	hud.down_changed.connect(player.set_touch_down)
	if intro_message != "":
		get_tree().create_timer(0.55).timeout.connect(func() -> void: hud.show_message(intro_message, 4.5))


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


func _process(_delta: float) -> void:
	var best: Interactable = null
	var best_distance := 9999.0
	for node in get_tree().get_nodes_in_group("interactable"):
		if node is Interactable and node.can_interact(player):
			var distance: float = (node as Node2D).global_position.distance_to(player.global_position)
			if distance < best_distance:
				best_distance = distance
				best = node

	if best != _nearby:
		if _nearby != null and is_instance_valid(_nearby):
			_nearby.set_highlight(false)
		_nearby = best
		if _nearby != null:
			_nearby.set_highlight(true)
			hud.set_prompt(_nearby.get_prompt())
		else:
			hud.set_prompt("")
	elif _nearby != null and is_instance_valid(_nearby):
		hud.set_prompt(_nearby.get_prompt())


func _unhandled_input(event: InputEvent) -> void:
	if not pointer_interactions:
		return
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
	for node in get_tree().get_nodes_in_group("interactable"):
		if not node is Interactable or not node.is_visible_in_tree():
			continue
		var candidate := node as Interactable
		if not candidate.contains_point(world_position):
			continue
		var distance := (candidate as Node2D).global_position.distance_to(world_position)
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


func _on_interact() -> void:
	if _nearby == null or not is_instance_valid(_nearby):
		return
	_activate(_nearby)
