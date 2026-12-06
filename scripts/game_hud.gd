class_name GameHUD
extends CanvasLayer

signal interact_pressed
signal left_changed(pressed: bool)
signal right_changed(pressed: bool)
signal up_changed(pressed: bool)
signal down_changed(pressed: bool)
signal run_changed(pressed: bool)
signal jump_pressed
signal grab_pressed

@export var title_text: String = "Aventura"
@export var show_inventory: bool = true
@export var show_touch_controls: bool = false
@export var show_vertical_controls: bool = true
@export_multiline var info_text: String = ""

@onready var title_label: Label = $Root/TopBar/TopRow/TitleLabel
@onready var inventory_panel: PanelContainer = $Root/InventoryPanel
@onready var inventory_label: Label = $Root/InventoryPanel/InventoryLabel
@onready var info_panel: PanelContainer = $Root/InfoPanel
@onready var info_label: Label = $Root/InfoPanel/InfoLabel
@onready var prompt_panel: PanelContainer = $Root/PromptPanel
@onready var prompt_label: Label = $Root/PromptPanel/PromptLabel
@onready var message_panel: PanelContainer = $Root/MessagePanel
@onready var message_label: Label = $Root/MessagePanel/MessageLabel
@onready var tutorial_panel: PanelContainer = $Root/TutorialPanel
@onready var tutorial_title: Label = $Root/TutorialPanel/TutorialRows/TutorialTitle
@onready var tutorial_text: Label = $Root/TutorialPanel/TutorialRows/TutorialText
@onready var tutorial_button: Button = $Root/TutorialPanel/TutorialRows/TutorialButton
@onready var left_button: Button = $Root/TouchControls/LeftButton
@onready var right_button: Button = $Root/TouchControls/RightButton
@onready var up_button: Button = $Root/TouchControls/UpButton
@onready var down_button: Button = $Root/TouchControls/DownButton
@onready var interact_button: Button = $Root/TouchControls/InteractButton
@onready var run_button: Button = $Root/TouchControls/RunButton
@onready var jump_button: Button = $Root/TouchControls/JumpButton
@onready var grab_button: Button = $Root/TouchControls/GrabButton

var _message_tween: Tween
var _tutorial_tween: Tween
var _tutorial_steps: Array = []
var _tutorial_index := 0


func _ready() -> void:
	title_label.text = title_text
	inventory_panel.visible = show_inventory
	$Root/TouchControls.visible = show_touch_controls
	up_button.visible = show_vertical_controls
	down_button.visible = show_vertical_controls
	message_panel.visible = false
	prompt_panel.visible = false
	tutorial_panel.visible = false
	set_info(info_text)
	GameState.progress_changed.connect(_refresh_inventory)
	_refresh_inventory()

	$Root/TopBar/TopRow/BackButton.pressed.connect(_on_back_pressed)
	left_button.button_down.connect(func() -> void: left_changed.emit(true))
	left_button.button_up.connect(func() -> void: left_changed.emit(false))
	left_button.mouse_exited.connect(func() -> void: left_changed.emit(false))
	right_button.button_down.connect(func() -> void: right_changed.emit(true))
	right_button.button_up.connect(func() -> void: right_changed.emit(false))
	right_button.mouse_exited.connect(func() -> void: right_changed.emit(false))
	up_button.button_down.connect(func() -> void: up_changed.emit(true))
	up_button.button_up.connect(func() -> void: up_changed.emit(false))
	up_button.mouse_exited.connect(func() -> void: up_changed.emit(false))
	down_button.button_down.connect(func() -> void: down_changed.emit(true))
	down_button.button_up.connect(func() -> void: down_changed.emit(false))
	down_button.mouse_exited.connect(func() -> void: down_changed.emit(false))
	interact_button.pressed.connect(func() -> void: interact_pressed.emit())
	run_button.button_down.connect(func() -> void: run_changed.emit(true))
	run_button.button_up.connect(func() -> void: run_changed.emit(false))
	run_button.mouse_exited.connect(func() -> void: run_changed.emit(false))
	jump_button.pressed.connect(_on_jump_pressed)
	grab_button.pressed.connect(_on_grab_pressed)
	tutorial_button.pressed.connect(_on_tutorial_button_pressed)


