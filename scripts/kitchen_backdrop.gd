extends Node2D

const WIDTH := 1280.0
const HEIGHT := 720.0
const WALL := Color("#F7E5CF")
const WALL_LIGHT := Color("#FFF3E2")
const WALL_DARK := Color("#EAD4B8")
const TILE := Color("#DCEBE4")
const TILE_LINE := Color("#C8DDD4")
const WOOD := Color("#C78B56")
const WOOD_LIGHT := Color("#E8B77E")
const WOOD_DARK := Color("#9B643F")
const INK := Color("#5A4332")
const STEAM := Color(1.0, 0.99, 0.94, 0.28)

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
	draw_rect(Rect2(0.0, 0.0, WIDTH, HEIGHT), WALL)
	_draw_wall()
	_draw_window()
	_draw_shelves()
	_draw_tiles()
	_draw_floor()
	_draw_counter()
	_draw_stove()
	_draw_pantry()
	_draw_plants()
	_draw_lights()
	if not _reduce:
		_draw_steam()


func _draw_wall() -> void:
	draw_rect(Rect2(0.0, 0.0, WIDTH, 68.0), Color("#EAD7BE"))
	for index in range(62):
		var x := float(index) * 22.0
		draw_rect(Rect2(x, 68.0, 9.0, 236.0), Color(1.0, 0.98, 0.92, 0.10))
	draw_rect(Rect2(0.0, 304.0, WIDTH, 14.0), Color("#D7B995"))
	draw_rect(Rect2(0.0, 318.0, WIDTH, 8.0), Color(1.0, 0.98, 0.92, 0.34))
	_round_rect(Rect2(250.0, 206.0, 420.0, 86.0), 30.0, Color(1.0, 0.96, 0.88, 0.34))


func _draw_window() -> void:
	var frame := Rect2(42.0, 82.0, 198.0, 142.0)
	_round_rect(Rect2(frame.position.x + 5.0, frame.position.y + 8.0, frame.size.x, frame.size.y), 20.0, Color(0.30, 0.23, 0.16, 0.13))
	_round_rect(frame, 20.0, Color("#FFF7E9"))
	_round_rect(Rect2(frame.position.x + 10.0, frame.position.y + 10.0, frame.size.x - 20.0, frame.size.y - 20.0), 14.0, Color("#CDEBF7"))
	draw_rect(Rect2(frame.position.x + 10.0, frame.position.y + 104.0, frame.size.x - 20.0, 28.0), Color("#DDEFC9"))
	draw_circle(Vector2(182.0, 128.0), 20.0, Color("#FFE7A3"))
	draw_circle(Vector2(182.0, 128.0), 13.0, Color("#FFD36B"))
	draw_circle(Vector2(94.0, 122.0), 18.0, Color(1.0, 1.0, 1.0, 0.76))
	draw_circle(Vector2(113.0, 116.0), 16.0, Color(1.0, 1.0, 1.0, 0.76))
	draw_circle(Vector2(78.0, 128.0), 12.0, Color(1.0, 1.0, 1.0, 0.76))
	draw_rect(Rect2(frame.position.x + 106.0, frame.position.y + 10.0, 7.0, frame.size.y - 20.0), Color("#FFF7E9"))
	draw_rect(Rect2(frame.position.x + 10.0, frame.position.y + 66.0, frame.size.x - 20.0, 7.0), Color("#FFF7E9"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(28.0, 82.0), Vector2(58.0, 66.0), Vector2(58.0, 232.0), Vector2(28.0, 252.0)
	]), Color("#F4B8BE"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(254.0, 82.0), Vector2(224.0, 66.0), Vector2(224.0, 232.0), Vector2(254.0, 252.0)
	]), Color("#F4B8BE"))
	for index in range(5):
		var y := 92.0 + float(index) * 31.0
		draw_circle(Vector2(43.0, y), 4.0, Color(1.0, 1.0, 1.0, 0.35))
		draw_circle(Vector2(239.0, y), 4.0, Color(1.0, 1.0, 1.0, 0.35))


