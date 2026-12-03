class_name PlayerHealthOverlay
extends Node2D

var _acne := 0
var _healthy := 0
var _texture_size := Vector2(160.0, 160.0)
var _time := 0.0


func setup(texture_size: Vector2) -> void:
	if texture_size.x > 1.0 and texture_size.y > 1.0:
		_texture_size = texture_size
	queue_redraw()


func set_state(acne_level: int, healthy_level: int) -> void:
	_acne = acne_level
	_healthy = healthy_level
	queue_redraw()


func _process(delta: float) -> void:
	if _healthy <= 0 and _acne <= 0:
		return
	_time += delta
	queue_redraw()


func _draw() -> void:
	if _healthy > 0:
		_draw_healthy()
	if _acne > 0:
		_draw_acne()


func _draw_healthy() -> void:
	var pulse := 0.55 + 0.45 * sin(_time * 4.2)
	var center := Vector2(0.0, -_texture_size.y * 0.06)
	draw_circle(center, _texture_size.x * 0.31, Color(0.42, 0.82, 0.48, 0.10 + 0.06 * pulse))
	for index in mini(_healthy, 3):
		var x := -_texture_size.x * 0.27 + float(index) * _texture_size.x * 0.27
		var y := -_texture_size.y * 0.42 + sin(_time * 3.4 + float(index) * 1.7) * _texture_size.y * 0.025
		_draw_heart(Vector2(x, y), _texture_size.x * 0.022, Color(0.34, 0.72, 0.44, 0.95))


func _draw_acne() -> void:
	var face_y := -_texture_size.y * 0.16
	var spots := [
		Vector2(-_texture_size.x * 0.09, face_y + _texture_size.y * 0.02),
		Vector2(_texture_size.x * 0.08, face_y + _texture_size.y * 0.01),
		Vector2(-_texture_size.x * 0.02, face_y - _texture_size.y * 0.035),
		Vector2(_texture_size.x * 0.13, face_y - _texture_size.y * 0.045),
		Vector2(-_texture_size.x * 0.13, face_y - _texture_size.y * 0.030)
	]
	for index in mini(_acne, spots.size()):
		var spot: Vector2 = spots[index]
		draw_circle(spot, _texture_size.x * 0.023, Color("#D64B4B"))
		draw_circle(spot + Vector2(-_texture_size.x * 0.007, -_texture_size.y * 0.007), _texture_size.x * 0.008, Color(1.0, 1.0, 1.0, 0.75))


func _draw_heart(center: Vector2, radius: float, color: Color) -> void:
	draw_circle(center + Vector2(-radius * 0.55, -radius * 0.28), radius * 0.62, color)
	draw_circle(center + Vector2(radius * 0.55, -radius * 0.28), radius * 0.62, color)
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(-radius * 1.12, -radius * 0.10),
		center + Vector2(0.0, radius * 1.15),
		center + Vector2(radius * 1.12, -radius * 0.10)
	]), color)
