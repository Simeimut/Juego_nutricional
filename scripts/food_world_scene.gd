extends AdventureWorld

const BG_MARKET := "res://assets/backgrounds/fondo_mercado_nivel2.jpg"
const BG_CASHIER := "res://mercado_primera_persona/mercado_fp_caja.jpg"
const BG_DUENA := "res://mercado_primera_persona/duena_mercado_animaciones.png"
const BG_DAIRY_CLOSED := "res://mercado_primera_persona/mercado_fp_lacteos_cerrado.jpg"
const BG_DAIRY_OPEN := "res://mercado_primera_persona/mercado_fp_lacteos_abierto.jpg"
const MarketBattleScript := preload("res://scripts/market_nutrition_battle.gd")

const JUNK_TEXTURES := {
	"pastel": "res://nivel_2_batallas/villanos/pastel_villano.png",
	"dona": "res://nivel_2_batallas/villanos/dona_villana.png",
	"refresco": "res://nivel_2_batallas/villanos/refresco_villano.png",
	"papitas": "res://nivel_2_batallas/villanos/papitas_villanas.png"
}
const PRODUCT_TEXTURE_FALLBACKS := {
	"limon": "res://nuevo_diseño_cocina/food/alimentos_sanos_enteros_individuales/limon.png",
	"aguacate": "res://nuevo_diseño_cocina/food/alimentos_sanos_enteros_individuales/aguacate.png"
}
const DEPT_BACKGROUNDS := {
	"frutas": "res://mercado_primera_persona/mercado_fp_frutas.jpg",
	"verduras": "res://mercado_primera_persona/mercado_fp_verduras.jpg",
	"granos": "res://mercado_primera_persona/mercado_fp_granos.jpg",
	"lacteos": BG_DAIRY_CLOSED,
	"proteinas": "res://mercado_primera_persona/mercado_fp_proteinas.jpg",
	"comida_chatarra": "res://nivel_2_batallas/mercado_fp_comida_chatarra.jpg",
	"mesas_sillas": "res://mercado_primera_persona/mercado_fp_mesas_sillas.jpg"
}
const DEPT_NAMES := {
	"frutas": "Frutas",
	"verduras": "Verduras",
	"granos": "Granos",
	"lacteos": "Lácteos",
	"proteinas": "Proteínas",
	"comida_chatarra": "Comida chatarra",
	"mesas_sillas": "Mesas y sillas"
}
const DEPT_ORDER := ["frutas", "verduras", "granos", "lacteos", "proteinas", "comida_chatarra", "mesas_sillas"]
const JUNK_IDS := ["pastel", "dona", "refresco", "papitas"]
const MARKET_DISPLAY_SAMPLES := [
	{"id": "manzana", "position": Vector2(44, 203)},
	{"id": "platano", "position": Vector2(96, 203)},
	{"id": "naranja", "position": Vector2(148, 203)},
	{"id": "fresa", "position": Vector2(194, 203)},
	{"id": "limon", "position": Vector2(236, 203)},
	{"id": "aguacate", "position": Vector2(278, 203)},
	{"id": "pastel", "position": Vector2(48, 330)},
	{"id": "dona", "position": Vector2(106, 330)},
	{"id": "refresco", "position": Vector2(164, 330)},
	{"id": "papitas", "position": Vector2(222, 330)},
	{"id": "lechuga", "position": Vector2(385, 252)},
	{"id": "tomate", "position": Vector2(430, 252)},
	{"id": "zanahoria", "position": Vector2(475, 252)},
	{"id": "maiz", "position": Vector2(385, 354)},
	{"id": "brocoli", "position": Vector2(430, 354)},
	{"id": "papa", "position": Vector2(475, 354)},
	{"id": "arroz", "position": Vector2(553, 252)},
	{"id": "avena", "position": Vector2(610, 252)},
	{"id": "frijoles", "position": Vector2(668, 252)},
	{"id": "lentejas", "position": Vector2(553, 354)},
	{"id": "tortillas", "position": Vector2(610, 354)},
	{"id": "pan", "position": Vector2(668, 354)},
	{"id": "leche", "position": Vector2(744, 256)},
	{"id": "yogur", "position": Vector2(790, 256)},
	{"id": "queso", "position": Vector2(824, 256)},
	{"id": "mantequilla", "position": Vector2(744, 356)},
	{"id": "queso_panela", "position": Vector2(790, 356)},
	{"id": "huevo", "position": Vector2(914, 252)},
	{"id": "pechuga_pollo", "position": Vector2(955, 252)},
	{"id": "filete_pescado", "position": Vector2(996, 252)}
]

# Catalog: unique normalized id, visible name, category, price (coins)
const CATALOG := [
	{"id":"manzana", "name":"Manzana", "category":"frutas", "price":4},
	{"id":"platano", "name":"Plátano", "category":"frutas", "price":3},
	{"id":"naranja", "name":"Naranja", "category":"frutas", "price":4},
	{"id":"fresa", "name":"Fresa", "category":"frutas", "price":5},
	{"id":"limon", "name":"Limón", "category":"frutas", "price":2},
	{"id":"aguacate", "name":"Aguacate", "category":"frutas", "price":5},
	{"id":"lechuga", "name":"Lechuga", "category":"verduras", "price":4},
	{"id":"tomate", "name":"Tomate", "category":"verduras", "price":3},
	{"id":"zanahoria", "name":"Zanahoria", "category":"verduras", "price":3},
	{"id":"maiz", "name":"Maíz", "category":"verduras", "price":3},
	{"id":"brocoli", "name":"Brócoli", "category":"verduras", "price":4},
	{"id":"papa", "name":"Papa", "category":"verduras", "price":3},
	{"id":"arroz", "name":"Arroz", "category":"granos", "price":4},
	{"id":"avena", "name":"Avena", "category":"granos", "price":3},
	{"id":"frijoles", "name":"Frijoles", "category":"granos", "price":4},
	{"id":"lentejas", "name":"Lentejas", "category":"granos", "price":4},
	{"id":"tortillas", "name":"Tortilla", "category":"granos", "price":3},
	{"id":"pan", "name":"Pan integral", "category":"granos", "price":3},
	{"id":"leche", "name":"Leche", "category":"lacteos", "price":4},
	{"id":"yogur", "name":"Yogur", "category":"lacteos", "price":4},
	{"id":"queso", "name":"Queso", "category":"lacteos", "price":5},
	{"id":"mantequilla", "name":"Mantequilla", "category":"lacteos", "price":3},
	{"id":"queso_panela", "name":"Queso panela", "category":"lacteos", "price":5},
	{"id":"huevo", "name":"Huevo", "category":"proteinas", "price":3},
	{"id":"pechuga_pollo", "name":"Pollo", "category":"proteinas", "price":6},
	{"id":"filete_pescado", "name":"Pescado", "category":"proteinas", "price":6},
	{"id":"pastel", "name":"Pastel", "category":"comida_chatarra", "price":6},
	{"id":"dona", "name":"Dona", "category":"comida_chatarra", "price":4},
	{"id":"refresco", "name":"Refresco", "category":"comida_chatarra", "price":5},
	{"id":"papitas", "name":"Papitas", "category":"comida_chatarra", "price":4}
]

# Areas in general market (1280x720) for click/approach interaction.
const DEPT_ZONES := {
	"frutas": Rect2(20, 190, 340, 70),
	"verduras": Rect2(360, 165, 170, 325),
	"granos": Rect2(530, 165, 190, 325),
	"lacteos": Rect2(720, 165, 160, 325),
	"proteinas": Rect2(880, 165, 130, 325),
	"comida_chatarra": Rect2(20, 280, 230, 130),
	"mesas_sillas": Rect2(1040, 385, 225, 280),
	"caja": Rect2(310, 280, 60, 135)
}

