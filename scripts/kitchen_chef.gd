class_name KitchenChef
extends Node2D

## Personaje de la cocina: camina por el piso con flechas/WASD (Shift corre,
## Espacio salta) y además va solo a cada estación cuando la receta avanza
## (fregadero, refrigerador, tabla, plato...), reaccionando con sus poses.

signal arrived

const BUBBLE_INK := Color("#2c5a1c")
const BUBBLE_FILL := Color("#FFFDF6")
const BUBBLE_OUTLINE := Color("#8cc56a")
const GROUND_SHADOW := Color(0.36, 0.24, 0.14, 0.22)
## Zona central donde el personaje pasa por delante de los botones de acción:
## ahí se vuelve semitransparente para no tapar el texto.
const BUTTON_ZONE := Rect2(300.0, 500.0, 680.0, 190.0)

@export var walk_speed: float = 210.0
@export var run_multiplier: float = 1.6
@export var lane_min_x: float = 70.0
@export var lane_max_x: float = 1210.0
@export var lane_top_y: float = 672.0
@export var lane_bottom_y: float = 708.0
@export var jump_height: float = 30.0
@export var jump_duration: float = 0.42

var sprite: AnimatedSprite2D
var _bubble: PanelContainer
var _bubble_label: Label
var _bubble_tween: Tween
var _sprite_height := 150.0
var _sprite_base_y := 0.0
var _target_x := 0.0
var _has_target := false
var _auto_run := false
var _arrival_pose := ""
var _arrival_pose_time := 0.0
var _arrival_face := 0
var _pose := ""
var _pose_remaining := 0.0
var _jump_remaining := 0.0
var _time := 0.0
var _reduce := false
var _input_enabled := true


func _ready() -> void:
	_reduce = GameState.reduce_motion_enabled()
	sprite = AnimatedSprite2D.new()
	sprite.name = "ChefSprite"
	add_child(sprite)
	var character_id := GameState.selected_character()
	ArtAssets.apply_character_art(sprite, character_id if character_id != "" else "nina", true)
	# La sombra elíptica del piso (_draw) sustituye al drop shadow, que al
	# caminar y desvanecerse se ve como un contorno "fantasma".
	sprite.material = null
	var frame := _frame_texture()
	if frame != null:
		var cell_height := frame.get_size().y * sprite.scale.y
		# Las celdas tienen ~4 px de margen inferior; los pies quedan en y = 0.
		_sprite_base_y = -cell_height * 0.5 + 3.0 * sprite.scale.y
		_sprite_height = cell_height
	sprite.position.y = _sprite_base_y
	sprite.play("idle")
	_build_bubble()
	_target_x = position.x


func _frame_texture() -> Texture2D:
	if sprite.sprite_frames == null or not sprite.sprite_frames.has_animation("idle"):
		return null
	return sprite.sprite_frames.get_frame_texture("idle", 0)


func _build_bubble() -> void:
	_bubble = PanelContainer.new()
	_bubble.name = "SpeechBubble"
	_bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = BUBBLE_FILL
	style.border_color = BUBBLE_OUTLINE
	style.set_border_width_all(3)
	style.border_width_bottom = 5
	style.set_corner_radius_all(18)
	style.content_margin_left = 14.0
	style.content_margin_right = 14.0
	style.content_margin_top = 6.0
	style.content_margin_bottom = 6.0
	style.shadow_color = Color(0.25, 0.18, 0.12, 0.18)
	style.shadow_size = 4
	style.shadow_offset = Vector2(0.0, 2.0)
	_bubble.add_theme_stylebox_override("panel", style)
	_bubble_label = Label.new()
	_bubble_label.add_theme_color_override("font_color", BUBBLE_INK)
	_bubble_label.add_theme_font_size_override("font_size", 18)
	var shared_font := UiStyle.font()
	if shared_font != null:
		_bubble_label.add_theme_font_override("font", shared_font)
	_bubble_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_bubble_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bubble.add_child(_bubble_label)
	_bubble.visible = false
	add_child(_bubble)


func _process(delta: float) -> void:
	_time += delta
	var direction := _input_direction() if _input_enabled else Vector2.ZERO
	var running := Input.is_physical_key_pressed(KEY_SHIFT)
	var velocity := Vector2.ZERO

	if direction != Vector2.ZERO:
		# El jugador toma el control: se cancela el paseo automático.
		_has_target = false
		_pose_remaining = 0.0
		velocity = direction * walk_speed * (run_multiplier if running else 1.0)
	elif _has_target:
		var distance := _target_x - position.x
		running = _auto_run
		var step := walk_speed * (run_multiplier if running else 1.0) * delta
		if absf(distance) <= step:
			position.x = _target_x
			_finish_auto_walk()
		else:
			velocity.x = signf(distance) * walk_speed * (run_multiplier if running else 1.0)
			direction = Vector2(signf(distance), 0.0)

	position += velocity * delta
	position.x = clampf(position.x, lane_min_x, lane_max_x)
	position.y = clampf(position.y, lane_top_y, lane_bottom_y)
	if absf(velocity.x) > 1.0:
		sprite.flip_h = velocity.x < 0.0

	_update_animation(delta, velocity != Vector2.ZERO, running)
	_update_bubble()
	_update_zone_fade(delta)


