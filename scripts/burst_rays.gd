@tool
class_name BurstRays
extends Control
## Tres trazos de "brillo" que se abren hacia un lado, como los destellos que
## acompañan a la insignia de elegido y al botón principal.

@export var facing_left := true:
	set(value):
		facing_left = value
		queue_redraw()
@export var ray_color := Color("#ffc83a"):
	set(value):
		ray_color = value
		queue_redraw()
@export var outline_color := Color("#ef9a1c"):
	set(value):
		outline_color = value
		queue_redraw()
@export var thickness := 7.0:
	set(value):
		thickness = value
		queue_redraw()
@export var spread_degrees := 95.0:
	set(value):
		spread_degrees = value
		queue_redraw()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var center := Vector2(size.x, size.y * 0.5) if facing_left else Vector2(0.0, size.y * 0.5)
	var base := PI if facing_left else 0.0
	var reach := size.x - thickness
	for index in 3:
		var t := float(index) / 2.0
		var angle := base + deg_to_rad(lerpf(-spread_degrees, spread_degrees, t) * 0.5)
		var dir := Vector2.from_angle(angle)
		var inner_length := reach * (0.42 if index == 1 else 0.5)
		var from := center + dir * inner_length
		var to := center + dir * reach * (1.0 if index == 1 else 0.92)
		_draw_stroke(from, to, thickness + 3.0, outline_color)
		_draw_stroke(from, to, thickness, ray_color)


func _draw_stroke(from: Vector2, to: Vector2, width: float, color: Color) -> void:
	draw_line(from, to, color, width, true)
	draw_circle(from, width * 0.5, color, true, -1.0, true)
	draw_circle(to, width * 0.5, color, true, -1.0, true)
