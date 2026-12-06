extends Node2D

const BOARD := Vector2(1280.0, 720.0)

var _time := 0.0
var _reduce := false
var _motes: Array = []


func _ready() -> void:
	_reduce = GameState.reduce_motion_enabled()
	var rng := RandomNumberGenerator.new()
	rng.seed = 9137
	for i in 18:
		_motes.append({
			"x": rng.randf_range(40.0, BOARD.x - 40.0),
			"y": rng.randf_range(120.0, BOARD.y - 80.0),
			"speed": rng.randf_range(3.0, 8.0),
			"phase": rng.randf_range(0.0, TAU),
			"radius": rng.randf_range(1.0, 2.2),
			"alpha": rng.randf_range(0.05, 0.14)
		})
	set_process(not _reduce)
	queue_redraw()


func _process(delta: float) -> void:
	if _reduce:
		return
	_time += delta
	queue_redraw()


func _draw() -> void:
	for mote in _motes:
		var y := fposmod(float(mote["y"]) - _time * float(mote["speed"]), BOARD.y)
		var x := float(mote["x"]) + sin(_time * 0.5 + float(mote["phase"])) * 5.0
		draw_circle(Vector2(x, y), float(mote["radius"]), Color(1.0, 0.98, 0.90, float(mote["alpha"])))
