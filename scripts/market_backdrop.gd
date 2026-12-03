extends Node2D

const WIDTH := 1280.0
const HEIGHT := 720.0
const INK := Color("#5A4332")
const WOOD := Color("#C78B56")
const WOOD_LIGHT := Color("#E8B77E")
const WOOD_DARK := Color("#9B643F")

var _reduce := false
var _time := 0.0


func _ready() -> void:
	_reduce = GameState.reduce_motion_enabled()
	set_process(not _reduce)
	queue_redraw()


func _process(delta: float) -> void:
	if _reduce:
		return
	_time += delta
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(0.0, 0.0, WIDTH, HEIGHT), Color("#F6E8D2"))
	_draw_sky()
	_draw_wall()
	_draw_floor()
	_draw_shopfronts()
	_draw_bakery_case()
	_draw_planters()
	_draw_string_lights()


func _draw_sky() -> void:
	draw_rect(Rect2(0.0, 0.0, WIDTH, 92.0), Color("#CDEBF7"))
	draw_rect(Rect2(0.0, 64.0, WIDTH, 28.0), Color("#E7F6EA"))
	draw_circle(Vector2(1146.0, 54.0), 30.0, Color("#FFE7A3"))
	draw_circle(Vector2(1146.0, 54.0), 21.0, Color("#FFD36B"))
	_draw_cloud(Vector2(164.0, 46.0), 0.8)
	_draw_cloud(Vector2(562.0, 38.0), 0.66)
	_draw_cloud(Vector2(842.0, 56.0), 0.54)


func _draw_cloud(center: Vector2, size: float) -> void:
	var tint := Color(1.0, 1.0, 1.0, 0.84)
	draw_circle(center + Vector2(-26.0, 6.0) * size, 18.0 * size, tint)
	draw_circle(center + Vector2(-4.0, -8.0) * size, 23.0 * size, tint)
	draw_circle(center + Vector2(24.0, 3.0) * size, 17.0 * size, tint)
	_round_rect(Rect2(center.x - 42.0 * size, center.y + 4.0 * size, 84.0 * size, 18.0 * size), 9.0 * size, tint)


func _draw_wall() -> void:
	draw_rect(Rect2(0.0, 92.0, WIDTH, 470.0), Color("#F8EAD6"))
	draw_rect(Rect2(0.0, 146.0, WIDTH, 414.0), Color("#F5E3CA"))
	for index in range(40):
		var x := float(index) * 34.0
		draw_rect(Rect2(x, 146.0, 12.0, 414.0), Color(1.0, 0.98, 0.92, 0.12))
	draw_rect(Rect2(0.0, 538.0, WIDTH, 24.0), Color("#D5AF83"))
	draw_rect(Rect2(0.0, 562.0, WIDTH, 8.0), Color("#F4D9B3"))
	for index in range(7):
		var x := 54.0 + float(index) * 194.0
		_round_rect(Rect2(x, 92.0, 126.0, 54.0), 14.0, Color(1.0, 0.96, 0.88, 0.45))
		draw_line(Vector2(x + 18.0, 104.0), Vector2(x + 108.0, 104.0), Color(0.70, 0.49, 0.31, 0.28), 2.0)


func _draw_floor() -> void:
	draw_rect(Rect2(0.0, 562.0, WIDTH, HEIGHT - 562.0), Color("#DDB88B"))
	for row in range(4):
		for column in range(17):
			var x := float(column) * 82.0 - (40.0 if row % 2 == 1 else 0.0)
			var y := 566.0 + float(row) * 39.0
			_round_rect(Rect2(x + 2.0, y + 2.0, 72.0, 30.0), 8.0, Color(1.0, 0.95, 0.86, 0.13))
			draw_line(Vector2(x, y + 35.0), Vector2(x + 78.0, y + 35.0), Color(0.58, 0.38, 0.22, 0.15), 2.0)
	_round_rect(Rect2(506.0, 586.0, 268.0, 132.0), 32.0, Color(0.40, 0.30, 0.19, 0.10))
	_round_rect(Rect2(498.0, 578.0, 284.0, 134.0), 32.0, Color("#F1DDBB"))
	for index in range(8):
		var x := 526.0 + float(index % 4) * 58.0
		var y := 604.0 + float(index / 4) * 48.0
		_round_rect(Rect2(x, y, 42.0, 32.0), 10.0, Color("#E1C79F"))


