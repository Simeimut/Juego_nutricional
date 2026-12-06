extends Node2D

## Fondo ilustrado de la cocina infantil, dibujado por código (no es una imagen
## estática): ventana con cortinas rosadas, repisas con frascos y vajilla,
## muebles de madera, horno, huacal con verduras y plantas. La interfaz va
## encima en capas propias; aquí solo se dibuja lo que asoma entre paneles.

const WIDTH := 1280.0
const HEIGHT := 720.0
const WALL_TOP := Color("#fff3de")
const WALL_BOTTOM := Color("#fbe1c0")
const STRIPE := Color(1.0, 1.0, 1.0, 0.22)
const TILE := Color("#fdf0dc")
const TILE_LINE := Color("#efd3ad")
const WOOD := Color("#e2a565")
const WOOD_LIGHT := Color("#f3c58b")
const WOOD_DARK := Color("#a8692f")
const WOOD_LINE := Color(0.55, 0.32, 0.12, 0.25)
const FLOOR := Color("#f8cfa4")
const FLOOR_LINE := Color("#eab486")
const CURTAIN := Color("#f8b3c3")
const CURTAIN_DARK := Color("#ec8fa6")
const LEAF := Color("#6dbb3c")
const LEAF_DARK := Color("#3f8a2a")
const LEAF_LIGHT := Color("#9fdc5e")
const STEAM := Color(1.0, 1.0, 1.0, 0.3)

var _reduce := false
var _time := 0.0


func _ready() -> void:
	_reduce = GameState.reduce_motion_enabled()
	set_process(not _reduce)
	queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	_gradient_rect(Rect2(0.0, 0.0, WIDTH, 330.0), WALL_TOP, WALL_BOTTOM)
	for index in range(40):
		draw_rect(Rect2(float(index) * 34.0, 0.0, 12.0, 330.0), STRIPE)
	_draw_backsplash()
	_draw_window()
	_draw_shelves()
	_draw_hanging_rack()
	_draw_counters()
	_draw_stove()
	_draw_floor()
	_draw_side_plants()
	_draw_crate()
	_draw_corner_plants()
	if not _reduce:
		_draw_steam()


# ---------------------------------------------------------------- pared

func _draw_backsplash() -> void:
	draw_rect(Rect2(0.0, 330.0, WIDTH, 110.0), TILE)
	for row in range(3):
		for column in range(30):
			var x := float(column) * 46.0 - (23.0 if row % 2 == 1 else 0.0)
			var y := 330.0 + float(row) * 36.0
			_round_rect(Rect2(x + 2.0, y + 2.0, 42.0, 32.0), 6.0, Color(1.0, 1.0, 1.0, 0.35))
			draw_line(Vector2(x, y + 36.0), Vector2(x + 46.0, y + 36.0), TILE_LINE, 2.0)
			draw_line(Vector2(x + 46.0, y), Vector2(x + 46.0, y + 36.0), TILE_LINE, 2.0)
	draw_rect(Rect2(0.0, 322.0, WIDTH, 10.0), Color("#f1d2a6"))


