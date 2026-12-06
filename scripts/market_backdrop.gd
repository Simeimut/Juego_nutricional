extends Node2D

const WIDTH := 1280.0
const HEIGHT := 720.0
const BG_TEXTURE_PATH := "res://assets/backgrounds/fondo_mercado_nivel2.jpg"

const WALL := Color("#F8EBD5")
const WALL_DEEP := Color("#F1DCC0")
const WAINSCOT := Color("#F3E0C4")
const TRIM := Color("#DDBB8F")
const FLOOR := Color("#F4E7CF")
const GROUT := Color("#E3CFAD")
const WOOD := Color("#CE9560")
const WOOD_LIGHT := Color("#EAC28C")
const WOOD_PALE := Color("#F2D5A6")
const WOOD_DARK := Color("#A76E42")
const WOOD_INK := Color("#7D5236")
const MINT := Color("#BFE0C6")
const MINT_DEEP := Color("#8FC2A0")
const PINK := Color("#F4B9C3")
const PINK_DEEP := Color("#E795A5")
const YELLOW := Color("#F8DA92")
const YELLOW_PALE := Color("#FFEFC0")
const PEACH := Color("#F3BE9B")
const GLASS := Color(0.80, 0.93, 0.95, 0.42)
const GLASS_HI := Color(1.0, 1.0, 1.0, 0.62)
const INK := Color("#5A4332")

var _bg_texture: Texture2D
var _font: Font = ThemeDB.fallback_font


func _ready() -> void:
	_bg_texture = load(BG_TEXTURE_PATH) as Texture2D
	var fallback_font: Font = ThemeDB.fallback_font
	if fallback_font != null:
		_font = fallback_font
	queue_redraw()


func _draw() -> void:
	if _bg_texture != null:
		draw_texture_rect(_bg_texture, Rect2(0.0, 0.0, WIDTH, HEIGHT), false)
		return
	draw_rect(Rect2(0.0, 0.0, WIDTH, HEIGHT), Color("#F8EBD5"))



func _draw_ceiling() -> void:
	draw_rect(Rect2(0.0, 0.0, WIDTH, 84.0), Color("#F6E6CB"))
	draw_rect(Rect2(0.0, 0.0, WIDTH, 12.0), Color("#E7CDA6"))
	for x in [140.0, 440.0, 740.0, 1040.0]:
		draw_rect(Rect2(x, 0.0, 30.0, 84.0), Color("#EAD2AC"))
		draw_rect(Rect2(x, 0.0, 8.0, 84.0), Color(1.0, 1.0, 1.0, 0.16))
	draw_rect(Rect2(0.0, 72.0, WIDTH, 12.0), TRIM)
	draw_rect(Rect2(0.0, 72.0, WIDTH, 4.0), Color(1.0, 1.0, 1.0, 0.35))


func _draw_wall() -> void:
	draw_rect(Rect2(0.0, 84.0, WIDTH, 354.0), WALL)
	draw_rect(Rect2(0.0, 84.0, WIDTH, 16.0), WALL_DEEP)
	for index in range(40):
		var x := float(index) * 32.0
		draw_rect(Rect2(x, 100.0, 12.0, 338.0), Color(1.0, 1.0, 1.0, 0.05))
	draw_rect(Rect2(0.0, 352.0, WIDTH, 86.0), WAINSCOT)
	draw_rect(Rect2(0.0, 352.0, WIDTH, 12.0), Color("#E7CDA8"))
	for index in range(50):
		var x := float(index) * 26.0
		draw_line(Vector2(x, 364.0), Vector2(x, 438.0), Color(0.68, 0.52, 0.35, 0.15), 2.0)
	draw_rect(Rect2(0.0, 428.0, WIDTH, 10.0), Color("#D3B183"))
	draw_rect(Rect2(0.0, 424.0, WIDTH, 5.0), Color(1.0, 1.0, 1.0, 0.28))


func _draw_wall_decor() -> void:
	_draw_bunting()
	_draw_picture_frame(Rect2(1048.0, 196.0, 94.0, 68.0), PINK, "apple")
	_draw_picture_frame(Rect2(1156.0, 196.0, 86.0, 68.0), MINT, "cupcake")
	_draw_clock(Vector2(1236.0, 300.0), 24.0)