func _exit_tree() -> void:
	if _message_tween != null and _message_tween.is_valid():
		_message_tween.kill()
	if _tutorial_tween != null and _tutorial_tween.is_valid():
		_tutorial_tween.kill()
	if GameState.progress_changed.is_connected(_refresh_inventory):
		GameState.progress_changed.disconnect(_refresh_inventory)


func set_title(value: String) -> void:
	title_text = value
	if is_node_ready():
		title_label.text = value


func set_prompt(value: String) -> void:
	if prompt_label == null or prompt_label.text == value:
		return
	prompt_label.text = value
	prompt_panel.visible = value != ""


func set_info(value: String) -> void:
	info_text = value
	if not is_node_ready():
		return
	if info_label.text == value:
		return
	info_label.text = value
	info_panel.visible = value != ""


func show_message(value: String, duration: float = 3.0) -> void:
	if _message_tween != null and _message_tween.is_valid():
		_message_tween.kill()
	message_label.text = value
	message_panel.visible = true
	message_panel.modulate.a = 0.0
	_message_tween = create_tween()
	_message_tween.tween_property(message_panel, "modulate:a", 1.0, 0.16)
	_message_tween.tween_interval(duration)
	_message_tween.tween_property(message_panel, "modulate:a", 0.0, 0.25)
	_message_tween.tween_callback(func() -> void: message_panel.visible = false)


func start_tutorial(steps: Array) -> void:
	if GameState.tutorial_completed() or steps.is_empty():
		return
	_tutorial_steps = steps.duplicate(true)
	_tutorial_index = 0
	tutorial_panel.visible = true
	_show_tutorial_step()


func notify_tutorial_action(action: String) -> void:
	if not tutorial_panel.visible or _tutorial_steps.is_empty():
		return
	if _tutorial_index >= _tutorial_steps.size():
		return
	var step: Dictionary = _tutorial_steps[_tutorial_index]
	if String(step.get("action", "")) != action:
		return
	_tutorial_index += 1
	if _tutorial_index >= _tutorial_steps.size():
		_finish_tutorial()
	else:
		_show_tutorial_step()


func _show_tutorial_step() -> void:
	var step: Dictionary = _tutorial_steps[_tutorial_index]
	tutorial_title.text = "Paso %d de %d: %s" % [
		_tutorial_index + 1,
		_tutorial_steps.size(),
		String(step.get("title", "Tutorial"))
	]
	tutorial_text.text = String(step.get("text", ""))
	tutorial_button.text = "Terminar" if _tutorial_index == _tutorial_steps.size() - 1 else "Omitir tutorial"
	if _tutorial_tween != null and _tutorial_tween.is_valid():
		_tutorial_tween.kill()
	tutorial_panel.modulate.a = 0.0
	_tutorial_tween = create_tween()
	_tutorial_tween.tween_property(tutorial_panel, "modulate:a", 1.0, 0.20)


func _finish_tutorial() -> void:
	tutorial_panel.visible = false
	_tutorial_steps.clear()
	GameState.mark_tutorial_completed()
	show_message("¡Listo! Ya conoces los controles.", 2.4)


func _on_jump_pressed() -> void:
	AudioManager.play_click()
	jump_pressed.emit()


func _on_grab_pressed() -> void:
	AudioManager.play_click()
	grab_pressed.emit()


func _on_tutorial_button_pressed() -> void:
	AudioManager.play_click()
	_finish_tutorial()


func _refresh_inventory() -> void:
	if inventory_label == null:
		return
	var value := "Monedas: %d  |  Canasta: %d" % [GameState.coin_count(), GameState.total_ingredients_collected()]
	if inventory_label.text == value:
		return
	inventory_label.text = value