func _draw_window() -> void:
	var frame := Rect2(54.0, 62.0, 330.0, 214.0)
	_round_rect(Rect2(frame.position + Vector2(6.0, 9.0), frame.size), 22.0, Color(0.45, 0.28, 0.12, 0.16))
	_round_rect(frame, 22.0, Color("#fffaf0"))
	var glass := frame.grow(-12.0)
	_gradient_rect(glass, Color("#7fcdf3"), Color("#d6f1fb"))
	# Nubes, colinas y un árbol frutal al fondo.
	for cloud in [Vector2(120.0, 108.0), Vector2(270.0, 96.0), Vector2(330.0, 150.0)]:
		_cloud(cloud)
	draw_circle(Vector2(140.0, 300.0), 120.0, Color("#a8db72"))
	draw_circle(Vector2(330.0, 310.0), 120.0, Color("#8fcf5c"))
	draw_rect(Rect2(glass.position.x, 236.0, glass.size.x, glass.end.y - 236.0), Color("#8fcf5c"))
	draw_rect(Rect2(296.0, 176.0, 10.0, 60.0), Color("#9a6232"))
	draw_circle(Vector2(301.0, 168.0), 30.0, Color("#5fb043"))
	draw_circle(Vector2(284.0, 176.0), 20.0, Color("#6fc04e"))
	draw_circle(Vector2(318.0, 178.0), 20.0, Color("#6fc04e"))
	for fruit in [Vector2(290.0, 160.0), Vector2(312.0, 172.0), Vector2(296.0, 186.0)]:
		draw_circle(fruit, 5.0, Color("#ff6b4a"))
	# Marco con parteluces.
	draw_rect(Rect2(frame.get_center().x - 5.0, glass.position.y, 10.0, glass.size.y), Color("#fffaf0"))
	draw_rect(Rect2(glass.position.x, frame.get_center().y - 5.0, glass.size.x, 10.0), Color("#fffaf0"))
	draw_line(glass.position + Vector2(18.0, 14.0), glass.position + Vector2(52.0, 14.0), Color(1, 1, 1, 0.7), 5.0, true)
	draw_line(glass.position + Vector2(18.0, 26.0), glass.position + Vector2(36.0, 26.0), Color(1, 1, 1, 0.6), 5.0, true)
	# Alféizar con maceta.
	_round_rect(Rect2(40.0, 268.0, 358.0, 18.0), 8.0, WOOD)
	draw_rect(Rect2(46.0, 270.0, 346.0, 4.0), Color(1, 1, 1, 0.3))
	_pot_plant(Vector2(108.0, 268.0), 0.9)
	_pot_plant(Vector2(336.0, 268.0), 0.7)
	# Cortinas con volados y lazo.
	_curtain(Rect2(22.0, 46.0, 86.0, 250.0), false)
	_curtain(Rect2(330.0, 46.0, 86.0, 250.0), true)
	_round_rect(Rect2(18.0, 38.0, 402.0, 16.0), 8.0, WOOD_DARK)
	for index in range(14):
		draw_circle(Vector2(32.0 + float(index) * 28.5, 60.0), 15.0, CURTAIN)
		draw_circle(Vector2(32.0 + float(index) * 28.5, 56.0), 15.0, Color("#fbc6d2"))


func _curtain(rect: Rect2, right_side: bool) -> void:
	var points := PackedVector2Array()
	var steps := 16
	var inner_x := rect.position.x if right_side else rect.end.x
	var outer_x := rect.end.x if right_side else rect.position.x
	points.append(Vector2(outer_x, rect.position.y))
	points.append(Vector2(inner_x, rect.position.y))
	for step in range(steps + 1):
		var t := float(step) / float(steps)
		var y := rect.position.y + t * rect.size.y
		# Se recoge en el lazo (60 %) y vuelve a abrirse abajo.
		var pinch := 1.0 - sin(clampf(t / 0.6, 0.0, 1.0) * PI * 0.5) * 0.55
		if t > 0.6:
			pinch = 0.45 + (t - 0.6) / 0.4 * 0.35
		var x := lerpf(outer_x, inner_x, pinch)
		points.append(Vector2(x, y))
	points.append(Vector2(outer_x, rect.end.y))
	draw_colored_polygon(points, CURTAIN)
	for fold in range(3):
		var fx := lerpf(outer_x, inner_x, 0.2 + float(fold) * 0.18)
		draw_line(Vector2(fx, rect.position.y + 10.0), Vector2(lerpf(outer_x, fx, 0.6), rect.position.y + rect.size.y * 0.6), CURTAIN_DARK, 3.0, true)
	for row in range(9):
		for column in range(3):
			var dot := Vector2(lerpf(outer_x, inner_x, 0.18 + float(column) * 0.18), rect.position.y + 22.0 + float(row) * 26.0)
			if row * 26 < int(rect.size.y * 0.55):
				draw_circle(dot, 2.6, Color(1, 1, 1, 0.55))
	var tie := Vector2(lerpf(outer_x, inner_x, 0.42), rect.position.y + rect.size.y * 0.6)
	_round_rect(Rect2(tie - Vector2(22.0, 7.0), Vector2(44.0, 14.0)), 7.0, Color("#e46e8a"))
	draw_circle(tie, 8.0, Color("#ff9db3"))