func _draw_bunting() -> void:
	var rope := Color(0.45, 0.32, 0.22, 0.5)
	var colors := [PINK, MINT, YELLOW, PEACH]
	for index in range(10):
		var x0 := 20.0 + float(index) * 128.0
		var x1 := x0 + 128.0
		var mid := Vector2((x0 + x1) * 0.5, 108.0)
		draw_line(Vector2(x0, 90.0), mid, rope, 2.0, true)
		draw_line(mid, Vector2(x1, 90.0), rope, 2.0, true)
		draw_colored_polygon(PackedVector2Array([
			mid + Vector2(-18.0, 0.0),
			mid + Vector2(18.0, 0.0),
			mid + Vector2(0.0, 27.0)
		]), colors[index % colors.size()])


func _draw_picture_frame(rect: Rect2, fill: Color, kind: String) -> void:
	_round_rect(Rect2(rect.position + Vector2(3.0, 5.0), rect.size), 10.0, Color(0.24, 0.17, 0.11, 0.14))
	_round_rect(rect, 10.0, WOOD_DARK)
	_round_rect(Rect2(rect.position + Vector2(6.0, 6.0), rect.size - Vector2(12.0, 12.0)), 7.0, fill)
	_draw_sign_icon(rect.get_center(), kind, 1.15)


func _draw_clock(center: Vector2, radius: float) -> void:
	draw_circle(center, radius + 6.0, WOOD_DARK)
	draw_circle(center, radius, Color("#FFF7E8"))
	draw_circle(center, radius - 5.0, Color("#FDF0D8"))
	for index in range(12):
		var angle := TAU * float(index) / 12.0
		var direction := Vector2(cos(angle), sin(angle))
		draw_line(center + direction * (radius - 8.0), center + direction * (radius - 4.0), INK, 2.0, true)
	draw_line(center, center + Vector2(0.0, -radius * 0.52), INK, 3.0, true)
	draw_line(center, center + Vector2(radius * 0.36, radius * 0.22), INK, 3.0, true)
	draw_circle(center, 3.2, PINK_DEEP)


func _draw_sign_boards() -> void:
	var boards := [
		{"rect": Rect2(36.0, 112.0, 168.0, 56.0), "fill": Color("#FBE3E6"), "icon": "apple"},
		{"rect": Rect2(216.0, 112.0, 156.0, 56.0), "fill": Color("#FCE8D2"), "icon": "cupcake"},
		{"rect": Rect2(392.0, 112.0, 156.0, 56.0), "fill": Color("#E2F0DC"), "icon": "carrot"},
		{"rect": Rect2(562.0, 112.0, 156.0, 56.0), "fill": Color("#F8EAC7"), "icon": "grain"},
		{"rect": Rect2(732.0, 112.0, 156.0, 56.0), "fill": Color("#DDECF4"), "icon": "milk"}
	]
	for board in boards:
		_draw_hanging_board(board["rect"], board["fill"], String(board["icon"]))
	_draw_welcome_board(Rect2(918.0, 114.0, 84.0, 48.0))


func _draw_hanging_board(rect: Rect2, fill: Color, icon_kind: String) -> void:
	var rope := Color(0.45, 0.32, 0.22, 0.55)
	draw_line(Vector2(rect.position.x + 18.0, 84.0), Vector2(rect.position.x + 18.0, rect.position.y), rope, 3.0, true)
	draw_line(Vector2(rect.end.x - 18.0, 84.0), Vector2(rect.end.x - 18.0, rect.position.y), rope, 3.0, true)
	_round_rect(Rect2(rect.position + Vector2(3.0, 5.0), rect.size), 12.0, Color(0.25, 0.18, 0.12, 0.16))
	_round_rect(rect, 12.0, WOOD_DARK)
	_round_rect(Rect2(rect.position + Vector2(5.0, 5.0), rect.size - Vector2(10.0, 10.0)), 9.0, fill)
	_round_rect(Rect2(rect.position + Vector2(10.0, 10.0), rect.size - Vector2(20.0, 20.0)), 7.0, Color(1.0, 1.0, 1.0, 0.22))
	_draw_sign_icon(Vector2(rect.position.x + 26.0, rect.position.y + rect.size.y * 0.5), icon_kind, 1.0)