func _draw_shelves() -> void:
	_round_rect(Rect2(914.0, 102.0, 326.0, 20.0), 10.0, Color("#A96F46"))
	_round_rect(Rect2(926.0, 122.0, 302.0, 8.0), 4.0, Color("#C58A5C"))
	_round_rect(Rect2(948.0, 76.0, 84.0, 34.0), 10.0, Color("#F4B8BE"))
	_round_rect(Rect2(1050.0, 80.0, 58.0, 30.0), 10.0, Color("#B8D8B0"))
	_round_rect(Rect2(1124.0, 74.0, 76.0, 36.0), 10.0, Color("#F4D98A"))
	for index in range(7):
		var x := 950.0 + float(index) * 38.0
		var jar := Rect2(x, 130.0, 24.0, 38.0 + float(index % 3) * 8.0)
		_round_rect(jar, 8.0, Color(0.98, 0.91, 0.76, 0.96))
		draw_rect(Rect2(x + 5.0, jar.position.y + 2.0, 14.0, 7.0), Color("#B9885E"))
		draw_circle(Vector2(x + 12.0, jar.end.y - 12.0), 5.0, [Color("#E8A65C"), Color("#8DB36A"), Color("#E8836F")][index % 3])
	_round_rect(Rect2(936.0, 176.0, 292.0, 12.0), 6.0, Color("#B77C50"))
	for index in range(4):
		var x := 970.0 + float(index) * 66.0
		_round_rect(Rect2(x, 154.0, 34.0, 24.0), 8.0, [Color("#F4B8BE"), Color("#F4D98A"), Color("#B8D8B0"), Color("#B9D8F2")][index])
		draw_circle(Vector2(x + 17.0, 166.0), 7.0, Color(1.0, 0.99, 0.94, 0.7))


func _draw_tiles() -> void:
	draw_rect(Rect2(0.0, 222.0, WIDTH, 82.0), TILE)
	for row in range(2):
		for column in range(24):
			var x := float(column) * 54.0 - (18.0 if row % 2 == 1 else 0.0)
			var y := 222.0 + float(row) * 41.0
			draw_rect(Rect2(x, y, 52.0, 39.0), Color(1.0, 1.0, 0.98, 0.13))
			draw_line(Vector2(x, y + 39.0), Vector2(x + 52.0, y + 39.0), TILE_LINE, 1.5)
			draw_line(Vector2(x + 52.0, y), Vector2(x + 52.0, y + 39.0), TILE_LINE, 1.5)


func _draw_floor() -> void:
	draw_rect(Rect2(0.0, 556.0, WIDTH, HEIGHT - 556.0), Color("#D8B48B"))
	for index in range(22):
		var x := float(index) * 60.0
		draw_line(Vector2(x, 556.0), Vector2(x - 46.0, HEIGHT), Color(0.55, 0.38, 0.24, 0.18), 2.0)
	for index in range(4):
		var y := 584.0 + float(index) * 38.0
		draw_line(Vector2(0.0, y), Vector2(WIDTH, y), Color(0.55, 0.38, 0.24, 0.12), 2.0)


func _draw_counter() -> void:
	_round_rect(Rect2(244.0, 286.0, 742.0, 292.0), 34.0, Color(0.31, 0.22, 0.14, 0.16))
	_round_rect(Rect2(238.0, 274.0, 744.0, 292.0), 34.0, WOOD)
	_round_rect(Rect2(252.0, 286.0, 716.0, 252.0), 26.0, WOOD_LIGHT)
	_round_rect(Rect2(252.0, 298.0, 716.0, 36.0), 18.0, Color("#F2C895"))
	draw_rect(Rect2(252.0, 334.0, 716.0, 8.0), Color(0.52, 0.33, 0.20, 0.18))
	for index in range(7):
		var x := 282.0 + float(index) * 104.0
		var wave := sin(float(index) * 1.8) * 9.0
		draw_line(Vector2(x, 380.0 + wave), Vector2(x + 68.0, 382.0 - wave), Color(0.56, 0.36, 0.21, 0.13), 2.0)
	for index in range(4):
		var x := 296.0 + float(index) * 170.0
		_round_rect(Rect2(x, 430.0, 132.0, 76.0), 16.0, Color(0.58, 0.38, 0.22, 0.12))
		_round_rect(Rect2(x + 8.0, 438.0, 116.0, 60.0), 12.0, Color(0.98, 0.88, 0.72, 0.28))
		draw_circle(Vector2(x + 66.0, 468.0), 4.0, Color("#9B643F"))
	_round_rect(Rect2(286.0, 356.0, 176.0, 104.0), 22.0, Color(0.63, 0.43, 0.26, 0.16))
	_round_rect(Rect2(294.0, 364.0, 160.0, 88.0), 18.0, Color("#E8C58E"))
	_round_rect(Rect2(302.0, 372.0, 144.0, 72.0), 14.0, Color("#F5D9A8"))


