extends Control

const NEXT_SCENE := "res://scenes/character_selection.tscn"
const VIDEO_PATH := "res://assets/Portada/portada.ogv"
const POSTER_PATH := "res://assets/Portada/portada_poster.jpg"
const SCRIM_SHADER := "res://assets/ui/portada_scrim.gdshader"

const CREAM := Color("#FFF6E5")
const CORAL := Color("#E8836F")
const CORAL_DARK := Color("#C4573F")
const INK := Color("#2D3A2E")

const VIDEO_VOLUME_DB := -6.0
const VIDEO_MUTED_DB := -80.0

var _video: VideoStreamPlayer
var _poster: TextureRect
var _scrim: ColorRect
var _ui: Control
var _actions: VBoxContainer
var _top_bar: HBoxContainer
var _start_button: Button
var _skip_button: Button
var _mute_button: Button
var _reduce_button: Button
var _pulse: Tween
var _reduce := false
var _muted := true
var _leaving := false
var _time := 0.0
var _video_natural_size := Vector2.ZERO
var _video_frame_ready := false
var _volume_tween: Tween


func _ready() -> void:
	_reduce = GameState.reduce_motion_enabled()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_video()
	_build_scrim()
	_build_ui()
	_apply_video_mode()
	_update_mute_button()
	_update_reduce_button()
	_entrance()
	call_deferred("_start_pulse")


func _build_video() -> void:
	var backdrop := ColorRect.new()
	backdrop.name = "Backdrop"
	backdrop.color = Color("#2A1F18")
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	backdrop.z_index = -2
	add_child(backdrop)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_video = VideoStreamPlayer.new()
	_video.name = "IntroVideo"
	_video.expand = true
	_video.volume_db = VIDEO_MUTED_DB
	_video.buffering_msec = 250
	_video.loop = true
	_video.autoplay = false
	_video.visible = false
	_video.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_video)
	_video.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)

	_poster = TextureRect.new()
	_poster.name = "Poster"
	_poster.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_poster.z_index = -1
	_poster.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_poster.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	if ResourceLoader.exists(POSTER_PATH):
		_poster.texture = load(POSTER_PATH)
	add_child(_poster)
	_poster.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	if _poster.texture != null:
		_video_natural_size = _poster.texture.get_size()


func _build_scrim() -> void:
	_scrim = ColorRect.new()
	_scrim.name = "Scrim"
	_scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if ResourceLoader.exists(SCRIM_SHADER):
		var material := ShaderMaterial.new()
		material.shader = load(SCRIM_SHADER)
		_scrim.material = material
	else:
		_scrim.color = Color(0.1, 0.08, 0.06, 0.42)
	add_child(_scrim)
	_scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _build_ui() -> void:
	_ui = Control.new()
	_ui.name = "Overlay"
	_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_ui)
	_ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_build_top_bar()
	_build_actions()


func _build_top_bar() -> void:
	_top_bar = HBoxContainer.new()
	_top_bar.name = "TopBar"
	_top_bar.alignment = BoxContainer.ALIGNMENT_END
	_top_bar.add_theme_constant_override("separation", 12)
	_top_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui.add_child(_top_bar)
	_top_bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_top_bar.offset_left = 24.0
	_top_bar.offset_top = 20.0
	_top_bar.offset_right = -24.0
	_top_bar.offset_bottom = 68.0

	var button_size := Vector2(190.0, 44.0)
	var light_fill := Color(1.0, 0.97, 0.91, 0.9)
	_reduce_button = _make_button("Movimiento: normal", light_fill, INK, 14, 14)
	_reduce_button.custom_minimum_size = button_size
	_reduce_button.pressed.connect(_toggle_reduce)
	_top_bar.add_child(_reduce_button)

	_mute_button = _make_button("Activar sonido", light_fill, INK, 14, 14)
	_mute_button.custom_minimum_size = button_size
	_mute_button.pressed.connect(_toggle_mute)
	_top_bar.add_child(_mute_button)

	_skip_button = _make_button("Saltar", Color(0.28, 0.22, 0.18, 0.76), CREAM, 14, 14)
	_skip_button.custom_minimum_size = button_size
	_skip_button.pressed.connect(_skip)
	_top_bar.add_child(_skip_button)


func _build_actions() -> void:
	_actions = VBoxContainer.new()
	_actions.name = "Actions"
	_actions.alignment = BoxContainer.ALIGNMENT_CENTER
	_actions.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui.add_child(_actions)
	_actions.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_actions.offset_left = -240.0
	_actions.offset_top = -126.0
	_actions.offset_right = 240.0
	_actions.offset_bottom = -52.0

	_start_button = _make_button("COMENZAR", CORAL_DARK, CREAM, 28, 26)
	_start_button.custom_minimum_size = Vector2(300.0, 66.0)
	_start_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_start_button.add_theme_constant_override("outline_size", 0)
	_start_button.pressed.connect(_start)
	_start_button.mouse_entered.connect(_on_start_hover.bind(true))
	_start_button.mouse_exited.connect(_on_start_hover.bind(false))
	_actions.add_child(_start_button)