func _draw_welcome_board(rect: Rect2) -> void:
	_round_rect(Rect2(rect.position + Vector2(3.0, 5.0), rect.size), 11.0, Color(0.25, 0.18, 0.12, 0.16))
	_round_rect(rect, 11.0, WOOD_DARK)
	_round_rect(Rect2(rect.position + Vector2(4.0, 4.0), rect.size - Vector2(8.0, 8.0)), 8.0, Color("#FFF3D9"))
	if _font != null:
		draw_string(_font, Vector2(rect.position.x + 6.0, rect.position.y + 32.0), "¡HOLA!", HORIZONTAL_ALIGNMENT_CENTER, rect.size.x - 12.0, 18, PINK_DEEP)


func _draw_sign_icon(center: Vector2, kind: String, scale: float) -> void:
	match kind:
		"apple":
			draw_circle(center + Vector2(0.0, 2.0) * scale, 11.0 * scale, PINK_DEEP)
			draw_circle(center + Vector2(-4.0, -1.0) * scale, 4.0 * scale, Color(1.0, 1.0, 1.0, 0.35))
			draw_line(center + Vector2(0.0, -8.0) * scale, center + Vector2(3.0, -15.0) * scale, WOOD_INK, 2.0 * scale, true)
			draw_circle(center + Vector2(7.0, -12.0) * scale, 4.5 * scale, Color("#7DBD72"))
		"cupcake":
			draw_colored_polygon(PackedVector2Array([
				center + Vector2(-10.0, 3.0) * scale,
				center + Vector2(10.0, 3.0) * scale,
				center + Vector2(7.0, 15.0) * scale,
				center + Vector2(-7.0, 15.0) * scale
			]), WOOD_PALE)
			draw_circle(center, 11.0 * scale, PINK)
			draw_circle(center + Vector2(-6.0, 3.0) * scale, 6.0 * scale, PINK)
			draw_circle(center + Vector2(6.0, 3.0) * scale, 6.0 * scale, PINK)
			draw_circle(center + Vector2(0.0, -12.0) * scale, 3.0 * scale, Color("#E9655E"))
		"carrot":
			draw_colored_polygon(PackedVector2Array([
				center + Vector2(-8.0, -6.0) * scale,
				center + Vector2(8.0, -6.0) * scale,
				center + Vector2(0.0, 15.0) * scale
			]), Color("#E98A4B"))
			for index in range(3):
				var leaf_x := -6.0 + float(index) * 6.0
				draw_line(center + Vector2(leaf_x, -6.0) * scale, center + Vector2(leaf_x * 1.4, -15.0) * scale, Color("#6D9E5A"), 2.0 * scale, true)
		"grain":
			draw_colored_polygon(PackedVector2Array([
				center + Vector2(-9.0, -7.0) * scale,
				center + Vector2(9.0, -7.0) * scale,
				center + Vector2(7.0, 13.0) * scale,
				center + Vector2(-7.0, 13.0) * scale
			]), Color("#D8B77D"))
			draw_line(center + Vector2(0.0, -8.0) * scale, center + Vector2(0.0, -15.0) * scale, WOOD_INK, 2.0 * scale, true)
			draw_circle(center + Vector2(0.0, 2.0) * scale, 4.0 * scale, Color("#EAC56B"))
		"milk":
			_round_rect(Rect2(center + Vector2(-7.0, -10.0) * scale, Vector2(14.0, 24.0) * scale), 4.0 * scale, Color("#F9F6EA"))
			draw_rect(Rect2(center + Vector2(-4.0, -15.0) * scale, Vector2(8.0, 6.0) * scale), Color("#7FB7D8"))
			_round_rect(Rect2(center + Vector2(-6.0, 0.0) * scale, Vector2(12.0, 8.0) * scale), 3.0 * scale, Color("#9CCDE5"))


func _draw_floor() -> void:
	draw_rect(Rect2(0.0, 438.0, WIDTH, HEIGHT - 438.0), FLOOR)
	var vanish := Vector2(640.0, 420.0)
	for index in range(1, 8):
		var weight := float(index) / 8.0
		var y := 438.0 + 282.0 * (weight * weight)
		draw_line(Vector2(0.0, y), Vector2(WIDTH, y), GROUT, 2.0, true)
	for index in range(-9, 10):
		var bottom_x := 640.0 + float(index) * 82.0
		draw_line(vanish, Vector2(bottom_x, 720.0), Color(GROUT.r, GROUT.g, GROUT.b, 0.55), 1.6, true)
	for index in range(18):
		var x := fposmod(float(index) * 151.0 + 40.0, WIDTH)
		var y := 474.0 + fposmod(float(index) * 61.0, 230.0)
		draw_circle(Vector2(x, y), 2.0, Color(1.0, 1.0, 1.0, 0.08))


