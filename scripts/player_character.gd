class_name PlayerCharacter
extends CharacterBody2D

signal interact_requested
signal action_performed(action: String)
signal carry_changed(item: Node2D)

const GRABBABLE_GROUPS := ["carryables", "ingredient_collectibles"]

@export var speed: float = 228.0
@export var run_multiplier: float = 1.45
@export var jump_height: float = 22.0
@export var jump_duration: float = 0.36
@export var grab_distance: float = 112.0
@export var min_x: float = 78.0
@export var max_x: float = 1202.0
@export var min_y: float = 132.0
@export var max_y: float = 556.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var carried_item: Node2D
var _market_fatigued := false
var _normal_sprite_frames: SpriteFrames
var _normal_sprite_scale := Vector2.ONE

var _spawn_position: Vector2
var _base_sprite_y: float = -82.0
var _base_sprite_scale: Vector2 = Vector2.ONE
var _time: float = 0.0
var _touch_direction := Vector2.ZERO
var _touch_left := false
var _touch_right := false
var _touch_up := false
var _touch_down := false
var _touch_run := false
var _jump_remaining := 0.0
var _visual_jump_arc := 0.0
var _visual_pose_arc := 0.0
var _pose_remaining := 0.0
var _visual_frequency := 2.4
var _visual_amplitude := 1.4
var _move_notified := false
var _run_notified := false
var _sitting := false
var _seat: Node
var _acne := 0
var _weight := 0
var _healthy := 0
var _health_overlay: PlayerHealthOverlay

const DEFAULT_CARRY_OFFSET := Vector2(0.0, -78.0)
const DEFAULT_DROP_OFFSET := Vector2(0.0, 54.0)


func _ready() -> void:
	_spawn_position = global_position
	ArtAssets.apply_character_art(sprite, GameState.selected_character(), true)
	_base_sprite_y = sprite.position.y
	_base_sprite_scale = sprite.scale
	sprite.play("idle")
	_setup_health_overlay()


func _physics_process(delta: float) -> void:
	if _sitting:
		if _input_direction() != Vector2.ZERO:
			stand_up()
		else:
			velocity = Vector2.ZERO
			_update_visual(delta, Vector2.ZERO, false)
			_update_carried_item()
			return
	var direction := _input_direction()
	var running := _is_running()
	var multiplier := run_multiplier if running else 1.0
	var fatigue_multiplier := 0.58 if _market_fatigued else 1.0
	velocity = direction * speed * multiplier * fatigue_multiplier if direction != Vector2.ZERO else Vector2.ZERO
	move_and_slide()
	var bounded_x := clampf(global_position.x, min_x, max_x)
	var bounded_y := clampf(global_position.y, min_y, max_y)
	if bounded_x != global_position.x or bounded_y != global_position.y:
		global_position = Vector2(bounded_x, bounded_y)

	if direction != Vector2.ZERO and not _move_notified:
		_move_notified = true
		_notify_action("move")
	if running and not _run_notified:
		_run_notified = true
		_notify_action("run")
	elif not running:
		_run_notified = false

	_update_visual(delta, direction, running)
	_update_carried_item()


func _input_direction() -> Vector2:
	var direction := Vector2.ZERO
	if Input.is_action_pressed("ui_left") or Input.is_physical_key_pressed(KEY_A):
		direction.x -= 1.0
	if Input.is_action_pressed("ui_right") or Input.is_physical_key_pressed(KEY_D):
		direction.x += 1.0
	if Input.is_action_pressed("ui_up") or Input.is_physical_key_pressed(KEY_W):
		direction.y -= 1.0
	if Input.is_action_pressed("ui_down") or Input.is_physical_key_pressed(KEY_S):
		direction.y += 1.0
	direction += _touch_direction
	if direction.length() > 1.0:
		direction = direction.normalized()
	return direction