func _make_button(value: String, fill: Color, font_color: Color, font_size: int, horizontal_margin: int = 22) -> Button:
	var button := Button.new()
	button.text = value
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.add_theme_font_size_override("font_size", font_size)
	button.add_theme_color_override("font_color", font_color)
	button.add_theme_color_override("font_hover_color", font_color)
	button.add_theme_color_override("font_pressed_color", font_color)
	button.add_theme_color_override("font_focus_color", font_color)
	button.add_theme_stylebox_override("normal", _make_style(fill, fill.darkened(0.16), 24, 3, horizontal_margin))
	button.add_theme_stylebox_override("hover", _make_style(fill.lightened(0.08), CORAL, 24, 4, horizontal_margin))
	button.add_theme_stylebox_override("pressed", _make_style(fill.darkened(0.08), CORAL_DARK, 24, 4, horizontal_margin))
	button.add_theme_stylebox_override("focus", _make_style(fill.lightened(0.10), CREAM, 24, 4, horizontal_margin))
	button.mouse_entered.connect(func() -> void: _tween_scale(button, Vector2(1.05, 1.05)))
	button.mouse_exited.connect(func() -> void: _tween_scale(button, Vector2.ONE))
	button.button_down.connect(func() -> void: _tween_scale(button, Vector2(0.97, 0.97)))
	button.button_up.connect(func() -> void: _tween_scale(button, Vector2(1.05, 1.05)))
	button.focus_entered.connect(func() -> void: _tween_scale(button, Vector2(1.05, 1.05)))
	button.focus_exited.connect(func() -> void: _tween_scale(button, Vector2.ONE))
	return button


func _make_style(fill: Color, border: Color, radius: int, border_width: int = 3, horizontal_margin: int = 22) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(border_width)
	style.set_corner_radius_all(radius)
	style.content_margin_left = horizontal_margin
	style.content_margin_top = 10.0
	style.content_margin_right = horizontal_margin
	style.content_margin_bottom = 10.0
	style.shadow_color = Color(0.12, 0.09, 0.06, 0.22)
	style.shadow_size = 8
	style.shadow_offset = Vector2(0.0, 5.0)
	return style


func _tween_scale(node: Control, target: Vector2) -> void:
	if node == null:
		return
	var previous: Variant = node.get_meta("hover_tween") if node.has_meta("hover_tween") else null
	if previous is Tween and (previous as Tween).is_valid():
		(previous as Tween).kill()
	node.pivot_offset = node.size * 0.5
	var tween := create_tween()
	node.set_meta("hover_tween", tween)
	tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(node, "scale", target, 0.14)


func _apply_video_mode() -> void:
	var stream: VideoStream = null
	if ResourceLoader.exists(VIDEO_PATH):
		var loaded: Variant = load(VIDEO_PATH)
		if loaded is VideoStream:
			stream = loaded as VideoStream
	if stream != null and not _reduce:
		_video.stream = stream
		_video.expand = true
		_video.volume_db = VIDEO_MUTED_DB
		_video.modulate.a = 0.0
		_video.visible = true
		_video_frame_ready = false
		_update_video_cover()
		_video.play()
		_video.set_paused(false)
		_update_video_volume(true)
		_poll_video_ready()
	else:
		_video.visible = false
		_video.stop()
		_video.stream = null
		_video.modulate.a = 0.0
		_video_frame_ready = false


func _poll_video_ready() -> void:
	if _video == null or _video_frame_ready or not _video.visible:
		return
	var frame: Texture2D = _video.get_video_texture()
	if frame == null:
		return
	var frame_size := frame.get_size()
	if frame_size.x <= 0.0 or frame_size.y <= 0.0:
		return
	if _video.stream_position <= 0.0:
		return
	if not frame_size.is_equal_approx(_video_natural_size):
		_video_natural_size = frame_size
		_update_video_cover()
	_video_frame_ready = true
	_fade_video_in()


func _update_video_cover() -> void:
	if _video == null:
		return
	var view_size := size
	if view_size.x <= 0.0 or view_size.y <= 0.0:
		view_size = get_viewport_rect().size
	if view_size.x <= 0.0 or view_size.y <= 0.0:
		return
	var natural := _video_natural_size
	if natural.x <= 0.0 or natural.y <= 0.0:
		natural = Vector2(1280.0, 720.0)
	var cover_scale := maxf(view_size.x / natural.x, view_size.y / natural.y)
	var cover_size := (natural * cover_scale).ceil()
	_video.size = cover_size
	_video.position = ((view_size - cover_size) * 0.5).floor()
	_video.pivot_offset = cover_size * 0.5