func _draw_entrance() -> void:
	var door := Rect2(896.0, 150.0, 128.0, 320.0)
	_round_rect(Rect2(door.position + Vector2(4.0, 6.0), door.size), 26.0, Color(0.25, 0.20, 0.14, 0.14))
	_round_rect(Rect2(door.position.x - 10.0, door.position.y - 10.0, door.size.x + 20.0, door.size.y + 10.0), 28.0, WOOD_DARK)
	_round_rect(door, 22.0, Color("#FFE7B8"))
	_round_rect(Rect2(door.position.x + 8.0, door.position.y + 8.0, door.size.x - 16.0, door.size.y - 8.0), 18.0, Color("#FFF3D2"))
	for index in range(4):
		var x := door.position.x + 22.0 + float(index) * 30.0
		draw_rect(Rect2(x, door.position.y + 16.0, 11.0, door.size.y - 30.0), Color(1.0, 0.95, 0.80, 0.35))
	draw_rect(Rect2(door.position.x + 4.0, door.position.y + 4.0, door.size.x - 8.0, 12.0), Color(0.55, 0.40, 0.26, 0.18))
	_round_rect(Rect2(door.position.x + 2.0, 448.0, door.size.x - 4.0, 34.0), 12.0, Color("#E7C79A"))
	_round_rect(Rect2(door.position.x + 10.0, 452.0, door.size.x - 20.0, 24.0), 9.0, Color("#F6E3BE"))
	_round_rect(Rect2(door.position.x + 22.0, 456.0, door.size.x - 44.0, 17.0), 8.0, MINT)
	for index in range(3):
		var x := door.position.x + 34.0 + float(index) * 18.0
		draw_line(Vector2(x, 460.0), Vector2(x, 469.0), Color(1.0, 1.0, 1.0, 0.5), 2.0, true)
	draw_line(Vector2(door.position.x + 8.0, door.position.y + 20.0), Vector2(door.position.x + 8.0, door.end.y - 6.0), Color(1.0, 1.0, 1.0, 0.30), 3.0, true)


func _draw_left_shelf() -> void:
	_draw_shelf_board(Rect2(36.0, 246.0, 336.0, 14.0))
	_draw_jar(Vector2(58.0, 228.0), YELLOW)
	_draw_jar(Vector2(90.0, 228.0), PINK)
	_draw_jar(Vector2(122.0, 228.0), MINT)
	_draw_bread(Vector2(166.0, 232.0), 0.9)
	_draw_bread(Vector2(214.0, 232.0), 0.85)
	_draw_cupcake(Vector2(258.0, 230.0), 0.85, PINK)
	_draw_cupcake(Vector2(300.0, 230.0), 0.8, MINT)
	_draw_cupcake(Vector2(342.0, 230.0), 0.75, PEACH)


func _draw_left_counter() -> void:
	_round_rect(Rect2(24.0, 350.0, 356.0, 200.0), 26.0, Color(0.30, 0.22, 0.14, 0.16))
	_round_rect(Rect2(26.0, 344.0, 348.0, 200.0), 24.0, WOOD_DARK)
	_round_rect(Rect2(32.0, 350.0, 336.0, 184.0), 20.0, WOOD)
	_round_rect(Rect2(40.0, 356.0, 320.0, 168.0), 16.0, WOOD_LIGHT)
	for index in range(3):
		var x := 50.0 + float(index) * 104.0
		_round_rect(Rect2(x, 434.0, 92.0, 82.0), 12.0, WOOD)
		_round_rect(Rect2(x + 6.0, 440.0, 80.0, 70.0), 9.0, Color("#F1D3A2"))
		draw_circle(Vector2(x + 46.0, 458.0), 5.0, WOOD_INK)
	_round_rect(Rect2(18.0, 330.0, 364.0, 30.0), 13.0, WOOD_DARK)
	_round_rect(Rect2(20.0, 326.0, 360.0, 26.0), 12.0, WOOD_PALE)
	draw_line(Vector2(28.0, 334.0), Vector2(372.0, 334.0), Color(1.0, 1.0, 1.0, 0.42), 2.0, true)
	draw_rect(Rect2(26.0, 532.0, 348.0, 12.0), Color(0.30, 0.20, 0.12, 0.22))
	_round_rect(Rect2(64.0, 340.0, 118.0, 16.0), 7.0, Color(0.35, 0.24, 0.15, 0.18))
	_round_rect(Rect2(190.0, 340.0, 118.0, 16.0), 7.0, Color(0.35, 0.24, 0.15, 0.18))


