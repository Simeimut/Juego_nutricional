extends Control

@onready var boy_card: Button = $Content/Cards/BoyCard
@onready var girl_card: Button = $Content/Cards/GirlCard
@onready var boy_badge: Control = $Content/Cards/BoyCard/SelectedBadge
@onready var girl_badge: Control = $Content/Cards/GirlCard/SelectedBadge
@onready var boy_sprite: AnimatedSprite2D = $Content/Cards/BoyCard/Preview
@onready var girl_sprite: AnimatedSprite2D = $Content/Cards/GirlCard/Preview
@onready var continue_button: Button = $Content/Actions/ContinueButton
@onready var cancel_button: Button = $Content/Actions/CancelButton
@onready var button_rays: Array[Control] = [$Content/Actions/RaysLeft, $Content/Actions/RaysRight]

## Borde y halo luminoso de la tarjeta elegida.
const SELECTED_BORDER := {
	"nino": Color(0.364706, 0.72549, 0.141176),
	"nina": Color(0.894118, 0.384314, 0.509804)
}
const SELECTED_GLOW := {
	"nino": Color(0.67451, 0.92549, 0.247059, 0.85),
	"nina": Color(1.0, 0.611765, 0.709804, 0.85)
}
const ACCESSIBLE_TEXT := {
	"nino": "Elegiste al Niño: ¡será tu compañero de aventura!",
	"nina": "Elegiste a la Niña: ¡será tu compañera de aventura!"
}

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
var _card_styles: Dictionary = {}
var _decorations: Array[Control] = []
var _decoration_bases: Dictionary = {}


func _ready() -> void:
	_reduce = GameState.reduce_motion_enabled()
	_original_character = GameState.selected_character()
	ArtAssets.apply_character_art(boy_sprite, "nino")
	ArtAssets.apply_character_art(girl_sprite, "nina")
	# En las tarjetas la sombra la pone el óvalo de suelo; el shader de sombra
	# deja un halo gris sobre el fondo claro de la tarjeta.
	boy_sprite.material = null
	girl_sprite.material = null

	boy_card.pressed.connect(_select_character.bind("nino", true))
	girl_card.pressed.connect(_select_character.bind("nina", true))
	boy_card.mouse_entered.connect(_on_card_hover.bind("nino", true))
	boy_card.mouse_exited.connect(_on_card_hover.bind("nino", false))
	girl_card.mouse_entered.connect(_on_card_hover.bind("nina", true))
	girl_card.mouse_exited.connect(_on_card_hover.bind("nina", false))
	continue_button.pressed.connect(_on_continue_pressed)
	cancel_button.pressed.connect(_on_cancel_pressed)
	_card_styles["nino"] = _build_card_styles(boy_card, "nino")
	_card_styles["nina"] = _build_card_styles(girl_card, "nina")
	for button in [continue_button, cancel_button]:
		_connect_button_motion(button)
	_setup_decorations()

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
		continue_button.tooltip_text = "Elige un personaje para comenzar."
		_set_button_rays(false)

	call_deferred("_capture_idle_bases")
	content_entrance()


func _select_character(character_id: String, play_sound: bool) -> void:
	_selected = character_id
	GameState.set_selected_character(character_id)
	var boy_selected := character_id == "nino"
	var badge_was_visible := boy_badge.visible if boy_selected else girl_badge.visible
	boy_badge.visible = boy_selected
	girl_badge.visible = not boy_selected
	# El personaje no elegido conserva su aspecto normal (no se atenúa).
	boy_card.modulate = Color.WHITE
	girl_card.modulate = Color.WHITE
	_apply_card_state(boy_card, "nino", boy_selected)
	_apply_card_state(girl_card, "nina", not boy_selected)
	_scale_card(boy_card, Vector2(1.04, 1.04) if boy_selected else Vector2.ONE)
	_scale_card(girl_card, Vector2(1.04, 1.04) if not boy_selected else Vector2.ONE)
	if not badge_was_visible:
		_pop_badge(boy_badge if boy_selected else girl_badge)
	continue_button.tooltip_text = String(ACCESSIBLE_TEXT.get(character_id, ""))
	continue_button.disabled = false
	_set_button_rays(true)
	if play_sound:
		AudioManager.play_pop()
		_celebrate(character_id)