func apply_cream_style() -> void:
	if not is_node_ready():
		return
	var cream := Color("#FFF8E8")
	var border := Color("#D8B37A")
	var ink := Color("#3E2A14")
	var green := Color("#2C5A1C")
	var make_panel_style := func() -> StyleBoxFlat:
		var s := StyleBoxFlat.new()
		s.bg_color = cream
		s.border_color = border
		s.set_border_width_all(3)
		s.border_width_bottom = 6
		s.set_corner_radius_all(18)
		s.content_margin_left = 14
		s.content_margin_right = 14
		s.content_margin_top = 10
		s.content_margin_bottom = 10
		s.shadow_color = Color(0.27, 0.16, 0.06, 0.18)
		s.shadow_size = 7
		s.shadow_offset = Vector2(0, 4)
		return s
	var make_button_style := func(fill: Color, b: Color, bottom: int) -> StyleBoxFlat:
		var s := StyleBoxFlat.new()
		s.bg_color = fill
		s.border_color = b
		s.set_border_width_all(3)
		s.border_width_bottom = bottom
		s.set_corner_radius_all(15)
		s.content_margin_left = 10
		s.content_margin_right = 10
		s.content_margin_top = 8
		s.content_margin_bottom = 8
		return s
	for panel in [$Root/TopBar, $Root/InventoryPanel, $Root/InfoPanel, $Root/TutorialPanel]:
		var pc := panel as PanelContainer
		if pc:
			pc.add_theme_stylebox_override("panel", make_panel_style.call() as StyleBoxFlat)
	for panel in [$Root/PromptPanel]:
		var pc := panel as PanelContainer
		if pc:
			pc.add_theme_stylebox_override("panel", make_button_style.call(Color(0.98, 0.93, 0.84, 0.96), border, 4) as StyleBoxFlat)
	for panel in [$Root/MessagePanel]:
		var pc := panel as PanelContainer
		if pc:
			var ms: StyleBoxFlat = make_panel_style.call() as StyleBoxFlat
			ms.bg_color = Color("#FFFDF8")
			pc.add_theme_stylebox_override("panel", ms)
	title_label.add_theme_color_override("font_color", green)
	inventory_label.add_theme_color_override("font_color", ink)
	info_label.add_theme_color_override("font_color", ink)
	prompt_label.add_theme_color_override("font_color", ink)
	message_label.add_theme_color_override("font_color", ink)
	tutorial_title.add_theme_color_override("font_color", green)
	tutorial_text.add_theme_color_override("font_color", ink)
	var btns := [
		$Root/TopBar/TopRow/BackButton,
		$Root/TutorialPanel/TutorialRows/TutorialButton,
		$Root/TouchControls/LeftButton,
		$Root/TouchControls/RightButton,
		$Root/TouchControls/UpButton,
		$Root/TouchControls/DownButton,
		$Root/TouchControls/InteractButton,
		$Root/TouchControls/RunButton,
		$Root/TouchControls/JumpButton,
		$Root/TouchControls/GrabButton,
	]
	for b in btns:
		var btn := b as Button
		if btn == null:
			continue
		btn.add_theme_color_override("font_color", ink)
		btn.add_theme_color_override("font_hover_color", ink)
		btn.add_theme_color_override("font_pressed_color", ink)
		btn.add_theme_stylebox_override("normal", make_button_style.call(Color("#F3E3C6"), border, 6) as StyleBoxFlat as StyleBoxFlat)
		btn.add_theme_stylebox_override("hover", make_button_style.call(Color("#FFF1D8"), Color("#E6C890"), 6) as StyleBoxFlat as StyleBoxFlat)
		btn.add_theme_stylebox_override("pressed", make_button_style.call(Color("#E8D6B8"), border, 3) as StyleBoxFlat as StyleBoxFlat)
		btn.add_theme_stylebox_override("focus", make_button_style.call(Color("#FFF1D8"), Color("#8DB36A"), 6) as StyleBoxFlat as StyleBoxFlat)


func _on_back_pressed() -> void:
	AudioManager.play_click()
	SceneManager.go("res://scenes/main_menu.tscn")