func _cloud(center: Vector2) -> void:
	var color := Color(1, 1, 1, 0.92)
	draw_circle(center, 16.0, color)
	draw_circle(center + Vector2(-18.0, 6.0), 12.0, color)
	draw_circle(center + Vector2(18.0, 6.0), 12.0, color)
	_round_rect(Rect2(center + Vector2(-28.0, 2.0), Vector2(56.0, 16.0)), 8.0, color)


# ---------------------------------------------------------------- repisas

func _draw_shelves() -> void:
	for shelf_y in [176.0, 262.0]:
		_round_rect(Rect2(830.0, shelf_y, 460.0, 16.0), 6.0, WOOD)
		draw_rect(Rect2(836.0, shelf_y + 2.0, 448.0, 4.0), Color(1, 1, 1, 0.3))
		draw_rect(Rect2(836.0, shelf_y + 12.0, 448.0, 4.0), WOOD_DARK)
		for bracket_x in [880.0, 1230.0]:
			draw_colored_polygon(PackedVector2Array([
				Vector2(bracket_x, shelf_y + 16.0), Vector2(bracket_x + 14.0, shelf_y + 16.0), Vector2(bracket_x + 14.0, shelf_y + 40.0)
			]), WOOD_DARK)
	# Frascos con tapas de colores (repisa alta).
	var jar_colors := [Color("#ff9db3"), Color("#7fd0e8"), Color("#ffc533"), Color("#9be07a"), Color("#ffad5a")]
	for index in range(5):
		var x := 990.0 + float(index) * 50.0
		var height := 40.0 + float(index % 2) * 8.0
		_jar(Rect2(x, 176.0 - height, 34.0, height), jar_colors[index])
	# Platos apilados, tazones y tarros (repisa baja).
	for plate in range(4):
		_round_rect(Rect2(1000.0, 252.0 - float(plate) * 7.0, 76.0, 9.0), 4.5, Color("#7fbcea") if plate % 2 == 0 else Color("#a9d6f5"))
	for bowl in range(3):
		_round_rect(Rect2(1104.0, 250.0 - float(bowl) * 9.0, 64.0, 12.0), 6.0, Color("#ffd166") if bowl % 2 == 0 else Color("#ffe39a"))
	_jar(Rect2(1190.0, 218.0, 36.0, 44.0), Color("#ff8a65"))
	_jar(Rect2(940.0, 222.0, 34.0, 40.0), Color("#c5e8a0"))


func _jar(rect: Rect2, content: Color) -> void:
	_round_rect(rect, 8.0, Color(0.85, 0.95, 1.0, 0.85))
	_round_rect(Rect2(rect.position.x + 3.0, rect.position.y + rect.size.y * 0.4, rect.size.x - 6.0, rect.size.y * 0.6 - 3.0), 6.0, content.lightened(0.15))
	_round_rect(Rect2(rect.position.x - 2.0, rect.position.y - 6.0, rect.size.x + 4.0, 10.0), 4.0, content.darkened(0.1))
	draw_line(rect.position + Vector2(7.0, 8.0), rect.position + Vector2(7.0, rect.size.y - 8.0), Color(1, 1, 1, 0.75), 3.0, true)