var _catalog_by_id: Dictionary = {}
var _cart: Dictionary = {} # id -> qty (temporary, not paid)
var _mode: String = "market" # market | dept | cashier
var _active_dept: String = ""
var _pay_locked: bool = false
var _dairy_open: bool = false
var _is_market_tired: bool = false
var _battle_ui: Control
var _eating_overlay: Control
var _eat_at_tables_button: Button
var _player_frozen := false
var _player_control_was_enabled := true

# UI nodes
var _overlay: CanvasLayer
var _dept_layer: Control
var _dept_bg: TextureRect
var _dept_title: Label
var _dept_products: Control
var _dept_hint_panel: PanelContainer
var _dept_hint: Label
var _cart_panel: PanelContainer
var _cart_label: Label
var _cart_list: VBoxContainer
var _cart_total_label: Label
var _open_cashier_btn: Button
var _status_label: Label
var _cashier_layer: Control
var _cashier_bg: TextureRect
var _cashier_foreground: TextureRect
var _cashier_panel: PanelContainer
var _dept_top_bar: HBoxContainer
var _cashier_list: VBoxContainer
var _cashier_total: Label
var _cashier_wallet: Label
var _cashier_message: Label
var _pay_btn: Button
var _cashier_back_btn: Button
var _dairy_toggle_btn: Button
var _duena: AnimatedSprite2D
var _duena_idle_toggle: float = 0.0

@onready var _market_backdrop: Node2D = get_node_or_null("MarketBackdrop") as Node2D
@onready var _pickups_root: Node2D = get_node_or_null("Pickups") as Node2D
@onready var _display_food: Node2D = get_node_or_null("DisplayFood") as Node2D
@onready var _zone_labels: Node2D = get_node_or_null("ZoneLabels") as Node2D
@onready var _basket: MarketBasket = get_node_or_null("Props/MarketBasket") as MarketBasket

func _ready() -> void:
	super._ready()
	hud.apply_level_identity("02 · Mundo de alimentos", Color("#E99A42"), "orange")
	hud.show_inventory = false
	hud.info_text = ""
	var inventory_panel := hud.get_node_or_null("Root/InventoryPanel") as Control
	if inventory_panel != null:
		inventory_panel.visible = false
	var info_panel := hud.get_node_or_null("Root/InfoPanel") as Control
	if info_panel != null:
		info_panel.visible = false
	_build_catalog_index()
	_hide_legacy_market_nodes()
	_populate_market_display()
	_build_market_ui()
	_refresh_all_ui()
	get_viewport().size_changed.connect(_on_market_viewport_changed)
	call_deferred("_on_market_viewport_changed")
	GameState.progress_changed.connect(_refresh_all_ui)
	AudioManager.start_ambience("market")

func _exit_tree() -> void:
	AudioManager.stop_ambience()
	if get_viewport().size_changed.is_connected(_on_market_viewport_changed):
		get_viewport().size_changed.disconnect(_on_market_viewport_changed)
	if GameState.progress_changed.is_connected(_refresh_all_ui):
		GameState.progress_changed.disconnect(_refresh_all_ui)

func _build_catalog_index() -> void:
	_catalog_by_id.clear()
	for item_v in CATALOG:
		var item: Dictionary = item_v
		var id := GameState.normalize_ingredient_id(String(item.get("id", "")))
		if id == "":
			continue
		_catalog_by_id[id] = item

func _hide_legacy_market_nodes() -> void:
	# Keep the main backdrop/player/basket visuals, but hide old static pickup clutter.
	if _pickups_root != null:
		_pickups_root.visible = false
		for c in _pickups_root.get_children():
			if c is CanvasItem:
				(c as CanvasItem).visible = false
			if c is Node:
				c.set_process(false)
	if _display_food != null:
		_display_food.visible = true
	for node in get_tree().get_nodes_in_group("ingredient_collectibles"):
		var p := node as Area2D
		if p == null:
			continue
		p.monitoring = false
		p.monitorable = false
		p.visible = false
		p.set_process(false)
	if _basket != null:
		_basket.visible = true

func _populate_market_display() -> void:
	if _display_food == null:
		return
	for child in _display_food.get_children():
		child.queue_free()
	for sample_v in MARKET_DISPLAY_SAMPLES:
		var sample: Dictionary = sample_v
		var ingredient_id := String(sample.get("id", ""))
		var texture := _product_texture(ingredient_id)
		if texture == null:
			push_warning("No se pudo cargar la muestra del mercado: %s" % ingredient_id)
			continue
		var sprite := Sprite2D.new()
		sprite.texture = texture
		var sample_position: Vector2 = sample["position"]
		sprite.position = sample_position
		sprite.z_index = 0
		ArtAssets.fit_sprite(sprite, texture, 34.0)
		ArtAssets.add_shadow(sprite, texture)
		_display_food.add_child(sprite)

func _process(delta: float) -> void:
	super._process(delta)
	_update_dept_prompt()
	_update_duena_idle(delta)

func _unhandled_input(event: InputEvent) -> void:
	if _mode != "market":
		return
	var pointer := _decode_pointer(event)
	if pointer.is_empty() or not bool(pointer["is_press"]):
		return
	var world := pointer["world_position"] as Vector2
	var dept := _dept_at_point(world)
	if dept == "":
		return
	_open_department_or_cashier(dept)
	get_viewport().set_input_as_handled()

func _update_dept_prompt() -> void:
	if _mode != "market" or player == null:
		return
	var near := _dept_near_player()
	if near == "":
		if hud != null and _nearby == null:
			hud.set_prompt("")
		return
	if hud != null and _nearby == null:
		if near == "caja":
			hud.set_prompt("Caja: presiona E o haz clic para pagar")
		else:
			hud.set_prompt("Entrar a %s (E o clic)" % String(DEPT_NAMES.get(near, near)))

func _on_interact() -> void:
	if _mode == "market":
		var near := _dept_near_player()
		if near != "":
			_open_department_or_cashier(near)
			if hud != null:
				hud.notify_tutorial_action("interact")
			return
	super._on_interact()

func _dept_at_point(world: Vector2) -> String:
	for id_v in DEPT_ORDER:
		var id := String(id_v)
		var rect: Rect2 = DEPT_ZONES.get(id, Rect2())
		if rect.has_point(world):
			return id
	var caja_rect: Rect2 = DEPT_ZONES.get("caja", Rect2())
	if caja_rect.has_point(world):
		return "caja"
	return ""

func _dept_near_player() -> String:
	if player == null:
		return ""
	for id_v in DEPT_ORDER:
		var id := String(id_v)
		var rect: Rect2 = DEPT_ZONES.get(id, Rect2())
		if rect.grow(30.0).has_point(player.global_position):
			return id
	var caja_rect: Rect2 = DEPT_ZONES.get("caja", Rect2())
	if caja_rect.grow(30.0).has_point(player.global_position):
		return "caja"
	return ""

func _open_department_or_cashier(id: String) -> void:
	AudioManager.play_click()
	if id == "caja":
		_open_cashier()
	else:
		_open_department(id)

func _make_panel_style(fill: Color, border: Color, radius: int = 16) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fill
	s.border_color = border
	s.set_border_width_all(3)
	s.border_width_bottom = 5
	s.set_corner_radius_all(radius)
	s.content_margin_left = 12
	s.content_margin_right = 12
	s.content_margin_top = 8
	s.content_margin_bottom = 8
	s.shadow_color = Color(0.2, 0.14, 0.08, 0.18)
	s.shadow_size = 6
	s.shadow_offset = Vector2(0, 3)
	return s

