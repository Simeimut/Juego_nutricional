class_name Interactable
extends Area2D

signal interacted(actor: Node2D)

@export var prompt_text: String = "Usar"
@export var max_distance: float = 135.0

var _collision_shape: CollisionShape2D


func _ready() -> void:
	add_to_group("interactable")
	monitoring = false
	monitorable = false
	_collision_shape = get_node_or_null("CollisionShape2D") as CollisionShape2D


func get_prompt() -> String:
	return prompt_text


func can_interact(actor: Node2D) -> bool:
	if not is_visible_in_tree() or actor == null:
		return false
	if global_position.distance_to(actor.global_position) > max_distance:
		return false
	return get_prompt() != ""


func set_highlight(active: bool) -> void:
	modulate = Color(1.0, 1.0, 0.80) if active else Color.WHITE


func contains_point(world_position: Vector2) -> bool:
	if _collision_shape == null or _collision_shape.shape == null:
		return false
	var local_position := _collision_shape.global_transform.affine_inverse() * world_position
	var shape := _collision_shape.shape
	if shape is RectangleShape2D:
		var rectangle := shape as RectangleShape2D
		return Rect2(-rectangle.size * 0.5, rectangle.size).has_point(local_position)
	if shape is CircleShape2D:
		var circle := shape as CircleShape2D
		return local_position.length() <= circle.radius
	return false


func interact(actor: Node2D) -> void:
	interacted.emit(actor)
