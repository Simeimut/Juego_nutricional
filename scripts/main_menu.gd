extends Control

const SCENES := {
	"GardenButton": "res://scenes/garden.tscn",
	"FoodButton": "res://scenes/food_world.tscn",
	"KitchenButton": "res://scenes/healthy_kitchen.tscn"
}

@onready var character_preview: AnimatedSprite2D = $Content/CharacterPreview
## El letrero completo "respira" suavemente (antes solo el título).
@onready var title_label: Control = get_node_or_null("Content/Sign") as Control
@onready var subtitle_label: Label = get_node_or_null("Content/Sign/Ribbon/SubtitleLabel") as Label
@onready var hint_label: Control = $Content/HintPill

var _menu_buttons: Array[Button] = []


func _ready() -> void:
	ArtAssets.apply_character_art(character_preview, GameState.selected_character())
	# La sombra la pone el óvalo de suelo; el shader deja un halo gris.
	character_preview.material = null
	character_preview.play("idle")
	_animate_character()

	for button_name in SCENES.keys():
		var button := find_child(button_name, true, false)
		if button is Button:
			_menu_buttons.append(button)
			_connect_button(button, String(SCENES[button_name]))
	_animate_title()
	entrance()


func _connect_button(button: Button, path: String) -> void:
	button.pressed.connect(func() -> void:
		AudioManager.play_click()
		SceneManager.go(path)
	)
	button.mouse_entered.connect(_animate_button.bind(button, Vector2(1.045, 1.045)))
	button.mouse_exited.connect(_animate_button.bind(button, Vector2.ONE))
	button.button_down.connect(_animate_button.bind(button, Vector2(0.98, 0.98)))
	button.button_up.connect(_animate_button.bind(button, Vector2.ONE))
	# El botón "Explorar" dibujado dentro de la tarjeta reacciona con ella.
	var cta := button.get_node_or_null("CallToAction")
	if cta != null and "hovered" in cta:
		button.mouse_entered.connect(func() -> void: cta.set("hovered", true))
		button.mouse_exited.connect(func() -> void:
			cta.set("hovered", false)
			cta.set("pressed", false)
		)
		button.button_down.connect(func() -> void: cta.set("pressed", true))
		button.button_up.connect(func() -> void: cta.set("pressed", false))


func _animate_button(button: Button, target: Vector2) -> void:
	var previous: Variant = null
	if button.has_meta("button_tween"):
		previous = button.get_meta("button_tween")
	if previous is Tween and (previous as Tween).is_valid():
		(previous as Tween).kill()
	button.pivot_offset = button.size * 0.5
	var tween := create_tween()
	button.set_meta("button_tween", tween)
	tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(button, "scale", target, 0.16)


func _animate_title() -> void:
	if title_label == null:
		return
	title_label.pivot_offset = title_label.size * 0.5
	var tween := create_tween()
	tween.set_loops()
	tween.tween_property(title_label, "scale", Vector2(1.018, 1.018), 1.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(title_label, "scale", Vector2.ONE, 1.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _animate_character() -> void:
	if GameState.reduce_motion_enabled():
		return
	var base_y := character_preview.position.y
	var tween := create_tween()
	tween.set_loops()
	tween.tween_property(character_preview, "position:y", base_y - 5.0, 1.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(character_preview, "position:y", base_y, 1.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func entrance() -> void:
	modulate.a = 0.0
	var root_tween := create_tween()
	root_tween.tween_property(self, "modulate:a", 1.0, 0.35)

	hint_label.modulate.a = 0.0
	var text_tween := create_tween()
	if subtitle_label != null:
		subtitle_label.modulate.a = 0.0
		text_tween.tween_property(subtitle_label, "modulate:a", 1.0, 0.45)
		text_tween.parallel().tween_property(hint_label, "modulate:a", 1.0, 0.45)
	else:
		text_tween.tween_property(hint_label, "modulate:a", 1.0, 0.45)

	for index in _menu_buttons.size():
		var button := _menu_buttons[index]
		button.modulate.a = 0.0
		button.pivot_offset = button.size * 0.5
		button.scale = Vector2(0.94, 0.94)
		var tween := create_tween()
		tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween.tween_interval(index * 0.08)
		tween.parallel().tween_property(button, "modulate:a", 1.0, 0.28)
		tween.parallel().tween_property(button, "scale", Vector2.ONE, 0.38)