func _make_button(text: String, fill: Color, border: Color) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_size_override("font_size", 16)
	b.add_theme_color_override("font_color", Color("#3E2A14"))
	b.add_theme_color_override("font_hover_color", Color("#3E2A14"))
	b.add_theme_color_override("font_pressed_color", Color("#3E2A14"))
	b.add_theme_color_override("font_disabled_color", Color("#4c3525"))
	b.add_theme_stylebox_override("normal", _make_panel_style(fill, border, 14))
	b.add_theme_stylebox_override("hover", _make_panel_style(fill.lightened(0.05), border.lightened(0.08), 14))
	b.add_theme_stylebox_override("pressed", _make_panel_style(fill.darkened(0.05), border, 14))
	b.add_theme_stylebox_override("disabled", _make_panel_style(Color(0.86,0.84,0.8,0.9), Color(0.7,0.68,0.64), 14))
	return b

func _build_market_ui() -> void:
	_overlay = CanvasLayer.new()
	_overlay.name = "MarketUILayer"
	_overlay.layer = 20
	add_child(_overlay)

	# Compact cart summary stays clear of the market fixtures.
	_cart_panel = PanelContainer.new()
	_cart_panel.name = "CartPanel"
	_cart_panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_cart_panel.offset_left = -310.0
	_cart_panel.offset_top = 12.0
	_cart_panel.offset_right = -18.0
	_cart_panel.offset_bottom = 74.0
	var cart_panel_style := _make_panel_style(Color(1.0,0.97,0.91,0.96), Color("#D8B37A"), 18)
	cart_panel_style.content_margin_top = 4.0
	cart_panel_style.content_margin_bottom = 4.0
	cart_panel_style.set_border_width_all(2)
	cart_panel_style.border_width_bottom = 3
	_cart_panel.add_theme_stylebox_override("panel", cart_panel_style)
	_overlay.add_child(_cart_panel)
	var cart_v := HBoxContainer.new()
	cart_v.add_theme_constant_override("separation", 6)
	_cart_panel.add_child(cart_v)
	_cart_label = Label.new()
	_cart_label.text = "Canasta (0)"
	_cart_label.custom_minimum_size = Vector2(100, 0)
	_cart_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cart_label.add_theme_font_size_override("font_size", 15)
	_cart_label.add_theme_color_override("font_color", Color("#5A3A1E"))
	cart_v.add_child(_cart_label)
	var cart_scroll := ScrollContainer.new()
	cart_scroll.visible = false
	cart_v.add_child(cart_scroll)
	_cart_list = VBoxContainer.new()
	_cart_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cart_list.add_theme_constant_override("separation", 4)
	cart_scroll.add_child(_cart_list)
	_cart_total_label = Label.new()
	_cart_total_label.text = "Total: 0"
	_cart_total_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_cart_total_label.add_theme_font_size_override("font_size", 16)
	_cart_total_label.add_theme_color_override("font_color", Color("#2D5A2D"))
	cart_v.add_child(_cart_total_label)
	_cart_total_label.custom_minimum_size = Vector2(42, 0)
	_cart_total_label.add_theme_font_size_override("font_size", 13)
	_open_cashier_btn = _make_button("Ir a caja", Color("#F6D27A"), Color("#D7A84A"))
	_open_cashier_btn.custom_minimum_size = Vector2(90, 36)
	var compact_cart_style := _make_panel_style(Color("#F6D27A"), Color("#D7A84A"), 12)
	compact_cart_style.content_margin_left = 4.0
	compact_cart_style.content_margin_right = 4.0
	compact_cart_style.content_margin_top = 3.0
	compact_cart_style.content_margin_bottom = 3.0
	compact_cart_style.set_border_width_all(1)
	compact_cart_style.border_width_bottom = 2
	_open_cashier_btn.add_theme_stylebox_override("normal", compact_cart_style)
	_open_cashier_btn.add_theme_stylebox_override("hover", compact_cart_style)
	_open_cashier_btn.add_theme_stylebox_override("pressed", compact_cart_style)
	_open_cashier_btn.add_theme_font_size_override("font_size", 13)
	_open_cashier_btn.pressed.connect(_open_cashier)
	cart_v.add_child(_open_cashier_btn)

	_status_label = Label.new()
	_status_label.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_status_label.offset_left = 22.0
	_status_label.offset_top = -42.0
	_status_label.offset_right = 922.0
	_status_label.offset_bottom = -18.0
	_status_label.add_theme_font_size_override("font_size", 14)
	_status_label.add_theme_color_override("font_color", Color("#5A3A1E"))
	_status_label.add_theme_color_override("font_outline_color", Color(1,1,1,0.9))
	_status_label.add_theme_constant_override("outline_size", 4)
	_overlay.add_child(_status_label)

	# Department first-person layer
	_dept_layer = Control.new()
	_dept_layer.name = "DeptLayer"
	_dept_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dept_layer.visible = false
	_overlay.add_child(_dept_layer)
	_dept_bg = TextureRect.new()
	_dept_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dept_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_dept_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_dept_layer.add_child(_dept_bg)
	var dept_dim := ColorRect.new()
	dept_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dept_dim.color = Color(0.12, 0.09, 0.06, 0.08)
	dept_dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dept_layer.add_child(dept_dim)

	var top_bar := HBoxContainer.new()
	top_bar.position = Vector2(20, 16)
	top_bar.size = Vector2(410, 46)
	top_bar.add_theme_constant_override("separation", 10)
	_dept_top_bar = top_bar
	_dept_layer.add_child(top_bar)
	var back_btn := _make_button("Volver al mercado", Color("#FFF8E8"), Color("#D8B37A"))
	back_btn.custom_minimum_size = Vector2(190, 42)
	back_btn.pressed.connect(_close_department)
	top_bar.add_child(back_btn)
	_dairy_toggle_btn = _make_button("Abrir refrigerador", Color("#E5F3FA"), Color("#93BED1"))
	_dairy_toggle_btn.custom_minimum_size = Vector2(190, 42)
	_dairy_toggle_btn.visible = false
	_dairy_toggle_btn.pressed.connect(_toggle_dairy_case)
	top_bar.add_child(_dairy_toggle_btn)
	_dept_title = Label.new()
	_dept_title.text = "Departamento"
	_dept_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_dept_title.add_theme_font_size_override("font_size", 25)
	_dept_title.add_theme_color_override("font_color", Color("#5A3A1E"))
	_dept_title.add_theme_color_override("font_outline_color", Color(1.0,0.97,0.88,0.95))
	_dept_title.add_theme_constant_override("outline_size", 2)
	_dept_title.position = Vector2(450, 35)
	_dept_title.size = Vector2(380, 66)
	_dept_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_dept_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_dept_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dept_title.z_index = 4
	_dept_layer.add_child(_dept_title)

	_dept_products = Control.new()
	_dept_products.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dept_products.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dept_layer.add_child(_dept_products)
	_dept_hint_panel = PanelContainer.new()
	_dept_hint_panel.anchor_left = 0.5
	_dept_hint_panel.anchor_top = 1.0
	_dept_hint_panel.anchor_right = 0.5
	_dept_hint_panel.anchor_bottom = 1.0
	_dept_hint_panel.offset_left = -400.0
	_dept_hint_panel.offset_top = -62.0
	_dept_hint_panel.offset_right = 400.0
	_dept_hint_panel.offset_bottom = -14.0
	_dept_hint_panel.visible = false
	_dept_hint_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var hint_style := StyleBoxFlat.new()
	hint_style.bg_color = Color("#fff9eb")
	hint_style.border_color = Color("#bd986b")
	hint_style.set_border_width_all(2)
	hint_style.set_corner_radius_all(22)
	hint_style.content_margin_left = 12.0
	hint_style.content_margin_right = 12.0
	hint_style.content_margin_top = 5.0
	hint_style.content_margin_bottom = 5.0
	hint_style.shadow_color = Color(0.2, 0.14, 0.08, 0.18)
	hint_style.shadow_size = 5
	hint_style.shadow_offset = Vector2(0.0, 2.0)
	_dept_hint_panel.add_theme_stylebox_override("panel", hint_style)
	_overlay.add_child(_dept_hint_panel)
	_dept_hint = Label.new()
	_dept_hint.text = "Haz clic en un producto para agregarlo a tu canasta."
	_dept_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_dept_hint.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_dept_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_dept_hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_dept_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_dept_hint.add_theme_font_size_override("font_size", 14)
	_dept_hint.add_theme_color_override("font_color", Color("#4c3525"))
	_dept_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dept_hint_panel.add_child(_dept_hint)

	# Cashier layer
	_cashier_layer = Control.new()
	_cashier_layer.name = "CashierLayer"
	_cashier_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_cashier_layer.visible = false
	_overlay.add_child(_cashier_layer)
	_cashier_bg = TextureRect.new()
	_cashier_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	_cashier_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_cashier_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_cashier_bg.texture = _load_market_texture(BG_CASHIER)
	_cashier_layer.add_child(_cashier_bg)

	_duena = AnimatedSprite2D.new()
	_duena.name = "Duena"
	_duena.position = Vector2(500, 205)
	_duena.scale = Vector2(0.72, 0.72)
	_duena.z_index = 1
	_cashier_layer.add_child(_duena)
	_setup_duena_frames()
	_duena.play("idle")

	if _cashier_bg.texture != null:
		var foreground_atlas := AtlasTexture.new()
		foreground_atlas.atlas = _cashier_bg.texture
		foreground_atlas.region = Rect2(5, 400, 1366, 368)
		_cashier_foreground = TextureRect.new()
		_cashier_foreground.position = Vector2(0, 375)
		_cashier_foreground.size = Vector2(1280, 345)
		_cashier_foreground.texture = foreground_atlas
		_cashier_foreground.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_cashier_foreground.stretch_mode = TextureRect.STRETCH_SCALE
		_cashier_foreground.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_cashier_foreground.z_index = 2
		_cashier_layer.add_child(_cashier_foreground)

	_cashier_panel = PanelContainer.new()
	_cashier_panel.anchor_left = 0.0
	_cashier_panel.anchor_top = 0.0
	_cashier_panel.anchor_right = 0.0
	_cashier_panel.anchor_bottom = 1.0
	_cashier_panel.offset_left = 20.0
	_cashier_panel.offset_top = 116.0
	_cashier_panel.offset_right = 420.0
	_cashier_panel.offset_bottom = -18.0
	_cashier_panel.z_index = 4
	_cashier_panel.add_theme_stylebox_override("panel", _make_panel_style(Color(1.0,0.97,0.91,0.95), Color("#D8B37A"), 20))
	_cashier_layer.add_child(_cashier_panel)
	var cv := VBoxContainer.new()
	cv.add_theme_constant_override("separation", 8)
	_cashier_panel.add_child(cv)
	var ct := Label.new()
	ct.text = "Caja del mercado"
	ct.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ct.add_theme_font_size_override("font_size", 23)
	ct.add_theme_color_override("font_color", Color("#5A3A1E"))
	cv.add_child(ct)
	_cashier_wallet = Label.new()
	_cashier_wallet.add_theme_font_size_override("font_size", 16)
	_cashier_wallet.add_theme_color_override("font_color", Color("#355C35"))
	cv.add_child(_cashier_wallet)
	var cscroll := ScrollContainer.new()
	cscroll.custom_minimum_size = Vector2(0, 230)
	cscroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cv.add_child(cscroll)
	_cashier_list = VBoxContainer.new()
	_cashier_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cashier_list.add_theme_constant_override("separation", 6)
	cscroll.add_child(_cashier_list)
	_cashier_total = Label.new()
	_cashier_total.add_theme_font_size_override("font_size", 20)
	_cashier_total.add_theme_color_override("font_color", Color("#2D5A2D"))
	cv.add_child(_cashier_total)
	_cashier_message = Label.new()
	_cashier_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_cashier_message.add_theme_font_size_override("font_size", 15)
	_cashier_message.add_theme_color_override("font_color", Color("#8A3A2E"))
	cv.add_child(_cashier_message)
	var btn_row := HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 8)
	cv.add_child(btn_row)
	_cashier_back_btn = _make_button("Volver", Color("#FFF8E8"), Color("#D8B37A"))
	_cashier_back_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cashier_back_btn.pressed.connect(_close_cashier)
	btn_row.add_child(_cashier_back_btn)
	var garden_btn := _make_button("Ir al huerto", Color("#E9F4D9"), Color("#8DB36A"))
	garden_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	garden_btn.pressed.connect(func(): SceneManager.go("res://scenes/garden.tscn"))
	btn_row.add_child(garden_btn)
	_pay_btn = _make_button("Pagar", Color("#F6D27A"), Color("#D7A84A"))
	_pay_btn.custom_minimum_size = Vector2(0, 44)
	_pay_btn.pressed.connect(_on_pay_pressed)
	cv.add_child(_pay_btn)
	_overlay.move_child(_cart_panel, _overlay.get_child_count() - 1)
	_overlay.move_child(_status_label, _overlay.get_child_count() - 1)

