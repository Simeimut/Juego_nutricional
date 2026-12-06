extends Control

signal processed_changed(count: int, total: int)

const ORDER := ["knife", "pot", "pan", "oven", "blender", "spoon"]
const CAPTIONS := {
	"knife": "Cuchillo",
	"pot": "Olla",
	"pan": "Sartén",
	"oven": "Horno",
	"blender": "Batidora",
	"spoon": "Colgantes"
}
const INK := Color("#2D3A2E")
const CREAM := Color("#FFFDF8")
const CORAL := Color("#E8836F")
const GREEN := Color("#7CC24A")
const ICONS := {
	"knife": "res://assets/ui/utensils/knife.svg",
	"pot": "res://assets/ui/utensils/pot.svg",
	"pan": "res://assets/ui/utensils/pan.svg",
	"oven": "res://assets/ui/utensils/oven.svg",
	"blender": "res://assets/ui/utensils/blender.svg",
	"spoon": "res://assets/ui/utensils/hanging.svg"
}
const CARD_SIZE := Vector2(96.0, 68.0)
const CARD_STEP := 105.0
const BAR_WIDTH := 400.0


class UtensilCard extends Control:
	const CARD_INK := Color("#2D3A2E")
	const CARD_CORAL := Color("#E8836F")
	const CARD_GREEN := Color("#8DB36A")

	var controller: Node
	var icon_texture: Texture2D
	var kind := ""
	var caption := ""
	var hover := false
	var active := false
	var impulse := 0.0
	var particles: CPUParticles2D

	var _caption: Label
	var _bg_normal: StyleBoxFlat
	var _bg_hover: StyleBoxFlat
	var _bg_active: StyleBoxFlat

	func _ready() -> void:
		custom_minimum_size = Vector2(96.0, 68.0)
		size = Vector2(96.0, 68.0)
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		focus_mode = Control.FOCUS_ALL
		_bg_normal = _style(Color("#FFFDF6"), Color("#EBD3A8"))
		_bg_hover = _style(Color("#FFFFFF"), Color("#F0A04B"))
		_bg_active = _style(Color("#EEF8E2"), CARD_GREEN)
		_caption = Label.new()
		_caption.text = caption
		_caption.position = Vector2(0.0, 46.0)
		_caption.size = Vector2(96.0, 18.0)
		_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_caption.add_theme_font_size_override("font_size", 14)
		_caption.add_theme_color_override("font_color", Color("#3e2a14"))
		_caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_caption)
		mouse_entered.connect(func() -> void:
			hover = true
			queue_redraw()
		)
		mouse_exited.connect(func() -> void:
			hover = false
			queue_redraw()
		)
		set_process(true)

	func _style(fill: Color, border: Color) -> StyleBoxFlat:
		var style := StyleBoxFlat.new()
		style.bg_color = fill
		style.border_color = border
		style.set_border_width_all(3)
		style.border_width_bottom = 5
		style.set_corner_radius_all(16)
		style.shadow_color = Color(0.36, 0.22, 0.08, 0.18)
		style.shadow_size = 4
		style.shadow_offset = Vector2(0.0, 3.0)
		return style

	func _process(delta: float) -> void:
		if impulse > 0.0:
			impulse = maxf(impulse - delta * 1.7, 0.0)
			queue_redraw()
		elif active:
			queue_redraw()

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				controller.call("begin_utensil_drag", self)
				accept_event()
			else:
				controller.call("end_utensil_drag")
				accept_event()
		elif event is InputEventScreenTouch:
			if event.pressed:
				controller.call("begin_utensil_drag", self)
			else:
				controller.call("end_utensil_drag")
			accept_event()

	func flash() -> void:
		active = true
		impulse = 1.0
		queue_redraw()
		var tween := create_tween()
		tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween.tween_property(self, "scale", Vector2(1.08, 1.08), 0.1)
		tween.tween_property(self, "scale", Vector2.ONE, 0.28)

	func set_active(value: bool) -> void:
		active = value
		queue_redraw()

	func puff() -> void:
		if particles == null:
			return
		particles.emitting = false
		particles.restart()
		particles.emitting = true

	func _draw() -> void:
		var style := _bg_normal
		if active:
			style = _bg_active
		elif hover:
			style = _bg_hover
		draw_style_box(style, Rect2(Vector2.ZERO, size))
		_draw_icon()
		if impulse > 0.0:
			var alpha := impulse * 0.45
			draw_circle(Vector2(34.0, 6.0 - (1.0 - impulse) * 4.0), 2.5 + impulse * 2.0, Color(1.0, 1.0, 1.0, alpha))
			draw_circle(Vector2(44.0, 2.0 - (1.0 - impulse) * 6.0), 2.0 + impulse * 1.6, Color(1.0, 1.0, 1.0, alpha))
			draw_circle(Vector2(54.0, 7.0 - (1.0 - impulse) * 4.0), 2.2 + impulse * 1.8, Color(1.0, 1.0, 1.0, alpha))

	func _draw_icon() -> void:
		var area := Rect2(18.0, 4.0, 60.0, 44.0)
		var wobble := 0.0
		if active and kind in ["pot", "pan", "blender"]:
			wobble = sin(float(Time.get_ticks_msec()) * 0.02) * 1.2
		if icon_texture != null:
			draw_texture_rect(icon_texture, Rect2(area.position + Vector2(wobble, 0.0), area.size), false)
		if not (active or impulse > 0.0):
			return
		match kind:
			"pot", "blender":
				draw_circle(Vector2(40.0, 8.0), 3.4, Color(1.0, 1.0, 1.0, 0.75))
				draw_circle(Vector2(52.0, 5.0), 2.8, Color(1.0, 1.0, 1.0, 0.65))
			"pan":
				draw_circle(Vector2(38.0, 8.0), 2.8, Color("#F6C86B"))
				draw_circle(Vector2(48.0, 4.0), 2.2, Color("#F6C86B"))
			"oven":
				draw_rect(Rect2(36.0, 22.0, 24.0, 16.0), Color(0.98, 0.62, 0.28, 0.55), true)
			"knife", "spoon":
				draw_circle(Vector2(70.0, 10.0), 3.0, Color(1.0, 0.95, 0.7, 0.9))