func _draw_hanging_rack() -> void:
	_round_rect(Rect2(1120.0, 290.0, 150.0, 10.0), 5.0, WOOD_DARK)
	for index in range(4):
		var x := 1138.0 + float(index) * 36.0
		draw_line(Vector2(x, 298.0), Vector2(x, 340.0), Color("#5f6a72"), 4.0, true)
		match index % 3:
			0:
				draw_circle(Vector2(x, 348.0), 10.0, Color("#5f6a72"))
			1:
				_round_rect(Rect2(x - 8.0, 338.0, 16.0, 22.0), 5.0, Color("#5f6a72"))
			_:
				for prong in [-5.0, 0.0, 5.0]:
					draw_line(Vector2(x + prong, 338.0), Vector2(x + prong, 356.0), Color("#5f6a72"), 2.5, true)


# ---------------------------------------------------------------- muebles

func _draw_counters() -> void:
	# Mostrador de fondo a lo largo de toda la cocina.
	_round_rect(Rect2(-10.0, 430.0, WIDTH + 20.0, 24.0), 10.0, WOOD_LIGHT)
	draw_rect(Rect2(0.0, 448.0, WIDTH, 6.0), WOOD_DARK)
	_gradient_rect(Rect2(0.0, 454.0, WIDTH, 120.0), WOOD, Color("#cf8f52"))
	for index in range(16):
		var x := 6.0 + float(index) * 82.0
		_round_rect(Rect2(x, 466.0, 74.0, 96.0), 10.0, Color("#eab176"))
		_round_rect(Rect2(x + 6.0, 472.0, 62.0, 84.0), 8.0, Color("#f0bd84"))
		draw_circle(Vector2(x + 37.0, 486.0), 4.5, WOOD_DARK)
	# Fregadero visible bajo la ventana (el chef va ahí a lavar).
	_round_rect(Rect2(112.0, 420.0, 120.0, 18.0), 8.0, Color("#cfdde4"))
	draw_line(Vector2(172.0, 420.0), Vector2(172.0, 396.0), Color("#8fa3ad"), 6.0, true)
	draw_line(Vector2(172.0, 396.0), Vector2(190.0, 396.0), Color("#8fa3ad"), 6.0, true)
	# Alacena lateral de madera entre las tarjetas y la mesa.
	_round_rect(Rect2(250.0, 300.0, 110.0, 270.0), 16.0, WOOD)
	_round_rect(Rect2(260.0, 312.0, 90.0, 110.0), 12.0, WOOD_LIGHT)
	_round_rect(Rect2(260.0, 432.0, 90.0, 126.0), 12.0, WOOD_LIGHT)
	draw_circle(Vector2(338.0, 368.0), 5.0, WOOD_DARK)
	draw_circle(Vector2(338.0, 494.0), 5.0, WOOD_DARK)


func _draw_stove() -> void:
	var body := Rect2(918.0, 330.0, 124.0, 240.0)
	_round_rect(Rect2(body.position + Vector2(5.0, 7.0), body.size), 18.0, Color(0.3, 0.2, 0.1, 0.16))
	_round_rect(body, 18.0, Color("#dfe7ec"))
	_round_rect(Rect2(926.0, 338.0, 108.0, 40.0), 12.0, Color("#f2f6f8"))
	for knob in range(3):
		draw_circle(Vector2(948.0 + float(knob) * 32.0, 358.0), 8.0, Color("#7f8f99"))
		draw_circle(Vector2(948.0 + float(knob) * 32.0, 358.0), 4.0, Color("#ff8a65"))
	_round_rect(Rect2(930.0, 392.0, 100.0, 120.0), 14.0, Color("#5d6b74"))
	var glow := 0.2 if _reduce else 0.18 + sin(_time * 2.0) * 0.06
	_round_rect(Rect2(940.0, 404.0, 80.0, 70.0), 10.0, Color(1.0, 0.62, 0.3, glow))
	draw_line(Vector2(938.0, 492.0), Vector2(1022.0, 492.0), Color("#c5d1d8"), 6.0, true)
	# Olla con vapor sobre el horno.
	_round_rect(Rect2(944.0, 300.0, 72.0, 32.0), 10.0, Color("#ff8a65"))
	_round_rect(Rect2(938.0, 294.0, 84.0, 10.0), 5.0, Color("#e8673f"))
	draw_circle(Vector2(980.0, 290.0), 5.0, Color("#e8673f"))