func _on_market_viewport_changed() -> void:
	var viewport_size := get_viewport().get_visible_rect().size
	if viewport_size.x <= 0.0 or viewport_size.y <= 0.0:
		return
	var scale_x := viewport_size.x / 1280.0
	var scale_y := viewport_size.y / 720.0
	if _dept_top_bar != null:
		_dept_top_bar.position = Vector2(20.0, 16.0 * scale_y)
		_dept_top_bar.size = Vector2(minf(410.0, viewport_size.x - 32.0), 46.0 * scale_y)
	if _dept_title != null:
		_dept_title.position = Vector2(450.0 * scale_x, 35.0 * scale_y)
		_dept_title.size = Vector2(380.0 * scale_x, 66.0 * scale_y)
	if _dept_hint_panel != null:
		var hint_width := minf(800.0 * scale_x, viewport_size.x - 32.0)
		_dept_hint_panel.offset_left = -hint_width * 0.5
		_dept_hint_panel.offset_right = hint_width * 0.5
		_dept_hint_panel.offset_top = -62.0 * scale_y
		_dept_hint_panel.offset_bottom = -14.0 * scale_y
	if _status_label != null:
		_status_label.offset_right = minf(922.0 * scale_x, viewport_size.x - 22.0)
		_status_label.add_theme_font_size_override("font_size", 12 if scale_x < 0.9 else 14)
	if _cashier_foreground != null:
		_cashier_foreground.position = Vector2(0.0, 375.0 * scale_y)
		_cashier_foreground.size = Vector2(viewport_size.x, 345.0 * scale_y)
	if _cashier_panel != null:
		_cashier_panel.offset_left = 20.0 * scale_x
		_cashier_panel.offset_right = 420.0 * scale_x
		_cashier_panel.offset_top = 116.0 * scale_y
		_cashier_panel.offset_bottom = -18.0 * scale_y
	if _duena != null:
		var character_scale := minf(scale_x, scale_y)
		_duena.position = Vector2(500.0 * scale_x, 205.0 * scale_y)
		_duena.scale = Vector2.ONE * 0.72 * character_scale
	if _mode == "dept" and not _active_dept.is_empty():
		_build_department_products(_active_dept)

