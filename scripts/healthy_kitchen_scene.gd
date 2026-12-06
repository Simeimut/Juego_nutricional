extends Node2D

# --- Data -------------------------------------------------------------------
const RECIPES := [
	{
		"id": "ensalada_colorida",
		"name": "Ensalada colorida",
		"image": "res://nuevo_diseño_cocina/food/recetas_terminadas_individuales/recetas_terminadas_01.png",
		"ingredients": ["lechuga", "tomate", "zanahoria", "maiz"],
		"optional": ["limon"],
		"utensils": ["Tabla", "Cuchillo", "Bowl", "Plato"],
		"steps": ["fridge", "wash", "prep_cut", "plate", "serve"]
	},
	{
		"id": "arroz_frijoles_aguacate",
		"name": "Arroz con frijoles y aguacate",
		"image": "res://nuevo_diseño_cocina/food/recetas_terminadas_individuales/recetas_terminadas_02.png",
		"ingredients": ["arroz", "frijoles", "aguacate", "tomate"],
		"optional": ["limon"],
		"utensils": ["Olla", "Cuchara", "Tabla", "Cuchillo", "Bowl"],
		"steps": ["fridge", "wash", "stove", "prep_cut", "plate", "serve"]
	},
	{
		"id": "salteado_verduras",
		"name": "Salteado de verduras",
		"image": "res://nuevo_diseño_cocina/food/recetas_terminadas_individuales/recetas_terminadas_03.png",
		"ingredients": ["brocoli", "zanahoria", "maiz", "tomate"],
		"optional": [],
		"utensils": ["Tabla", "Cuchillo", "Sartén", "Espátula"],
		"steps": ["fridge", "wash", "prep_cut", "stove", "serve"]
	},
	{
		"id": "avena_frutas",
		"name": "Avena con frutas",
		"image": "res://nuevo_diseño_cocina/food/recetas_terminadas_individuales/recetas_terminadas_04.png",
		"ingredients": ["avena", "platano", "fresa", "manzana"],
		"optional": [],
		"utensils": ["Olla", "Cuchara", "Tabla", "Cuchillo", "Bowl"],
		"steps": ["fridge", "wash", "stove", "prep_cut", "plate", "serve"]
	},
	{
		"id": "ensalada_frutas",
		"name": "Ensalada de frutas frescas",
		"image": "res://nuevo_diseño_cocina/food/recetas_terminadas_individuales/recetas_terminadas_05.png",
		"ingredients": ["manzana", "platano", "naranja", "fresa"],
		"optional": ["limon"],
		"utensils": ["Tabla", "Cuchillo", "Bowl", "Plato"],
		"steps": ["fridge", "wash", "prep_cut", "plate", "serve"]
	},
	{
		"id": "licuado_saludable",
		"name": "Licuado saludable",
		"image": "res://nuevo_diseño_cocina/food/recetas_terminadas_individuales/recetas_terminadas_06.png",
		"ingredients": ["fresa", "platano", "naranja", "avena"],
		"optional": [],
		"utensils": ["Licuadora", "Vaso"],
		"steps": ["fridge", "wash", "prep_cut", "blender", "serve"]
	}
]
const NAMES := {
	"lechuga":"Lechuga","tomate":"Tomate","zanahoria":"Zanahoria","maiz":"Maíz",
	"arroz":"Arroz","frijoles":"Frijoles","brocoli":"Brócoli","avena":"Avena",
	"manzana":"Manzana","platano":"Plátano","naranja":"Naranja","fresa":"Fresa",
	"limon":"Limón","aguacate":"Aguacate"
}
const NEEDS_WASH := ["lechuga","tomate","zanahoria","maiz","brocoli","manzana","platano","naranja","fresa","limon","aguacate"]
const NEEDS_CUT := ["lechuga","tomate","zanahoria","brocoli","manzana","platano","naranja","fresa","limon","aguacate"]

# Backgrounds
const BG_MAIN := "res://assets/backgrounds/cocina_principal_limpia.jpg"
const BG_FRIDGE_CLOSED := "res://nuevo_diseño_cocina/backgrounds/estacion_refrigerador_cerrado.jpeg"
const BG_FRIDGE_OPEN := "res://nuevo_diseño_cocina/backgrounds/estacion_refrigerador_abierto_ui.jpeg"
const BG_SINK_EMPTY := "res://nuevo_diseño_cocina/backgrounds/fregadero_primera_persona_vacio.jpg"
const BG_SINK_WATER := "res://nuevo_diseño_cocina/backgrounds/fregadero_primera_persona_agua.jpg"
const BG_TABLE := "res://nuevo_diseño_cocina/backgrounds/mesa.jpeg"
const BG_STOVE := "res://nuevo_diseño_cocina/backgrounds/estufas_primera_persona.jpg"
const BG_BLENDER := "res://nuevo_diseño_cocina/backgrounds/licuadora_primera_persona.jpg"
const BG_EAT_NINA := "res://nuevo_diseño_cocina/backgrounds/comer_nina.jpg"
const BG_EAT_NINO := "res://nuevo_diseño_cocina/backgrounds/comer_nino.jpg"

# Individual props/materials (no full spritesheets shown)
const TEX_BOARD := "res://nuevo_diseño_cocina/props/materiales_cocina_cenital_individuales/materiales_cocina_cenital_03.png"
const TEX_BOWL := "res://nuevo_diseño_cocina/props/materiales_cocina_cenital_individuales/materiales_cocina_cenital_01.png"
const TEX_PLATE := "res://nuevo_diseño_cocina/props/materiales_cocina_cenital_individuales/materiales_cocina_cenital_02.png"
const TEX_KNIFE := "res://nuevo_diseño_cocina/props/acciones_cuchillo_individuales/acciones_cuchillo_01.png"
const TEX_POT := "res://nuevo_diseño_cocina/props/acciones_olla_individuales/acciones_olla_01.png"
const TEX_PAN := "res://nuevo_diseño_cocina/props/acciones_sarten_individuales/acciones_sarten_01.png"
const TEX_SPOON := "res://nuevo_diseño_cocina/props/acciones_cuchara_y_espatula_individuales/acciones_cuchara_y_espatula_01.png"
const TEX_SPATULA := "res://nuevo_diseño_cocina/props/acciones_cuchara_y_espatula_individuales/acciones_cuchara_y_espatula_03.png"
const TEX_BLENDER_PROP := "res://nuevo_diseño_cocina/props/acciones_batidora_individuales/acciones_batidora_01.png"
const TEX_JABON := "res://nuevo_diseño_cocina/props/jabon_fregadero_flor.png"
const TEX_LIMON := "res://nuevo_diseño_cocina/props/limon_exprimiendo_individuales/limon_exprimiendo_01.png"
const TEX_OIL := "res://nuevo_diseño_cocina/props/aceite_oliva_acciones_individuales/aceite_oliva_acciones_01.png"
const TEX_SALT := "res://nuevo_diseño_cocina/props/salero_acciones_individuales/salero_acciones_01.png"
const TEX_HONEY := "res://nuevo_diseño_cocina/props/miel_acciones_individuales/miel_acciones_01.png"
const TEX_COLANDER := "res://nuevo_diseño_cocina/props/acciones_batidor_y_colador_individuales/acciones_batidor_y_colador_03.png"
# Individual recipe results (same order as RECIPES)
const TEX_RECIPE_IMAGES := [
	"res://nuevo_diseño_cocina/food/recetas_terminadas_individuales/recetas_terminadas_01.png",
	"res://nuevo_diseño_cocina/food/recetas_terminadas_individuales/recetas_terminadas_02.png",
	"res://nuevo_diseño_cocina/food/recetas_terminadas_individuales/recetas_terminadas_03.png",
	"res://nuevo_diseño_cocina/food/recetas_terminadas_individuales/recetas_terminadas_04.png",
	"res://nuevo_diseño_cocina/food/recetas_terminadas_individuales/recetas_terminadas_05.png",
	"res://nuevo_diseño_cocina/food/recetas_terminadas_individuales/recetas_terminadas_06.png"
]
# Individual whole/cut food (named real assets; avoids wrong numbered mapping)
const TEX_WHOLE := {
	"manzana":"res://nuevo_diseño_cocina/food/alimentos_sanos_enteros_individuales/manzana.png",
	"platano":"res://nuevo_diseño_cocina/food/alimentos_sanos_enteros_individuales/platano.png",
	"naranja":"res://nuevo_diseño_cocina/food/alimentos_sanos_enteros_individuales/naranja.png",
	"brocoli":"res://nuevo_diseño_cocina/food/alimentos_sanos_enteros_individuales/brocoli.png",
	"zanahoria":"res://nuevo_diseño_cocina/food/alimentos_sanos_enteros_individuales/zanahoria.png",
	"maiz":"res://nuevo_diseño_cocina/food/alimentos_sanos_enteros_individuales/maiz.png",
	"tomate":"res://nuevo_diseño_cocina/food/alimentos_sanos_enteros_individuales/tomate.png",
	"lechuga":"res://nuevo_diseño_cocina/food/alimentos_sanos_enteros_individuales/lechuga.png",
	"aguacate":"res://nuevo_diseño_cocina/food/alimentos_sanos_enteros_individuales/aguacate.png",
	"fresa":"res://nuevo_diseño_cocina/food/alimentos_sanos_enteros_individuales/fresa.png",
	"frijoles":"res://nuevo_diseño_cocina/food/alimentos_sanos_enteros_individuales/frijol.png",
	"arroz":"res://nuevo_diseño_cocina/food/cereales_y_tuberculos_individuales/arroz.png",
	"avena":"res://nuevo_diseño_cocina/food/alimentos_sanos_enteros_individuales/avena.png",
	"limon":"res://nuevo_diseño_cocina/food/alimentos_sanos_enteros_individuales/limon.png"
}
const TEX_CUT := {
	"manzana":"res://nuevo_diseño_cocina/food/alimentos_cortados_individuales/manzana.png",
	"platano":"res://nuevo_diseño_cocina/food/alimentos_cortados_individuales/platano.png",
	"naranja":"res://nuevo_diseño_cocina/food/alimentos_cortados_individuales/naranja.png",
	"brocoli":"res://nuevo_diseño_cocina/food/alimentos_cortados_individuales/brocoli.png",
	"zanahoria":"res://nuevo_diseño_cocina/food/alimentos_cortados_individuales/zanahoria.png",
	"maiz":"res://nuevo_diseño_cocina/food/alimentos_cortados_individuales/maiz.png",
	"tomate":"res://nuevo_diseño_cocina/food/alimentos_cortados_individuales/tomate_cortado.png",
	"lechuga":"res://nuevo_diseño_cocina/food/alimentos_cortados_individuales/lechuga.png",
	"aguacate":"res://nuevo_diseño_cocina/food/alimentos_cortados_individuales/aguacate.png",
	"fresa":"res://nuevo_diseño_cocina/food/alimentos_cortados_individuales/fresa.png",
	"frijoles":"res://nuevo_diseño_cocina/food/alimentos_cortados_individuales/frijol.png",
	"arroz":"res://nuevo_diseño_cocina/food/cereales_y_tuberculos_individuales/arroz.png",
	"avena":"res://nuevo_diseño_cocina/food/alimentos_cortados_individuales/avena.png",
	"limon":"res://nuevo_diseño_cocina/food/alimentos_cortados_individuales/limon_cortado.png"
}
const TEX_EAT_CHAR := "res://nuevo_diseño_cocina/characters/personajes_comiendo.png"
const EAT_CHAR_INDIV := {
	"nina": "res://nuevo_diseño_cocina/characters/personajes_comiendo_individuales/personajes_comiendo_01.png",
	"nino": "res://nuevo_diseño_cocina/characters/personajes_comiendo_individuales/personajes_comiendo_05.png"
}