func _draw_floor() -> void:
	_gradient_rect(Rect2(0.0, 566.0, WIDTH, HEIGHT - 566.0), FLOOR, Color("#f3bf8f"))
	draw_rect(Rect2(0.0, 566.0, WIDTH, 6.0), Color(0.55, 0.3, 0.12, 0.18))
	for index in range(26):
		var x := float(index) * 64.0 - 160.0
		draw_line(Vector2(x + 80.0, 572.0), Vector2(x + (x - 560.0) * 0.35, HEIGHT), FLOOR_LINE, 2.0, true)
	for row in range(4):
		var y := 600.0 + float(row) * 34.0 + float(row * row) * 3.0
		draw_line(Vector2(0.0, y), Vector2(WIDTH, y), FLOOR_LINE, 2.0)


# ---------------------------------------------------------------- plantas y verduras

func _draw_side_plants() -> void:
	# Plantas que asoman por los bordes laterales, a media altura.
	_bush(Vector2(-6.0, 330.0), 0.9, -10.0)
	_bush(Vector2(-10.0, 470.0), 1.0, 10.0)
	_bush(Vector2(1290.0, 300.0), 0.8, 190.0)
	_bush(Vector2(1290.0, 470.0), 0.9, 170.0)
	_pot_plant(Vector2(26.0, 430.0), 0.8)


func _draw_crate() -> void:
	var crate := Rect2(14.0, 600.0, 250.0, 120.0)
	_round_rect(Rect2(crate.position + Vector2(6.0, 8.0), crate.size), 12.0, Color(0.35, 0.2, 0.08, 0.2))
	var foods := [
		["lechuga", Vector2(40.0, 548.0), 84.0],
		["tomate", Vector2(108.0, 556.0), 70.0],
		["zanahoria", Vector2(166.0, 540.0), 76.0],
		["manzana", Vector2(18.0, 572.0), 56.0],
		["tomate", Vector2(198.0, 566.0), 58.0]
	]
	for food in foods:
		var texture := ArtAssets.food_texture(String(food[0]))
		if texture != null:
			var size := float(food[2])
			draw_texture_rect(texture, Rect2(food[1] as Vector2, Vector2(size, size)), false)
	_round_rect(crate, 12.0, WOOD)
	for plank in range(3):
		var y := crate.position.y + 10.0 + float(plank) * 36.0
		_round_rect(Rect2(crate.position.x + 8.0, y, crate.size.x - 16.0, 28.0), 8.0, WOOD_LIGHT)
		draw_line(Vector2(crate.position.x + 24.0, y + 14.0), Vector2(crate.end.x - 24.0, y + 12.0), WOOD_LINE, 2.0, true)
	for nail_x in [crate.position.x + 18.0, crate.end.x - 18.0]:
		for nail_y in [crate.position.y + 24.0, crate.position.y + 60.0, crate.position.y + 96.0]:
			draw_circle(Vector2(nail_x, nail_y), 3.5, WOOD_DARK)


func _draw_corner_plants() -> void:
	_bush(Vector2(-20.0, 730.0), 1.3, -60.0)
	_bush(Vector2(300.0, 735.0), 0.9, -100.0)
	_bush(Vector2(1300.0, 735.0), 1.3, -120.0)
	_bush(Vector2(1000.0, 740.0), 0.8, -80.0)
	for daisy in [Vector2(64.0, 690.0), Vector2(278.0, 676.0), Vector2(1220.0, 664.0), Vector2(1020.0, 700.0)]:
		_daisy(daisy)