func _draw_vegetable_shelf() -> void:
	_round_rect(Rect2(396.0, 192.0, 156.0, 320.0), 20.0, Color(0.28, 0.30, 0.20, 0.14))
	_round_rect(Rect2(392.0, 186.0, 156.0, 320.0), 22.0, WOOD_DARK)
	_round_rect(Rect2(400.0, 194.0, 140.0, 304.0), 16.0, Color("#E7F3DD"))
	draw_rect(Rect2(400.0, 194.0, 10.0, 304.0), WOOD)
	draw_rect(Rect2(530.0, 194.0, 10.0, 304.0), WOOD)
	for y in [250.0, 322.0, 394.0, 466.0]:
		_draw_shelf_board(Rect2(404.0, y, 132.0, 12.0))
	_round_rect(Rect2(392.0, 472.0, 156.0, 34.0), 15.0, WOOD_DARK)
	_round_rect(Rect2(400.0, 478.0, 140.0, 18.0), 9.0, Color(0.32, 0.22, 0.14, 0.18))


func _draw_grain_shelf() -> void:
	_round_rect(Rect2(566.0, 192.0, 156.0, 320.0), 20.0, Color(0.30, 0.26, 0.18, 0.14))
	_round_rect(Rect2(562.0, 186.0, 156.0, 320.0), 22.0, WOOD_DARK)
	_round_rect(Rect2(570.0, 194.0, 140.0, 304.0), 16.0, Color("#FBF0D8"))
	draw_rect(Rect2(570.0, 194.0, 10.0, 304.0), WOOD)
	draw_rect(Rect2(700.0, 194.0, 10.0, 304.0), WOOD)
	for y in [250.0, 322.0, 394.0, 466.0]:
		_draw_shelf_board(Rect2(574.0, y, 132.0, 12.0))
	_round_rect(Rect2(562.0, 472.0, 156.0, 34.0), 15.0, WOOD_DARK)
	_round_rect(Rect2(570.0, 478.0, 140.0, 18.0), 9.0, Color(0.32, 0.22, 0.14, 0.18))


func _draw_fridge() -> void:
	_round_rect(Rect2(736.0, 182.0, 156.0, 330.0), 24.0, Color(0.20, 0.30, 0.30, 0.14))
	_round_rect(Rect2(732.0, 176.0, 156.0, 330.0), 24.0, Color("#CFE7E4"))
	_round_rect(Rect2(738.0, 182.0, 144.0, 318.0), 18.0, Color("#E4F3F0"))
	_round_rect(Rect2(746.0, 214.0, 128.0, 282.0), 14.0, GLASS)
	draw_rect(Rect2(808.0, 218.0, 4.0, 274.0), Color("#B9D8D2"))
	for y in [250.0, 316.0, 382.0, 448.0]:
		draw_rect(Rect2(750.0, y, 120.0, 7.0), Color(1.0, 1.0, 1.0, 0.78))
	_round_rect(Rect2(800.0, 300.0, 6.0, 70.0), 3.0, Color("#8FB8B2"))
	_round_rect(Rect2(814.0, 300.0, 6.0, 70.0), 3.0, Color("#8FB8B2"))
	_round_rect(Rect2(764.0, 186.0, 92.0, 20.0), 10.0, Color("#BEE0DA"))
	draw_circle(Vector2(780.0, 196.0), 6.0, Color("#FFF6E6"))
	draw_line(Vector2(752.0, 226.0), Vector2(752.0, 492.0), GLASS_HI, 2.0, true)


