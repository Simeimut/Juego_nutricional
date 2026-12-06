@tool
class_name LeafSprig
extends Control
## Ramita de hojas dibujada con polígonos (sin texturas) para decorar letreros
## y tablillas. El tallo nace en `origin_ratio` y las hojas se abren en abanico
## alrededor de `direction_degrees`.

@export var origin_ratio := Vector2(0.5, 0.5):
	set(value):
		origin_ratio = value
		queue_redraw()
@export var direction_degrees := 0.0:
	set(value):
		direction_degrees = value
		queue_redraw()
@export var spread_degrees := 70.0:
	set(value):
		spread_degrees = value
		queue_redraw()
@export_range(1, 6) var leaf_count := 3:
	set(value):
		leaf_count = value
		queue_redraw()
@export var leaf_length := 30.0:
	set(value):
		leaf_length = value
		queue_redraw()
@export var leaf_width := 15.0:
	set(value):
		leaf_width = value
		queue_redraw()
@export var leaf_color := Color("#6dbb3c"):
	set(value):
		leaf_color = value
		queue_redraw()
@export var shade_color := Color("#3f8a2a"):
	set(value):
		shade_color = value
		queue_redraw()
@export var outline_color := Color("#2f6b22"):
	set(value):
		outline_color = value
		queue_redraw()

const SEGMENTS := 12


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var origin := size * origin_ratio
	var base := deg_to_rad(direction_degrees)
	var spread := deg_to_rad(spread_degrees)
	for index in leaf_count:
		var t := 0.5 if leaf_count == 1 else float(index) / float(leaf_count - 1)
		var angle := base + lerpf(-spread * 0.5, spread * 0.5, t)
		# La hoja central es un poco más grande para dar volumen al conjunto.
		var center_weight := 1.0 - absf(t - 0.5) * 0.5
		_draw_leaf(origin, angle, leaf_length * center_weight, leaf_width * center_weight)


func _draw_leaf(origin: Vector2, angle: float, length: float, width: float) -> void:
	var dir := Vector2.from_angle(angle)
	var normal := dir.orthogonal()
	var upper := PackedVector2Array()
	var lower := PackedVector2Array()
	for step in SEGMENTS + 1:
		var t := float(step) / float(SEGMENTS)
		var bulge := sin(PI * pow(t, 0.8)) * width * 0.5
		var along := origin + dir * (t * length)
		upper.append(along + normal * bulge)
		lower.append(along - normal * bulge)
	var outline := PackedVector2Array(upper)
	for step in range(SEGMENTS - 1, 0, -1):
		outline.append(lower[step])
	# Mitad iluminada y mitad en sombra, como las hojas ilustradas.
	var light_half := PackedVector2Array(upper)
	light_half.append(origin + dir * length)
	var shade_half := PackedVector2Array()
	for step in SEGMENTS + 1:
		shade_half.append(origin + dir * (float(step) / float(SEGMENTS) * length))
	for step in range(SEGMENTS - 1, 0, -1):
		shade_half.append(lower[step])
	draw_colored_polygon(outline, leaf_color)
	draw_colored_polygon(shade_half, shade_color)
	var closed := PackedVector2Array(outline)
	closed.append(outline[0])
	draw_polyline(closed, outline_color, 1.6, true)
	draw_line(origin, origin + dir * (length * 0.82), outline_color.lerp(leaf_color, 0.35), 1.4, true)