func _setup_duena_frames() -> void:
	var tex := _load_market_texture(BG_DUENA)
	if tex == null:
		push_warning("No se pudo cargar duena_mercado_animaciones.png")
		return
	# 2x2 spritesheet (1376x768 => 688x384 cells). Inspected bboxes (non-alpha) per quadrant:
	# TL(0,0)=idle, TR(688,0)=wave, BL(0,384)=charge, BR(688,384)=deliver.
	# Use trimmed regions inside each cell (padding) to avoid neighbor bleed.
	var fw := int(tex.get_width() / 2)
	var fh := int(tex.get_height() / 2)
	var idle_r := Rect2i(310, 16, 264, 368)
	var wave_r := Rect2i(fw + 32, 16, 314, 368)
	var charge_r := Rect2i(310, fh + 0, 316, 366)
	var deliver_r := Rect2i(fw + 68, fh + 0, 362, 366)
	var frames := SpriteFrames.new()
	frames.remove_animation("default")
	var order := {
		"idle": [idle_r],
		"wave": [wave_r, idle_r],
		"charge": [charge_r],
		"deliver": [deliver_r],
		"celebrate": [deliver_r, idle_r]
	}
	var speeds := {"idle": 1.0, "wave": 1.8, "charge": 1.0, "deliver": 1.0, "celebrate": 2.0}
	var loops := {"idle": true, "wave": true, "charge": false, "deliver": false, "celebrate": false}
	for anim_name_v in order.keys():
		var anim_name := String(anim_name_v)
		frames.add_animation(anim_name)
		frames.set_animation_speed(anim_name, float(speeds[anim_name]))
		frames.set_animation_loop(anim_name, bool(loops[anim_name]))
		for rect_v in order[anim_name]:
			var rect: Rect2i = rect_v
			var atlas := AtlasTexture.new()
			atlas.atlas = tex
			atlas.region = rect
			frames.add_frame(anim_name, atlas)
	_duena.sprite_frames = frames
	_duena.centered = true

func _update_duena_idle(delta: float) -> void:
	if _mode != "cashier" or _pay_locked or _duena == null or _duena.sprite_frames == null:
		return
	_duena_idle_toggle += delta
	if _duena.animation == "charge" or _duena.animation == "deliver":
		return
	# Gentle idle/wave alternation.
	if _duena_idle_toggle >= 4.0:
		_duena_idle_toggle = 0.0
		_duena.play("wave")
	elif _duena.animation == "wave" and _duena_idle_toggle > 1.2:
		_duena.play("idle")
	elif _duena.animation != "idle" and _duena.animation != "wave":
		_duena.play("idle")

func _open_department(id: String) -> void:
	_active_dept = id
	_mode = "dept"
	_set_player_frozen(true)
	_dept_layer.visible = true
	_dept_hint_panel.visible = true
	_cashier_layer.visible = false
	_cart_panel.visible = true
	_status_label.visible = false
	_dept_title.text = String(DEPT_NAMES.get(id, id.capitalize()))
	_dept_title.visible = id != "comida_chatarra" and id != "mesas_sillas"
	var bg_path := String(DEPT_BACKGROUNDS.get(id, ""))
	_dept_bg.texture = _load_market_texture(bg_path)
	_dairy_open = false
	_dairy_toggle_btn.visible = id == "lacteos"
	_dairy_toggle_btn.text = "Abrir refrigerador"
	if id == "mesas_sillas":
		_cart_panel.visible = false
	_build_department_products(id)
	_refresh_all_ui()
	hud.set_prompt("")

func _close_department() -> void:
	_mode = "market"
	_active_dept = ""
	_dept_layer.visible = false
	_dept_hint_panel.visible = false
	_cashier_layer.visible = false
	_cart_panel.visible = true
	_status_label.visible = true
	_dairy_toggle_btn.visible = false
	_set_player_frozen(false)
	_refresh_all_ui()
	hud.set_prompt("")

func _open_cashier() -> void:
	if _pay_locked:
		return
	_mode = "cashier"
	_set_player_frozen(true)
	_dept_layer.visible = false
	_dept_hint_panel.visible = false
	_cashier_layer.visible = true
	_cart_panel.visible = false
	_status_label.visible = false
	_refresh_all_ui()
	if _duena and _duena.sprite_frames:
		_duena_idle_toggle = 0.0
		_duena.play("idle")
	hud.set_prompt("")

func _close_cashier() -> void:
	if _pay_locked:
		return
	_mode = "market"
	_cashier_layer.visible = false
	_dept_layer.visible = false
	_dept_hint_panel.visible = false
	_cart_panel.visible = true
	_status_label.visible = true
	_pay_locked = false
	_set_player_frozen(false)
	_refresh_all_ui()
	hud.set_prompt("")

func _build_department_products(dept_id: String) -> void:
	for c in _dept_products.get_children():
		c.queue_free()
	_eat_at_tables_button = null
	if dept_id == "mesas_sillas":
		_dept_hint.text = "¿Compraste comida chatarra? Siéntate para ver cómo recuperar energía."
		_eat_at_tables_button = _make_button("Sentarse a comer", Color("#EAF3D8"), Color("#8DB36A"))
		_eat_at_tables_button.custom_minimum_size = Vector2(260.0, 68.0)
		var viewport_size := get_viewport().get_visible_rect().size
		_eat_at_tables_button.position = Vector2((viewport_size.x - 260.0) * 0.5, viewport_size.y * 555.0 / 720.0)
		_eat_at_tables_button.pressed.connect(_on_eat_at_tables)
		_dept_products.add_child(_eat_at_tables_button)
		return
	_dept_hint.text = "Haz clic en un producto para agregarlo a tu canasta."
	var department_items: Array[Dictionary] = []
	for item_v in CATALOG:
		var item: Dictionary = item_v
		if String(item.get("category", "")) == dept_id:
			department_items.append(item)
	var positions := _department_product_positions(dept_id, department_items.size())
	for product_index in range(department_items.size()):
		var item: Dictionary = department_items[product_index]
		var id := GameState.normalize_ingredient_id(String(item.get("id", "")))
		var card := _create_product_card(id)
		card.position = positions[product_index]
		_dept_products.add_child(card)

func _department_product_positions(dept_id: String, product_count: int) -> Array[Vector2]:
	var columns := 2 if product_count == 4 else 3
	var positions: Array[Vector2] = []
	var viewport_size := get_viewport().get_visible_rect().size
	var scale_x := viewport_size.x / 1280.0
	var scale_y := viewport_size.y / 720.0
	var shelf_left := 260.0 * scale_x
	var shelf_width := 760.0 * scale_x
	var column_gap := 155.0 * scale_x
	if dept_id == "lacteos":
		shelf_left = 340.0 * scale_x
		shelf_width = 600.0 * scale_x
		column_gap = 35.0 * scale_x
	var row_count := int(ceil(float(product_count) / float(columns)))
	for row in range(row_count):
		var items_in_row := mini(columns, product_count - row * columns)
		var max_gap := maxf((shelf_width - items_in_row * 150.0) / maxf(items_in_row - 1, 1), 0.0)
		var row_gap := minf(column_gap, max_gap)
		var row_width := items_in_row * 150.0 + maxi(items_in_row - 1, 0) * row_gap
		var start_x := shelf_left + (shelf_width - row_width) * 0.5
		var y := 160.0 * scale_y + float(row) * 185.0 * scale_y
		for column in range(items_in_row):
			positions.append(Vector2(start_x + float(column) * (150.0 + row_gap), y))
	return positions

