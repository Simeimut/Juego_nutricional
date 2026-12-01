class_name MarketBasket
extends Interactable

signal contents_changed(count: int)

@export var carry_offset: Vector2 = Vector2(0.0, -62.0)
@export var drop_offset: Vector2 = Vector2(0.0, 30.0)

var _carrier: Node2D
var _base_z: int = 0
var _content_nodes: Dictionary = {}
var _content_bases: Dictionary = {}
var _art: Sprite2D
var _art_base_pos := Vector2.ZERO
var _art_base_scale := Vector2.ONE
var _art_base_rotation := 0.0
var _wobble := 0.0
var _time := 0.0
var _reduce := false


func _ready() -> void:
	super._ready()
	add_to_group("carryables")
	_reduce = GameState.reduce_motion_enabled()
	_base_z = z_index
	_art = get_node_or_null("Art") as Sprite2D
	if _art != null:
		_art_base_pos = _art.position
		_art_base_scale = _art.scale
		_art_base_rotation = _art.rotation
	for child in get_children():
		if child is Sprite2D and child.name.begins_with("Content_"):
			var ingredient_id := child.name.substr("Content_".length())
			var content := child as Sprite2D
			content.texture = ArtAssets.food_texture(ingredient_id)
			content.visible = false
			_content_nodes[ingredient_id] = content
			_content_bases[ingredient_id] = {
				"pos": content.position,
				"scale": content.scale,
				"phase": randf() * TAU
			}
	if not GameState.progress_changed.is_connected(_refresh_contents):
		GameState.progress_changed.connect(_refresh_contents)
	_refresh_contents()


func _exit_tree() -> void:
	if GameState.progress_changed.is_connected(_refresh_contents):
		GameState.progress_changed.disconnect(_refresh_contents)


func get_prompt() -> String:
	return "" if is_carried() else "Coger canasta"


func can_interact(actor: Node2D) -> bool:
	if is_carried():
		return false
	return super.can_interact(actor)


func interact(actor: Node2D) -> void:
	if actor == null or is_carried():
		return
	if actor.has_method("request_grab"):
		actor.call("request_grab")
		return
	set_carried(actor, true)


func is_carried() -> bool:
	return _carrier != null


func set_carried(carrier: Node2D, active: bool) -> void:
	_carrier = carrier if active else null
	z_index = 40 if active else _base_z
	_refresh_contents()


func get_carry_offset() -> Vector2:
	return carry_offset


func get_drop_offset() -> Vector2:
	return drop_offset


func contents_count() -> int:
	var count := 0
	for content in _content_nodes.values():
		if (content as Sprite2D).visible:
			count += 1
	return count


func nudge(amount: float = 1.0) -> void:
	_wobble = minf(_wobble + 0.55 * amount, 1.0)
	AudioManager.play_pop()


func _process(delta: float) -> void:
	if _wobble <= 0.0001:
		return
	if _reduce:
		_wobble = 0.0
		_reset_pose()
		return
	_time += delta
	_wobble = maxf(_wobble - delta * 1.8, 0.0)
	if _wobble <= 0.0001:
		_reset_pose()
		return
	if _art != null:
		var swing := sin(_time * 20.0) * _wobble
		_art.rotation = _art_base_rotation + swing * 0.06
		_art.position = _art_base_pos + Vector2(0.0, -absf(swing) * 2.0)
		_art.scale = _art_base_scale * (1.0 + absf(swing) * 0.04)
	for ingredient_id in _content_nodes.keys():
		var content := _content_nodes[ingredient_id] as Sprite2D
		if content == null or not content.visible:
			continue
		var base: Dictionary = _content_bases[ingredient_id]
		var phase := float(base["phase"])
		content.position = Vector2(base["pos"]) + Vector2(0.0, sin(_time * 16.0 + phase) * 2.5 * _wobble)
		content.rotation = sin(_time * 12.0 + phase) * 0.14 * _wobble
		content.scale = Vector2(base["scale"]) * (1.0 + sin(_time * 14.0 + phase) * 0.05 * _wobble)


func _reset_pose() -> void:
	if _art != null:
		_art.position = _art_base_pos
		_art.scale = _art_base_scale
		_art.rotation = _art_base_rotation
	for ingredient_id in _content_nodes.keys():
		var content := _content_nodes[ingredient_id] as Sprite2D
		if content == null:
			continue
		var base: Dictionary = _content_bases[ingredient_id]
		content.position = Vector2(base["pos"])
		content.scale = Vector2(base["scale"])
		content.rotation = 0.0


func _refresh_contents() -> void:
	var collected: Dictionary = GameState.data.get("collected_ingredients", {})
	var count := 0
	for ingredient_id in _content_nodes.keys():
		var content := _content_nodes[ingredient_id] as Sprite2D
		var found := false
		for pickup_id in collected.keys():
			if String(pickup_id).begins_with("market_") and String(collected[pickup_id]) == String(ingredient_id):
				found = true
				break
		content.visible = found
		if found:
			count += 1
	contents_changed.emit(count)