func _draw_stove() -> void:
	var body := Rect2(824.0, 340.0, 186.0, 218.0)
	_round_rect(Rect2(body.position.x + 5.0, body.position.y + 7.0, body.size.x, body.size.y), 24.0, Color(0.25, 0.19, 0.14, 0.16))
	_round_rect(body, 24.0, Color("#CFD9D2"))
	_round_rect(Rect2(834.0, 350.0, 166.0, 42.0), 16.0, Color("#E7EDE7"))
	_round_rect(Rect2(842.0, 398.0, 150.0, 142.0), 18.0, Color("#5D6B64"))
	_round_rect(Rect2(852.0, 410.0, 130.0, 94.0), 14.0, Color("#3F4944"))
	_round_rect(Rect2(862.0, 419.0, 110.0, 76.0), 11.0, Color(0.94, 0.58, 0.30, 0.22 if _reduce else 0.18 + sin(_time * 2.2) * 0.07))
	draw_line(Vector2(850.0, 515.0), Vector2(984.0, 515.0), Color("#B7C3BC"), 5.0, true)
	for offset in [-55.0, 55.0]:
		draw_circle(Vector2(917.0 + offset, 366.0), 13.0, Color("#82918A"))
		draw_circle(Vector2(917.0 + offset, 366.0), 8.0, Color("#39443E"))
	_round_rect(Rect2(864.0, 306.0, 106.0, 26.0), 13.0, Color("#5C4A3E"))
	draw_circle(Vector2(917.0, 307.0), 42.0, Color(0.25, 0.23, 0.20, 0.18))
	draw_circle(Vector2(917.0, 304.0), 39.0, Color("#4D5A53"))
	draw_circle(Vector2(917.0, 304.0), 31.0, Color("#6E7C74"))
	draw_circle(Vector2(917.0, 304.0), 24.0, Color("#D7B06B"))
	for index in range(3):
		var angle := _time * 0.6 + float(index) * 2.1
		draw_circle(Vector2(917.0 + cos(angle) * 11.0, 304.0 + sin(angle) * 8.0), 3.4, Color("#8ACB72"))


func _draw_pantry() -> void:
	_round_rect(Rect2(26.0, 292.0, 222.0, 10.0), 5.0, Color("#B77C50"))
	_round_rect(Rect2(36.0, 302.0, 202.0, 222.0), 22.0, Color(0.58, 0.39, 0.23, 0.12))
	_round_rect(Rect2(42.0, 476.0, 190.0, 12.0), 6.0, Color("#B77C50"))
	_round_rect(Rect2(42.0, 378.0, 190.0, 12.0), 6.0, Color("#B77C50"))
	for index in range(3):
		var x := 58.0 + float(index) * 58.0
		_round_rect(Rect2(x, 422.0, 42.0, 54.0), 10.0, [Color("#F4B8BE"), Color("#F4D98A"), Color("#B8D8B0")][index])
		draw_circle(Vector2(x + 21.0, 442.0), 10.0, Color(1.0, 0.99, 0.94, 0.65))
	for index in range(2):
		var x := 70.0 + float(index) * 96.0
		_round_rect(Rect2(x, 330.0, 58.0, 48.0), 12.0, Color("#E7C79A"))
		draw_rect(Rect2(x + 8.0, 334.0, 42.0, 8.0), Color("#C78B56"))
	_round_rect(Rect2(1030.0, 292.0, 212.0, 10.0), 5.0, Color("#B77C50"))
	_round_rect(Rect2(1038.0, 302.0, 196.0, 222.0), 22.0, Color(0.58, 0.39, 0.23, 0.10))
	_round_rect(Rect2(1038.0, 378.0, 196.0, 12.0), 6.0, Color("#B77C50"))
	_round_rect(Rect2(1038.0, 478.0, 196.0, 12.0), 6.0, Color("#B77C50"))
	for index in range(3):
		var x := 1054.0 + float(index) * 58.0
		_round_rect(Rect2(x, 424.0, 42.0, 54.0), 10.0, [Color("#F4D98A"), Color("#B9D8F2"), Color("#F4B8BE")][index])
		draw_circle(Vector2(x + 21.0, 446.0), 10.0, Color(1.0, 0.99, 0.94, 0.62))


