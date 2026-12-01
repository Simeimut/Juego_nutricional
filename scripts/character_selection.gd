extends Control

@onready var boy_card: Button = $Content/Cards/BoyCard
@onready var girl_card: Button = $Content/Cards/GirlCard
@onready var boy_badge: PanelContainer = $Content/Cards/BoyCard/SelectedBadge
@onready var girl_badge: PanelContainer = $Content/Cards/GirlCard/SelectedBadge
@onready var boy_sprite: AnimatedSprite2D = $Content/Cards/BoyCard/Preview
@onready var girl_sprite: AnimatedSprite2D = $Content/Cards/GirlCard/Preview
@onready var confirmation: Label = $Content/ConfirmationLabel
@onready var continue_button: Button = $Content/ContinueButton
@onready var cancel_button: Button = $Content/CancelButton

var _selected: String = ""
var _original_character: String = ""
var _return_path: String = "res://scenes/main_menu.tscn"

var _reduce := false
var _time := 0.0
var _bases_ready := false
var _boy_base_pos := Vector2.ZERO
var _girl_base_pos := Vector2.ZERO
var _boy_base_scale := Vector2.ONE
var _girl_base_scale := Vector2.ONE
var _boy_shadow_base := Vector2(3.0, 5.0)
var _girl_shadow_base := Vector2(3.0, 5.0)
var _boy_hover := false
var _girl_hover := false
var _boy_sparkles: CPUParticles2D
var _girl_sparkles: CPUParticles2D


func _ready() -> void:
	_reduce = GameState.reduce_motion_enabled()
	_original_character = GameState.selected_character()
	ArtAssets.apply_character_art(boy_sprite, "nino")
	ArtAssets.apply_character_art(girl_sprite, "nina")

	boy_card.pressed.connect(_select_character.bind("nino", true))
	girl_card.pressed.connect(_select_character.bind("nina", true))
	boy_card.mouse_entered.connect(_on_card_hover.bind("nino", true))
	boy_card.mouse_exited.connect(_on_card_hover.bind("nino", false))
	girl_card.mouse_entered.connect(_on_card_hover.bind("nina", true))
	girl_card.mouse_exited.connect(_on_card_hover.bind("nina", false))
	continue_button.pressed.connect(_on_continue_pressed)
	cancel_button.pressed.connect(_on_cancel_pressed)

	boy_sprite.play("idle")
	girl_sprite.play("idle")
	boy_badge.visible = false
	girl_badge.visible = false
	cancel_button.visible = _original_character != ""

	_boy_sparkles = _make_sparkles(boy_card, boy_sprite)
	_girl_sparkles = _make_sparkles(girl_card, girl_sprite)

	if _original_character != "":
		_select_character(_original_character, false)
	else:
		continue_button.disabled = true
		confirmation.text = "Elige un personaje para comenzar."

	call_deferred("_capture_idle_bases")
	content_entrance()


func _select_character(character_id: String, play_sound: bool) -> void:
	_selected = character_id
	GameState.set_selected_character(character_id)
	var boy_selected := character_id == "nino"
	boy_badge.visible = boy_selected
	girl_badge.visible = not boy_selected
	boy_card.modulate = Color.WHITE if boy_selected else Color(0.88, 0.88, 0.88)
	girl_card.modulate = Color.WHITE if not boy_selected else Color(0.88, 0.88, 0.88)
	_scale_card(boy_card, Vector2(1.035, 1.035) if boy_selected else Vector2.ONE)
	_scale_card(girl_card, Vector2(1.035, 1.035) if not boy_selected else Vector2.ONE)
	confirmation.text = "Este será tu compañero de aventura."
	continue_button.disabled = false
	if play_sound:
		AudioManager.play_pop()
		_celebrate(character_id)


func _on_card_hover(character_id: String, hovering: bool) -> void:
	if character_id == "nino":
		_boy_hover = hovering
	else:
		_girl_hover = hovering
	if hovering:
		AudioManager.play_bubble()


func _capture_idle_bases() -> void:
	_boy_base_pos = boy_sprite.position
	_girl_base_pos = girl_sprite.position
	_boy_base_scale = boy_sprite.scale
	_girl_base_scale = girl_sprite.scale
	_boy_shadow_base = _shadow_base(boy_sprite)
	_girl_shadow_base = _shadow_base(girl_sprite)
	_bases_ready = true
	if _reduce:
		_reset_sprite(boy_sprite, _boy_base_pos, _boy_base_scale, _boy_shadow_base)
		_reset_sprite(girl_sprite, _girl_base_pos, _girl_base_scale, _girl_shadow_base)