var _cards: Dictionary = {}
var _used: Dictionary = {}
var _active_timers: Dictionary = {}
var _puff_accum: Dictionary = {}
var _drag_card: UtensilCard
var _drag_home := Vector2.ZERO
var _drag_distance := 0.0
var _reduce := false
var _time := 0.0
var _oven_time := 0.0
var _status: Label
var _bar_fill: Panel


func _ready() -> void:
	_reduce = GameState.reduce_motion_enabled()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_rail()


func _build_rail() -> void:
	var rail := Panel.new()
	rail.name = "UtensilRail"
	rail.position = Vector2(314.0, 102.0)
	rail.size = Vector2(652.0, 102.0)
	rail.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rail.add_theme_stylebox_override("panel", _rail_style())
	theme = UiStyle.theme()
	add_child(rail)

	for index in ORDER.size():
		var kind := String(ORDER[index])
		var card := UtensilCard.new()
		card.controller = self
		card.kind = kind
		card.caption = String(CAPTIONS[kind])
		card.icon_texture = ArtAssets.cached_texture(String(ICONS[kind]))
		rail.add_child(card)
		card.position = Vector2(14.0 + float(index) * CARD_STEP, 8.0)
		card.size = CARD_SIZE
		_attach_particles(card)
		_cards[kind] = card

	_status = Label.new()
	_status.text = "Utensilios: 0/6"
	_status.position = Vector2(18.0, 77.0)
	_status.size = Vector2(200.0, 18.0)
	_status.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_status.add_theme_font_size_override("font_size", 13)
	_status.add_theme_color_override("font_color", Color("#5a3412"))
	_status.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rail.add_child(_status)

	var bar_bg := Panel.new()
	bar_bg.position = Vector2(232.0, 80.0)
	bar_bg.size = Vector2(BAR_WIDTH, 12.0)
	bar_bg.add_theme_stylebox_override("panel", _bar_style(Color("#f1e2c4"), Color("#d9b47a")))
	bar_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rail.add_child(bar_bg)

	_bar_fill = Panel.new()
	_bar_fill.position = Vector2(234.0, 82.0)
	_bar_fill.size = Vector2(0.0, 8.0)
	_bar_fill.add_theme_stylebox_override("panel", _bar_style(GREEN, GREEN, 0))
	_bar_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rail.add_child(_bar_fill)


func _bar_style(fill: Color, border: Color, border_width: int = 2) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(border_width)
	style.set_corner_radius_all(6)
	return style


func _rail_style() -> StyleBoxFlat:
	# Repisa de madera clara con borde tostado y grosor inferior.
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#FBEBCB")
	style.border_color = Color("#C68A4E")
	style.set_border_width_all(4)
	style.border_width_bottom = 9
	style.set_corner_radius_all(24)
	style.shadow_color = Color(0.36, 0.22, 0.08, 0.28)
	style.shadow_size = 10
	style.shadow_offset = Vector2(0.0, 6.0)
	return style