func _create_product_card(id: String) -> Button:
	var item: Dictionary = _catalog_by_id.get(id, {})
	var card := Button.new()
	card.name = "Product_" + id
	card.custom_minimum_size = Vector2(150, 135)
	card.size = card.custom_minimum_size
	card.focus_mode = Control.FOCUS_NONE
	card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	card.tooltip_text = "Agregar %s por $%d" % [String(item.get("name", id)), int(item.get("price", 0))]
	var normal_style := _product_card_style(Color("#fff9eb"), Color("#bd986b"))
	var hover_style := _product_card_style(Color("#fffdf5"), Color("#86ad61"))
	hover_style.shadow_size = 8
	hover_style.shadow_offset = Vector2(0.0, 4.0)
	var pressed_style := _product_card_style(Color("#f4e8cf"), Color("#bd986b"))
	pressed_style.shadow_size = 2
	pressed_style.shadow_offset = Vector2(0.0, 1.0)
	card.add_theme_stylebox_override("normal", normal_style)
	card.add_theme_stylebox_override("hover", hover_style)
	card.add_theme_stylebox_override("pressed", pressed_style)
	card.add_theme_stylebox_override("hover_pressed", pressed_style)
	card.add_theme_stylebox_override("focus", normal_style)
	card.pressed.connect(func(): _add_to_cart(id))
	card.set_meta("item_id", id)

	var vb := VBoxContainer.new()
	vb.set_anchors_preset(Control.PRESET_FULL_RECT)
	vb.offset_left = 6.0
	vb.offset_top = 4.0
	vb.offset_right = -6.0
	vb.offset_bottom = -4.0
	vb.add_theme_constant_override("separation", 1)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(vb)

	var icon_center := CenterContainer.new()
	icon_center.custom_minimum_size = Vector2(0.0, 64.0)
	icon_center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	icon_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(icon_center)
	var icon := TextureRect.new()
	icon.custom_minimum_size = Vector2(64.0, 64.0)
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.texture = _product_texture(id)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon_center.add_child(icon)

	var name_l := Label.new()
	name_l.text = String(item.get("name", id))
	name_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	name_l.clip_text = true
	name_l.custom_minimum_size = Vector2(0.0, 16.0)
	name_l.add_theme_font_size_override("font_size", 13)
	name_l.add_theme_color_override("font_color", Color("#4c3525"))
	var product_font := UiStyle.font()
	if product_font != null:
		name_l.add_theme_font_override("font", product_font)
	vb.add_child(name_l)

	var price := int(item.get("price", 0))
	var price_l := Label.new()
	price_l.text = "$%d" % price
	price_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	price_l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	price_l.custom_minimum_size = Vector2(0.0, 16.0)
	price_l.add_theme_font_size_override("font_size", 13)
	price_l.add_theme_color_override("font_color", Color("#55763f"))
	vb.add_child(price_l)

	var quantity_row := HBoxContainer.new()
	quantity_row.alignment = BoxContainer.ALIGNMENT_CENTER
	quantity_row.add_theme_constant_override("separation", 4)
	quantity_row.custom_minimum_size = Vector2(0.0, 22.0)
	quantity_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(quantity_row)

	var remove_button := _make_product_quantity_button("-")
	remove_button.name = "RemoveOne"
	remove_button.tooltip_text = "Quitar una unidad"
	remove_button.pressed.connect(func(): _decrease_cart(id))
	quantity_row.add_child(remove_button)

	var quantity_label := Label.new()
	quantity_label.name = "CartQuantity"
	quantity_label.text = "x0"
	quantity_label.custom_minimum_size = Vector2(34.0, 22.0)
	quantity_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	quantity_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	quantity_label.add_theme_font_size_override("font_size", 12)
	quantity_label.add_theme_color_override("font_color", Color("#4c3525"))
	quantity_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	quantity_row.add_child(quantity_label)

	var add_button := _make_product_quantity_button("+")
	add_button.tooltip_text = "Agregar una unidad"
	add_button.pressed.connect(func(): _add_to_cart(id))
	quantity_row.add_child(add_button)

	card.set_meta("quantity_label", quantity_label)
	card.set_meta("remove_button", remove_button)
	return card

