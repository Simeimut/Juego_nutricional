class_name IngredientCollectible
extends Interactable

signal collected(display_name: String)
signal purchased(display_name: String, price: int)
signal purchase_failed(display_name: String, price: int)

@export var ingredient_id: String = ""
@export var pickup_id: String = ""
@export var display_name: String = ""
@export var price: int = 0
@export var icon_scale: float = 1.0
@export var icon_texture: Texture2D

@onready var icon_sprite: Sprite2D = $Icon

var _base_y: float = 0.0
var _time: float = 0.0
var _carrier: Node2D
var _home_x: float = 0.0
var _base_rotation: float = 0.0
var _node_scale := Vector2.ONE
var _dragging := false
var _settling := false
var _velocity := Vector2.ZERO
var _reduce := false


func _ready() -> void:
	super._ready()
	add_to_group("ingredient_collectibles")
	_reduce = GameState.reduce_motion_enabled()
	var icon := ArtAssets.food_texture(ingredient_id)
	if icon == null:
		icon = icon_texture
	if icon != null:
		var reference_height := icon_texture.get_size().y if icon_texture != null else 96.0
		icon_sprite.texture = icon
		if icon != icon_texture:
			ArtAssets.fit_sprite(icon_sprite, icon, reference_height)
		icon_sprite.scale *= icon_scale
		ArtAssets.add_shadow(icon_sprite, icon)
	_base_y = position.y
	_home_x = position.x
	_base_rotation = rotation
	_node_scale = scale
	_time = randf() * TAU
	if price <= 0 and pickup_id != "" and GameState.has_collected_pickup(pickup_id):
		visible = false
		_remove_from_world()


func _process(delta: float) -> void:
	if not visible:
		return
	if _dragging:
		return
	_time += delta
	if _settling:
		if _reduce:
			_finish_settle()
			return
		_process_settle(delta)
		return
	if _reduce:
		position = Vector2(_home_x, _base_y)
		rotation = _base_rotation
		return
	position.y = _base_y + sin(_time * 2.6) * 5.0
	rotation = _base_rotation + sin(_time * 1.7) * 0.045


func _process_settle(delta: float) -> void:
	_velocity.y += 1500.0 * delta
	global_position += _velocity * delta
	rotation = lerpf(rotation, _base_rotation, minf(delta * 6.0, 1.0))
	scale = scale.lerp(_node_scale, minf(delta * 8.0, 1.0))
	position.x = lerpf(position.x, _home_x, minf(delta * 4.0, 1.0))
	if position.y >= _base_y and _velocity.y > 0.0:
		position.y = _base_y
		if absf(_velocity.y) > 70.0:
			_velocity.y = -_velocity.y * 0.42
			_velocity.x *= 0.55
		else:
			_finish_settle()


func _finish_settle() -> void:
	_settling = false
	_velocity = Vector2.ZERO
	position = Vector2(_home_x, _base_y)
	rotation = _base_rotation
	scale = _node_scale
	_time = randf() * TAU


func begin_drag() -> void:
	if not visible:
		return
	_dragging = true
	_settling = false
	_velocity = Vector2.ZERO
	rotation = 0.0
	z_index = 35
	scale = _node_scale * 1.1


func drag_to(world_position: Vector2) -> void:
	if not _dragging:
		return
	global_position = world_position


func end_drag(velocity: Vector2) -> void:
	if not _dragging:
		return
	_dragging = false
	_settling = true
	_velocity = velocity.limit_length(1500.0)
	z_index = 0
	_time = 0.0


func cancel_drag() -> void:
	_dragging = false
	_settling = false
	_velocity = Vector2.ZERO
	z_index = 0
	scale = _node_scale
	rotation = _base_rotation
	position = Vector2(_home_x, _base_y)


func get_prompt() -> String:
	if price > 0:
		return "Comprar %s ($%d)" % [display_name, price]
	return "Recoger " + display_name


func set_carried(carrier: Node2D, active: bool) -> void:
	_carrier = carrier if active else null
	_dragging = false
	_settling = false
	_velocity = Vector2.ZERO
	scale = _node_scale
	rotation = 0.0
	if active:
		set_process(false)
		z_index = 30
		return
	_base_y = position.y
	_home_x = position.x
	_time = randf() * TAU
	z_index = 0
	set_process(true)


func is_carried() -> bool:
	return _carrier != null


func interact(_actor: Node2D) -> void:
	if not visible or is_carried():
		return
	if _dragging or _settling:
		_dragging = false
		_settling = false
		_velocity = Vector2.ZERO
		scale = _node_scale
		rotation = _base_rotation
	var id := GameState.normalize_ingredient_id(ingredient_id)
	if price > 0:
		if GameState.coin_count() < maxi(price, 0):
			AudioManager.play_error()
			purchase_failed.emit(display_name, price)
			return
		if not GameState.purchase_ingredient(id, "", price):
			AudioManager.play_error()
			purchase_failed.emit(display_name, price)
			return
		AudioManager.play_correct()
		purchased.emit(display_name, price)
		_bounce_keep()
		return
	if not GameState.collect_ingredient(id, pickup_id):
		_remove_from_world()
		return
	AudioManager.play_correct()
	collected.emit(display_name)
	_remove_from_world()
	_animate_remove()


func _bounce_keep() -> void:
	var tween := create_tween()
	tween.tween_property(self, "scale", _node_scale * 1.15, 0.08).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "scale", _node_scale, 0.12)


func _animate_remove() -> void:
	var tween := create_tween()
	tween.tween_property(self, "scale", Vector2(0.2, 0.2), 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(self, "modulate:a", 0.0, 0.18)
	tween.tween_callback(hide)


func _remove_from_world() -> void:
	remove_from_group("interactable")
	monitoring = false
	monitorable = false
	set_process(false)