func _draw_shopfronts() -> void:
	var zones := [
		{"rect": Rect2(26.0, 150.0, 303.0, 402.0), "fill": Color("#F9E0E4"), "accent": Color("#E98692"), "stripe": Color("#FFF3E8")},
		{"rect": Rect2(337.0, 150.0, 303.0, 402.0), "fill": Color("#E2F0DC"), "accent": Color("#76A96D"), "stripe": Color("#FFF3E8")},
		{"rect": Rect2(648.0, 150.0, 303.0, 402.0), "fill": Color("#F8EAC7"), "accent": Color("#D5A244"), "stripe": Color("#FFF3E8")},
		{"rect": Rect2(959.0, 150.0, 295.0, 402.0), "fill": Color("#DDECF4"), "accent": Color("#6D9DBA"), "stripe": Color("#FFF3E8")}
	]
	for zone in zones:
		var rect: Rect2 = zone["rect"]
		var fill: Color = zone["fill"]
		var accent: Color = zone["accent"]
		var stripe: Color = zone["stripe"]
		_round_rect(Rect2(rect.position.x + 4.0, rect.position.y + 8.0, rect.size.x, rect.size.y), 28.0, Color(0.35, 0.27, 0.18, 0.12))
		_round_rect(rect, 28.0, fill)
		_round_rect(Rect2(rect.position.x + 8.0, rect.position.y + 8.0, rect.size.x - 16.0, rect.size.y - 16.0), 22.0, Color(1.0, 0.98, 0.94, 0.33))
		_draw_awning(rect, accent, stripe)
		_draw_zone_shelf(rect, accent)
		if rect.position.x > 900.0:
			_round_rect(Rect2(984.0, 240.0, 272.0, 38.0), 15.0, accent.darkened(0.08))
			_round_rect(Rect2(988.0, 243.0, 264.0, 32.0), 13.0, Color("#FFF9ED"))

		_round_rect(Rect2(rect.position.x + 22.0, 512.0, rect.size.x - 44.0, 28.0), 12.0, Color(0.38, 0.27, 0.18, 0.16))
		_round_rect(Rect2(rect.position.x + 18.0, 504.0, rect.size.x - 36.0, 28.0), 12.0, WOOD)
		_round_rect(Rect2(rect.position.x + 26.0, 508.0, rect.size.x - 52.0, 10.0), 5.0, WOOD_LIGHT)
		for offset in [52.0, 104.0, 196.0, 248.0]:
			if offset >= rect.size.x - 34.0:
				continue
			_round_rect(Rect2(rect.position.x + offset, 502.0, 8.0, 34.0), 3.0, Color("#8C5A3C"))


func _draw_awning(rect: Rect2, accent: Color, stripe: Color) -> void:
	var top := rect.position.y + 14.0
	draw_rect(Rect2(rect.position.x + 10.0, top, rect.size.x - 20.0, 8.0), Color(0.38, 0.27, 0.18, 0.18))
	var awning_top := top + 6.0
	var awning_height := 60.0
	for index in range(9):
		var x := rect.position.x + 12.0 + float(index) * (rect.size.x - 24.0) / 9.0
		draw_rect(Rect2(x, awning_top, (rect.size.x - 24.0) / 9.0 + 1.0, awning_height), accent if index % 2 == 0 else stripe)
	_round_rect(Rect2(rect.position.x + 8.0, awning_top + awning_height - 9.0, rect.size.x - 16.0, 20.0), 9.0, Color("#FFF9ED"))
	for index in range(12):
		var x := rect.position.x + 18.0 + float(index) * (rect.size.x - 36.0) / 11.0
		draw_circle(Vector2(x, awning_top + awning_height + 15.0), 6.0, accent if index % 2 == 0 else stripe)
	draw_line(Vector2(rect.position.x + 20.0, awning_top + 2.0), Vector2(rect.position.x + rect.size.x - 20.0, awning_top + 2.0), Color(1.0, 1.0, 1.0, 0.35), 3.0, true)


func _draw_zone_shelf(rect: Rect2, accent: Color) -> void:
	var shelf_y := rect.position.y + 92.0
	_round_rect(Rect2(rect.position.x + 24.0, shelf_y, rect.size.x - 48.0, 14.0), 7.0, WOOD)
	_round_rect(Rect2(rect.position.x + 30.0, shelf_y + 14.0, rect.size.x - 60.0, 6.0), 3.0, Color("#E8B77E"))
	_round_rect(Rect2(rect.position.x + 32.0, shelf_y + 32.0, rect.size.x - 64.0, 12.0), 6.0, Color(0.70, 0.50, 0.32, 0.22))
	for index in range(3):
		var x := rect.position.x + 52.0 + float(index) * 84.0
		_round_rect(Rect2(x, shelf_y - 34.0, 48.0, 38.0), 9.0, Color(1.0, 0.98, 0.94, 0.75))
		draw_circle(Vector2(x + 24.0, shelf_y - 17.0), 9.0, accent.lightened(0.22))
	_round_rect(Rect2(rect.position.x + 44.0, shelf_y + 50.0, rect.size.x - 88.0, 46.0), 12.0, Color(1.0, 1.0, 1.0, 0.18))
	for index in range(4):
		var x := rect.position.x + 60.0 + float(index) * 55.0
		_round_rect(Rect2(x, shelf_y + 60.0, 34.0, 26.0), 7.0, accent.lightened(0.52))
		draw_circle(Vector2(x + 17.0, shelf_y + 73.0), 5.0, Color(1.0, 0.99, 0.94, 0.72))