func _product_card_style(fill: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(2)
	style.set_corner_radius_all(12)
	style.anti_aliasing = true
	style.content_margin_left = 5.0
	style.content_margin_right = 5.0
	style.content_margin_top = 3.0
	style.content_margin_bottom = 3.0
	style.shadow_color = Color(0.24, 0.16, 0.08, 0.18)
	style.shadow_size = 5
	style.shadow_offset = Vector2(0.0, 3.0)
	return style

func _make_product_quantity_button(text: String) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(28.0, 22.0)
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.add_theme_font_size_override("font_size", 14)
	button.add_theme_color_override("font_color", Color("#4c3525"))
	button.add_theme_color_override("font_hover_color", Color("#4c3525"))
	button.add_theme_color_override("font_pressed_color", Color("#4c3525"))
	button.add_theme_color_override("font_disabled_color", Color("#8b806e"))
	var normal := _product_card_style(Color("#f4e8cf"), Color("#bd986b"))
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(7)
	normal.shadow_size = 0
	normal.content_margin_left = 0.0
	normal.content_margin_right = 0.0
	normal.content_margin_top = 0.0
	normal.content_margin_bottom = 0.0
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color("#e6f0d7")
	hover.border_color = Color("#86ad61")
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = Color("#e2d1af")
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("disabled", normal)
	return button


func _product_texture(id: String) -> Texture2D:
	var texture := ArtAssets.food_texture(id, String(PRODUCT_TEXTURE_FALLBACKS.get(id, "")))
	if texture != null:
		return texture
	var path := String(JUNK_TEXTURES.get(id, ""))
	return _load_market_texture(path)


func _load_market_texture(path: String) -> Texture2D:
	if path.is_empty():
		return null
	if not ResourceLoader.exists(path):
		push_warning("No se encontró el recurso del mercado: %s" % path)
		return null
	return load(path) as Texture2D


func _toggle_dairy_case() -> void:
	if _active_dept != "lacteos":
		return
	_dairy_open = not _dairy_open
	_dept_bg.texture = _load_market_texture(BG_DAIRY_OPEN if _dairy_open else BG_DAIRY_CLOSED)
	_dairy_toggle_btn.text = "Cerrar refrigerador" if _dairy_open else "Abrir refrigerador"
	AudioManager.play_click()


func _on_eat_at_tables() -> void:
	if _is_market_tired:
		_start_market_battle()
		return
	var junk_id := _first_junk_in_inventory()
	if junk_id == "":
		hud.show_message("No tienes comida chatarra para comer. Puedes volver a los departamentos.", 3.2)
		AudioManager.play_wrong()
		return
	if not GameState.use_ingredients({junk_id: 1}):
		hud.show_message("Ese producto ya no está en tu inventario.", 2.8)
		AudioManager.play_wrong()
		_refresh_all_ui()
		return
	_mode = "story"
	_set_player_frozen(true)
	_show_meal_story_stage(0)
	_refresh_all_ui()


func _first_junk_in_inventory() -> String:
	for junk_id_v in JUNK_IDS:
		var junk_id := String(junk_id_v)
		if GameState.ingredient_count(junk_id) > 0:
			return junk_id
	return ""


func _show_meal_story_stage(stage: int) -> void:
	_dept_hint_panel.visible = false
	if _eating_overlay != null and is_instance_valid(_eating_overlay):
		_eating_overlay.queue_free()
	_eating_overlay = Control.new()
	_eating_overlay.name = "JunkFoodStory"
	_eating_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_eating_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_overlay.add_child(_eating_overlay)

	var background := TextureRect.new()
	background.set_anchors_preset(Control.PRESET_FULL_RECT)
	background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	var image_path := "res://nivel_2_batallas/nina_silla_comiendo_chatarra.jpg" if stage == 0 else "res://nivel_2_batallas/nina_silla_malestar_chatarra.jpg"
	background.texture = _load_market_texture(image_path)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_eating_overlay.add_child(background)

	var caption_panel := PanelContainer.new()
	caption_panel.anchor_left = 0.5
	caption_panel.anchor_top = 1.0
	caption_panel.anchor_right = 0.5
	caption_panel.anchor_bottom = 1.0
	caption_panel.offset_left = -430.0
	caption_panel.offset_top = -184.0
	caption_panel.offset_right = 430.0
	caption_panel.offset_bottom = -26.0
	caption_panel.add_theme_stylebox_override("panel", _make_panel_style(Color(1.0, 0.97, 0.91, 0.96), Color("#D8B37A"), 22))
	_eating_overlay.add_child(caption_panel)
	var caption_layout := VBoxContainer.new()
	caption_layout.alignment = BoxContainer.ALIGNMENT_CENTER
	caption_layout.add_theme_constant_override("separation", 10)
	caption_panel.add_child(caption_layout)

	var caption := Label.new()
	caption.text = "Disfrutar está bien, pero demasiada comida chatarra puede causar malestar." if stage == 0 else "El exceso de azúcar puede causar malestar y hacer que baje tu energía."
	caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.add_theme_font_size_override("font_size", 20)
	caption.add_theme_color_override("font_color", Color("#4A321C"))
	caption_layout.add_child(caption)
	var next_button := _make_button("Continuar", Color("#EAF3D8"), Color("#8DB36A"))
	next_button.custom_minimum_size = Vector2(220.0, 46.0)
	next_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	next_button.pressed.connect(func() -> void:
		if stage == 0:
			_show_meal_story_stage(1)
		else:
			_start_market_battle()
	)
	caption_layout.add_child(next_button)


func _start_market_battle() -> void:
	if _battle_ui != null and is_instance_valid(_battle_ui):
		return
	_dept_hint_panel.visible = false
	if _eating_overlay != null and is_instance_valid(_eating_overlay):
		_eating_overlay.queue_free()
		_eating_overlay = null
	_is_market_tired = true
	player.set_market_fatigue(true)
	_mode = "battle"
	_set_player_frozen(true)
	_battle_ui = MarketBattleScript.new() as Control
	_battle_ui.name = "MarketNutritionBattle"
	_battle_ui.connect("battle_won", Callable(self, "_on_market_battle_won"))
	_battle_ui.connect("battle_exit", Callable(self, "_on_market_battle_exit"))
	_overlay.add_child(_battle_ui)
	AudioManager.play_pop()


func _on_market_battle_won() -> void:
	if _battle_ui != null and is_instance_valid(_battle_ui):
		_battle_ui.queue_free()
	_battle_ui = null
	_is_market_tired = false
	player.set_market_fatigue(false)
	GameState.add_coins(25)
	GameState.add_ingredient("brocoli", 1)
	GameState.award_medal("Guardián Saludable")
	_mode = "market"
	_active_dept = ""
	_dept_layer.visible = false
	_dept_hint_panel.visible = false
	_cashier_layer.visible = false
	_cart_panel.visible = true
	_set_player_frozen(false)
	_refresh_all_ui()
	AudioManager.play_success()
	hud.show_message("¡Ganaste! +25 monedas, 1 brócoli y la medalla Guardián Saludable.", 5.0)


func _on_market_battle_exit() -> void:
	if _battle_ui != null and is_instance_valid(_battle_ui):
		_battle_ui.queue_free()
	_battle_ui = null
	_mode = "dept"
	_active_dept = "mesas_sillas"
	_dept_hint_panel.visible = true
	_set_player_frozen(false)
	hud.show_message("Descansa y vuelve a las mesas cuando quieras reintentar.", 3.6)


func _set_player_frozen(frozen: bool) -> void:
	if player == null or _player_frozen == frozen:
		return
	if frozen:
		_player_control_was_enabled = player.is_physics_processing()
		player.set_physics_process(false)
		player.set_process_unhandled_input(false)
	else:
		player.set_physics_process(_player_control_was_enabled)
		player.set_process_unhandled_input(_player_control_was_enabled)
	_player_frozen = frozen

func _refresh_product_cards() -> void:
	if _dept_products == null:
		return
	for c in _dept_products.get_children():
		if c.has_meta("item_id"):
			var id := String(c.get_meta("item_id"))
			if c is Button:
				var item: Dictionary = _catalog_by_id.get(id, {})
				var qty := _cart_qty(id)
				(c as Button).tooltip_text = "Agregar %s por $%d. En la canasta: %d" % [
					String(item.get("name", id)),
					int(item.get("price", 0)),
					qty
				]
				var quantity_label := (c as Button).get_meta("quantity_label", null) as Label
				if quantity_label != null:
					quantity_label.text = "x%d" % qty
				var remove_button := (c as Button).get_meta("remove_button", null) as Button
				if remove_button != null:
					remove_button.disabled = qty <= 0

func _cart_qty(id: String) -> int:
	return int(_cart.get(id, 0))

func _cart_total() -> int:
	var total := 0
	for id_v in _cart.keys():
		var id := String(id_v)
		var item: Dictionary = _catalog_by_id.get(id, {})
		total += int(item.get("price", 0)) * int(_cart[id])
	return total

func _cart_count() -> int:
	var count := 0
	for q_v in _cart.values():
		count += int(q_v)
	return count

func _add_to_cart(id: String, amount: int = 1) -> void:
	if not _catalog_by_id.has(id) or amount <= 0:
		return
	_cart[id] = _cart_qty(id) + amount
	AudioManager.play_correct()
	var item: Dictionary = _catalog_by_id.get(id, {})
	if _mode == "dept" and _dept_hint != null:
		_dept_hint.text = "%s agregado. Canasta: %d producto(s)." % [String(item.get("name", id)), _cart_count()]
	_refresh_all_ui()
	_pulse_cart()

func _decrease_cart(id: String) -> void:
	if not _cart.has(id):
		return
	var next := _cart_qty(id) - 1
	if next <= 0:
		_cart.erase(id)
	else:
		_cart[id] = next
	AudioManager.play_click()
	_refresh_all_ui()

func _remove_from_cart(id: String) -> void:
	if _cart.has(id):
		_cart.erase(id)
		AudioManager.play_click()
		_refresh_all_ui()

func _pulse_cart() -> void:
	if _cart_panel == null:
		return
	var t := create_tween()
	_cart_panel.scale = Vector2.ONE
	t.tween_property(_cart_panel, "scale", Vector2(1.03, 1.03), 0.08)
	t.tween_property(_cart_panel, "scale", Vector2.ONE, 0.10)

func _refresh_all_ui() -> void:
	_refresh_cart_ui()
	_refresh_cashier_ui()
	_refresh_product_cards()
	_refresh_status()
	if _eat_at_tables_button != null and is_instance_valid(_eat_at_tables_button):
		_eat_at_tables_button.text = "Recuperar energía" if _is_market_tired else "Sentarse a comer"

func _refresh_status() -> void:
	var coins := GameState.coin_count()
	var count := _cart_count()
	var total := _cart_total()
	if _status_label:
		_status_label.visible = _mode == "market"
		_status_label.text = "Explora el mercado · Monedas: %d · Canasta: %d ($%d)" % [coins, count, total]
	if hud:
		hud.set_info("")
	if _cart_label:
		_cart_label.text = "Canasta (%d)" % count

func _refresh_cart_ui() -> void:
	if _cart_list == null:
		return
	for c in _cart_list.get_children():
		c.queue_free()
	if _cart.is_empty():
		var empty := Label.new()
		empty.text = "Tu canasta está vacía."
		empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		empty.add_theme_font_size_override("font_size", 14)
		empty.add_theme_color_override("font_color", Color("#7A6A55"))
		_cart_list.add_child(empty)
	else:
		for id_v in _cart.keys():
			var id := String(id_v)
			var item: Dictionary = _catalog_by_id.get(id, {})
			var qty := _cart_qty(id)
			var price := int(item.get("price", 0))
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 4)
			row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			var name_l := Label.new()
			name_l.text = "%s x%d" % [String(item.get("name", id)), qty]
			name_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			name_l.clip_text = true
			name_l.add_theme_font_size_override("font_size", 13)
			name_l.add_theme_color_override("font_color", Color("#4A321C"))
			row.add_child(name_l)
			var sub_l := Label.new()
			sub_l.text = "$%d" % (price * qty)
			sub_l.add_theme_font_size_override("font_size", 13)
			sub_l.add_theme_color_override("font_color", Color("#2D5A2D"))
			row.add_child(sub_l)
			var minus := Button.new()
			minus.text = "-"
			minus.custom_minimum_size = Vector2(24, 24)
			minus.focus_mode = Control.FOCUS_NONE
			minus.pressed.connect(func(): _decrease_cart(id))
			row.add_child(minus)
			var plus := Button.new()
			plus.text = "+"
			plus.custom_minimum_size = Vector2(24, 24)
			plus.focus_mode = Control.FOCUS_NONE
			plus.pressed.connect(func(): _add_to_cart(id, 1))
			row.add_child(plus)
			var del := Button.new()
			del.text = "x"
			del.custom_minimum_size = Vector2(24, 24)
			del.focus_mode = Control.FOCUS_NONE
			del.pressed.connect(func(): _remove_from_cart(id))
			row.add_child(del)
			_cart_list.add_child(row)
	if _cart_total_label:
		_cart_total_label.text = "$%d" % _cart_total()
	if _open_cashier_btn:
		_open_cashier_btn.disabled = _cart.is_empty() and _mode == "market"