const VFX_AGUA := "res://nuevo_diseño_cocina/vfx/efectos_agua.png"
const VFX_ESPUMA := "res://nuevo_diseño_cocina/vfx/espuma_lavado_limpia.png"
const VFX_FUEGO := "res://nuevo_diseño_cocina/vfx/acciones_fuego_estufa.png"
const VFX_VAPOR := "res://nuevo_diseño_cocina/vfx/efectos_agua.png"

const INK := Color("#3e2a14")
const GREEN := Color("#2c5a1c")
const MUTED := Color("#7a6a55")
const CREAM := Color("#fff8e6")
const BORDER := Color("#d8b37a")

# --- State ------------------------------------------------------------------
enum Mode {SELECT, EXPLORE, STATION}

@onready var hud: GameHUD = $HUD
@onready var completion_root: Control = $CompletionLayer/CompletionRoot
@onready var background: TextureRect = $WorldBg/Background
@onready var station_art: TextureRect = $StationLayer/StationArt
@onready var ui_root: Control = $UILayer/UIRoot
@onready var player: PlayerCharacter = $PlayLayer/Player
@onready var sink_zone: Area2D = $PlayLayer/Stations/SinkZone
@onready var stove_zone: Area2D = $PlayLayer/Stations/StoveZone
@onready var fridge_zone: Area2D = $PlayLayer/Stations/FridgeZone
@onready var table_zone: Area2D = $PlayLayer/Stations/TableZone
@onready var blender_zone: Area2D = get_node_or_null("PlayLayer/Stations/BlenderZone") as Area2D
@onready var table_board_sprite: Sprite2D = $PlayLayer/TableBoard
@onready var stove_utensil_sprite: Sprite2D = $PlayLayer/StoveUtensil

var _mode: int = Mode.SELECT
var _recipe: Dictionary = {}
var _step_index := 0
var _station_mode := false # compat name used by helpers
var _near_station := -1
var _interact_prompt: Label
var _top_bar: HBoxContainer
var _station_title: Label
var _basket_label: Label
var _step_row: HBoxContainer
var _status_pills: Dictionary = {}
var _hint_panel: PanelContainer
var _hint_label: Label
var _action_row: HBoxContainer
var _ingredient_panel: PanelContainer
var _ingredient_list: VBoxContainer
var _work_area: Control
var _selection_layer: Control
var _station_panel: HBoxContainer

# per-recipe runtime state
var _have: Array[String] = []
var _washed: Array[String] = []
var _cut: Array[String] = []
var _cooked: Array[String] = []
var _plated: Array[String] = []
var _served := false
var _fridge_open := false
var _sink_on := false
var _sink_soaped := false
var _stove_on := false
var _blender_loaded: Array[String] = []
var _blender_on := false
var _reserved: Dictionary = {}

# sprites
var _tool: TextureRect
var _vfx: TextureRect
var _vfx2: TextureRect
var _food_sprite: TextureRect
var _extra_sprite: TextureRect
var _board: TextureRect
var _container: TextureRect

func _ready() -> void:
	hud.show_touch_controls = false
	hud.apply_cream_style()
	hud.show_inventory = false
	hud.info_text = ""
	var tb := hud.get_node_or_null("Root/TopBar") as Control
	if tb: tb.visible = false
	var inv := hud.get_node_or_null("Root/InventoryPanel") as Control
	if inv: inv.visible = false
	var msg := hud.get_node_or_null("Root/MessagePanel") as Control
	if msg:
		msg.anchor_left = 0.0; msg.anchor_top = 0.0; msg.anchor_right = 0.0; msg.anchor_bottom = 0.0
		msg.offset_left = 360.0; msg.offset_right = 920.0; msg.offset_top = 86.0; msg.offset_bottom = 138.0
	GameState.progress_changed.connect(_refresh_ui)
	_build_ui()
	_setup_player_and_zones()
	_refresh_ui()
	_show_recipe_select()

func _exit_tree() -> void:
	if GameState.progress_changed.is_connected(_refresh_ui):
		GameState.progress_changed.disconnect(_refresh_ui)

func _unhandled_input(event: InputEvent) -> void:
	if _mode != Mode.STATION:
		return
	if event.is_action_pressed("ui_cancel") or (event is InputEventKey and event.pressed and not event.echo and (event.physical_keycode == KEY_ESCAPE or event.keycode == KEY_ESCAPE)):
		AudioManager.play_click()
		_back_to_explore()
		get_viewport().set_input_as_handled()

# --- Helpers ----------------------------------------------------------------
func _tex(path: String) -> Texture2D:
	return ArtAssets.cached_texture(path)


func _food_tex(id: String) -> Texture2D:
	var p: String = String(TEX_WHOLE.get(id, ""))
	if p != "":
		var t := _tex(p)
		if t != null: return t
	return ArtAssets.food_texture(id)

func _food_cut_tex(id: String) -> Texture2D:
	var p: String = String(TEX_CUT.get(id, ""))
	if p != "":
		var t := _tex(p)
		if t != null: return t
	return _food_tex(id)

func _is_nina() -> bool:
	return GameState.selected_character() == "nina"

func _ing_name(id: String) -> String:
	return String(NAMES.get(id, id.capitalize()))

func _recipe_by_id(id: String) -> Dictionary:
	for r in RECIPES:
		if String(r.get("id","")) == id: return r
	return {}

func _current_step() -> String:
	var steps: Array = _recipe.get("steps", [])
	if _step_index < 0 or _step_index >= steps.size(): return "serve"
	return String(steps[_step_index])

func _step_label(s: String) -> String:
	match s:
		"fridge": return "Refrigerador"
		"wash": return "Lavar"
		"prep_cut": return "Cortar/Preparar"
		"stove": return "Cocinar"
		"blender": return "Licuadora"
		"plate": return "Servir"
		"serve": return "Comer"
	return s

# --- UI ---------------------------------------------------------------------
func _make_button(text: String, palette: String, font_size: int = 20) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	UiStyle.style_button(b, palette, 20, font_size)
	return b