func _draw_bakery_case() -> void:
	var case_rect := Rect2(1008.0, 284.0, 224.0, 168.0)
	_round_rect(Rect2(case_rect.position.x + 5.0, case_rect.position.y + 7.0, case_rect.size.x, case_rect.size.y), 22.0, Color(0.36, 0.27, 0.18, 0.14))
	_round_rect(case_rect, 22.0, Color("#B98556"))
	_round_rect(Rect2(1016.0, 292.0, 208.0, 128.0), 16.0, Color(0.86, 0.94, 0.95, 0.72))
	_round_rect(Rect2(1022.0, 298.0, 196.0, 114.0), 13.0, Color(1.0, 0.99, 0.95, 0.32))
	for index in range(2):
		var y := 326.0 + float(index) * 58.0
		_round_rect(Rect2(1022.0, y, 196.0, 9.0), 4.0, Color(1.0, 0.98, 0.93, 0.78))
		for item in range(4):
			var x := 1034.0 + float(item) * 46.0
			var tint: Color = [Color("#F7D9B8"), Color("#EAB66E"), Color("#F3A6B8"), Color("#F6C95F")][(item + index) % 4]
			_round_rect(Rect2(x, y - 28.0, 34.0, 28.0), 9.0, tint)
			draw_circle(Vector2(x + 17.0, y - 31.0), 5.0, Color("#FFF3DC"))
	_round_rect(Rect2(1004.0, 444.0, 232.0, 22.0), 10.0, Color("#8C5A3C"))
	_round_rect(Rect2(1010.0, 448.0, 220.0, 8.0), 4.0, Color("#D2A370"))
	draw_line(Vector2(1118.0, 448.0), Vector2(1118.0, 284.0), Color(1.0, 1.0, 1.0, 0.30), 4.0, true)


func _draw_planters() -> void:
	var centers: Array[Vector2] = [Vector2(128.0, 548.0), Vector2(1148.0, 548.0)]
	for center in centers:
		_round_rect(Rect2(center.x - 44.0, center.y - 8.0, 88.0, 34.0), 11.0, Color("#B97858"))
		_round_rect(Rect2(center.x - 38.0, center.y - 4.0, 76.0, 24.0), 8.0, Color("#D58F69"))
		for index in range(6):
			var x := center.x - 28.0 + float(index) * 11.0
			var y := center.y - 22.0 - float(index % 2) * 8.0
			draw_circle(Vector2(x, y), 8.0, [Color("#7FBD72"), Color("#94CB84"), Color("#6DAE65")][index % 3])
	for index in range(18):
		var x := float((index * 137 + 63) % 1210) + 34.0
		var y := 570.0 + float((index * 79 + 19) % 120)
		draw_circle(Vector2(x, y), 2.0, Color(1.0, 0.96, 0.84, 0.28))


func _draw_string_lights() -> void:
	var points := PackedVector2Array()
	for index in range(13):
		var x := 10.0 + float(index) * 105.0
		var y := 92.0 + sin(float(index) * 1.1) * 13.0
		points.append(Vector2(x, y))
	draw_polyline(points, Color(0.37, 0.27, 0.19, 0.56), 2.0, true)
	for index in range(1, 12):
		var point := points[index]
		var glow := 0.05 + sin(_time * 1.6 + float(index)) * 0.018
		draw_circle(point + Vector2(0.0, 7.0), 17.0, Color(1.0, 0.91, 0.61, glow))
		draw_circle(point + Vector2(0.0, 7.0), 5.0, Color("#FFE7A3"))
	for index in range(7):
		var x := 72.0 + float(index) * 182.0
		draw_line(Vector2(x, 146.0), Vector2(x, 164.0), Color(0.42, 0.30, 0.20, 0.38), 2.0)
		draw_colored_polygon(PackedVector2Array([
			Vector2(x - 19.0, 164.0), Vector2(x + 19.0, 164.0), Vector2(x + 12.0, 190.0), Vector2(x - 12.0, 190.0)
		]), [Color("#E98692"), Color("#76A96D"), Color("#D5A244"), Color("#6D9DBA")][index % 4])


func _round_rect(rect: Rect2, radius: float, color: Color) -> void:
	var r := minf(minf(radius, rect.size.x * 0.5), rect.size.y * 0.5)
	draw_rect(Rect2(rect.position.x + r, rect.position.y, rect.size.x - 2.0 * r, rect.size.y), color)
	draw_rect(Rect2(rect.position.x, rect.position.y + r, rect.size.x, rect.size.y - 2.0 * r), color)
	draw_circle(Vector2(rect.position.x + r, rect.position.y + r), r, color)
	draw_circle(Vector2(rect.end.x - r, rect.position.y + r), r, color)
	draw_circle(Vector2(rect.position.x + r, rect.end.y - r), r, color)
	draw_circle(Vector2(rect.end.x - r, rect.end.y - r), r, color)