func _is_running() -> bool:
	return _touch_run or Input.is_physical_key_pressed(KEY_SHIFT)


func _update_visual(delta: float, direction: Vector2, running: bool) -> void:
	_time += delta
	var moving := direction != Vector2.ZERO
	var target_frequency := 14.0 if running else 10.5 if moving else 2.4
	var target_amplitude := 3.6 if running else 2.8 if moving else 1.4
	if carried_item != null:
		target_frequency *= 0.85
		target_amplitude *= 0.65
	var smoothing := clampf(delta * 9.0, 0.0, 1.0)
	_visual_frequency = lerpf(_visual_frequency, target_frequency, smoothing)
	_visual_amplitude = lerpf(_visual_amplitude, target_amplitude, smoothing)

	var jump_arc := 0.0
	if _jump_remaining > 0.0:
		_jump_remaining = maxf(0.0, _jump_remaining - delta)
		var progress := 1.0 - clampf(_jump_remaining / maxf(jump_duration, 0.01), 0.0, 1.0)
		jump_arc = sin(progress * PI)
	_visual_jump_arc = jump_arc

	var pose_arc := 0.0
	if _pose_remaining > 0.0:
		_pose_remaining = maxf(0.0, _pose_remaining - delta)
		pose_arc = sin(clampf(_pose_remaining / 0.26, 0.0, 1.0) * PI)
	_visual_pose_arc = pose_arc

	var step := sin(_time * _visual_frequency)
	var bob := absf(step) * _visual_amplitude * 0.55 + step * _visual_amplitude * 0.45
	sprite.position.y = _base_sprite_y + bob - jump_arc * jump_height
	sprite.rotation = step * (0.024 if running else 0.020 if moving else 0.007) - jump_arc * 0.04 + pose_arc * 0.05
	var stretch := Vector2(1.0 + jump_arc * 0.05, 1.0 - jump_arc * 0.08)
	if running and moving:
		stretch *= Vector2(1.03, 0.97)
	stretch *= Vector2(1.0 + pose_arc * 0.05, 1.0 - pose_arc * 0.09)
	var health_scale := Vector2(
		1.0 + float(_weight) * 0.035,
		1.0 + float(_weight) * 0.020
	)
	var target_scale := _base_sprite_scale * stretch * health_scale
	sprite.scale = sprite.scale.lerp(target_scale, smoothing)
	if absf(direction.x) > 0.12:
		sprite.flip_h = direction.x < 0.0
	if _jump_remaining > 0.0:
		_play_animation("jump")
	else:
		_play_animation(_locomotion_animation(moving, running))


func _locomotion_animation(moving: bool, running: bool) -> String:
	if not moving:
		return "idle"
	if running and sprite.sprite_frames != null and sprite.sprite_frames.has_animation("run"):
		return "run"
	return "walk"


func _play_animation(animation_name: String) -> void:
	if sprite.animation == animation_name:
		if not sprite.is_playing():
			sprite.play(animation_name)
		return
	sprite.play(animation_name)


func _setup_health_overlay() -> void:
	_health_overlay = PlayerHealthOverlay.new()
	_health_overlay.z_index = 1
	sprite.add_child(_health_overlay)
	if sprite.sprite_frames != null:
		var frame := sprite.sprite_frames.get_frame_texture("idle", 0)
		if frame != null:
			_health_overlay.setup(frame.get_size())


func apply_health_effect(healthy: bool) -> void:
	if healthy:
		_healthy = mini(_healthy + 1, 3)
		_acne = maxi(_acne - 1, 0)
		_weight = maxi(_weight - 1, 0)
	else:
		_acne = mini(_acne + 1, 5)
		_weight = mini(_weight + 1, 4)
		_healthy = 0
	_refresh_health_overlay()
	play_action_pose()


func _refresh_health_overlay() -> void:
	if _health_overlay != null:
		_health_overlay.set_state(_acne, _healthy)