func _label(text: String, size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	var f := UiStyle.font()
	if f: l.add_theme_font_override("font", f)
	return l

func _build_ui() -> void:
	ui_root.theme = UiStyle.theme()

	_top_bar = HBoxContainer.new()
	_top_bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_top_bar.offset_left = 16; _top_bar.offset_top = 10; _top_bar.offset_right = -16; _top_bar.offset_bottom = 62
	_top_bar.add_theme_constant_override("separation", 12)
	ui_root.add_child(_top_bar)

	var back_btn := _make_button("← Volver", "cream", 16)
	back_btn.custom_minimum_size = Vector2(120, 44)
	back_btn.pressed.connect(func():
		AudioManager.play_click()
		if _mode == Mode.STATION:
			_back_to_explore()
		else:
			SceneManager.go("res://scenes/main_menu.tscn"))
	_top_bar.add_child(back_btn)

	var title_panel := PanelContainer.new()
	title_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_panel.add_theme_stylebox_override("panel", UiStyle.box(Color("#fff6dc"), BORDER, 18, 3, 6, 0.18))
	_top_bar.add_child(title_panel)
	var tc := CenterContainer.new()
	title_panel.add_child(tc)
	_station_title = _label("Cocina saludable", 28, GREEN)
	tc.add_child(_station_title)

	var basket_panel := PanelContainer.new()
	basket_panel.add_theme_stylebox_override("panel", UiStyle.box(CREAM, BORDER, 18, 3, 6, 0.18))
	_top_bar.add_child(basket_panel)
	var br := HBoxContainer.new()
	br.add_theme_constant_override("separation", 8)
	var bm := MarginContainer.new()
	bm.add_theme_constant_override("margin_left", 10); bm.add_theme_constant_override("margin_right", 12)
	bm.add_theme_constant_override("margin_top", 6); bm.add_theme_constant_override("margin_bottom", 6)
	bm.add_child(br); basket_panel.add_child(bm)
	var bicon := TextureRect.new()
	bicon.texture = ArtAssets.cached_texture("res://assets/garden/garden_05.png")
	bicon.custom_minimum_size = Vector2(30,30)
	bicon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bicon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	br.add_child(bicon)
	_basket_label = _label("Canasta: 0", 20, INK)
	br.add_child(_basket_label)

	# step row
	var step_panel := PanelContainer.new()
	step_panel.set_anchors_preset(Control.PRESET_TOP_WIDE)
	step_panel.offset_left = 180; step_panel.offset_top = 70; step_panel.offset_right = -180; step_panel.offset_bottom = 118
	step_panel.add_theme_stylebox_override("panel", UiStyle.box(Color("#fffaf0"), Color("#e3cfa8"), 16, 2, 4, 0.1))
	ui_root.add_child(step_panel)
	_step_row = HBoxContainer.new()
	_step_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_step_row.add_theme_constant_override("separation", 10)
	step_panel.add_child(_step_row)

	# station panel (quick buttons)
	_station_panel = HBoxContainer.new()
	_station_panel.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_station_panel.offset_left = 220; _station_panel.offset_top = 126; _station_panel.offset_right = -220; _station_panel.offset_bottom = 176
	_station_panel.alignment = BoxContainer.ALIGNMENT_CENTER
	_station_panel.add_theme_constant_override("separation", 10)
	ui_root.add_child(_station_panel)
	_add_station_btn("Refrigerador", "fridge", "mint")
	_add_station_btn("Fregadero", "wash", "blue")
	_add_station_btn("Mesa", "prep_cut", "green")
	_add_station_btn("Estufa", "stove", "orange")
	_add_station_btn("Licuadora", "blender", "pink")
	_add_station_btn("Servir/Comer", "serve", "cream")

	# hint
	_hint_panel = PanelContainer.new()
	_hint_panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_hint_panel.offset_left = 260; _hint_panel.offset_top = -118; _hint_panel.offset_right = -260; _hint_panel.offset_bottom = -74
	_hint_panel.add_theme_stylebox_override("panel", UiStyle.box(CREAM, BORDER, 16, 3, 5, 0.15))
	ui_root.add_child(_hint_panel)
	var hm := MarginContainer.new()
	hm.add_theme_constant_override("margin_left",14); hm.add_theme_constant_override("margin_right",14)
	hm.add_theme_constant_override("margin_top",6); hm.add_theme_constant_override("margin_bottom",6)
	_hint_panel.add_child(hm)
	_hint_label = _label("", 20, INK)
	_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hm.add_child(_hint_label)

	# actions
	_action_row = HBoxContainer.new()
	_action_row.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_action_row.offset_left = 180; _action_row.offset_top = -64; _action_row.offset_right = -180; _action_row.offset_bottom = -12
	_action_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_action_row.add_theme_constant_override("separation", 12)
	ui_root.add_child(_action_row)

	# ingredient panel
	_ingredient_panel = PanelContainer.new()
	_ingredient_panel.position = Vector2(24, 190)
	_ingredient_panel.size = Vector2(260, 420)
	_ingredient_panel.add_theme_stylebox_override("panel", UiStyle.box(Color("#fffaf2"), Color("#e6cfaa"), 20, 3, 6, 0.16))
	ui_root.add_child(_ingredient_panel)
	var ipm := MarginContainer.new()
	ipm.add_theme_constant_override("margin_left",12); ipm.add_theme_constant_override("margin_right",12)
	ipm.add_theme_constant_override("margin_top",10); ipm.add_theme_constant_override("margin_bottom",10)
	_ingredient_panel.add_child(ipm)
	var ipv := VBoxContainer.new(); ipv.add_theme_constant_override("separation",8); ipm.add_child(ipv)
	var ipt := _label("Ingredientes", 20, GREEN); ipt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; ipv.add_child(ipt)
	var sc := ScrollContainer.new(); sc.size_flags_vertical = Control.SIZE_EXPAND_FILL; sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; ipv.add_child(sc)
	_ingredient_list = VBoxContainer.new(); _ingredient_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL; _ingredient_list.add_theme_constant_override("separation",6); sc.add_child(_ingredient_list)

	# work area / sprites
	_work_area = Control.new()
	_work_area.set_anchors_preset(Control.PRESET_FULL_RECT)
	_work_area.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_root.add_child(_work_area)

	_food_sprite = TextureRect.new()
	_food_sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_food_sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_food_sprite.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_work_area.add_child(_food_sprite)

	_tool = TextureRect.new()
	_tool.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_tool.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_tool.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_work_area.add_child(_tool)

	_vfx = TextureRect.new()
	_vfx.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_vfx.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_vfx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_work_area.add_child(_vfx)

	_vfx2 = TextureRect.new()
	_vfx2.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_vfx2.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_vfx2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_work_area.add_child(_vfx2)

	_extra_sprite = TextureRect.new()
	_extra_sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_extra_sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_extra_sprite.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_work_area.add_child(_extra_sprite)

	_board = TextureRect.new()
	_board.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_board.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_board.visible = false
	_work_area.add_child(_board)

	_container = TextureRect.new()
	_container.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_container.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_container.visible = false
	_work_area.add_child(_container)

	_build_selection_layer()
	_build_interact_prompt()

func _add_station_btn(label: String, step: String, palette: String) -> void:
	var b := _make_button(label, palette, 15)
	b.custom_minimum_size = Vector2(130, 40)
	b.pressed.connect(func(): _open_station_for_step(step))
	b.set_meta("step", step)
	_station_panel.add_child(b)

func _build_interact_prompt() -> void:
	_interact_prompt = Label.new()
	_interact_prompt.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_interact_prompt.offset_left = 300; _interact_prompt.offset_top = -170
	_interact_prompt.offset_right = -300; _interact_prompt.offset_bottom = -132
	_interact_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_interact_prompt.add_theme_font_size_override("font_size", 22)
	_interact_prompt.add_theme_color_override("font_color", Color("#fff8e6"))
	_interact_prompt.add_theme_color_override("font_outline_color", Color(0.25,0.16,0.08,0.9))
	_interact_prompt.add_theme_constant_override("outline_size", 6)
	_interact_prompt.visible = false
	ui_root.add_child(_interact_prompt)

# --- Recipe selection -------------------------------------------------------
func _build_selection_layer() -> void:
	_selection_layer = Control.new()
	_selection_layer.name = "SelectionLayer"
	_selection_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_selection_layer.visible = false
	_selection_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_root.add_child(_selection_layer)

	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	panel.offset_left = -360.0
	panel.offset_top = 86.0
	panel.offset_right = -16.0
	panel.offset_bottom = 500.0
	panel.add_theme_stylebox_override("panel", UiStyle.box(Color("#fffaf0"), BORDER, 20, 3, 8, 0.16))
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_selection_layer.add_child(panel)

	var m := MarginContainer.new()
	m.add_theme_constant_override("margin_left", 12); m.add_theme_constant_override("margin_right", 12)
	m.add_theme_constant_override("margin_top", 10); m.add_theme_constant_override("margin_bottom", 10)
	panel.add_child(m)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 6); m.add_child(v)

	var head := HBoxContainer.new(); head.add_theme_constant_override("separation", 8); v.add_child(head)
	var title := _label("Recetas", 24, GREEN)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title)
	var close_x := Button.new()
	close_x.text = "X"
	close_x.custom_minimum_size = Vector2(34, 30)
	close_x.focus_mode = Control.FOCUS_NONE
	UiStyle.style_button(close_x, "cream", 14, 10)
	close_x.pressed.connect(func(): _toggle_recipe_panel(false))
	head.add_child(close_x)
	var sub := _label("Elige una receta. Usa lo que ya tienes en canasta.", 12, INK)
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(sub)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.custom_minimum_size = Vector2(0, 320)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 8)
	scroll.add_child(list)

	for r in RECIPES:
		list.add_child(_recipe_card(r))

	var close_btn := _make_button("Cerrar", "cream", 14)
	close_btn.custom_minimum_size = Vector2(0, 34)
	close_btn.pressed.connect(func():
		if _recipe.is_empty():
			hud.show_message("Elige una receta para empezar a cocinar.", 2.0)
			return
		_toggle_recipe_panel(false)
	)
	v.add_child(close_btn)

func _recipe_card(r: Dictionary) -> Control:
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(0, 0)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.add_theme_stylebox_override("panel", UiStyle.box(Color("#fffdf8"), Color("#ead8b8"), 16, 2, 4, 0.1))
	var m := MarginContainer.new()
	m.add_theme_constant_override("margin_left",10); m.add_theme_constant_override("margin_right",10)
	m.add_theme_constant_override("margin_top",8); m.add_theme_constant_override("margin_bottom",8)
	card.add_child(m)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation",4); m.add_child(v)

	var top := HBoxContainer.new(); top.add_theme_constant_override("separation",8); v.add_child(top)
	var img := TextureRect.new()
	img.custom_minimum_size = Vector2(72, 56)
	img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	img.texture = _tex(String(r.get("image","")))
	top.add_child(img)
	var name_box := VBoxContainer.new(); name_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL; top.add_child(name_box)
	var nm := _label(String(r["name"]), 18, GREEN)
	nm.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_box.add_child(nm)
	var missing := _missing_recipe_ingredients(r)
	var status_text := "Lista para cocinar" if missing.is_empty() else "Faltan: %d" % missing.size()
	var st := _label(status_text, 12, GREEN if missing.is_empty() else Color("#B05A2A"))
	name_box.add_child(st)

	var ingr_names: Array[String] = []
	for id in r.get("ingredients", []): ingr_names.append(_ing_name(String(id)))
	var il := _label("Ingredientes: " + ", ".join(ingr_names), 11, MUTED)
	il.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(il)

	var btn := _make_button("Preparar" if missing.is_empty() else "Ver faltantes", "green" if missing.is_empty() else "orange", 14)
	btn.custom_minimum_size = Vector2(0, 34)
	btn.pressed.connect(func(): _start_recipe(r))
	v.add_child(btn)
	return card
func _on_recipes_pressed() -> void:
	_toggle_recipe_panel(not _selection_layer.visible)

func _toggle_recipe_panel(show_panel: bool) -> void:
	_selection_layer.visible = show_panel
	_selection_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE

func _show_recipe_select() -> void:
	# Compact side window (no full-screen pre-kitchen selector).
	_mode = Mode.EXPLORE if not _recipe.is_empty() else Mode.SELECT
	_station_mode = false
	_toggle_recipe_panel(true)
	station_art.visible = false
	background.visible = true
	background.texture = _tex(BG_MAIN)
	_top_bar.visible = true
	_station_title.text = "Cocina saludable"
	_step_row.get_parent().visible = not _recipe.is_empty()
	_station_panel.visible = false
	_hint_panel.visible = not _recipe.is_empty()
	_action_row.visible = false
	_ingredient_panel.visible = false
	_work_area.visible = false
	_interact_prompt.visible = false
	_clear_stage()
	if player:
		player.visible = not _recipe.is_empty()
		player.set_physics_process(not _recipe.is_empty())
	if _recipe.is_empty():
		_hint_label.text = "Elige una receta en la ventana derecha. Compra ingredientes faltantes en el mercado."

func _missing_recipe_ingredients(r: Dictionary) -> Array[String]:
	var missing: Array[String] = []
	for id in r.get("ingredients", []):
		var sid := GameState.normalize_ingredient_id(String(id))
		if GameState.ingredient_count(sid) <= 0 and not missing.has(sid):
			missing.append(sid)
	return missing

func _start_recipe(r: Dictionary) -> void:
	var missing: Array[String] = _missing_recipe_ingredients(r)
	if not missing.is_empty():
		var names: Array[String] = []
		for id: String in missing:
			names.append(_ing_name(id))
		hud.show_message("Faltan ingredientes: %s. Cómpralos en el mercado." % ", ".join(names), 4.0)
		AudioManager.play_wrong()
		_refresh_ui()
		return
	_recipe = r.duplicate(true)
	_step_index = 0
	_have.clear(); _washed.clear(); _cut.clear(); _cooked.clear(); _plated.clear(); _blender_loaded.clear()
	_served = false; _fridge_open = false; _sink_on = false; _sink_soaped = false; _stove_on = false; _blender_on = false
	_selection_layer.visible = false
	_mode = Mode.EXPLORE
	_station_mode = false
	_refresh_ui()
	_enter_explore()
	_build_step_pills()
	hud.show_message("Receta: %s. ¡Vamos a cocinar!" % String(_recipe.get("name","")), 2.8)