func _input_direction() -> Vector2:
	var direction := Vector2.ZERO
	if Input.is_physical_key_pressed(KEY_LEFT) or Input.is_physical_key_pressed(KEY_A):
		direction.x -= 1.0
	if Input.is_physical_key_pressed(KEY_RIGHT) or Input.is_physical_key_pressed(KEY_D):
		direction.x += 1.0
	if Input.is_physical_key_pressed(KEY_UP) or Input.is_physical_key_pressed(KEY_W):
		direction.y -= 1.0
	if Input.is_physical_key_pressed(KEY_DOWN) or Input.is_physical_key_pressed(KEY_S):
		direction.y += 1.0
	if direction.length() > 1.0:
		direction = direction.normalized()
	return direction


func _unhandled_input(event: InputEvent) -> void:
	if not _input_enabled or not event is InputEventKey:
		return
	var key_event := event as InputEventKey
	if key_event.pressed and not key_event.echo and key_event.physical_keycode == KEY_SPACE:
		hop()
		get_viewport().set_input_as_handled()


func _update_animation(delta: float, moving: bool, running: bool) -> void:
	var jump_arc := 0.0
	if _jump_remaining > 0.0:
		_jump_remaining = maxf(0.0, _jump_remaining - delta)
		jump_arc = sin((1.0 - _jump_remaining / jump_duration) * PI)
	if _pose_remaining > 0.0:
		_pose_remaining = maxf(0.0, _pose_remaining - delta)

	var bob := 0.0
	if not _reduce:
		if moving:
			bob = -absf(sin(_time * (15.0 if running else 11.0))) * (3.0 if running else 2.0)
		else:
			bob = sin(_time * 2.3) * 1.0
	sprite.position.y = _sprite_base_y + bob - jump_arc * jump_height

	if _jump_remaining > 0.0:
		_play("jump")
	elif moving:
		_play("run" if running else "walk")
	elif _pose_remaining > 0.0 and _pose != "":
		_play(_pose)
	else:
		_play("idle")


func _play(animation_name: String) -> void:
	if sprite.sprite_frames == null or not sprite.sprite_frames.has_animation(animation_name):
		animation_name = "idle"
	if sprite.animation != animation_name or not sprite.is_playing():
		sprite.play(animation_name)


func _update_bubble() -> void:
	if _bubble == null or not _bubble.visible:
		return
	_bubble.reset_size()
	var bubble_size := _bubble.get_combined_minimum_size()
	var x := -bubble_size.x * 0.5
	# Mantener la burbuja dentro de la pantalla en los bordes.
	x = clampf(x, 12.0 - position.x, 1268.0 - position.x - bubble_size.x)
	_bubble.position = Vector2(x, sprite.position.y - _sprite_height * 0.5 - bubble_size.y - 4.0)


func _update_zone_fade(delta: float) -> void:
	var body := Rect2(position.x - 45.0, position.y - _sprite_height, 90.0, _sprite_height)
	var target_alpha := 0.55 if body.intersects(BUTTON_ZONE) and _input_enabled else 1.0
	sprite.modulate.a = lerpf(sprite.modulate.a, target_alpha, clampf(delta * 8.0, 0.0, 1.0))


func _finish_auto_walk() -> void:
	_has_target = false
	if _arrival_face != 0:
		sprite.flip_h = _arrival_face < 0
	if _arrival_pose != "":
		pose(_arrival_pose, _arrival_pose_time)
	arrived.emit()


## Camina (o corre si está lejos) hasta `x`. Al llegar mira hacia `face`
## (-1 izquierda, 1 derecha, 0 sin cambio) y hace la pose indicada.
func walk_to(x: float, arrival_pose: String = "", face: int = 0, pose_time: float = 1.4) -> void:
	_target_x = clampf(x, lane_min_x, lane_max_x)
	_arrival_pose = arrival_pose
	_arrival_pose_time = pose_time
	_arrival_face = face
	_auto_run = absf(_target_x - position.x) > 320.0
	_pose_remaining = 0.0
	if absf(_target_x - position.x) < 2.0:
		_finish_auto_walk()
	else:
		_has_target = true


func is_walking() -> bool:
	return _has_target


func pose(pose_name: String, duration: float = 1.2) -> void:
	_pose = pose_name
	_pose_remaining = duration


func hop() -> void:
	if _jump_remaining > 0.0:
		return
	_jump_remaining = jump_duration
	sprite.play("jump")
	AudioManager.play_pop()


func say(message: String, duration: float = 1.6) -> void:
	if _bubble == null:
		return
	_bubble_label.text = message
	_bubble.visible = true
	_bubble.modulate.a = 0.0
	_bubble.scale = Vector2(0.85, 0.85)
	_update_bubble()
	_bubble.pivot_offset = _bubble.get_combined_minimum_size() * Vector2(0.5, 1.0)
	if _bubble_tween != null and _bubble_tween.is_valid():
		_bubble_tween.kill()
	_bubble_tween = create_tween()
	_bubble_tween.set_parallel(true)
	_bubble_tween.tween_property(_bubble, "modulate:a", 1.0, 0.14)
	_bubble_tween.tween_property(_bubble, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_bubble_tween.chain().tween_interval(duration)
	_bubble_tween.chain().tween_property(_bubble, "modulate:a", 0.0, 0.25)
	_bubble_tween.chain().tween_callback(func() -> void: _bubble.visible = false)


## Bloquea el control del jugador (por ejemplo, mientras come).
func set_input_enabled(enabled: bool) -> void:
	_input_enabled = enabled
	if not enabled:
		_jump_remaining = 0.0


## Posición aproximada de la boca en coordenadas de pantalla.
func mouth_position() -> Vector2:
	return global_position + Vector2(6.0 if not sprite.flip_h else -6.0, sprite.position.y - _sprite_height * 0.12)


func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.28))
	draw_circle(Vector2.ZERO, 42.0, GROUND_SHADOW)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