func sit_at(world_position: Vector2, seat: Node = null) -> void:
	_sitting = true
	_seat = seat
	global_position = world_position
	velocity = Vector2.ZERO
	_touch_direction = Vector2.ZERO
	_touch_left = false
	_touch_right = false
	_touch_up = false
	_touch_down = false
	_play_animation("idle")
	play_action_pose()


func stand_up() -> void:
	if not _sitting:
		return
	_sitting = false
	var seat := _seat
	_seat = null
	if seat != null and is_instance_valid(seat) and seat.has_method("release_seat"):
		seat.call("release_seat", self)
	play_action_pose()


func is_sitting() -> bool:
	return _sitting


func set_market_fatigue(active: bool) -> void:
	if _market_fatigued == active or sprite == null:
		return
	if active:
		var character_id := GameState.selected_character()
		if character_id != "nino":
			character_id = "nina"
		var directory := "res://nivel_2_batallas/personajes_cansados/"
		var walking_path := directory + ("nino_cansado_caminando.png" if character_id == "nino" else "nina_cansada_caminando.png")
		var sitting_path := directory + ("nino_cansado_sentado.png" if character_id == "nino" else "nina_cansada_sentada.png")
		if not ResourceLoader.exists(walking_path) or not ResourceLoader.exists(sitting_path):
			push_warning("No se encontraron los sprites cansados del personaje: %s" % character_id)
			return
		var walking_texture := load(walking_path) as Texture2D
		var sitting_texture := load(sitting_path) as Texture2D
		if walking_texture == null or sitting_texture == null:
			push_warning("No se pudieron cargar los sprites cansados del personaje: %s" % character_id)
			return
		_normal_sprite_frames = sprite.sprite_frames
		_normal_sprite_scale = sprite.scale
		var tired_frames := SpriteFrames.new()
		tired_frames.remove_animation("default")
		for animation_name in ["idle", "walk", "run", "jump"]:
			tired_frames.add_animation(animation_name)
			tired_frames.set_animation_loop(animation_name, true)
		tired_frames.set_animation_speed("idle", 1.0)
		tired_frames.set_animation_speed("walk", 1.0)
		tired_frames.set_animation_speed("run", 1.0)
		tired_frames.set_animation_speed("jump", 1.0)
		tired_frames.add_frame("idle", sitting_texture)
		tired_frames.add_frame("walk", walking_texture)
		tired_frames.add_frame("run", walking_texture)
		tired_frames.add_frame("jump", walking_texture)
		sprite.sprite_frames = tired_frames
		sprite.scale = Vector2.ONE
		ArtAssets.fit_sprite(sprite, walking_texture, ArtAssets.CHARACTER_REFERENCE_HEIGHT)
		_base_sprite_scale = sprite.scale
		_market_fatigued = true
	else:
		if _normal_sprite_frames != null:
			sprite.sprite_frames = _normal_sprite_frames
		sprite.scale = _normal_sprite_scale
		_base_sprite_scale = _normal_sprite_scale
		_market_fatigued = false
		if _health_overlay != null:
			_health_overlay.visible = true
	if _market_fatigued and _health_overlay != null:
		_health_overlay.visible = false
	_play_animation("idle")
	velocity = Vector2.ZERO


func is_market_fatigued() -> bool:
	return _market_fatigued


func _unhandled_input(event: InputEvent) -> void:
	if not event is InputEventKey:
		return
	var key_event := event as InputEventKey
	if not key_event.pressed or key_event.echo:
		return
	if _key_matches(key_event, KEY_E):
		request_interact()
		get_viewport().set_input_as_handled()
	elif _key_matches(key_event, KEY_SPACE):
		request_jump()
		get_viewport().set_input_as_handled()
	elif _key_matches(key_event, KEY_G):
		request_grab()
		get_viewport().set_input_as_handled()


func _key_matches(event: InputEventKey, keycode: int) -> bool:
	return event.physical_keycode == keycode or event.keycode == keycode