func _fade_video_in() -> void:
	if _video == null or not _video.visible or _reduce or _leaving:
		return
	if _video.modulate.a >= 1.0:
		return
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(_video, "modulate:a", 1.0, 0.55)


func _entrance() -> void:
	if _reduce:
		return
	_actions.modulate.a = 0.0
	_top_bar.modulate.a = 0.0
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(_actions, "modulate:a", 1.0, 0.6)
	tween.tween_property(_top_bar, "modulate:a", 1.0, 0.5).set_delay(0.1)


func _start_pulse() -> void:
	if _start_button == null or _reduce:
		return
	_start_button.pivot_offset = _start_button.size * 0.5
	if _pulse != null and _pulse.is_valid():
		_pulse.kill()
	_pulse = create_tween().set_loops()
	_pulse.tween_property(_start_button, "scale", Vector2(1.045, 1.045), 1.15).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_pulse.tween_property(_start_button, "scale", Vector2.ONE, 1.15).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _on_start_hover(hovering: bool) -> void:
	if _reduce:
		return
	if hovering:
		if _pulse != null and _pulse.is_valid():
			_pulse.kill()
		_tween_scale(_start_button, Vector2(1.07, 1.07))
	else:
		_tween_scale(_start_button, Vector2.ONE)
		_start_pulse()


func _start() -> void:
	if _leaving:
		return
	_leaving = true
	AudioManager.unlock_audio()
	_set_muted(false)
	AudioManager.play_pop()
	if _pulse != null and _pulse.is_valid():
		_pulse.kill()
	if _reduce:
		SceneManager.go(NEXT_SCENE)
		return
	for canvas in [_video, _poster]:
		canvas.pivot_offset = canvas.size * 0.5
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(_video, "scale", Vector2(1.09, 1.09), 0.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tween.tween_property(_poster, "scale", Vector2(1.09, 1.09), 0.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tween.tween_property(_video, "modulate:a", 0.0, 0.45).set_delay(0.12)
	tween.tween_property(_actions, "modulate:a", 0.0, 0.4)
	tween.tween_property(_top_bar, "modulate:a", 0.0, 0.4)
	await tween.finished
	if is_inside_tree():
		SceneManager.go(NEXT_SCENE)


func _skip() -> void:
	if _leaving:
		return
	_leaving = true
	AudioManager.unlock_audio()
	AudioManager.play_click()
	if _video != null:
		_video.stop()
	SceneManager.go(NEXT_SCENE)


func _toggle_mute() -> void:
	AudioManager.unlock_audio()
	_set_muted(not _muted)
	AudioManager.play_click()


func _set_muted(value: bool) -> void:
	_muted = value
	_update_video_volume(false)
	_update_mute_button()


func _update_video_volume(instant: bool) -> void:
	if _video == null:
		return
	if _volume_tween != null and _volume_tween.is_valid():
		_volume_tween.kill()
	var target := VIDEO_MUTED_DB if _muted else VIDEO_VOLUME_DB
	if instant or not _video.visible or not _video.is_playing() or _reduce:
		_video.volume_db = target
		return
	_volume_tween = create_tween()
	_volume_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_volume_tween.tween_property(_video, "volume_db", target, 0.35)


func _update_mute_button() -> void:
	if _mute_button == null:
		return
	_mute_button.text = "Activar sonido" if _muted else "Silenciar sonido"


func _toggle_reduce() -> void:
	_reduce = not GameState.reduce_motion_enabled()
	GameState.set_reduce_motion_enabled(_reduce)
	_update_reduce_button()
	_apply_video_mode()
	_update_mute_button()
	if _reduce:
		if _pulse != null and _pulse.is_valid():
			_pulse.kill()
		_actions.modulate.a = 1.0
		_top_bar.modulate.a = 1.0
		_poster.scale = Vector2.ONE
	else:
		_start_pulse()
	AudioManager.play_click()


func _update_reduce_button() -> void:
	if _reduce_button == null:
		return
	_reduce_button.text = "Movimiento: reducido" if _reduce else "Movimiento: normal"


func _process(delta: float) -> void:
	if _reduce or _leaving:
		return
	if _video != null and _video.visible:
		_poll_video_ready()
		return
	_time += delta
	_poster.pivot_offset = _poster.size * 0.5
	_poster.scale = Vector2.ONE * (1.035 + sin(_time * 0.5) * 0.012)


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_update_video_cover()
		return
	if what == NOTIFICATION_VISIBILITY_CHANGED:
		if _video == null or not _video.visible:
			return
		if is_visible_in_tree():
			if not _leaving:
				_video.set_paused(false)
		else:
			_video.set_paused(true)


func _exit_tree() -> void:
	if _volume_tween != null and _volume_tween.is_valid():
		_volume_tween.kill()
	if _video != null:
		_video.stop()
		_video.stream = null