func _draw_plants() -> void:
	_round_rect(Rect2(1178.0, 438.0, 60.0, 66.0), 16.0, Color("#C97855"))
	_round_rect(Rect2(1186.0, 446.0, 44.0, 50.0), 12.0, Color("#DF8C66"))
	for index in range(7):
		var angle := -1.4 + float(index) * 0.46
		var start := Vector2(1208.0, 442.0)
		var finish := start + Vector2(cos(angle) * 38.0, sin(angle) * 54.0)
		draw_line(start, finish, Color("#5F9D63"), 5.0, true)
		draw_circle(finish, 12.0, [Color("#7DBD72"), Color("#91CB82"), Color("#6AAB64")][index % 3])
	_round_rect(Rect2(84.0, 260.0, 42.0, 34.0), 10.0, Color("#C97855"))
	for index in range(5):
		var angle := -1.5 + float(index) * 0.7
		draw_line(Vector2(105.0, 262.0), Vector2(105.0, 262.0) + Vector2(cos(angle) * 16.0, sin(angle) * 28.0), Color("#659D65"), 4.0, true)


func _draw_lights() -> void:
	for x in [396.0, 640.0, 884.0]:
		draw_line(Vector2(x, 0.0), Vector2(x, 54.0), Color("#7E5C43"), 4.0, true)
		draw_colored_polygon(PackedVector2Array([
			Vector2(x - 34.0, 54.0), Vector2(x + 34.0, 54.0), Vector2(x + 22.0, 82.0), Vector2(x - 22.0, 82.0)
		]), Color("#F4D98A"))
		draw_circle(Vector2(x, 86.0), 11.0, Color("#FFE7A3"))
		draw_circle(Vector2(x, 86.0), 42.0, Color(1.0, 0.90, 0.58, 0.06))
	_round_rect(Rect2(322.0, 194.0, 60.0, 18.0), 9.0, Color("#9B643F"))
	_round_rect(Rect2(898.0, 194.0, 60.0, 18.0), 9.0, Color("#9B643F"))
	for index in range(5):
		var x := 330.0 + float(index) * 8.0
		draw_line(Vector2(x, 212.0), Vector2(x + 4.0, 242.0), Color("#B7C3BC"), 3.0, true)
	for index in range(4):
		var x := 906.0 + float(index) * 10.0
		draw_line(Vector2(x, 212.0), Vector2(x + 5.0, 246.0), Color("#B7C3BC"), 3.0, true)


func _draw_steam() -> void:
	for index in range(4):
		var phase := _time * 0.9 + float(index) * 1.4
		var x := 906.0 + sin(phase) * 12.0 + float(index) * 4.0
		var y := 286.0 - fposmod(_time * 32.0 + float(index) * 24.0, 92.0)
		var alpha := clampf((y - 190.0) / 92.0, 0.0, 1.0) * 0.18
		draw_circle(Vector2(x, y), 7.0 + float(index), Color(STEAM.r, STEAM.g, STEAM.b, alpha))


func _round_rect(rect: Rect2, radius: float, color: Color) -> void:
	var r := minf(minf(radius, rect.size.x * 0.5), rect.size.y * 0.5)
	draw_rect(Rect2(rect.position.x + r, rect.position.y, rect.size.x - 2.0 * r, rect.size.y), color)
	draw_rect(Rect2(rect.position.x, rect.position.y + r, rect.size.x, rect.size.y - 2.0 * r), color)
	draw_circle(Vector2(rect.position.x + r, rect.position.y + r), r, color)
	draw_circle(Vector2(rect.end.x - r, rect.position.y + r), r, color)
	draw_circle(Vector2(rect.position.x + r, rect.end.y - r), r, color)
	draw_circle(Vector2(rect.end.x - r, rect.end.y - r), r, color)