func _build_step_pills() -> void:
	for c in _step_row.get_children(): c.queue_free()
	_status_pills.clear()
	var steps: Array = _recipe.get("steps", [])
	for i in range(steps.size()):
		var s := String(steps[i])
		var pill := PanelContainer.new()
		pill.add_theme_stylebox_override("panel", UiStyle.box(Color("#f7f1e6"), Color("#ddcfb8"), 14, 2, 4, 0.0))
		var m := MarginContainer.new()
		m.add_theme_constant_override("margin_left",10); m.add_theme_constant_override("margin_right",10)
		m.add_theme_constant_override("margin_top",4); m.add_theme_constant_override("margin_bottom",4)
		pill.add_child(m)
		var l := _label("%d. %s" % [i+1, _step_label(s)], 14, MUTED)
		l.name = "L"
		m.add_child(l)
		_step_row.add_child(pill)
		_status_pills[i] = pill

# --- Explore / station modes ------------------------------------------------
func _setup_player_and_zones() -> void:
	if player and player.sprite and player.sprite.sprite_frames:
		var tex: Texture2D = player.sprite.sprite_frames.get_frame_texture("idle", 0)
		if tex:
			var target_h := 185.0
			var s := target_h / maxf(tex.get_size().y, 1.0)
			player.sprite.scale = Vector2.ONE * s
			player.sprite.position.y = -10.0
			player._base_sprite_scale = player.sprite.scale
			player._base_sprite_y = player.sprite.position.y
	player.interact_requested.connect(_on_player_interact)
	player.min_x = 90.0; player.max_x = 1190.0; player.min_y = 380.0; player.max_y = 660.0; player.speed = 230.0
	player.set_touch_left(false); player.set_touch_right(false); player.set_touch_up(false); player.set_touch_down(false)
	var cam := get_node_or_null("BoardCamera") as Camera2D
	if cam:
		cam.position = Vector2(640, 360); cam.enabled = true
	_setup_world_props()
	_wire_station_clicks()

func _wire_station_clicks() -> void:
	var pairs := [
		{"zone": fridge_zone, "step": "fridge"},
		{"zone": sink_zone, "step": "wash"},
		{"zone": table_zone, "step": "prep_cut"},
		{"zone": stove_zone, "step": "stove"},
		{"zone": blender_zone, "step": "blender"}
	]
	for p in pairs:
		var z: Area2D = p["zone"]
		if z == null:
			continue
		z.input_pickable = true
		z.monitoring = true
		z.monitorable = false
		var step := String(p["step"])
		if not z.input_event.is_connected(_on_station_zone_input):
			z.input_event.connect(func(_vp, event, _shape_idx): _on_station_zone_input(_vp, event, _shape_idx, step))

func _on_station_zone_input(_viewport: Node, event: InputEvent, _shape_idx: int, step: String) -> void:
	if _mode != Mode.EXPLORE:
		return
	var pressed := false
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		pressed = mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT
	elif event is InputEventScreenTouch:
		var t := event as InputEventScreenTouch
		pressed = t.pressed
	if not pressed:
		return
	AudioManager.play_click()
	_open_station_for_step(step)
	get_viewport().set_input_as_handled()

func _setup_world_props() -> void:
	if table_board_sprite:
		table_board_sprite.texture = _tex(TEX_BOARD)
		table_board_sprite.centered = true
		table_board_sprite.position = Vector2(640, 375)
		table_board_sprite.scale = Vector2(0.34, 0.34)
	if stove_utensil_sprite:
		stove_utensil_sprite.texture = _tex(TEX_POT)
		stove_utensil_sprite.centered = true
		stove_utensil_sprite.visible = false
	_update_world_props_visibility()

func _update_world_props_visibility() -> void:
	var show_world := _mode == Mode.EXPLORE
	if table_board_sprite:
		table_board_sprite.visible = show_world
		table_board_sprite.z_index = 420
	if stove_utensil_sprite:
		# No cooking utensils as permanent decor in the main kitchen view.
		stove_utensil_sprite.visible = false
func _enter_explore() -> void:
	_mode = Mode.EXPLORE
	_station_mode = false
	_selection_layer.visible = false
	station_art.visible = false
	_update_world_props_visibility()
	background.visible = true
	background.texture = _tex(BG_MAIN)
	_top_bar.visible = true
	_station_title.text = "Cocina saludable - " + String(_recipe.get("name",""))
	_step_row.get_parent().visible = true
	_station_panel.visible = false
	_hint_panel.visible = false
	_action_row.visible = false
	_ingredient_panel.visible = false
	_work_area.visible = false
	_clear_stage()
	if player:
		player.visible = true
		player.set_physics_process(true)
	_refresh_ui()

func _back_to_explore() -> void:
	_sink_on = false; _sink_soaped = false; _stove_on = false; _blender_on = false
	_clear_fridge_visual_items()
	_enter_explore()

func _process(_delta: float) -> void:
	if _mode != Mode.EXPLORE:
		if _interact_prompt: _interact_prompt.visible = false
		if player:
			player.visible = false
			player.set_physics_process(false)
			player.velocity = Vector2.ZERO
		return
	if player:
		player.visible = true
		player.set_physics_process(true)
		player.z_index = int(clamp(player.global_position.y, 0.0, 700.0))
	_update_near_station()
	_update_prompt()

func _update_near_station() -> void:
	_near_station = -1
	var best := 99999.0
	var options := [
		{"id":"wash", "zone": sink_zone, "pos": Vector2(170, 520)},
		{"id":"stove", "zone": stove_zone, "pos": Vector2(830, 320)},
		{"id":"fridge", "zone": fridge_zone, "pos": Vector2(1060, 440)},
		{"id":"prep_cut", "zone": table_zone, "pos": Vector2(640, 560)},
		{"id":"blender", "zone": blender_zone, "pos": Vector2(1030, 320)}
	]
	for opt in options:
		var zone: Area2D = opt["zone"]
		if zone == null: continue
		var inside := false
		for b in zone.get_overlapping_bodies():
			if b == player: inside = true; break
		var d := player.global_position.distance_to(opt["pos"])
		if inside or d < 150.0:
			if d < best:
				best = d
				_near_station = _step_id_to_station(String(opt["id"]))

func _step_id_to_station(id: String) -> int:
	match id:
		"wash": return 1
		"stove": return 2
		"fridge": return 3
		"prep_cut": return 4
		"blender": return 5
	return -1

func _update_prompt() -> void:
	if _near_station == -1:
		_interact_prompt.visible = false
		return
	var text := ""
	match _near_station:
		1: text = "Fregadero: Presiona E o haz clic para lavar"
		2: text = "Estufa: Presiona E o haz clic para cocinar"
		3: text = "Refrigerador: Presiona E o haz clic para abrir"
		4: text = "Mesa: Presiona E o haz clic para preparar"
		5: text = "Licuadora: Presiona E o haz clic para usarla"
	_interact_prompt.text = text
	_interact_prompt.visible = text != ""

func _on_player_interact() -> void:
	if _mode != Mode.EXPLORE: return
	match _near_station:
		1: _open_station_for_step("wash")
		2: _open_station_for_step("stove")
		3: _open_station_for_step("fridge")
		4: _open_station_for_step("prep_cut")
		5: _open_station_for_step("blender")

func _next_required_station() -> String:
	if _recipe.is_empty():
		return "fridge"
	var steps: Array = _recipe.get("steps", [])
	for st in steps:
		var ss := String(st)
		if ss == "serve":
			if _is_recipe_ready_to_serve():
				return "serve"
			continue
		if not _step_done(ss):
			return ss
	return "serve"

func _required_station_for_step(step: String) -> String:
	var s := String(step)
	if s == "plate":
		s = "serve"
	if _recipe.is_empty():
		return "fridge"
	var steps: Array = _recipe.get("steps", [])
	if not steps.has(s):
		return ""
	for st in steps:
		var ss := String(st)
		if ss == "serve":
			continue
		if not _step_done(ss):
			return ss
	return s

func _station_name(step: String) -> String:
	match String(step):
		"fridge": return "Refrigerador"
		"wash": return "Fregadero"
		"prep_cut": return "Mesa de preparaci?n"
		"stove": return "Estufa"
		"blender": return "Licuadora"
		"serve","plate": return "Servir"
	return String(step)

func _can_open_station(step: String) -> bool:
	var s := String(step)
	if s == "plate":
		s = "serve"
	if s == "serve":
		if not _is_recipe_ready_to_serve():
			var next := _next_required_station()
			if next != "" and next != "serve":
				hud.show_message("Primero debes completar: %s." % _station_name(next), 2.2)
			else:
				hud.show_message("Completa la receta antes de servir.", 2.0)
			AudioManager.play_wrong()
			return false
		return true
	if _recipe.is_empty():
		return false
	var steps: Array = _recipe.get("steps", [])
	if not steps.has(s):
		hud.show_message("Esta receta no usa %s. Sigue con: %s." % [_station_name(s), _station_name(_next_required_station())], 2.4)
		AudioManager.play_click()
		return true
	var idx := steps.find(s)
	for i in range(idx):
		var prev := String(steps[i])
		if prev == "serve":
			continue
		if not _step_done(prev):
			hud.show_message("Primero debes completar el paso %d: %s." % [i + 1, _station_name(prev)], 2.2)
			AudioManager.play_wrong()
			return false
	return true

func _open_station_for_step(step: String) -> void:
	if _recipe.is_empty():
		_show_recipe_select(); return
	var s := String(step)
	if s == "plate": s = "serve"
	if not _can_open_station(s):
		return
	var steps: Array = _recipe.get("steps", [])
	if s in ["stove", "blender"] and not steps.has(s):
		# Allow inspection but give clear guidance.
		match s:
			"stove": _enter_stove(true)
			"blender": _enter_blender(true)
		return
	match s:
		"fridge": _enter_fridge()
		"wash": _enter_wash()
		"prep_cut": _enter_prep()
		"stove": _enter_stove(false)
		"blender": _enter_blender(false)
		"serve": _enter_serve()
		_: _enter_prep()

func _enter_station_mode(title: String, bg_path: String) -> void:
	_mode = Mode.STATION
	_station_mode = true
	_toggle_recipe_panel(false)
	_selection_layer.visible = false
	background.visible = false
	station_art.visible = true
	_update_world_props_visibility()
	station_art.texture = _tex(bg_path)
	_station_title.text = title
	_top_bar.visible = true
	_step_row.get_parent().visible = true
	_station_panel.visible = false
	_hint_panel.visible = true
	_action_row.visible = true
	_ingredient_panel.visible = true
	_work_area.visible = true
	_interact_prompt.visible = false
	if player:
		player.visible = false
		player.set_physics_process(false)
		player.velocity = Vector2.ZERO
	_clear_stage()
	_clear_fridge_visual_items()
	_refresh_ui()

