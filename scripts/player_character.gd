class_name PlayerCharacter
extends CharacterBody2D

signal interact_requested

const BOY_FRAMES := preload("res://assets/characters/boy_frames.tres")
const GIRL_FRAMES := preload("res://assets/characters/girl_frames.tres")

@export var speed: float = 228.0
@export var min_x: float = 78.0
@export var max_x: float = 1202.0
@export var min_y: float = 132.0
@export var max_y: float = 556.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var _spawn_position: Vector2
var _base_sprite_y: float = -82.0
var _time: float = 0.0
var _touch_direction := Vector2.ZERO


func _ready() -> void:
	_spawn_position = global_position
	_base_sprite_y = sprite.position.y
	var character_id := GameState.selected_character()
	var fallback_frames := GIRL_FRAMES if character_id == "nina" else BOY_FRAMES
	var frames := ArtAssets.character_frames(character_id, fallback_frames)
	if frames != fallback_frames:
		var reference_height := fallback_frames.get_frame_texture("idle", 0).get_size().y
		sprite.sprite_frames = frames
		ArtAssets.fit_sprite(sprite, frames.get_frame_texture("idle", 0), reference_height)
	ArtAssets.add_shadow(sprite, frames.get_frame_texture("idle", 0))
	sprite.play("idle")


func _physics_process(delta: float) -> void:
	var direction := _input_direction()
	velocity = direction * speed if direction != Vector2.ZERO else Vector2.ZERO
	move_and_slide()
	global_position.x = clampf(global_position.x, min_x, max_x)
	global_position.y = clampf(global_position.y, min_y, max_y)

	_time += delta
	var moving := direction != Vector2.ZERO
	var frequency := 10.5 if moving else 2.4
	var amplitude := 2.8 if moving else 1.4
	sprite.position.y = _base_sprite_y + sin(_time * frequency) * amplitude
	sprite.rotation = sin(_time * frequency) * (0.026 if moving else 0.009)
	if absf(direction.x) > 0.12:
		sprite.flip_h = direction.x < 0.0
	_play_animation("walk" if moving else "idle")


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


func _play_animation(animation_name: String) -> void:
	if sprite.animation == animation_name:
		if not sprite.is_playing():
			sprite.play(animation_name)
		return
	sprite.play(animation_name)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_E or event.keycode == KEY_E:
			request_interact()
			get_viewport().set_input_as_handled()


func set_touch_left(pressed: bool) -> void:
	_touch_direction.x -= 1.0 if pressed else -1.0
	_touch_direction.x = clampf(_touch_direction.x, -1.0, 1.0)


func set_touch_right(pressed: bool) -> void:
	_touch_direction.x += 1.0 if pressed else -1.0
	_touch_direction.x = clampf(_touch_direction.x, -1.0, 1.0)


func set_touch_up(pressed: bool) -> void:
	_touch_direction.y -= 1.0 if pressed else -1.0
	_touch_direction.y = clampf(_touch_direction.y, -1.0, 1.0)


func set_touch_down(pressed: bool) -> void:
	_touch_direction.y += 1.0 if pressed else -1.0
	_touch_direction.y = clampf(_touch_direction.y, -1.0, 1.0)


func request_jump() -> void:
	return


func request_interact() -> void:
	interact_requested.emit()
