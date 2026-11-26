class_name BoardBackdrop
extends Node2D

@export var mode: String = "garden"

const WIDTH := 1280.0
const HEIGHT := 720.0
const INK_SHADOW := Color(0.22, 0.28, 0.21, 0.12)


func _draw() -> void:
	draw_rect(Rect2(0.0, 0.0, WIDTH, HEIGHT), Color("#f5eddf"))
	_draw_grain()
	_draw_board_shell()
	if mode == "market":
		_draw_market_plaza()
	else:
		_draw_garden_table()


func _draw_grain() -> void:
	for index in range(110):
		var x := float((index * 137 + 41) % int(WIDTH))
		var y := float((index * 89 + 23) % int(HEIGHT))
		var radius := 0.8 + float(index % 4) * 0.35
		draw_circle(Vector2(x, y), radius, Color(0.55, 0.48, 0.34, 0.045))


func _draw_board_shell() -> void:
	var shadow := Rect2(26.0, 24.0, 1228.0, 680.0)
	_round_rect(shadow, 38.0, Color(0.26, 0.23, 0.16, 0.13))
	var board := Rect2(18.0, 14.0, 1244.0, 688.0)
	_round_rect(board, 38.0, Color("#fffaf1"))
	_round_rect(Rect2(28.0, 24.0, 1224.0, 668.0), 32.0, Color("#fdf5e8"))
	_round_rect(Rect2(38.0, 34.0, 1204.0, 648.0), 28.0, Color("#f8f0e2"))


func _draw_garden_table() -> void:
	_round_rect(Rect2(52.0, 100.0, 1176.0, 488.0), 34.0, Color(0.29, 0.36, 0.24, 0.10))
	_round_rect(Rect2(46.0, 92.0, 1188.0, 488.0), 34.0, Color("#e5efd9"))
	_round_rect(Rect2(60.0, 106.0, 1160.0, 460.0), 28.0, Color("#eaf3e0"))

	_round_rect(Rect2(118.0, 344.0, 1044.0, 72.0), 34.0, Color(0.42, 0.32, 0.19, 0.10))
	_round_rect(Rect2(112.0, 336.0, 1044.0, 72.0), 34.0, Color("#f5e5c3"))
	for index in range(13):
		var x := 178.0 + float(index) * 76.0
		draw_circle(Vector2(x, 372.0), 11.0, Color("#efd7a8"))
		draw_circle(Vector2(x - 2.0, 369.0), 6.0, Color("#f8e9c9"))

	for column in range(3):
		for row in range(2):
			var center := Vector2(380.0 + float(column) * 260.0, 254.0 + float(row) * 236.0)
			var tint := Color("#dce9cb") if (column + row) % 2 == 0 else Color("#d5e6c5")
			_round_rect(Rect2(center.x - 112.0, center.y - 92.0, 224.0, 184.0), 26.0, Color(0.28, 0.35, 0.23, 0.07))
			_round_rect(Rect2(center.x - 108.0, center.y - 98.0, 216.0, 184.0), 26.0, tint)

	for index in range(14):
		var x := 76.0 + float(index % 7) * 30.0
		var y := 606.0 + float(index / 7) * 26.0
		draw_circle(Vector2(x, y), 3.0, Color("#b8d4a8"))
	for index in range(10):
		var x := 1050.0 + float(index % 5) * 38.0
		var y := 606.0 + float(index / 5) * 28.0
		draw_circle(Vector2(x, y), 3.5, Color("#f1c5cd"))


func _draw_market_plaza() -> void:
	_round_rect(Rect2(46.0, 100.0, 1188.0, 490.0), 34.0, Color(0.29, 0.31, 0.24, 0.09))
	_round_rect(Rect2(42.0, 94.0, 1196.0, 490.0), 34.0, Color("#f7efd9"))

	var zones := [
		{"rect": Rect2(66.0, 116.0, 352.0, 440.0), "color": Color("#f9e4e6")},
		{"rect": Rect2(464.0, 116.0, 352.0, 440.0), "color": Color("#e4f0dc")},
		{"rect": Rect2(862.0, 116.0, 352.0, 440.0), "color": Color("#f8eccb")}
	]
	for zone in zones:
		var rect: Rect2 = zone["rect"]
		_round_rect(Rect2(rect.position.x + 4.0, rect.position.y + 8.0, rect.size.x, rect.size.y), 30.0, Color(0.28, 0.30, 0.22, 0.09))
		_round_rect(rect, 30.0, zone["color"])

	for x in [440.0, 838.0]:
		_round_rect(Rect2(x, 170.0, 20.0, 330.0), 10.0, Color("#fff8ea"))
	for center_x in [242.0, 640.0, 1038.0]:
		_round_rect(Rect2(center_x - 122.0, 394.0, 244.0, 94.0), 20.0, Color(0.36, 0.26, 0.16, 0.11))
		_round_rect(Rect2(center_x - 126.0, 384.0, 252.0, 94.0), 20.0, Color("#e0b989"))
		_round_rect(Rect2(center_x - 118.0, 374.0, 236.0, 22.0), 10.0, Color("#f2d6a6"))


func _round_rect(rect: Rect2, radius: float, color: Color) -> void:
	var r := minf(minf(radius, rect.size.x * 0.5), rect.size.y * 0.5)
	draw_rect(Rect2(rect.position.x + r, rect.position.y, rect.size.x - 2.0 * r, rect.size.y), color)
	draw_rect(Rect2(rect.position.x, rect.position.y + r, rect.size.x, rect.size.y - 2.0 * r), color)
	draw_circle(Vector2(rect.position.x + r, rect.position.y + r), r, color)
	draw_circle(Vector2(rect.end.x - r, rect.position.y + r), r, color)
	draw_circle(Vector2(rect.position.x + r, rect.end.y - r), r, color)
	draw_circle(Vector2(rect.end.x - r, rect.end.y - r), r, color)