func _draw_right_cafe() -> void:
	_draw_cafe_rug(Vector2(1130.0, 590.0))
	_draw_cafe_table(Vector2(1090.0, 426.0), 52.0)
	_draw_chair(Vector2(1040.0, 456.0), false)
	_draw_chair(Vector2(1142.0, 456.0), true)
	_draw_cupcake(Vector2(1076.0, 414.0), 0.55, PINK)
	_draw_donut(Vector2(1106.0, 416.0), 8.0, MINT_DEEP)
	_draw_cafe_table(Vector2(1204.0, 512.0), 42.0)
	_draw_chair(Vector2(1166.0, 540.0), false)
	_draw_chair(Vector2(1244.0, 540.0), true)
	_draw_cookie(Vector2(1198.0, 502.0), 7.0)
	_draw_cupcake(Vector2(1218.0, 500.0), 0.45, YELLOW)
	_draw_plant(Vector2(1262.0, 392.0), 1.1, Color("#C97855"))
	_draw_plant(Vector2(1052.0, 366.0), 0.7, Color("#B97858"))
	_draw_toy_blocks(Vector2(1060.0, 560.0))
	_draw_ball(Vector2(1180.0, 616.0), 17.0)


func _draw_cafe_rug(center: Vector2) -> void:
	_ellipse(Vector2(center.x, center.y + 6.0), 122.0, 64.0, Color(0.30, 0.22, 0.14, 0.10))
	_ellipse(center, 122.0, 64.0, Color("#F0D8C0"))
	_ellipse(center, 112.0, 57.0, Color("#F7E8D4"))
	_ellipse(center, 92.0, 46.0, Color("#EAD2E0"))
	_ellipse(center, 68.0, 34.0, Color("#F8E7EE"))
	for index in range(8):
		var angle := TAU * float(index) / 8.0
		var direction := Vector2(cos(angle), sin(angle))
		draw_line(center + direction * Vector2(78.0, 39.0), center + direction * Vector2(104.0, 52.0), Color(1.0, 1.0, 1.0, 0.22), 4.0, true)


func _draw_cafe_table(center: Vector2, radius: float) -> void:
	_ellipse(Vector2(center.x, center.y + radius * 0.62), radius, radius * 0.26, Color(0.30, 0.22, 0.14, 0.12))
	draw_rect(Rect2(center.x - radius * 0.46, center.y + 6.0, 8.0, radius * 1.05), WOOD_DARK)
	draw_rect(Rect2(center.x + radius * 0.46 - 8.0, center.y + 6.0, 8.0, radius * 1.05), WOOD_DARK)
	_ellipse(center, radius, radius * 0.34, WOOD_DARK)
	_ellipse(Vector2(center.x, center.y - 3.0), radius - 4.0, radius * 0.30, WOOD_LIGHT)
	draw_arc(Vector2(center.x, center.y - 3.0), radius - 7.0, PI, TAU, 24, Color(1.0, 1.0, 1.0, 0.35), 3.0, true)


func _draw_chair(center: Vector2, facing_left: bool) -> void:
	var back_x := center.x - 3.0
	if facing_left:
		back_x = center.x - 3.0
	_round_rect(Rect2(back_x, center.y - 34.0, 7.0, 46.0), 3.0, WOOD_DARK)
	_round_rect(Rect2(back_x + 2.0, center.y - 32.0, 3.0, 42.0), 2.0, WOOD_LIGHT)
	_round_rect(Rect2(center.x - 16.0, center.y, 32.0, 10.0), 5.0, WOOD)
	_round_rect(Rect2(center.x - 16.0, center.y, 32.0, 4.0), 2.0, WOOD_LIGHT)
	_round_rect(Rect2(center.x - 14.0, center.y + 8.0, 6.0, 22.0), 3.0, WOOD_DARK)
	_round_rect(Rect2(center.x + 8.0, center.y + 8.0, 6.0, 22.0), 3.0, WOOD_DARK)


func _draw_toy_blocks(center: Vector2) -> void:
	_round_rect(Rect2(center.x - 22.0, center.y + 8.0, 44.0, 12.0), 6.0, Color(0.30, 0.22, 0.14, 0.10))
	_round_rect(Rect2(center.x - 18.0, center.y - 2.0, 24.0, 22.0), 5.0, PINK)
	_round_rect(Rect2(center.x + 4.0, center.y + 2.0, 22.0, 18.0), 5.0, MINT)
	_round_rect(Rect2(center.x - 8.0, center.y - 22.0, 22.0, 22.0), 5.0, YELLOW)
	draw_circle(center + Vector2(-6.0, -11.0), 4.0, Color(1.0, 1.0, 1.0, 0.6))
	draw_circle(center + Vector2(15.0, 11.0), 3.0, Color(1.0, 1.0, 1.0, 0.6))
	draw_circle(center + Vector2(-6.0, 8.0), 3.5, Color(1.0, 1.0, 1.0, 0.55))