func _clear_stage() -> void:
	for n in [_tool,_vfx,_vfx2,_food_sprite,_extra_sprite,_board,_container]:
		if n == null: continue
		n.visible = false
		n.texture = null
		n.rotation_degrees = 0
		n.scale = Vector2.ONE
		n.modulate = Color.WHITE
		n.position = Vector2.ZERO
		n.size = Vector2.ZERO
	# keep work area clean when switching stations
	for c in _work_area.get_children():
		if c != null and String(c.name).begins_with("FridgeItem_"):
			c.queue_free()
func _set_actions(defs: Array) -> void:
	for c in _action_row.get_children(): c.queue_free()
	for d in defs:
		var b := _make_button(String(d.get("text","")), String(d.get("color","cream")), 18)
		b.custom_minimum_size = Vector2(160, 46)
		b.disabled = bool(d.get("disabled", false))
		var cb: Callable = d.get("cb", Callable())
		b.pressed.connect(func():
			AudioManager.play_click()
			if cb.is_valid(): cb.call())
		_action_row.add_child(b)

func _refresh_ui() -> void:
	_basket_label.text = "Canasta: %d" % GameState.total_ingredients_collected()
	_update_step_pills()
	_rebuild_ingredient_list()

func _update_step_pills() -> void:
	if _recipe.is_empty(): return
	var steps: Array = _recipe.get("steps", [])
	# auto-advance based on state
	_step_index = _compute_step_index()
	for i in range(steps.size()):
		var pill = _status_pills.get(i)
		if pill == null: continue
		var done := i < _step_index
		var active := i == _step_index
		var style := UiStyle.box(Color("#eef6e6") if done else (Color("#ffeec7") if active else Color("#f7f1e6")),
			Color("#8fc46a") if done else (Color("#efb45c") if active else Color("#ddcfb8")), 14, 2, 4, 0.0)
		(pill as PanelContainer).add_theme_stylebox_override("panel", style)
		var m := (pill as PanelContainer).get_child(0)
		if m and m.get_child_count() > 0:
			var l := m.get_child(0) as Label
			if l:
				l.add_theme_color_override("font_color", GREEN if done else (INK if active else MUTED))

func _compute_step_index() -> int:
	var steps: Array = _recipe.get("steps", [])
	for i in range(steps.size()):
		var s := String(steps[i])
		if not _step_done(s):
			return i
	return max(steps.size()-1, 0)

func _step_done(s: String) -> bool:
	match s:
		"fridge":
			for id in _recipe.get("ingredients", []):
				if not _have.has(String(id)): return false
			return true
		"wash":
			for id in _required_wash_ids():
				if not _washed.has(String(id)): return false
			return true
		"prep_cut":
			for id in _required_cut_ids():
				if not _cut.has(String(id)): return false
			return true
		"stove":
			return _cooked.has("__stove__")
		"blender":
			return _blender_on and _cooked.has("__blend__")
		"plate":
			return _plated.has("__served__") or _served
		"serve":
			return _served
	return false

func _required_wash_ids() -> Array[String]:
	var out: Array[String] = []
	for id in _recipe.get("ingredients", []):
		var sid := String(id)
		if NEEDS_WASH.has(sid): out.append(sid)
	for id in _recipe.get("optional", []):
		var sid := String(id)
		if NEEDS_WASH.has(sid) and _have.has(sid): out.append(sid)
	return out

func _required_cut_ids() -> Array[String]:
	var out: Array[String] = []
	for id in _recipe.get("ingredients", []):
		var sid := String(id)
		if NEEDS_CUT.has(sid): out.append(sid)
	for id in _recipe.get("optional", []):
		var sid := String(id)
		if NEEDS_CUT.has(sid) and _have.has(sid): out.append(sid)
	return out

func _all_required_have() -> bool:
	for id in _recipe.get("ingredients", []):
		if not _have.has(String(id)): return false
	return true

func _rebuild_ingredient_list() -> void:
	for c in _ingredient_list.get_children(): c.queue_free()
	if _recipe.is_empty():
		_ingredient_list.add_child(_label("Selecciona una receta.", 14, MUTED))
		return
	var title := _label("Receta: %s" % String(_recipe.get("name","")), 14, GREEN)
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_ingredient_list.add_child(title)
	var shown: Dictionary = {}
	for id in _recipe.get("ingredients", []):
		var sid := GameState.normalize_ingredient_id(String(id))
		shown[sid] = true
		_ingredient_list.add_child(_ingredient_row(sid, true))
	for id in _recipe.get("optional", []):
		var sid := GameState.normalize_ingredient_id(String(id))
		shown[sid] = true
		_ingredient_list.add_child(_ingredient_row(sid, false))
	if _station_context == "fridge":
		var extra_title := _label("Inventario disponible", 14, GREEN)
		extra_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_ingredient_list.add_child(extra_title)
		var inv: Dictionary = GameState.data.get("inventory", {})
		var keys := inv.keys()
		keys.sort()
		var any := false
		for k in keys:
			var sid := GameState.normalize_ingredient_id(String(k))
			var qty := int(inv.get(k, 0)) - int(_reserved.get(sid, 0))
			if qty <= 0 or shown.has(sid):
				continue
			any = true
			shown[sid] = true
			_ingredient_list.add_child(_inventory_row(sid, qty))
		if not any:
			_ingredient_list.add_child(_label("No hay m?s ingredientes en inventario.", 12, MUTED))

func _ingredient_row(id: String, required: bool) -> Control:
	var row := PanelContainer.new()
	row.add_theme_stylebox_override("panel", UiStyle.box(Color("#ffffff"), Color("#eadfca"), 12, 1, 2, 0.0))
	var m := MarginContainer.new()
	m.add_theme_constant_override("margin_left",8); m.add_theme_constant_override("margin_right",8)
	m.add_theme_constant_override("margin_top",4); m.add_theme_constant_override("margin_bottom",4)
	row.add_child(m)
	var hb := HBoxContainer.new(); hb.add_theme_constant_override("separation",6); m.add_child(hb)
	var icon := TextureRect.new()
	icon.texture = _food_tex(id)
	icon.custom_minimum_size = Vector2(30,30)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	hb.add_child(icon)
	var owned_qty := maxi(GameState.ingredient_count(id) - int(_reserved.get(id, 0)), 0)
	var nm := _label(_ing_name(id) + ("" if required else " (opcional)") + " x%d" % owned_qty, 14, INK)
	nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hb.add_child(nm)
	var status := "falta"
	if _served: status = "listo"
	elif _plated.has(id): status = "servido"
	elif _blender_loaded.has(id): status = "en vaso"
	elif _cooked.has(id): status = "cocido"
	elif _cut.has(id): status = "cortado"
	elif _washed.has(id): status = "lavado"
	elif _have.has(id): status = "tomado"
	elif owned_qty > 0: status = "en canasta"
	var st := _label(status, 12, GREEN if status!="falta" else MUTED)
	hb.add_child(st)
	# contextual action button
	if _mode == Mode.STATION:
		var step := _current_step_for_station()
		if step == "fridge" and not _have.has(id):
			var b := Button.new(); b.text="Tomar"; b.focus_mode=Control.FOCUS_NONE
			UiStyle.style_button(b,"mint",10,12)
			b.pressed.connect(func(): _take_ingredient(id))
			hb.add_child(b)
		elif step == "wash" and _have.has(id) and NEEDS_WASH.has(id) and not _washed.has(id):
			var b := Button.new(); b.text="Lavar"; b.focus_mode=Control.FOCUS_NONE
			UiStyle.style_button(b,"blue",10,12)
			b.pressed.connect(func(): _wash_one(id))
			hb.add_child(b)
		elif step == "prep_cut" and _have.has(id) and NEEDS_CUT.has(id) and not _cut.has(id) and (_washed.has(id) or not NEEDS_WASH.has(id)):
			var b := Button.new(); b.text="Cortar"; b.focus_mode=Control.FOCUS_NONE
			UiStyle.style_button(b,"green",10,12)
			b.pressed.connect(func(): _cut_one(id))
			hb.add_child(b)
		elif step == "prep_cut" and _have.has(id) and not NEEDS_CUT.has(id) and not _plated.has(id):
			var b := Button.new(); b.text="Añadir"; b.focus_mode=Control.FOCUS_NONE
			UiStyle.style_button(b,"green",10,12)
			b.pressed.connect(func(): _add_simple(id))
			hb.add_child(b)
		elif step == "blender" and _have.has(id) and not _blender_loaded.has(id) and (_washed.has(id) or not NEEDS_WASH.has(id)):
			var b := Button.new(); b.text="Al vaso"; b.focus_mode=Control.FOCUS_NONE
			UiStyle.style_button(b,"pink",10,12)
			b.pressed.connect(func(): _load_blender(id))
			hb.add_child(b)
	return row

func _inventory_row(id: String, qty: int) -> Control:
	var row := PanelContainer.new()
	row.add_theme_stylebox_override("panel", UiStyle.box(Color("#ffffff"), Color("#eadfca"), 12, 1, 2, 0.0))
	var m := MarginContainer.new()
	m.add_theme_constant_override("margin_left",8); m.add_theme_constant_override("margin_right",8)
	m.add_theme_constant_override("margin_top",4); m.add_theme_constant_override("margin_bottom",4)
	row.add_child(m)
	var hb := HBoxContainer.new(); hb.add_theme_constant_override("separation",6); m.add_child(hb)
	var icon := TextureRect.new()
	icon.texture = _food_tex(id)
	icon.custom_minimum_size = Vector2(30,30)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	hb.add_child(icon)
	var nm := _label(_ing_name(id) + " x%d" % qty, 14, INK)
	nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hb.add_child(nm)
	var st := _label("disponible", 12, GREEN)
	hb.add_child(st)
	return row

func _current_step_for_station() -> String:
	# best-effort based on visible station mode title/last opened; use _station_context
	return _station_context

var _station_context := ""

# --- Fridge -----------------------------------------------------------------
func _enter_fridge() -> void:
	_station_context = "fridge"
	_enter_station_mode("Refrigerador", BG_FRIDGE_OPEN if _fridge_open else BG_FRIDGE_CLOSED)
	_hint_label.text = "Abre el refrigerador y toma los ingredientes de la receta." if not _fridge_open else "Toca 'Tomar' en los ingredientes que necesitas."
	_set_actions([
		{"text":"Abrir/Cerrar", "color":"mint", "cb": func(): _toggle_fridge()},
		{"text":"Tomar faltante", "color":"green", "cb": func(): _take_missing()},
		{"text":"Ir a lavar", "color":"blue", "cb": func(): _enter_wash()},
		{"text":"Volver cocina", "color":"cream", "cb": func(): _back_to_explore()}
	])
	_render_fridge_contents()
	_refresh_ui()