func _attach_particles(card: UtensilCard) -> void:
	var particles := CPUParticles2D.new()
	particles.emitting = false
	particles.one_shot = true
	particles.amount = 9
	particles.lifetime = 0.9
	particles.explosiveness = 0.85
	particles.direction = Vector2(0.0, -1.0)
	particles.spread = 32.0
	particles.gravity = Vector2(0.0, -70.0)
	particles.initial_velocity_min = 22.0
	particles.initial_velocity_max = 58.0
	particles.scale_amount_min = 1.0
	particles.scale_amount_max = 2.4
	match card.kind:
		"pan", "oven":
			particles.color = Color(1.0, 0.73, 0.40, 0.85)
		"knife", "spoon":
			particles.color = Color(0.98, 0.92, 0.78, 0.85)
		_:
			particles.color = Color(1.0, 1.0, 1.0, 0.75)
	particles.texture = _soft_texture()
	particles.position = Vector2(48.0, 22.0)
	particles.z_index = 5
	card.add_child(particles)
	card.particles = particles


func _soft_texture() -> GradientTexture2D:
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 1.0])
	gradient.colors = PackedColorArray([Color(1.0, 1.0, 1.0, 1.0), Color(1.0, 1.0, 1.0, 0.0)])
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.width = 16
	texture.height = 16
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1.0, 0.5)
	return texture


func begin_utensil_drag(card: UtensilCard) -> void:
	if _drag_card != null:
		return
	_drag_card = card
	_drag_home = card.position
	_drag_distance = 0.0
	card.z_index = 10
	card.pivot_offset = card.size * 0.5


func end_utensil_drag() -> void:
	_release_drag()


func _release_drag() -> void:
	var card := _drag_card
	_drag_card = null
	if card == null or not is_instance_valid(card):
		return
	card.z_index = 0
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(card, "position", _drag_home, 0.55)
	tween.parallel().tween_property(card, "scale", Vector2.ONE, 0.3)
	use_utensil(card.kind)


func _input(event: InputEvent) -> void:
	if _drag_card == null:
		return
	if event is InputEventMouseMotion:
		_drag_card.position += event.relative
		_drag_distance += event.relative.length()
		get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag:
		_drag_card.position += event.relative
		_drag_distance += event.relative.length()
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		_release_drag()
		get_viewport().set_input_as_handled()
	elif event is InputEventScreenTouch and not event.pressed:
		_release_drag()
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	_time += delta
	if _oven_time > 0.0:
		_oven_time = maxf(_oven_time - delta, 0.0)
		if _oven_time <= 0.0:
			_oven_time = 0.0
			AudioManager.play_ding()
			var oven = _cards.get("oven")
			if oven != null:
				oven.puff()
		_update_status_text()
	for kind in _active_timers.keys():
		var remaining := float(_active_timers[kind]) - delta
		if remaining <= 0.0:
			_active_timers.erase(kind)
			var card = _cards.get(kind)
			if card != null:
				card.set_active(false)
		else:
			_active_timers[kind] = remaining
	if _reduce:
		return
	for kind in ["pot", "pan", "blender"]:
		if not _active_timers.has(kind):
			continue
		_puff_accum[kind] = float(_puff_accum.get(kind, 0.0)) + delta
		if float(_puff_accum[kind]) >= 1.1:
			_puff_accum[kind] = 0.0
			var card = _cards.get(kind)
			if card != null:
				card.puff()


func use_utensil(kind: String) -> void:
	var card = _cards.get(kind)
	if card == null:
		return
	card.flash()
	card.puff()
	match kind:
		"knife":
			AudioManager.play_chop()
		"pot":
			AudioManager.play_bubble()
		"pan":
			AudioManager.play_sizzle()
		"oven":
			AudioManager.play_whoosh()
			_oven_time = 8.0
		"blender":
			AudioManager.play_sizzle()
			AudioManager.play_whoosh()
		_:
			AudioManager.play_pop()
	_active_timers[kind] = 8.5 if kind == "oven" else 4.0
	_puff_accum[kind] = 0.0
	if not _used.has(kind):
		_used[kind] = true
		_update_progress()
	_update_status_text()


func _update_progress() -> void:
	var count := _used.size()
	var total := ORDER.size()
	if _bar_fill != null:
		_bar_fill.size.x = (BAR_WIDTH - 4.0) * (float(count) / float(total))
	processed_changed.emit(count, total)
	if count >= total:
		AudioManager.play_success()


func _update_status_text() -> void:
	if _status == null:
		return
	if _used.size() >= ORDER.size():
		_status.text = "¡Utensilios dominados!"
	elif _oven_time > 0.0:
		_status.text = "Horno: %.1f s" % _oven_time
	else:
		_status.text = "Utensilios: %d/%d" % [_used.size(), ORDER.size()]
