extends Node2D

const BOARD := Vector2(1280.0, 720.0)

var _time := 0.0
var _parallax := Vector2.ZERO
var _reduce := false
var _clouds: Array = []
var _birds: Array = []
var _dust: Array = []


func _ready() -> void:
	_reduce = GameState.reduce_motion_enabled()
	var rng := RandomNumberGenerator.new()
	rng.seed = 7241
	for i in 5:
		_clouds.append({
			"x": rng.randf_range(0.0, BOARD.x),
			"y": rng.randf_range(64.0, 150.0),
			"s": rng.randf_range(0.7, 1.3),
			"speed": rng.randf_range(3.0, 8.0),
			"depth": rng.randf_range(0.35, 0.8),
			"alpha": rng.randf_range(0.07, 0.13)
		})
	for i in 3:
		_birds.append({
			"x": rng.randf_range(0.0, BOARD.x),
			"y": rng.randf_range(120.0, 220.0),
			"speed": rng.randf_range(14.0, 24.0),
			"depth": rng.randf_range(0.5, 0.9),
			"phase": rng.randf_range(0.0, TAU)
		})
	for i in 20:
		_dust.append({
			"x": rng.randf_range(0.0, BOARD.x),
			"y": rng.randf_range(0.0, BOARD.y),
			"speed": rng.randf_range(5.0, 14.0),
			"depth": rng.randf_range(0.3, 1.0),
			"phase": rng.randf_range(0.0, TAU),
			"radius": rng.randf_range(1.2, 2.6)
		})
	set_process(not _reduce)
	queue_redraw()


func _process(delta: float) -> void:
	if _reduce:
		return
	_time += delta
	var mouse := get_global_mouse_position()
	var target := Vector2(
		clampf(mouse.x / BOARD.x - 0.5, -0.5, 0.5),
		clampf(mouse.y / BOARD.y - 0.5, -0.5, 0.5)
	) * Vector2(-26.0, -14.0)
	_parallax = _parallax.lerp(target, minf(delta * 2.6, 1.0))
	queue_redraw()


func _draw() -> void:
	var offset := _parallax
	_draw_sun(offset)
	for cloud in _clouds:
		var scale: float = cloud["s"]
		var x := fposmod(float(cloud["x"]) + _time * float(cloud["speed"]) + offset.x * float(cloud["depth"]), BOARD.x + 260.0) - 130.0
		_draw_cloud(Vector2(x, float(cloud["y"]) + offset.y * float(cloud["depth"])), scale, float(cloud["alpha"]))
	for bird in _birds:
		var bx := fposmod(float(bird["x"]) + _time * float(bird["speed"]) + offset.x * float(bird["depth"]), BOARD.x + 200.0) - 100.0
		var by := float(bird["y"]) + sin(_time * 0.9 + float(bird["phase"])) * 8.0
		_draw_bird(Vector2(bx, by) + offset * float(bird["depth"]), float(bird["phase"]))
	_draw_bunting(offset)
	_draw_dust(offset)


func _draw_sun(offset: Vector2) -> void:
	var center := Vector2(1088.0, 118.0) + offset * 0.6
	draw_circle(center, 92.0, Color(1.0, 0.86, 0.55, 0.055))
	draw_circle(center, 64.0, Color(1.0, 0.86, 0.55, 0.07))
	draw_circle(center, 40.0, Color(1.0, 0.9, 0.62, 0.10))


func _draw_cloud(center: Vector2, scale: float, alpha: float) -> void:
	var color := Color(1.0, 1.0, 1.0, alpha)
	draw_circle(center + Vector2(-24.0, -4.0) * scale, 23.0 * scale, color)
	draw_circle(center + Vector2(2.0, -16.0) * scale, 29.0 * scale, color)
	draw_circle(center + Vector2(30.0, -2.0) * scale, 21.0 * scale, color)
	draw_circle(center + Vector2(0.0, 8.0) * scale, 23.0 * scale, color)


func _draw_bird(center: Vector2, phase: float) -> void:
	var flap := sin(_time * 6.5 + phase) * 5.0
	var color := Color(0.28, 0.30, 0.26, 0.45)
	var wings := PackedVector2Array([
		center + Vector2(-11.0, flap),
		center + Vector2(-5.0, -2.0),
		center,
		center + Vector2(5.0, -2.0),
		center + Vector2(11.0, flap)
	])
	draw_polyline(wings, color, 2.0, true)


func _draw_bunting(offset: Vector2) -> void:
	var colors := [Color("#E8836F"), Color("#8DB36A"), Color("#F4D35E")]
	var rope := Color(0.36, 0.28, 0.20, 0.55)
	for i in 9:
		var a := Vector2(20.0 + i * 140.0, 92.0) + offset
		var b := Vector2(20.0 + (i + 1) * 140.0, 92.0) + offset
		var mid := (a + b) * 0.5 + Vector2(0.0, 20.0)
		draw_polyline(PackedVector2Array([a, mid, b]), rope, 2.0, true)
		var sway := sin(_time * 1.5 + i * 0.9) * 6.0
		var flag := PackedVector2Array([
			mid + Vector2(-24.0, 2.0),
			mid + Vector2(24.0, 2.0),
			mid + Vector2(sway, 36.0)
		])
		draw_colored_polygon(flag, colors[i % colors.size()])


func _draw_dust(offset: Vector2) -> void:
	for mote in _dust:
		var y := fposmod(float(mote["y"]) - _time * float(mote["speed"]) + offset.y * float(mote["depth"]), BOARD.y)
		var x := float(mote["x"]) + sin(_time * 0.8 + float(mote["phase"])) * 6.0 + offset.x * float(mote["depth"])
		draw_circle(Vector2(x, y), float(mote["radius"]), Color(1.0, 0.95, 0.8, 0.12))