func _toggle_fridge() -> void:
	_fridge_open = not _fridge_open
	station_art.texture = _tex(BG_FRIDGE_OPEN if _fridge_open else BG_FRIDGE_CLOSED)
	AudioManager.play_click()
	_hint_label.text = "Refrigerador abierto. Toca 'Tomar' en un ingrediente." if _fridge_open else "Refrigerador cerrado."
	if not _fridge_open:
		_clear_fridge_visual_items()
	else:
		_render_fridge_contents()
	_refresh_ui()

func _clear_fridge_visual_items() -> void:
	for c in _work_area.get_children():
		if c != null and String(c.name).begins_with("FridgeItem_"):
			c.queue_free()

func _set_fridge_items_visible(show_items: bool) -> void:
	for c in _work_area.get_children():
		if c == null or not String(c.name).begins_with("FridgeItem_"):
			continue
		if c is CanvasItem:
			(c as CanvasItem).visible = show_items
		if c is Control:
			(c as Control).mouse_filter = Control.MOUSE_FILTER_STOP if show_items else Control.MOUSE_FILTER_IGNORE
			(c as Control).disabled = not show_items if c is BaseButton else false

func _fridge_slots() -> Array[Vector2]:
	# 1280x720 layout: inside blue fridge interior (x ~655..845), max 3 per shelf.
	return [
		Vector2(690, 205), Vector2(760, 205), Vector2(830, 205),
		Vector2(685, 355), Vector2(755, 355), Vector2(825, 355),
		Vector2(685, 465), Vector2(755, 465), Vector2(825, 465)
	]

func _render_fridge_contents() -> void:
	# Visual contents inside fridge view (real GameState inventory)
	_clear_fridge_visual_items()
	if _station_context != "fridge":
		return
	_food_sprite.visible = false
	_extra_sprite.visible = false
	_tool.visible = false
	_vfx.visible = false
	_vfx2.visible = false
	_board.visible = false
	_container.visible = false
	if not _fridge_open:
		_set_fridge_items_visible(false)
		return
	var ids: Array[String] = []
	for id in _recipe.get("ingredients", []):
		var sid := GameState.normalize_ingredient_id(String(id))
		if not ids.has(sid) and GameState.ingredient_count(sid) - int(_reserved.get(sid, 0)) > 0 and not _have.has(sid):
			ids.append(sid)
	# Also show other owned ingredients so player sees what they bought (inside fridge).
	var inv: Dictionary = GameState.data.get("inventory", {})
	var keys := inv.keys()
	keys.sort()
	for k in keys:
		var sid := GameState.normalize_ingredient_id(String(k))
		var qty := GameState.ingredient_count(sid) - int(_reserved.get(sid, 0))
		if qty > 0 and not ids.has(sid) and not _have.has(sid):
			ids.append(sid)
	var slots := _fridge_slots()
	var count := 0
	for sid in ids:
		if count >= slots.size():
			break
		var node := TextureButton.new()
		node.name = "FridgeItem_%s_%d" % [sid, count]
		node.texture_normal = _food_tex(sid)
		node.ignore_texture_size = true
		node.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
		node.position = slots[count]
		node.size = Vector2(62, 62)
		node.mouse_filter = Control.MOUSE_FILTER_STOP
		node.focus_mode = Control.FOCUS_NONE
		node.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var sid_copy := sid
		node.pressed.connect(func(): _take_ingredient_from_fridge_click(sid_copy, node))
		_work_area.add_child(node)
		count += 1
	_set_fridge_items_visible(true)