func _refresh_cashier_ui() -> void:
	if _cashier_list == null:
		return
	for c in _cashier_list.get_children():
		c.queue_free()
	if _cart.is_empty():
		var empty := Label.new()
		empty.text = "No hay productos en la canasta. Vuelve a los departamentos para elegir."
		empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		empty.add_theme_font_size_override("font_size", 15)
		empty.add_theme_color_override("font_color", Color("#7A6A55"))
		_cashier_list.add_child(empty)
	else:
		for id_v in _cart.keys():
			var id := String(id_v)
			var item: Dictionary = _catalog_by_id.get(id, {})
			var qty := _cart_qty(id)
			var price := int(item.get("price", 0))
			var row := PanelContainer.new()
			row.custom_minimum_size = Vector2(0, 58)
			row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row.add_theme_stylebox_override("panel", _make_panel_style(Color(1,1,1,0.75), Color("#E8D7B8"), 10))
			var hb := HBoxContainer.new()
			hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			hb.add_theme_constant_override("separation", 8)
			row.add_child(hb)
			var icon := TextureRect.new()
			icon.custom_minimum_size = Vector2(40, 40)
			icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			icon.texture = _product_texture(id)
			hb.add_child(icon)
			var info := VBoxContainer.new()
			info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			hb.add_child(info)
			var nm := Label.new()
			nm.text = String(item.get("name", id))
			nm.clip_text = true
			nm.add_theme_font_size_override("font_size", 15)
			nm.add_theme_color_override("font_color", Color("#4A321C"))
			info.add_child(nm)
			var detail := Label.new()
			detail.text = "Cant. %d  |  $%d c/u  |  Subtotal $%d" % [qty, price, qty * price]
			detail.clip_text = true
			detail.add_theme_font_size_override("font_size", 11)
			detail.add_theme_color_override("font_color", Color("#6A5A45"))
			info.add_child(detail)
			var minus := _make_button("-", Color("#FFF3D6"), Color("#D8B37A"))
			minus.custom_minimum_size = Vector2(34, 34)
			minus.pressed.connect(func(): _decrease_cart(id))
			hb.add_child(minus)
			var plus := _make_button("+", Color("#EAF7D8"), Color("#8DB36A"))
			plus.custom_minimum_size = Vector2(34, 34)
			plus.pressed.connect(func(): _add_to_cart(id, 1))
			hb.add_child(plus)
			var del := _make_button("Quitar", Color("#FBE3DD"), Color("#D98A7B"))
			del.custom_minimum_size = Vector2(82, 34)
			del.pressed.connect(func(): _remove_from_cart(id))
			hb.add_child(del)
			_cashier_list.add_child(row)
	var total := _cart_total()
	var coins := GameState.coin_count()
	if _cashier_total:
		_cashier_total.text = "Total a pagar: $%d" % total
	if _cashier_wallet:
		_cashier_wallet.text = "Monedas disponibles: $%d" % coins
	if _pay_btn:
		_pay_btn.disabled = _pay_locked or _cart.is_empty()
	if _cashier_message and not _pay_locked:
		if _cart.is_empty():
			_cashier_message.text = "Agrega productos antes de pagar."
			_cashier_message.add_theme_color_override("font_color", Color("#7A6A55"))
		elif coins < total:
			var missing := total - coins
			_cashier_message.text = "¡Te faltan %d monedas para completar tu compra!" % missing
			_cashier_message.add_theme_color_override("font_color", Color("#B04A3A"))
		else:
			_cashier_message.text = "Tienes monedas suficientes. Puedes pagar cuando quieras."
			_cashier_message.add_theme_color_override("font_color", Color("#2D6A2D"))

func _on_pay_pressed() -> void:
	if _pay_locked:
		return
	if _cart.is_empty():
		_cashier_message.text = "Tu canasta está vacía."
		AudioManager.play_wrong()
		return
	var total := _cart_total()
	var coins := GameState.coin_count()
	if coins < total:
		var missing := total - coins
		_cashier_message.text = "¡Te faltan %d monedas para completar tu compra!" % missing
		_cashier_message.add_theme_color_override("font_color", Color("#B04A3A"))
		AudioManager.play_wrong()
		_refresh_all_ui()
		return
	# lock and process safely
	_pay_locked = true
	_pay_btn.disabled = true
	_cashier_back_btn.disabled = true
	_cashier_message.text = "Cobrando tu compra..."
	_cashier_message.add_theme_color_override("font_color", Color("#5A3A1E"))
	AudioManager.play_click()
	await _play_duena_sequence()
	if not is_inside_tree():
		return
	# transaction
	var cart_copy: Dictionary = _cart.duplicate(true)
	var ok := GameState.purchase_cart(cart_copy, total)
	if not ok:
		_pay_locked = false
		_cashier_back_btn.disabled = false
		_cashier_message.text = "No se pudo completar el pago. Revisa tus monedas."
		_cashier_message.add_theme_color_override("font_color", Color("#B04A3A"))
		AudioManager.play_wrong()
		_refresh_all_ui()
		return
	_cart.clear()
	AudioManager.play_correct()
	_cashier_message.text = "¡Gracias por tu compra!"
	_cashier_message.add_theme_color_override("font_color", Color("#2D6A2D"))
	if hud:
		hud.show_message("¡Gracias por tu compra! Tus alimentos ya están en la cocina.", 3.2)
	_pay_locked = false
	_cashier_back_btn.disabled = false
	_refresh_all_ui()
	# return duena to idle
	if _duena and _duena.sprite_frames:
		_duena.play("idle")

func _play_duena_sequence() -> void:
	if _duena == null or _duena.sprite_frames == null:
		await get_tree().create_timer(0.4).timeout
		return
	_duena.play("charge")
	await get_tree().create_timer(0.9).timeout
	if not is_instance_valid(self):
		return
	_duena.play("deliver")
	await get_tree().create_timer(1.0).timeout
	if not is_instance_valid(self):
		return

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if _mode == "cashier":
			_close_cashier()
			get_viewport().set_input_as_handled()
		elif _mode == "dept":
			_close_department()
			get_viewport().set_input_as_handled()
