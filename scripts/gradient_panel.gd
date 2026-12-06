@tool
class_name GradientPanel
extends Control
## Panel redondeado con degradado vertical, borde, "grosor" inferior (efecto
## 3D), brillo superior y sombra suave. Se usa para botones ilustrados y
## fondos de tarjeta. `hovered` aclara los colores y `pressed` hunde la cara
## y desplaza a los hijos para simular la pulsación.

@export var top_color := Color("#7cc94a"):
	set(value):
		top_color = value
		queue_redraw()
@export var bottom_color := Color("#3f9a2c"):
	set(value):
		bottom_color = value
		queue_redraw()
@export var border_color := Color("#2f7a22"):
	set(value):
		border_color = value
		queue_redraw()
@export var border_width := 2.0:
	set(value):
		border_width = value
		queue_redraw()
@export var depth := 5.0:
	set(value):
		depth = value
		queue_redraw()
@export var depth_color := Color("#2a6b1e"):
	set(value):
		depth_color = value
		queue_redraw()
@export var corner_radius := 18.0:
	set(value):
		corner_radius = value
		queue_redraw()
@export_range(0.0, 1.0) var gloss := 0.3:
	set(value):
		gloss = value
		queue_redraw()
@export var shadow_color := Color(0.25, 0.15, 0.06, 0.25):
	set(value):
		shadow_color = value
		queue_redraw()
@export var shadow_offset := Vector2(0, 4):
	set(value):
		shadow_offset = value
		queue_redraw()
@export var hovered := false:
	set(value):
		if hovered == value:
			return
		hovered = value
		queue_redraw()
@export var pressed := false:
	set(value):
		if pressed == value:
			return
		pressed = value
		_shift_children(_press_shift() if pressed else -_press_shift())
		queue_redraw()

const CORNER_STEPS := 8


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _press_shift() -> float:
	return roundf(depth * 0.6)


func _shift_children(amount: float) -> void:
	for child in get_children():
		if child is Control:
			(child as Control).position.y += amount


func _draw() -> void:
	var rect := Rect2(Vector2.ZERO, size)
	var radius := minf(corner_radius, minf(size.x, size.y) * 0.5)
	var sink := _press_shift() if pressed else 0.0
	if shadow_color.a > 0.0:
		var soft := Color(shadow_color, shadow_color.a * 0.45)
		_fill(_rounded(rect.grow(2.0).grow_individual(0, 0, 0, -sink * 0.5), radius + 2.0, shadow_offset * (0.5 if pressed else 1.0) + Vector2(0, 2)), soft)
		_fill(_rounded(rect, radius, shadow_offset * (0.5 if pressed else 1.0)), shadow_color)
	if depth > 0.0:
		_fill(_rounded(rect, radius), depth_color)
	var body := Rect2(rect.position + Vector2(0, sink), rect.size - Vector2(0, depth))
	if border_width > 0.0:
		_fill(_rounded(body, radius), border_color)
	var face := body.grow(-border_width)
	var face_radius := maxf(radius - border_width, 1.0)
	var top := _tint(top_color)
	var bottom := _tint(bottom_color)
	var points := _rounded(face, face_radius)
	var colors := PackedColorArray()
	for point in points:
		var t := clampf((point.y - face.position.y) / maxf(face.size.y, 1.0), 0.0, 1.0)
		colors.append(top.lerp(bottom, t))
	draw_polygon(points, colors)
	if gloss > 0.0:
		var shine := Rect2(face.position + Vector2(face_radius * 0.55, face.size.y * 0.08), Vector2(face.size.x - face_radius * 1.1, face.size.y * 0.36))
		_fill(_rounded(shine, shine.size.y * 0.5), Color(1, 1, 1, gloss))


func _tint(color: Color) -> Color:
	return color.lightened(0.1) if hovered else color


func _fill(points: PackedVector2Array, color: Color) -> void:
	if points.size() >= 3:
		draw_colored_polygon(points, color)


func _rounded(rect: Rect2, radius: float, offset := Vector2.ZERO) -> PackedVector2Array:
	var r := clampf(radius, 0.0, minf(rect.size.x, rect.size.y) * 0.5)
	var points := PackedVector2Array()
	var corners := [
		[rect.position + Vector2(rect.size.x - r, r), -PI * 0.5],
		[rect.position + Vector2(rect.size.x - r, rect.size.y - r), 0.0],
		[rect.position + Vector2(r, rect.size.y - r), PI * 0.5],
		[rect.position + Vector2(r, r), PI]
	]
	for corner in corners:
		var center: Vector2 = corner[0]
		var start: float = corner[1]
		for step in CORNER_STEPS + 1:
			var angle := start + PI * 0.5 * float(step) / float(CORNER_STEPS)
			points.append(center + Vector2.from_angle(angle) * r + offset)
	return points