func _draw_ball(center: Vector2, radius: float) -> void:
	draw_circle(Vector2(center.x, center.y + radius * 0.9), radius * 0.9, Color(0.30, 0.22, 0.14, 0.12))
	draw_circle(center, radius, Color("#B9D8F2"))
	draw_arc(center, radius * 0.72, PI * 0.15, PI * 0.85, 16, PINK, radius * 0.34, true)
	draw_arc(center, radius * 0.72, PI * 1.15, PI * 1.85, 16, YELLOW, radius * 0.34, true)
	draw_circle(center + Vector2(-radius * 0.35, -radius * 0.35), radius * 0.18, Color(1.0, 1.0, 1.0, 0.6))


func _draw_lamp_pendants() -> void:
	for x in [220.0, 640.0, 1060.0]:
		draw_line(Vector2(x, 0.0), Vector2(x, 64.0), WOOD_INK, 4.0, true)
		draw_colored_polygon(PackedVector2Array([
			Vector2(x - 40.0, 64.0),
			Vector2(x + 40.0, 64.0),
			Vector2(x + 26.0, 98.0),
			Vector2(x - 26.0, 98.0)
		]), Color(0.30, 0.22, 0.14, 0.18))
		draw_colored_polygon(PackedVector2Array([
			Vector2(x - 36.0, 62.0),
			Vector2(x + 36.0, 62.0),
			Vector2(x + 24.0, 94.0),
			Vector2(x - 24.0, 94.0)
		]), YELLOW)
		draw_colored_polygon(PackedVector2Array([
			Vector2(x - 28.0, 66.0),
			Vector2(x + 28.0, 66.0),
			Vector2(x + 18.0, 90.0),
			Vector2(x - 18.0, 90.0)
		]), YELLOW_PALE)
		draw_circle(Vector2(x, 100.0), 9.0, Color("#FFF6D8"))
		draw_circle(Vector2(x, 108.0), 18.0, Color(1.0, 0.90, 0.60, 0.10))
		draw_circle(Vector2(x, 108.0), 62.0, Color(1.0, 0.86, 0.52, 0.035))
		draw_circle(Vector2(x, 108.0), 110.0, Color(1.0, 0.86, 0.52, 0.022))


func _draw_shelf_board(rect: Rect2) -> void:
	_round_rect(Rect2(rect.position.x + 3.0, rect.position.y + 4.0, rect.size.x, rect.size.y + 6.0), 7.0, Color(0.30, 0.21, 0.13, 0.14))
	_round_rect(rect, 7.0, WOOD)
	_round_rect(Rect2(rect.position.x, rect.position.y, rect.size.x, 5.0), 3.0, WOOD_LIGHT)


func _draw_jar(center: Vector2, color: Color) -> void:
	_round_rect(Rect2(center.x - 11.0, center.y - 14.0, 22.0, 34.0), 7.0, Color("#FFF6E6"))
	_round_rect(Rect2(center.x - 11.0, center.y + 4.0, 22.0, 16.0), 6.0, color)
	draw_rect(Rect2(center.x - 9.0, center.y - 20.0, 18.0, 7.0), WOOD_DARK)
	draw_circle(Vector2(center.x - 4.0, center.y + 9.0), 2.0, Color(1.0, 1.0, 1.0, 0.55))


func _draw_bread(center: Vector2, scale: float) -> void:
	_ellipse(Vector2(center.x, center.y + 12.0), 22.0 * scale, 6.0 * scale, Color(0.30, 0.22, 0.14, 0.12))
	_ellipse(center, 22.0 * scale, 13.0 * scale, Color("#D99A55"))
	_ellipse(Vector2(center.x, center.y - 2.0), 18.0 * scale, 10.0 * scale, Color("#EAB66E"))
	for index in range(3):
		var x := center.x - 8.0 * scale + float(index) * 8.0 * scale
		draw_line(Vector2(x, center.y - 8.0 * scale), Vector2(x + 4.0 * scale, center.y + 6.0 * scale), Color("#C98545"), 2.0, true)