func _pot_plant(base: Vector2, scale_factor: float) -> void:
	var s := scale_factor
	for index in range(5):
		var angle := deg_to_rad(-90.0 + (float(index) - 2.0) * 28.0)
		_leaf(base + Vector2(0.0, -30.0 * s), angle, 34.0 * s, 16.0 * s)
	draw_colored_polygon(PackedVector2Array([
		base + Vector2(-20.0, -32.0) * s, base + Vector2(20.0, -32.0) * s,
		base + Vector2(15.0, 0.0) * s, base + Vector2(-15.0, 0.0) * s
	]), Color("#e8823a"))
	_round_rect(Rect2(base + Vector2(-23.0, -38.0) * s, Vector2(46.0, 10.0) * s), 4.0 * s, Color("#f7a24f"))


func _bush(base: Vector2, scale_factor: float, direction: float) -> void:
	for index in range(7):
		var angle := deg_to_rad(direction + (float(index) - 3.0) * 22.0)
		_leaf(base, angle, (70.0 + float(index % 3) * 14.0) * scale_factor, 34.0 * scale_factor)


func _leaf(origin: Vector2, angle: float, length: float, width: float) -> void:
	var dir := Vector2.from_angle(angle)
	var normal := dir.orthogonal()
	var upper := PackedVector2Array()
	var lower := PackedVector2Array()
	for step in range(11):
		var t := float(step) / 10.0
		var bulge := sin(PI * pow(t, 0.8)) * width * 0.5
		upper.append(origin + dir * (t * length) + normal * bulge)
		lower.append(origin + dir * (t * length) - normal * bulge)
	var outline := PackedVector2Array(upper)
	for step in range(9, 0, -1):
		outline.append(lower[step])
	draw_colored_polygon(outline, LEAF)
	var shade := PackedVector2Array()
	for step in range(11):
		shade.append(origin + dir * (float(step) / 10.0 * length))
	for step in range(9, 0, -1):
		shade.append(lower[step])
	draw_colored_polygon(shade, LEAF_DARK)
	draw_line(origin, origin + dir * length * 0.85, LEAF_LIGHT, 2.0, true)


func _daisy(center: Vector2) -> void:
	for petal in range(8):
		var angle := float(petal) * TAU / 8.0
		draw_circle(center + Vector2.from_angle(angle) * 9.0, 6.5, Color("#fffdf5"))
	draw_circle(center, 6.0, Color("#ffc533"))


func _draw_steam() -> void:
	for index in range(4):
		var phase := _time * 0.9 + float(index) * 1.4
		var x := 972.0 + sin(phase) * 10.0 + float(index) * 6.0
		var y := 286.0 - fposmod(_time * 30.0 + float(index) * 22.0, 80.0)
		var alpha := clampf((y - 206.0) / 80.0, 0.0, 1.0) * 0.35
		draw_circle(Vector2(x, y), 7.0 + float(index), Color(STEAM.r, STEAM.g, STEAM.b, alpha))


# ---------------------------------------------------------------- utilidades

func _gradient_rect(rect: Rect2, top: Color, bottom: Color) -> void:
	draw_polygon(
		PackedVector2Array([rect.position, Vector2(rect.end.x, rect.position.y), rect.end, Vector2(rect.position.x, rect.end.y)]),
		PackedColorArray([top, top, bottom, bottom])
	)


func _round_rect(rect: Rect2, radius: float, color: Color) -> void:
	# Polígono único: los colores translúcidos no muestran costuras.
	var r := minf(minf(radius, rect.size.x * 0.5), rect.size.y * 0.5)
	var points := PackedVector2Array()
	var corners := [
		[Vector2(rect.end.x - r, rect.position.y + r), -PI * 0.5],
		[Vector2(rect.end.x - r, rect.end.y - r), 0.0],
		[Vector2(rect.position.x + r, rect.end.y - r), PI * 0.5],
		[Vector2(rect.position.x + r, rect.position.y + r), PI]
	]
	for corner in corners:
		for step in range(7):
			var angle: float = float(corner[1]) + PI * 0.5 * float(step) / 6.0
			points.append((corner[0] as Vector2) + Vector2.from_angle(angle) * r)
	draw_colored_polygon(points, color)