func _take_ingredient_from_fridge_click(id: String, node: Control = null) -> void:
	if _station_context != "fridge" or not _fridge_open:
		return
	var sid := GameState.normalize_ingredient_id(id)
	if node != null and is_instance_valid(node):
		node.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var tw := create_tween()
		tw.tween_property(node, "scale", Vector2(1.12, 1.12), 0.06)
		tw.tween_property(node, "position", node.position + Vector2(-30, 70), 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		tw.parallel().tween_property(node, "modulate:a", 0.0, 0.18)
		await tw.finished
		if not is_instance_valid(self):
			return
	_take_ingredient(sid)

func _take_missing() -> void:
	if not _fridge_open:
		_toggle_fridge()
	for id in _recipe.get("ingredients", []):
		var sid := String(id)
		if not _have.has(sid):
			_take_ingredient(sid)
			return
	hud.show_message("Ya tienes los ingredientes de la receta.", 1.8)

func _take_ingredient(id: String) -> void:
	var sid := GameState.normalize_ingredient_id(id)
	if not _fridge_open:
		hud.show_message("Abre el refrigerador primero.", 1.4)
		AudioManager.play_wrong()
		return
	if _have.has(sid):
		hud.show_message("Ya tomaste %s." % _ing_name(sid), 1.2)
		return
	var available := GameState.ingredient_count(sid) - int(_reserved.get(sid, 0))
	if available <= 0:
		hud.show_message("No tienes %s disponible. C?mpralo en el mercado." % _ing_name(sid), 2.6)
		AudioManager.play_wrong()
		return
	_have.append(sid)
	_reserved[sid] = int(_reserved.get(sid, 0)) + 1
	AudioManager.play_pop()
	_render_fridge_contents()
	_show_food(sid, Vector2(560, 360), Vector2(140, 140))
	_animate_drop()
	hud.show_message("Tomaste %s para la receta." % _ing_name(sid), 1.4)
	_refresh_ui()
	if _all_required_have():
		var next := _next_required_station()
		if next == "" or next == "fridge":
			next = "wash" if _recipe.get("steps", []).has("wash") else "prep_cut"
		_hint_label.text = "Tienes todo. Ve a %s." % _station_name(next)

# --- Wash -------------------------------------------------------------------
func _enter_wash() -> void:
	if not _all_required_have():
		hud.show_message("Primero debes completar el paso 1: Refrigerador.", 2.2)
		AudioManager.play_wrong()
		_enter_fridge()
		return
	_station_context = "wash"
	_enter_station_mode("Fregadero", BG_SINK_WATER if _sink_on else BG_SINK_EMPTY)
	_extra_sprite.visible = true
	_extra_sprite.texture = _tex(TEX_JABON)
	_extra_sprite.position = Vector2(980, 250)
	_extra_sprite.size = Vector2(100, 170)
	_hint_label.text = "Abre el agua, usa jabón y enjuaga cada ingrediente."
	_update_wash_visuals()
	_set_actions([
		{"text":"Abrir/Cerrar agua", "color":"blue", "cb": func(): _toggle_water()},
		{"text":"Jabón", "color":"cream", "cb": func(): _use_soap()},
		{"text":"Enjuagar", "color":"mint", "cb": func(): _rinse_current()},
		{"text":"Volver cocina", "color":"cream", "cb": func(): _back_to_explore()}
	])
	_refresh_ui()

func _toggle_water() -> void:
	_sink_on = not _sink_on
	station_art.texture = _tex(BG_SINK_WATER if _sink_on else BG_SINK_EMPTY)
	_update_wash_visuals()
	AudioManager.play_pop()
	_hint_label.text = "Agua corriendo. Usa jabón y enjuaga." if _sink_on else "Agua cerrada." if _sink_on else "Agua cerrada."

func _update_wash_visuals(_keep_state: bool = false) -> void:
	_vfx.visible = _sink_on
	_vfx.texture = _tex(VFX_AGUA) if _sink_on else null
	_vfx.position = Vector2(360, 220)
	_vfx.size = Vector2(560, 340)
	_vfx2.visible = _sink_soaped and _sink_on
	_vfx2.texture = _tex(VFX_ESPUMA) if (_sink_soaped and _sink_on) else null
	_vfx2.position = Vector2(420, 360)
	_vfx2.size = Vector2(420, 220)

func _use_soap() -> void:
	if not _sink_on:
		hud.show_message("Primero abre el agua.", 1.6); AudioManager.play_wrong(); return
	_sink_soaped = true
	_update_wash_visuals()
	AudioManager.play_pop()
	hud.show_message("¡Espuma lista! Frota y enjuaga.", 1.6)

func _current_unwashed() -> String:
	for id in _required_wash_ids():
		if not _washed.has(id): return String(id)
	return ""

func _wash_one(id: String) -> void:
	_station_context = "wash"
	if not _sink_on:
		hud.show_message("Abre el agua para lavar.", 1.6); AudioManager.play_wrong(); return
	if not _have.has(id):
		hud.show_message("Primero toma %s del refrigerador." % _ing_name(id), 1.8)
		AudioManager.play_wrong()
		_enter_fridge()
		return
	_sink_soaped = true
	_update_wash_visuals(true)
	_show_food(id, Vector2(560, 390), Vector2(120, 120))
	await get_tree().create_timer(0.7).timeout
	if not is_instance_valid(self): return
	if not _washed.has(id): _washed.append(id)
	_sink_soaped = false
	_update_wash_visuals()
	AudioManager.play_correct()
	hud.show_message("%s quedó limpio." % _ing_name(id), 1.4)
	_refresh_ui()
	if _current_unwashed() == "":
		_hint_label.text = "Todo limpio. Ve a la mesa de preparación."

func _rinse_current() -> void:
	var id := _current_unwashed()
	if id == "": 
		hud.show_message("No hay nada por lavar.", 1.4); return
	_wash_one(id)

# --- Prep / cut / plate -----------------------------------------------------
func _enter_prep() -> void:
	_station_context = "prep_cut"
	_enter_station_mode("Mesa de preparación", BG_TABLE)
	_hint_label.text = "Coloca ingredientes, córtalos con el cuchillo y prepara el plato."
	_show_table_layout()
	_set_actions([
		{"text":"Cortar pendiente", "color":"green", "cb": func(): _cut_current()},
		{"text":"Agregar opcional", "color":"mint", "cb": func(): _add_optional()},
		{"text":"Siguiente paso", "color":"orange", "cb": func(): _go_next_from_prep()},
		{"text":"Volver cocina", "color":"cream", "cb": func(): _back_to_explore()}
	])
	_refresh_ui()

func _show_table_layout() -> void:
	_tool.visible = false
	_extra_sprite.visible = false
	_board.visible = true
	_board.texture = _tex(TEX_BOARD)
	_board.position = Vector2(430, 330)
	_board.size = Vector2(420, 210)
	_container.visible = true
	_container.texture = _tex(TEX_BOWL)
	_container.position = Vector2(860, 360)
	_container.size = Vector2(190, 150)
	var id := _current_uncut()
	if id == "":
		id = _current_unplated()
	if id != "":
		_show_food(id, Vector2(575, 350), Vector2(140,140))
		_food_sprite.z_index = 2
	else:
		_food_sprite.visible = false

func _current_uncut() -> String:
	for id in _required_cut_ids():
		var sid := String(id)
		if _have.has(sid) and not _cut.has(sid) and (_washed.has(sid) or not NEEDS_WASH.has(sid)):
			return sid
	return ""

func _current_unplated() -> String:
	for id in _recipe.get("ingredients", []):
		var sid := String(id)
		if _have.has(sid) and not _plated.has(sid):
			return sid
	return ""

var _cut_busy := false

func _cut_one(id: String) -> void:
	if _cut_busy:
		return
	_station_context = "prep_cut"
	if not _have.has(id): 
		hud.show_message("Primero toma %s del refrigerador." % _ing_name(id), 1.8); return
	if NEEDS_WASH.has(id) and not _washed.has(id):
		hud.show_message("Lava %s antes de cortarlo." % _ing_name(id), 1.8); _enter_wash(); return
	if not NEEDS_CUT.has(id):
		_add_simple(id); return
	if _cut.has(id):
		hud.show_message("%s ya está cortado." % _ing_name(id), 1.2); return
	_cut_busy = true
	_show_table_layout()
	# whole ingredient on board
	_show_food(id, Vector2(585, 380), Vector2(130,130))
	_tool.visible = true
	_tool.texture = _tex(TEX_KNIFE)
	_tool.position = Vector2(700, 360)
	_tool.size = Vector2(150, 150)
	_tool.rotation_degrees = -10
	AudioManager.play_chop()
	await get_tree().create_timer(0.85).timeout
	if not is_instance_valid(self): return
	if not _cut.has(id): _cut.append(id)
	# cut result stays on board, then moves to container
	_food_sprite.texture = _food_cut_tex(id)
	_food_sprite.visible = true
	_tool.visible = false
	AudioManager.play_correct()
	var t := create_tween()
	t.tween_property(_food_sprite, "position", Vector2(900, 390), 0.25).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_property(_food_sprite, "scale", Vector2(0.8,0.8), 0.1)
	await t.finished
	if not is_instance_valid(self): return
	_food_sprite.scale = Vector2.ONE
	hud.show_message("%s cortado y colocado en el recipiente." % _ing_name(id), 1.4)
	if not _plated.has(id):
		_plated.append(id)
	_cut_busy = false
	_refresh_ui()
	_show_table_layout()

func _cut_current() -> void:
	var id := _current_uncut()
	if id == "":
		# maybe plate non-cut items
		for ing in _recipe.get("ingredients", []):
			var sid := String(ing)
			if _have.has(sid) and not NEEDS_CUT.has(sid) and not _plated.has(sid):
				_add_simple(sid); return
		hud.show_message("No hay ingredientes pendientes de cortar.", 1.6)
		return
	_cut_one(id)

func _add_simple(id: String) -> void:
	if not _have.has(id):
		hud.show_message("Primero toma %s del refrigerador." % _ing_name(id), 1.4); _enter_fridge(); return
	if NEEDS_WASH.has(id) and not _washed.has(id):
		hud.show_message("Lava %s primero." % _ing_name(id), 1.4); _enter_wash(); return
	if not _plated.has(id):
		_plated.append(id)
	if not _cut.has(id) and NEEDS_CUT.has(id):
		_cut.append(id)
	_show_food(id, Vector2(560,360), Vector2(150,150))
	AudioManager.play_pop()
	hud.show_message("%s añadido a la preparación." % _ing_name(id), 1.3)
	_refresh_ui()

func _add_optional() -> void:
	for id in _recipe.get("optional", []):
		var sid := String(id)
		if not _have.has(sid):
			_take_ingredient(sid)
			return
		if NEEDS_WASH.has(sid) and not _washed.has(sid):
			_wash_one(sid); return
		if sid == "limon" and not _plated.has("limon"):
			_squeeze_lemon(); return
	hud.show_message("No hay opcionales pendientes.", 1.4)

func _squeeze_lemon() -> void:
	_tool.visible = true
	_tool.texture = _tex(TEX_LIMON)
	_tool.position = Vector2(650, 280)
	_tool.size = Vector2(180,180)
	_food_sprite.visible = true
	_food_sprite.texture = _food_tex("limon")
	_food_sprite.position = Vector2(540, 360)
	_food_sprite.size = Vector2(120,120)
	AudioManager.play_pop()
	_animate_squeeze()
	await get_tree().create_timer(0.7).timeout
	if not is_instance_valid(self): return
	if not _plated.has("limon"): _plated.append("limon")
	if not _cut.has("limon"): _cut.append("limon")
	hud.show_message("¡Limón agregado!", 1.3)
	_tool.visible = false
	_refresh_ui()

func _go_next_from_prep() -> void:
	# if recipe needs stove and not done, go stove
	if _recipe.get("steps", []).has("stove") and not _step_done("stove"):
		_enter_stove(); return
	if _recipe.get("steps", []).has("blender") and not _step_done("blender"):
		_enter_blender(); return
	_enter_serve()

# --- Stove ------------------------------------------------------------------
func _enter_stove(inspect_only: bool = false) -> void:
	if not inspect_only and not _step_done("prep_cut"):
		hud.show_message("Primero debes completar la preparaci?n en la mesa.", 2.2)
		AudioManager.play_wrong()
		_enter_prep()
		return
	_station_context = "stove"
	_enter_station_mode("Estufa", BG_STOVE)
	var recipe_id: String = str(_recipe.get("id", ""))
	var is_soup: bool = recipe_id == "arroz_frijoles_aguacate" or recipe_id == "avena_frutas"
	_tool.visible = true
	_tool.texture = _tex(TEX_POT) if is_soup else _tex(TEX_PAN)
	_tool.position = Vector2(470, 300) if is_soup else Vector2(420, 360)
	_tool.size = Vector2(360, 300) if is_soup else Vector2(520, 240)
	_extra_sprite.visible = true
	_extra_sprite.texture = _tex(TEX_SPOON) if is_soup else _tex(TEX_SPATULA)
	_extra_sprite.position = Vector2(760, 280)
	_extra_sprite.size = Vector2(220, 220)
	_vfx.visible = _stove_on
	_vfx.texture = _tex(VFX_FUEGO) if _stove_on else null
	_vfx.position = Vector2(360, 430); _vfx.size = Vector2(560, 220)
	_hint_label.text = "Enciende la estufa, coloca ingredientes y revuelve hasta cocinar."
	_set_actions([
		{"text":"Encender/Apagar", "color":"orange", "cb": func(): _toggle_stove()},
		{"text":"Añadir ingrediente", "color":"green", "cb": func(): _stove_add()},
		{"text":"Revolver", "color":"mint", "cb": func(): _stir()},
		{"text":"Siguiente paso", "color":"cream", "cb": func(): _finish_stove()}
	])
	_refresh_ui()

func _toggle_stove() -> void:
	_stove_on = not _stove_on
	_vfx.visible = _stove_on
	_vfx.texture = _tex(VFX_FUEGO) if _stove_on else null
	_vfx.position = Vector2(360, 430); _vfx.size = Vector2(560, 220)
	AudioManager.play_whoosh() if _stove_on else AudioManager.play_click()
	_hint_label.text = "Estufa encendida. A?ade ingredientes para cocinar."

func _load_blender(id: String) -> void:
	_station_context = "blender"
	if not _have.has(id): hud.show_message("Primero toma %s." % _ing_name(id), 1.5); return
	if NEEDS_WASH.has(id) and not _washed.has(id): hud.show_message("Lava %s primero." % _ing_name(id), 1.5); _enter_wash(); return
	if NEEDS_CUT.has(id) and not _cut.has(id):
		# quick prep for blender: cut then load
		_cut.append(id)
		if not _plated.has(id): _plated.append(id)
	_blender_loaded.append(id)
	_show_food(id, Vector2(590, 240), Vector2(110,110))
	_animate_drop()
	AudioManager.play_pop()
	hud.show_message("%s al vaso." % _ing_name(id), 1.2)
	_refresh_ui()

func _blend() -> void:
	var all_in := true
	for id in _recipe.get("ingredients", []):
		if not _blender_loaded.has(String(id)): all_in = false; break
	if not all_in:
		hud.show_message("Faltan ingredientes en la licuadora.", 1.8); AudioManager.play_wrong(); return
	_blender_on = true
	# Do not overlay the small blender prop on top of the first-person blender background.
	_tool.visible = false
	_tool.texture = null
	_vfx.visible = true
	_vfx.texture = _tex(VFX_VAPOR)
	_vfx.position = Vector2(560, 220)
	_vfx.size = Vector2(180, 180)
	AudioManager.play_whoosh()
	_animate_blend()
	await get_tree().create_timer(1.2).timeout
	if not is_instance_valid(self): return
	_vfx.visible = false
	_cooked.append("__blend__") if not _cooked.has("__blend__") else null
	_plated.append("__served__") if not _plated.has("__served__") else null
	for id in _recipe.get("ingredients", []):
		var sid := String(id)
		if not _plated.has(sid): _plated.append(sid)
	AudioManager.play_correct()
	hud.show_message("Licuado listo!", 1.8)
	_refresh_ui()
	_hint_label.text = "Licuado listo. Presiona Servir."

# --- Serve / Eat ------------------------------------------------------------
func _enter_serve() -> void:
	_station_context = "serve"
	_enter_station_mode("Servir y comer", BG_TABLE)
	_clear_stage()
	_board.visible = false
	_container.visible = true
	_container.texture = _tex(TEX_PLATE)
	_container.position = Vector2(430, 330)
	_container.size = Vector2(420, 220)
	_food_sprite.visible = true
	_food_sprite.texture = _tex(String(_recipe.get("image","")))
	_food_sprite.position = Vector2(490, 330)
	_food_sprite.size = Vector2(300, 180)
	var ready := _is_recipe_ready_to_serve()
	if ready:
		_hint_label.text = "Todo listo. Sirve el platillo y prueba tu receta."
	else:
		_hint_label.text = "A?n falta completar la receta antes de servir."
	_refresh_ui()
	_set_actions([
		{"text":"Servir plato", "color":"green", "cb": func(): _eat_meal()},
		{"text":"Volver cocina", "color":"cream", "cb": func(): _back_to_explore()}
	])

func _eat_meal() -> void:
	if not _is_recipe_ready_to_serve():
		hud.show_message("Completa la receta antes de comer.", 1.8); AudioManager.play_wrong(); return
	_served = true
	_enter_eat_screen()

func _enter_eat_screen() -> void:
	_station_context = "eat"
	_eat_stage = 0
	_eat_busy = false
	_enter_station_mode("A comer!", BG_TABLE)
	_show_eat_stage()
	_refresh_ui()

var _eat_stage := 0
var _eat_busy := false

func _show_eat_stage() -> void:
	_clear_stage()
	station_art.texture = _tex(BG_TABLE)
	_station_title.text = "A comer"
	# compact eat scene: selected character seated with plate on table
	_extra_sprite.visible = true
	var eat_path: String = String(EAT_CHAR_INDIV.get("nina" if _is_nina() else "nino", ""))
	_extra_sprite.texture = _tex(eat_path)
	_extra_sprite.position = Vector2(560, 150)
	_extra_sprite.size = Vector2(180, 280)
	_extra_sprite.modulate = Color(1,1,1,1)

	_container.visible = true
	_container.texture = _tex(TEX_PLATE)
	_container.position = Vector2(500, 430)
	_container.size = Vector2(280, 130)

	_food_sprite.visible = true
	_food_sprite.texture = _tex(String(_recipe.get("image","")))
	_food_sprite.position = Vector2(535, 430)
	_food_sprite.size = Vector2(210, 110)
	_food_sprite.modulate = Color.WHITE
	_apply_eat_progress_visual()
	if _eat_stage >= 4:
		_hint_label.text = "?Te lo comiste todo! Plato vac?o."
		_set_actions([
			{"text":"Terminar", "color":"green", "cb": func(): _finish_eating()},
			{"text":"Volver cocina", "color":"cream", "cb": func(): _back_to_explore()}
		])
	else:
		var bite_prompts := ["?Hora de comer!", "?Sigue! Otro bocado.", "?Muy bien! Uno m?s.", "??ltimo bocado!"]
		_hint_label.text = String(bite_prompts[min(_eat_stage, bite_prompts.size() - 1)])
		_set_actions([
			{"text":"Dar bocado", "color":"orange", "cb": func(): _eat_bite()},
			{"text":"Comer todo", "color":"green", "cb": func(): _eat_all()},
			{"text":"Volver cocina", "color":"cream", "cb": func(): _back_to_explore()}
		])

func _apply_eat_progress_visual() -> void:
	# progressively reduce visible food amount (uses existing recipe art)
	match _eat_stage:
		0:
			_food_sprite.visible = true
			_food_sprite.modulate.a = 1.0
			_food_sprite.scale = Vector2.ONE
		1:
			_food_sprite.visible = true
			_food_sprite.modulate.a = 0.85
			_food_sprite.scale = Vector2(0.85, 0.75)
		2:
			_food_sprite.visible = true
			_food_sprite.modulate.a = 0.7
			_food_sprite.scale = Vector2(0.7, 0.55)
		3:
			_food_sprite.visible = true
			_food_sprite.modulate.a = 0.55
			_food_sprite.scale = Vector2(0.5, 0.35)
		_:
			_food_sprite.visible = false
			_food_sprite.scale = Vector2.ONE
			_food_sprite.modulate = Color.WHITE
	_food_sprite.pivot_offset = _food_sprite.size * 0.5

func _eat_bite() -> void:
	if _eat_busy or _eat_stage >= 4:
		return
	_eat_busy = true
	AudioManager.play_pop()
	await get_tree().create_timer(0.35).timeout
	if not is_instance_valid(self): return
	_eat_stage = min(_eat_stage + 1, 4)
	_apply_eat_progress_visual()
	var bite_msgs := ["??am!", "?Mmm...", "?Delicioso!", "?Buen trabajo!"]
	hud.show_message(String(bite_msgs[min(_eat_stage - 1, bite_msgs.size() - 1)]), 1.0)
	if _eat_stage >= 4:
		await get_tree().create_timer(0.4).timeout
		if not is_instance_valid(self): return
		_finish_eating()
		return
	_show_eat_stage()
	_eat_busy = false

func _eat_all() -> void:
	if _eat_busy or _eat_stage >= 4:
		return
	_eat_busy = true
	_eat_stage = 4
	_apply_eat_progress_visual()
	AudioManager.play_correct()
	await get_tree().create_timer(0.35).timeout
	if not is_instance_valid(self): return
	_finish_eating()

func _finish_eating() -> void:
	_eat_stage = 4
	_eat_busy = false
	_show_eat_stage()
	station_art.texture = _tex(BG_EAT_NINA if _is_nina() else BG_EAT_NINO)
	_food_sprite.visible = false
	_extra_sprite.visible = false
	_consume_recipe_ingredients()
	if not _served:
		_served = true
		GameState.mark_recipe_cooked(String(_recipe.get("id", "")))
	_hint_label.text = "?Buen trabajo! Preparaste %s." % String(_recipe.get("name",""))
	_set_actions([
		{"text":"Otra receta", "color":"green", "cb": func(): _show_recipe_select()},
		{"text":"Repetir", "color":"orange", "cb": func(): _start_recipe(_recipe)},
		{"text":"Men?", "color":"cream", "cb": func(): SceneManager.go("res://scenes/main_menu.tscn")}
	])
	_refresh_ui()

func _consume_recipe_ingredients() -> void:
	if _served:
		return
	var req: Dictionary = {}
	for id in _recipe.get("ingredients", []):
		var sid := GameState.normalize_ingredient_id(String(id))
		req[sid] = int(req.get(sid, 0)) + 1
	for id in _recipe.get("optional", []):
		var sid := GameState.normalize_ingredient_id(String(id))
		if _have.has(sid) and GameState.ingredient_count(sid) > 0:
			req[sid] = int(req.get(sid, 0)) + 1
	if req.is_empty():
		_reserved.clear()
		return
	var ok := GameState.use_ingredients(req)
	if not ok:
		hud.show_message("No se pudieron descontar ingredientes. Revisa tu inventario.", 2.8)
	_reserved.clear()

func _is_recipe_ready_to_serve() -> bool:
	if _recipe.is_empty():
		return false
	if _step_done("stove") or _step_done("blender"):
		return true
	return _plated.has("__served__")

# --- Visual helpers / animations --------------------------------------------
func _show_food(id: String, pos: Vector2, size: Vector2) -> void:
	_food_sprite.visible = true
	_food_sprite.texture = _food_tex(id)
	_food_sprite.position = pos
	_food_sprite.size = size

func _animate_take() -> void:
	pass

func _animate_scrub() -> void:
	pass

func _animate_cut() -> void:
	pass
func _animate_drop() -> void:
	var t := create_tween()
	var p := _food_sprite.position
	_food_sprite.position = p + Vector2(0, -40)
	t.tween_property(_food_sprite, "position", p, 0.2).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)

