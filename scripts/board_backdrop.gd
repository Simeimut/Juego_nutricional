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
	_round_rect(Rect2(26.0, 24.0, 1228.0, 680.0), 38.0, Color(0.26, 0.23, 0.16, 0.13))
	_round_rect(Rect2(18.0, 14.0, 1244.0, 688.0), 38.0, Color("#fffaf1"))
	_round_rect(Rect2(28.0, 24.0, 1224.0, 668.0), 32.0, Color("#fdf5e8"))
	_round_rect(Rect2(38.0, 34.0, 1204.0, 648.0), 28.0, Color("#f8f0e2"))


func _draw_garden_table() -> void:
	_round_rect(Rect2(52.0, 100.0, 1176.0, 488.0), 34.0, Color(0.29, 0.36, 0.24, 0.10))
	_round_rect(Rect2(46.0, 92.0, 1188.0, 488.0), 34.0, Color("#e5efd9"))
	_round_rect(Rect2(60.0, 106.0, 1160.0, 460.0), 28.0, Color("#eaf3e0"))

	for index in range(8):
		var x := 92.0 + float(index) * 156.0
		_round_rect(Rect2(x, 112.0, 118.0, 12.0), 6.0, Color("#d8e8c7"))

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
			for index in range(5):
				var soil_x := center.x - 76.0 + float(index) * 38.0
				_round_rect(Rect2(soil_x, center.y - 62.0, 24.0, 122.0), 12.0, Color("#c8a878"))
				_round_rect(Rect2(soil_x + 3.0, center.y - 58.0, 18.0, 114.0), 9.0, Color("#d7b98b"))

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
		{"rect": Rect2(66.0, 116.0, 352.0, 440.0), "color": Color("#f9e4e6"), "accent": Color("#e9868f")},
		{"rect": Rect2(464.0, 116.0, 352.0, 440.0), "color": Color("#e4f0dc"), "accent": Color("#75a96e")},
		{"rect": Rect2(862.0, 116.0, 352.0, 440.0), "color": Color("#f8eccb"), "accent": Color("#d8a548")}
	]
	for zone in zones:
		var rect: Rect2 = zone["rect"]
		var accent: Color = zone["accent"]
		_round_rect(Rect2(rect.position.x + 4.0, rect.position.y + 8.0, rect.size.x, rect.size.y), 30.0, Color(0.28, 0.30, 0.22, 0.09))
		_round_rect(rect, 30.0, zone["color"])
		_round_rect(Rect2(rect.position.x + 12.0, rect.position.y + 12.0, rect.size.x - 24.0, 62.0), 20.0, accent.lightened(0.32))
		for index in range(7):
			var tile_x := rect.position.x + 22.0 + float(index % 4) * 82.0
			var tile_y := rect.position.y + 210.0 + float(index / 4) * 78.0
			_round_rect(Rect2(tile_x, tile_y, 64.0, 50.0), 12.0, Color(1.0, 1.0, 1.0, 0.14))

	for x in [440.0, 838.0]:
		_round_rect(Rect2(x, 170.0, 20.0, 330.0), 10.0, Color("#fff8ea"))
		_round_rect(Rect2(x + 4.0, 180.0, 12.0, 310.0), 6.0, Color("#e7d8bd"))

	for center_x in [242.0, 640.0, 1038.0]:
		_draw_stall_base(center_x)
		_draw_planter(center_x - 140.0, 542.0, Color("#7fbd72"))
		_draw_planter(center_x + 140.0, 542.0, Color("#f0a06e"))

	_draw_path()
	_draw_market_crates()


func _draw_stall_base(center_x: float) -> void:
	_round_rect(Rect2(center_x - 132.0, 386.0, 264.0, 104.0), 22.0, Color(0.36, 0.26, 0.16, 0.13))
	_round_rect(Rect2(center_x - 136.0, 374.0, 272.0, 104.0), 22.0, Color("#c79260"))
	_round_rect(Rect2(center_x - 128.0, 368.0, 256.0, 30.0), 14.0, Color("#efd0a0"))
	_round_rect(Rect2(center_x - 128.0, 458.0, 256.0, 22.0), 10.0, Color("#a87148"))
	for offset in [-98.0, -32.0, 34.0, 100.0]:
		_round_rect(Rect2(center_x + offset - 22.0, 390.0, 44.0, 54.0), 8.0, Color("#d9ad75"))


func _draw_path() -> void:
	_round_rect(Rect2(512.0, 584.0, 256.0, 118.0), 30.0, Color(0.35, 0.30, 0.22, 0.08))
	_round_rect(Rect2(508.0, 578.0, 264.0, 118.0), 30.0, Color("#f1e2c8"))
	for index in range(9):
		var x := 536.0 + float(index % 5) * 52.0
		var y := 600.0 + float(index / 5) * 44.0
		_round_rect(Rect2(x, y, 38.0, 26.0), 10.0, Color("#e2cda9"))


func _draw_market_crates() -> void:
	for center in [Vector2(90.0, 546.0), Vector2(1190.0, 546.0)]:
		_round_rect(Rect2(center.x - 42.0, center.y - 16.0, 84.0, 58.0), 10.0, Color(0.35, 0.26, 0.16, 0.16))
		_round_rect(Rect2(center.x - 46.0, center.y - 24.0, 92.0, 58.0), 10.0, Color("#b98556"))
		_round_rect(Rect2(center.x - 38.0, center.y - 16.0, 76.0, 42.0), 8.0, Color("#d2a370"))


func _draw_planter(x: float, y: float, color: Color) -> void:
	_round_rect(Rect2(x - 26.0, y - 8.0, 52.0, 34.0), 10.0, Color(0.29, 0.28, 0.20, 0.12))
	_round_rect(Rect2(x - 28.0, y - 14.0, 56.0, 34.0), 10.0, Color("#b97858"))
	for index in range(5):
		var leaf_x := x - 18.0 + float(index) * 9.0
		draw_circle(Vector2(leaf_x, y - 22.0 + float(index % 2) * 5.0), 8.0, color)


func _round_rect(rect: Rect2, radius: float, color: Color) -> void:
	var r := minf(minf(radius, rect.size.x * 0.5), rect.size.y * 0.5)
	draw_rect(Rect2(rect.position.x + r, rect.position.y, rect.size.x - 2.0 * r, rect.size.y), color)
	draw_rect(Rect2(rect.position.x, rect.position.y + r, rect.size.x, rect.size.y - 2.0 * r), color)
	draw_circle(Vector2(rect.position.x + r, rect.position.y + r), r, color)
	draw_circle(Vector2(rect.end.x - r, rect.position.y + r), r, color)
	draw_circle(Vector2(rect.position.x + r, rect.end.y - r), r, color)
	draw_circle(Vector2(rect.end.x - r, rect.end.y - r), r, color)
