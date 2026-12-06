@tool
class_name WoodGrain
extends Control
## Vetas de madera y clavos dibujados sobre un panel liso para que los letreros
## y tablillas parezcan tablones ilustrados.

@export var grain_color := Color(0.56, 0.33, 0.13, 0.22):
	set(value):
		grain_color = value
		queue_redraw()
@export_range(1, 8) var line_count := 3:
	set(value):
		line_count = value
		queue_redraw()
@export var show_nails := true:
	set(value):
		show_nails = value
		queue_redraw()
@export var nail_inset := 14.0:
	set(value):
		nail_inset = value
		queue_redraw()
@export var seed_value := 7:
	set(value):
		seed_value = value
		queue_redraw()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	for index in line_count:
		var y := size.y * (float(index) + 0.5) / float(line_count) + rng.randf_range(-3.0, 3.0)
		var start := rng.randf_range(0.04, 0.22) * size.x
		var finish := size.x - rng.randf_range(0.04, 0.22) * size.x
		var points := PackedVector2Array()
		var amplitude := rng.randf_range(1.0, 2.4)
		var frequency := rng.randf_range(0.012, 0.022)
		var phase := rng.randf() * TAU
		var x := start
		while x <= finish:
			points.append(Vector2(x, y + sin(x * frequency + phase) * amplitude))
			x += 8.0
		if points.size() > 1:
			draw_polyline(points, grain_color, 2.0, true)
	if show_nails:
		for nail_x in [nail_inset, size.x - nail_inset]:
			var center := Vector2(nail_x, size.y * 0.5)
			draw_circle(center, 4.2, Color(0.45, 0.27, 0.11, 0.85), true, -1.0, true)
			draw_circle(center + Vector2(-1.0, -1.0), 1.8, Color(1.0, 0.88, 0.66, 0.9), true, -1.0, true)
