class_name BoardBackdrop
extends Node2D

@export var mode: String = "garden"

const WIDTH := 1280.0
const HEIGHT := 720.0
const INK_SHADOW := Color(0.22, 0.28, 0.21, 0.12)
const GARDEN_BACKGROUND := preload("res://assets/garden/fondo_huerto_nivel1.jpg")


func _draw() -> void:
	if mode == "garden":
		draw_texture_rect(GARDEN_BACKGROUND, Rect2(0.0, 0.0, WIDTH, HEIGHT), false)
		return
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
	draw_rect(Rect2(0.0, 0.0, WIDTH, HEIGHT), Color("#BEE4A7"))
	_draw_farm_sky()
	draw_rect(Rect2(0.0, 134.0, WIDTH, 586.0), Color("#B9E2A0"))
	_draw_hill(210.0, 196.0, 300.0, 112.0, Color("#A9D98C"))
	_draw_hill(1040.0, 206.0, 360.0, 126.0, Color("#A4D587"))
	_draw_hill(660.0, 176.0, 280.0, 84.0, Color("#B4DF99"))
	_draw_grass_texture()
	_draw_field_bed()
	_draw_farm_path()
	_draw_farm_fences()
	_draw_farm_flowers()


func _draw_farm_sky() -> void:
	draw_rect(Rect2(0.0, 0.0, WIDTH, 150.0), Color("#CDEBF7"))
	draw_rect(Rect2(0.0, 104.0, WIDTH, 46.0), Color("#E5F5E6"))
	draw_circle(Vector2(1128.0, 66.0), 42.0, Color("#FFE7A3"))
	draw_circle(Vector2(1128.0, 66.0), 30.0, Color("#FFD36B"))
	for index in range(8):
		var angle := TAU * float(index) / 8.0
		var start := Vector2(1128.0, 66.0) + Vector2(cos(angle), sin(angle)) * 54.0
		var finish := Vector2(1128.0, 66.0) + Vector2(cos(angle), sin(angle)) * 66.0
		draw_line(start, finish, Color(1.0, 0.86, 0.48, 0.65), 5.0, true)
	_draw_cloud(Vector2(210.0, 54.0), 1.0)
	_draw_cloud(Vector2(620.0, 38.0), 0.82)
	_draw_cloud(Vector2(900.0, 86.0), 0.68)


func _draw_cloud(center: Vector2, size: float) -> void:
	var tint := Color(1.0, 1.0, 1.0, 0.86)
	draw_circle(center + Vector2(-34.0, 8.0) * size, 22.0 * size, tint)
	draw_circle(center + Vector2(-8.0, -8.0) * size, 30.0 * size, tint)
	draw_circle(center + Vector2(28.0, 3.0) * size, 24.0 * size, tint)
	_round_rect(Rect2(center.x - 52.0 * size, center.y + 5.0 * size, 104.0 * size, 22.0 * size), 11.0 * size, tint)


func _draw_hill(center_x: float, base_y: float, radius_x: float, radius_y: float, color: Color) -> void:
	draw_colored_polygon(PackedVector2Array([
		Vector2(center_x - radius_x, base_y),
		Vector2(center_x - radius_x * 0.72, base_y - radius_y * 0.60),
		Vector2(center_x - radius_x * 0.24, base_y - radius_y),
		Vector2(center_x + radius_x * 0.32, base_y - radius_y * 0.88),
		Vector2(center_x + radius_x * 0.78, base_y - radius_y * 0.48),
		Vector2(center_x + radius_x, base_y)
	]), color)


func _draw_grass_texture() -> void:
	for index in range(150):
		var x := float((index * 83 + 37) % 1240) + 20.0
		var y := 154.0 + float((index * 61 + 19) % 542)
		var tint := Color("#9FD185") if index % 3 != 0 else Color("#ADD98F")
		draw_line(Vector2(x, y), Vector2(x - 3.0, y - 7.0), tint, 2.0, true)
		draw_line(Vector2(x, y), Vector2(x + 4.0, y - 5.0), tint, 2.0, true)
	for index in range(42):
		var x := float((index * 137 + 73) % 1220) + 30.0
		var y := 168.0 + float((index * 97 + 29) % 520)
		draw_circle(Vector2(x, y), 2.4, Color(1.0, 1.0, 1.0, 0.24))


func _draw_field_bed() -> void:
	_round_rect(Rect2(356.0, 126.0, 734.0, 456.0), 34.0, Color(0.28, 0.38, 0.22, 0.10))
	_round_rect(Rect2(348.0, 118.0, 738.0, 456.0), 34.0, Color("#D8EFC2"))
	_round_rect(Rect2(360.0, 130.0, 714.0, 432.0), 28.0, Color("#E5F4D3"))
	for row in range(3):
		var y := 200.0 + float(row) * 140.0
		_round_rect(Rect2(374.0, y + 15.0, 686.0, 44.0), 20.0, Color(0.51, 0.68, 0.36, 0.08))