## Estilos normal/hover del .tscn y un estilo "elegido" derivado: borde más
## grueso e intenso y un halo suave del color del personaje.
func _build_card_styles(card: Button, character_id: String) -> Dictionary:
	var normal := card.get_theme_stylebox("normal") as StyleBoxFlat
	var hover := card.get_theme_stylebox("hover") as StyleBoxFlat
	var selected: StyleBoxFlat = null
	if normal != null:
		selected = normal.duplicate() as StyleBoxFlat
		var border := SELECTED_BORDER[character_id] as Color
		selected.bg_color = Color(1.0, 0.988, 0.94)
		selected.set_border_width_all(9)
		selected.border_color = border
		selected.shadow_color = SELECTED_GLOW[character_id] as Color
		selected.shadow_size = 24
		selected.shadow_offset = Vector2.ZERO
	return {"normal": normal, "hover": hover, "selected": selected}


func _set_button_rays(active: bool) -> void:
	for rays in button_rays:
		rays.visible = active


func _apply_card_state(card: Button, character_id: String, selected: bool) -> void:
	var styles: Dictionary = _card_styles.get(character_id, {})
	if styles.is_empty() or styles["selected"] == null:
		return
	var normal: StyleBox = styles["selected"] if selected else styles["normal"]
	var hover: StyleBox = styles["selected"] if selected else styles["hover"]
	card.add_theme_stylebox_override("normal", normal)
	card.add_theme_stylebox_override("hover", hover)
	card.add_theme_stylebox_override("pressed", hover)
	card.add_theme_stylebox_override("focus", hover)


func _pop_badge(badge: Control) -> void:
	badge.pivot_offset = badge.size * 0.5
	if _reduce:
		badge.scale = Vector2.ONE
		return
	badge.scale = Vector2(0.4, 0.4)
	badge.rotation = -0.12
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(badge, "scale", Vector2.ONE, 0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(badge, "rotation", 0.0, 0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _connect_button_motion(button: Button) -> void:
	button.mouse_entered.connect(_animate_button.bind(button, Vector2(1.045, 1.045)))
	button.mouse_exited.connect(_animate_button.bind(button, Vector2.ONE))
	button.button_down.connect(_animate_button.bind(button, Vector2(0.97, 0.97)))
	button.button_up.connect(_animate_button.bind(button, Vector2.ONE))


func _animate_button(button: Button, target: Vector2) -> void:
	if button.disabled and target != Vector2.ONE:
		return
	var previous: Variant = button.get_meta("button_tween") if button.has_meta("button_tween") else null
	if previous is Tween and (previous as Tween).is_valid():
		(previous as Tween).kill()
	button.pivot_offset = button.size * 0.5
	var tween := create_tween()
	button.set_meta("button_tween", tween)
	tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(button, "scale", target, 0.16)


func _setup_decorations() -> void:
	var holder := get_node_or_null("Content/Sign/Decorations")
	if holder == null:
		return
	for child in holder.get_children():
		if child is TextureRect:
			var fruit := child as TextureRect
			_decorations.append(fruit)
			_decoration_bases[fruit] = {"y": fruit.position.y, "rotation": fruit.rotation}


func _animate_decorations() -> void:
	for index in _decorations.size():
		var fruit := _decorations[index]
		var base: Dictionary = _decoration_bases[fruit]
		var phase := float(index) * 1.3
		fruit.position.y = float(base["y"]) + sin(_time * 1.6 + phase) * 3.0
		fruit.rotation = float(base["rotation"]) + sin(_time * 1.1 + phase) * 0.05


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
	_animate_decorations()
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