func _shadow_base(sprite: AnimatedSprite2D) -> Vector2:
	if sprite.material is ShaderMaterial:
		var value: Variant = (sprite.material as ShaderMaterial).get_shader_parameter("shadow_offset")
		if value is Vector2:
			return value as Vector2
	return Vector2(3.0, 5.0)


func _reset_sprite(sprite: AnimatedSprite2D, base_pos: Vector2, base_scale: Vector2, shadow_base: Vector2) -> void:
	sprite.position = base_pos
	sprite.scale = base_scale
	sprite.rotation = 0.0
	sprite.offset = Vector2.ZERO
	if sprite.material is ShaderMaterial:
		(sprite.material as ShaderMaterial).set_shader_parameter("shadow_offset", shadow_base)


func _process(delta: float) -> void:
	if not _bases_ready or _reduce:
		return
	_time += delta
	_animate_sprite(boy_sprite, _boy_base_pos, _boy_base_scale, _boy_shadow_base, _boy_hover, 0.0)
	_animate_sprite(girl_sprite, _girl_base_pos, _girl_base_scale, _girl_shadow_base, _girl_hover, 1.9)


func _animate_sprite(sprite: AnimatedSprite2D, base_pos: Vector2, base_scale: Vector2, shadow_base: Vector2, hover: bool, phase: float) -> void:
	var breath := sin(_time * 1.5 + phase)
	var sway := sin(_time * 0.85 + phase * 1.7)
	var lift := -9.0 if hover else 0.0
	sprite.position = base_pos + Vector2(sway * 1.4, breath * 2.4 + lift)
	var hover_scale := 1.035 if hover else 1.0
	var target := base_scale * hover_scale
	sprite.scale = Vector2(target.x * (1.0 + breath * 0.012), target.y * (1.0 - breath * 0.012))
	sprite.rotation = sway * 0.02 + (-0.025 if hover else 0.0)
	if sprite.material is ShaderMaterial:
		var shadow := shadow_base + Vector2(sway * 0.7, breath * 0.6)
		if hover:
			shadow += Vector2(0.0, shadow_base.y * 0.8)
		(sprite.material as ShaderMaterial).set_shader_parameter("shadow_offset", shadow)


func _celebrate(character_id: String) -> void:
	if _reduce:
		return
	var sprite: AnimatedSprite2D = boy_sprite if character_id == "nino" else girl_sprite
	var sparkles: CPUParticles2D = _boy_sparkles if character_id == "nino" else _girl_sparkles
	sprite.offset = Vector2.ZERO
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(sprite, "offset", Vector2(0.0, -18.0), 0.16)
	tween.tween_property(sprite, "offset", Vector2.ZERO, 0.26).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	_emit_sparkles(sparkles)


func _make_sparkles(parent: Control, sprite: AnimatedSprite2D) -> CPUParticles2D:
	var particles := CPUParticles2D.new()
	particles.emitting = false
	particles.one_shot = true
	particles.amount = 16
	particles.lifetime = 0.75
	particles.explosiveness = 0.95
	particles.direction = Vector2(0.0, -1.0)
	particles.spread = 180.0
	particles.gravity = Vector2(0.0, 190.0)
	particles.initial_velocity_min = 70.0
	particles.initial_velocity_max = 165.0
	particles.scale_amount_min = 1.2
	particles.scale_amount_max = 2.6
	particles.color = Color("#FFD98A")
	particles.texture = _sparkle_texture()
	particles.z_index = 30
	particles.position = sprite.position + Vector2(0.0, -18.0)
	parent.add_child(particles)
	return particles


func _sparkle_texture() -> GradientTexture2D:
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 1.0])
	gradient.colors = PackedColorArray([Color(1.0, 1.0, 1.0, 1.0), Color(1.0, 1.0, 1.0, 0.0)])
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.width = 18
	texture.height = 18
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1.0, 0.5)
	return texture


func _emit_sparkles(particles: CPUParticles2D) -> void:
	if particles == null:
		return
	particles.emitting = false
	particles.restart()
	particles.emitting = true


func _scale_card(card: Button, target: Vector2) -> void:
	card.pivot_offset = card.size * 0.5
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(card, "scale", target, 0.2)


func _on_continue_pressed() -> void:
	if _selected == "":
		return
	AudioManager.play_click()
	GameState.set_selected_character(_selected)
	SceneManager.go(_return_path)


func _on_cancel_pressed() -> void:
	AudioManager.play_click()
	if _original_character != "":
		GameState.set_selected_character(_original_character)
	SceneManager.go(_return_path)


func content_entrance() -> void:
	var content: Control = $Content
	content.modulate.a = 0.0
	content.scale = Vector2(0.96, 0.96)
	content.pivot_offset = content.size * 0.5
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(content, "modulate:a", 1.0, 0.35)
	tween.tween_property(content, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
