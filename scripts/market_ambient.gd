extends Node2D

const BOARD := Vector2(1280.0, 720.0)
const LAMP_X := [220.0, 640.0, 1060.0]

var _time := 0.0
var _reduce := false
var _motes: Array = []
var _sparkles: Array = []


func _ready() -> void:
	_reduce = GameState.reduce_motion_enabled()
	var rng := RandomNumberGenerator.new()
	rng.seed = 9137
	for i in 26:
		_motes.append({
			"x": rng.randf_range(40.0, BOARD.x - 40.0),
			"y": rng.randf_range(120.0, BOARD.y - 60.0),
			"speed": rng.randf_range(4.0, 12.0),
			"phase": rng.randf_range(0.0, TAU),
			"radius": rng.randf_range(1.2, 2.8),
			"alpha": rng.randf_range(0.10, 0.26)
		})
	for i in 14:
		_sparkles.append({
			"x": rng.randf_range(60.0, BOARD.x - 60.0),
			"y": rng.randf_range(110.0, 500.0),
			"phase": rng.randf_range(0.0, TAU),
			"speed": rng.randf_range(1.2, 2.6),
			"size": rng.randf_range(2.0, 4.5)
		})
	set_process(not _reduce)
	queue_redraw()


func _process(delta: float) -> void:
	if _reduce:
		return
	_time += delta
	queue_redraw()


func _draw() -> void:
	_draw_light_shafts()
	_draw_lamp_glow()
	_draw_motes()
	_draw_sparkles()


func _draw_light_shafts() -> void:
	for index in range(LAMP_X.size()):
		var x := float(LAMP_X[index])
		var pulse := 0.5 + sin(_time * 0.8 + float(index) * 1.7) * 0.5
		var top := Vector2(x, 104.0)
		var spread := 210.0
		var shaft := PackedVector2Array([
			top + Vector2(-28.0, 0.0),
			top + Vector2(28.0, 0.0),
			top + Vector2(spread, 470.0),
			top + Vector2(-spread, 470.0)
		])
		draw_colored_polygon(shaft, Color(1.0, 0.90, 0.62, 0.035 + pulse * 0.02))
		draw_colored_polygon(PackedVector2Array([
			top + Vector2(-14.0, 0.0),
			top + Vector2(14.0, 0.0),
			top + Vector2(spread * 0.7, 410.0),
			top + Vector2(-spread * 0.7, 410.0)
		]), Color(1.0, 0.94, 0.72, 0.03 + pulse * 0.018))


func _draw_lamp_glow() -> void:
	for index in range(LAMP_X.size()):
		var center := Vector2(float(LAMP_X[index]), 104.0)
		var pulse := 0.5 + sin(_time * 1.6 + float(index) * 2.1) * 0.5
		draw_circle(center, 20.0 + pulse * 6.0, Color(1.0, 0.92, 0.66, 0.06 + pulse * 0.05))
		draw_circle(center, 9.0, Color(1.0, 0.97, 0.82, 0.30 + pulse * 0.20))


func _draw_motes() -> void:
	for mote in _motes:
		var y := fposmod(float(mote["y"]) - _time * float(mote["speed"]), BOARD.y)
		var x := float(mote["x"]) + sin(_time * 0.7 + float(mote["phase"])) * 7.0
		draw_circle(Vector2(x, y), float(mote["radius"]), Color(1.0, 0.96, 0.82, float(mote["alpha"])))


func _draw_sparkles() -> void:
	for sparkle in _sparkles:
		var twinkle := 0.5 + sin(_time * float(sparkle["speed"]) + float(sparkle["phase"])) * 0.5
		if twinkle < 0.25:
			continue
		var center := Vector2(float(sparkle["x"]), float(sparkle["y"]))
		var size := float(sparkle["size"]) * twinkle
		var color := Color(1.0, 0.98, 0.86, 0.18 + twinkle * 0.42)
		draw_line(center + Vector2(-size, 0.0), center + Vector2(size, 0.0), color, 1.6, true)
		draw_line(center + Vector2(0.0, -size), center + Vector2(0.0, size), color, 1.6, true)