func _draw_farm_path() -> void:
	var path_points := PackedVector2Array([
		Vector2(220.0, 308.0),
		Vector2(226.0, 408.0),
		Vector2(252.0, 500.0),
		Vector2(324.0, 566.0),
		Vector2(448.0, 608.0),
		Vector2(620.0, 624.0),
		Vector2(780.0, 660.0)
	])
	draw_polyline(path_points, Color("#DDBA83"), 84.0, true)
	draw_polyline(path_points, Color("#F2D8A8"), 72.0, true)
	for point in path_points:
		draw_circle(point, 36.0, Color("#F2D8A8"))
	for index in range(20):
		var t := float(index) / 19.0
		var point := _path_point(path_points, t)
		draw_circle(point + Vector2(cos(float(index) * 1.7) * 22.0, sin(float(index) * 1.3) * 15.0), 3.2, Color(0.72, 0.55, 0.32, 0.18))


func _path_point(points: PackedVector2Array, weight: float) -> Vector2:
	var scaled := weight * float(points.size() - 1)
	var index := int(floor(scaled))
	if index >= points.size() - 1:
		return points[points.size() - 1]
	return points[index].lerp(points[index + 1], scaled - float(index))


func _draw_farm_fences() -> void:
	_draw_fence_horizontal(354.0, 1088.0, 132.0)
	_draw_fence_horizontal(354.0, 562.0, 584.0)
	_draw_fence_horizontal(766.0, 1088.0, 584.0)
	_draw_fence_vertical(354.0, 132.0, 584.0)
	_draw_fence_vertical(1088.0, 132.0, 584.0)
	_draw_fence_horizontal(82.0, 286.0, 494.0)
	_draw_fence_vertical(82.0, 494.0, 634.0)


func _draw_fence_horizontal(from_x: float, to_x: float, y: float) -> void:
	var length := to_x - from_x
	var posts := maxi(int(length / 54.0), 1)
	for index in range(posts + 1):
		var x := from_x + length * float(index) / float(posts)
		_round_rect(Rect2(x - 6.0, y - 24.0, 12.0, 48.0), 5.0, Color("#F9EACF"))
		_round_rect(Rect2(x - 4.0, y - 21.0, 8.0, 42.0), 4.0, Color("#FFF6E5"))
		draw_circle(Vector2(x, y - 26.0), 7.0, Color("#F4DFBE"))
	_round_rect(Rect2(from_x, y - 18.0, length, 8.0), 4.0, Color("#F9EACF"))
	_round_rect(Rect2(from_x, y + 4.0, length, 8.0), 4.0, Color("#F9EACF"))
	_round_rect(Rect2(from_x, y - 16.0, length, 4.0), 2.0, Color("#FFF8EA"))


func _draw_fence_vertical(x: float, from_y: float, to_y: float) -> void:
	var length := to_y - from_y
	var posts := maxi(int(length / 54.0), 1)
	for index in range(posts + 1):
		var y := from_y + length * float(index) / float(posts)
		_round_rect(Rect2(x - 6.0, y - 6.0, 12.0, 12.0), 4.0, Color("#F9EACF"))
	_round_rect(Rect2(x - 16.0, from_y, 8.0, length), 4.0, Color("#F9EACF"))
	_round_rect(Rect2(x + 8.0, from_y, 8.0, length), 4.0, Color("#F9EACF"))
	_round_rect(Rect2(x - 14.0, from_y, 4.0, length), 2.0, Color("#FFF8EA"))


func _draw_farm_flowers() -> void:
	var patches := [
		Vector2(84.0, 584.0), Vector2(132.0, 602.0), Vector2(1120.0, 492.0),
		Vector2(1168.0, 558.0), Vector2(298.0, 96.0), Vector2(976.0, 98.0),
		Vector2(70.0, 232.0), Vector2(1206.0, 316.0)
	]
	for patch_index in range(patches.size()):
		var center: Vector2 = patches[patch_index]
		for index in range(5):
			var offset := Vector2(float((index * 19 + patch_index * 7) % 42) - 21.0, float((index * 11) % 20) - 10.0)
			var position := center + offset
			draw_line(position, position + Vector2(0.0, 10.0), Color("#79B56A"), 2.0, true)
			var tint: Color = [Color("#F4A6B8"), Color("#FFD36B"), Color("#B9D8F2")][(index + patch_index) % 3]
			draw_circle(position, 4.4, tint)
			draw_circle(position, 1.7, Color("#FFF5C9"))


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