func set_touch_left(pressed: bool) -> void:
	_touch_left = pressed
	_update_touch_direction()


func set_touch_right(pressed: bool) -> void:
	_touch_right = pressed
	_update_touch_direction()


func set_touch_up(pressed: bool) -> void:
	_touch_up = pressed
	_update_touch_direction()


func set_touch_down(pressed: bool) -> void:
	_touch_down = pressed
	_update_touch_direction()


func set_touch_run(pressed: bool) -> void:
	_touch_run = pressed


func set_touch_jump() -> void:
	request_jump()


func set_touch_grab() -> void:
	request_grab()


func _update_touch_direction() -> void:
	_touch_direction = Vector2(
		(1.0 if _touch_right else 0.0) - (1.0 if _touch_left else 0.0),
		(1.0 if _touch_down else 0.0) - (1.0 if _touch_up else 0.0)
	)


func play_action_pose() -> void:
	_pose_remaining = 0.26


func request_jump() -> void:
	_jump_remaining = jump_duration
	_play_animation("jump")
	AudioManager.play_pop()
	_notify_action("jump")


func request_grab() -> void:
	if carried_item != null:
		drop_carried_item()
		return
	var candidate := _nearest_grabbable()
	if candidate == null:
		return
	carried_item = candidate
	if candidate.has_method("set_carried"):
		candidate.call("set_carried", self, true)
	else:
		candidate.set_process(false)
	candidate.z_index = 30
	candidate.global_position = global_position + _carry_offset_for(candidate)
	play_action_pose()
	AudioManager.play_pop()
	carry_changed.emit(candidate)
	_notify_action("grab")


func drop_carried_item() -> void:
	if carried_item == null:
		return
	var item := carried_item
	if item.has_method("set_carried"):
		item.call("set_carried", null, false)
	else:
		item.set_process(true)
	var drop_position := global_position + _drop_offset_for(item)
	drop_position.x = clampf(drop_position.x, min_x, max_x)
	drop_position.y = clampf(drop_position.y, min_y, max_y)
	item.global_position = drop_position
	item.z_index = 0
	carried_item = null
	play_action_pose()
	AudioManager.play_click()
	carry_changed.emit(null)
	_notify_action("drop")


func _nearest_grabbable() -> Node2D:
	var best: Node2D = null
	var best_distance := grab_distance
	var seen: Dictionary = {}
	for group_name in GRABBABLE_GROUPS:
		for node in get_tree().get_nodes_in_group(group_name):
			if not node is Node2D or seen.has(node.get_instance_id()):
				continue
			seen[node.get_instance_id()] = true
			var candidate := node as Node2D
			if candidate == carried_item or not candidate.visible:
				continue
			if candidate.has_method("is_carried") and bool(candidate.call("is_carried")):
				continue
			var distance := candidate.global_position.distance_to(global_position)
			if distance < best_distance:
				best_distance = distance
				best = candidate
	return best


func _update_carried_item() -> void:
	if carried_item == null:
		return
	if not is_instance_valid(carried_item):
		carried_item = null
		carry_changed.emit(null)
		return
	var offset := _carry_offset_for(carried_item)
	offset.y -= _visual_jump_arc * jump_height * 0.85 + _visual_pose_arc * 8.0
	carried_item.global_position = global_position + offset


func _carry_offset_for(item: Node2D) -> Vector2:
	if item.has_method("get_carry_offset"):
		return item.call("get_carry_offset") as Vector2
	return DEFAULT_CARRY_OFFSET


func _drop_offset_for(item: Node2D) -> Vector2:
	if item.has_method("get_drop_offset"):
		return item.call("get_drop_offset") as Vector2
	return DEFAULT_DROP_OFFSET


func request_interact() -> void:
	interact_requested.emit()


func _notify_action(action: String) -> void:
	action_performed.emit(action)