func _draw_cupcake(center: Vector2, scale: float, frosting: Color) -> void:
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(-11.0, 2.0) * scale,
		center + Vector2(11.0, 2.0) * scale,
		center + Vector2(8.0, 18.0) * scale,
		center + Vector2(-8.0, 18.0) * scale
	]), WOOD_PALE)
	draw_circle(center + Vector2(0.0, -2.0) * scale, 12.0 * scale, frosting)
	draw_circle(center + Vector2(-7.0, 2.0) * scale, 6.0 * scale, frosting)
	draw_circle(center + Vector2(7.0, 2.0) * scale, 6.0 * scale, frosting)
	draw_circle(center + Vector2(-3.0, -6.0) * scale, 4.0 * scale, Color(1.0, 1.0, 1.0, 0.4))
	draw_circle(center + Vector2(2.0, -16.0) * scale, 3.5 * scale, Color("#E9655E"))


func _draw_donut(center: Vector2, radius: float, icing: Color) -> void:
	draw_circle(center, radius, Color("#E8B87A"))
	draw_circle(center, radius - 2.0, Color("#F4C98B"))
	draw_circle(center, radius * 0.42, Color("#FBEFD9"))
	draw_arc(center, radius * 0.72, 0.0, TAU, 20, icing, radius * 0.30, true)
	for index in range(5):
		var angle := float(index) * 1.3
		var point := center + Vector2(cos(angle), sin(angle)) * radius * 0.72
		draw_circle(point, 1.3, Color("#FFF3C7"))


func _draw_cookie(center: Vector2, radius: float) -> void:
	draw_circle(center, radius, Color("#C98A55"))
	draw_circle(center, radius * 0.86, Color("#DDA268"))
	for offset in [Vector2(-0.4, -0.2), Vector2(0.3, -0.45), Vector2(0.1, 0.2), Vector2(-0.3, 0.45), Vector2(0.45, 0.25)]:
		draw_circle(center + offset * radius, radius * 0.14, Color("#6B4226"))


func _draw_cake_slice(center: Vector2, scale: float) -> void:
	_round_rect(Rect2(center.x - 11.0 * scale, center.y - 6.0 * scale, 22.0 * scale, 16.0 * scale), 4.0 * scale, Color("#F7D9B8"))
	_round_rect(Rect2(center.x - 11.0 * scale, center.y - 11.0 * scale, 22.0 * scale, 8.0 * scale), 3.0 * scale, PINK)
	draw_circle(center + Vector2(0.0, -14.0) * scale, 3.5 * scale, Color("#E9655E"))
	draw_circle(center + Vector2(-4.0, 1.0) * scale, 1.5 * scale, Color(1.0, 1.0, 1.0, 0.5))


func _draw_plant(center: Vector2, scale: float, pot_color: Color) -> void:
	_round_rect(Rect2(center.x - 16.0 * scale, center.y - 4.0 * scale, 32.0 * scale, 26.0 * scale), 8.0 * scale, pot_color)
	_round_rect(Rect2(center.x - 13.0 * scale, center.y, 26.0 * scale, 18.0 * scale), 6.0 * scale, pot_color.lightened(0.18))
	for index in range(7):
		var angle := -1.5 + float(index) * 0.42
		var start := Vector2(center.x, center.y - 2.0 * scale)
		var finish := start + Vector2(cos(angle) * 22.0, sin(angle) * 38.0) * scale
		draw_line(start, finish, Color("#5F9D63"), 4.0 * scale, true)
		draw_circle(finish, 8.0 * scale, [Color("#7DBD72"), Color("#91CB82"), Color("#6AAB64")][index % 3])


func _ellipse(center: Vector2, radius_x: float, radius_y: float, color: Color) -> void:
	var points := PackedVector2Array()
	for index in range(24):
		var angle := TAU * float(index) / 24.0
		points.append(center + Vector2(cos(angle) * radius_x, sin(angle) * radius_y))
	draw_colored_polygon(points, color)


func _round_rect(rect: Rect2, radius: float, color: Color) -> void:
	var r := minf(minf(radius, rect.size.x * 0.5), rect.size.y * 0.5)
	draw_rect(Rect2(rect.position.x + r, rect.position.y, rect.size.x - 2.0 * r, rect.size.y), color)
	draw_rect(Rect2(rect.position.x, rect.position.y + r, rect.size.x, rect.size.y - 2.0 * r), color)
	draw_circle(Vector2(rect.position.x + r, rect.position.y + r), r, color)
	draw_circle(Vector2(rect.end.x - r, rect.position.y + r), r, color)
	draw_circle(Vector2(rect.position.x + r, rect.end.y - r), r, color)
	draw_circle(Vector2(rect.end.x - r, rect.end.y - r), r, color)