func _animate_stir() -> void:
	var t := create_tween()
	var p := _extra_sprite.position
	_extra_sprite.rotation_degrees = 0
	t.tween_property(_extra_sprite, "rotation_degrees", -12, 0.08)
	t.tween_property(_extra_sprite, "rotation_degrees", 12, 0.08)
	t.tween_property(_extra_sprite, "rotation_degrees", -8, 0.08)
	t.tween_property(_extra_sprite, "rotation_degrees", 0, 0.08)
	_extra_sprite.pivot_offset = _extra_sprite.size * 0.5

func _animate_squeeze() -> void:
	var t := create_tween()
	_tool.scale = Vector2.ONE
	t.tween_property(_tool, "scale", Vector2(1.05,0.95), 0.08)
	t.tween_property(_tool, "scale", Vector2(1,1), 0.08)
	t.tween_property(_tool, "scale", Vector2(1.05,0.95), 0.08)
	t.tween_property(_tool, "scale", Vector2(1,1), 0.08)

func _animate_blend() -> void:
	if not _tool.visible:
		return
	var t := create_tween()
	var p := _tool.position
	for i in range(6):
		t.tween_property(_tool, "position:x", p.x + 6, 0.04)
		t.tween_property(_tool, "position:x", p.x - 6, 0.04)
	t.tween_property(_tool, "position", p, 0.04)

func _stove_add() -> void:
	if not _stove_on:
		hud.show_message("Enciende la estufa primero.", 1.6)
		AudioManager.play_wrong()
		return
	for id in _recipe.get("ingredients", []):
		var sid := String(id)
		if _cooked.has(sid):
			continue
		if not _have.has(sid):
			_take_ingredient(sid)
			return
		if NEEDS_WASH.has(sid) and not _washed.has(sid):
			hud.show_message("Lava %s primero." % _ing_name(sid), 1.6)
			_enter_wash()
			return
		if NEEDS_CUT.has(sid) and not _cut.has(sid):
			hud.show_message("Corta %s antes de cocinarlo." % _ing_name(sid), 1.6)
			_enter_prep()
			return
		_cooked.append(sid)
		_show_food(sid, Vector2(560, 360), Vector2(110, 110))
		_animate_drop()
		AudioManager.play_pop()
		hud.show_message("%s a?adido." % _ing_name(sid), 1.2)
		_refresh_ui()
		return
	hud.show_message("Ya agregaste todos los ingredientes de esta receta.", 1.6)

func _stir() -> void:
	if not _stove_on:
		hud.show_message("Enciende la estufa primero.", 1.6)
		AudioManager.play_wrong()
		return
	AudioManager.play_whoosh()
	_animate_stir()
	hud.show_message("Mezclando...", 1.0)

func _finish_stove() -> void:
	var all_in := true
	for id in _recipe.get("ingredients", []):
		if not _cooked.has(String(id)):
			all_in = false
			break
	if not all_in:
		hud.show_message("A?ade y revuelve los ingredientes primero.", 1.8)
		AudioManager.play_wrong()
		return
	if not _cooked.has("__stove__"):
		_cooked.append("__stove__")
	if not _plated.has("__served__"):
		_plated.append("__served__")
	AudioManager.play_correct()
	hud.show_message("?Cocci?n lista!", 1.6)
	_refresh_ui()
	_enter_serve()

func _enter_blender(inspect_only: bool = false) -> void:
	if not inspect_only:
		if not _all_required_have():
			hud.show_message("Primero debes completar el paso 1: Refrigerador.", 2.2)
			AudioManager.play_wrong()
			_enter_fridge()
			return
		for id in _required_wash_ids():
			if not _washed.has(String(id)):
				hud.show_message("Primero debes completar el lavado en el fregadero.", 2.2)
				AudioManager.play_wrong()
				_enter_wash()
				return
	_station_context = "blender"
	_enter_station_mode("Licuadora", BG_BLENDER)
	# The blender is already drawn in BG_BLENDER; keep tool hidden to avoid a duplicated small blender.
	_tool.visible = false
	_tool.texture = null
	if inspect_only:
		_hint_label.text = "Esta receta no usa licuadora aqu?. Sigue con: %s." % _station_name(_next_required_station())
		_set_actions([
			{"text":"Ir al paso actual", "color":"green", "cb": func(): _open_station_for_step(_next_required_station())},
			{"text":"Volver cocina", "color":"cream", "cb": func(): _back_to_explore()}
		])
	else:
		_hint_label.text = "A?ade ingredientes a la licuadora y mezcla hasta que quede suave."
		_set_actions([
			{"text":"Licuar", "color":"pink", "cb": func(): _blend()},
			{"text":"Servir", "color":"green", "cb": func(): _enter_serve()},
			{"text":"Volver cocina", "color":"cream", "cb": func(): _back_to_explore()}
		])
	_refresh_ui()

func _serve_plate() -> void:
	_enter_serve()
