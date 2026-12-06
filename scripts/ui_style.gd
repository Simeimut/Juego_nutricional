class_name UiStyle
extends RefCounted
## Estilos compartidos por las pantallas rediseñadas (menú, selección y
## actividades): tipografía redondeada, tarjetas crema con borde de color y
## botones "3D" con grosor inferior y brillo.

const FONT_PATH := "res://assets/ui/font_round.tres"

const INK := Color("#4c3525")
const GREEN_INK := Color("#4f8a43")
const CREAM := Color("#fff9eb")
const LEAF := Color("#7cc24a")
const LEAF_DARK := Color("#4f8a43")
const WOOD := Color("#e6b977")
const WOOD_DARK := Color("#94592a")
const TAN := Color("#bd986b")
const LEVEL_ACCENTS := {
	"garden": Color("#4f8a43"),
	"market": Color("#e99a42"),
	"kitchen": Color("#559bd0")
}

## Paletas de botón: relleno, borde, texto.
const BUTTON_PALETTES := {
	"green": [Color("#c9ee86"), Color("#7fbf3c"), Color("#2f5d12")],
	"blue": [Color("#a6dcf8"), Color("#4fa6dc"), Color("#164f7a")],
	"orange": [Color("#ffc27a"), Color("#e8892e"), Color("#7a3a08")],
	"pink": [Color("#ffb7c6"), Color("#e46e8a"), Color("#7a1f38")],
	"cream": [Color("#fff9eb"), Color("#bd986b"), Color("#4c3525")],
	"mint": [Color("#cdf0c2"), Color("#79c25a"), Color("#245a18")]
}
const DISABLED_FILL := Color("#ece8df")
const DISABLED_BORDER := Color("#cfc8bb")
const DISABLED_TEXT := Color("#9a9184")

static var _font: Font
static var _theme: Theme


static func font() -> Font:
	if _font == null and ResourceLoader.exists(FONT_PATH):
		_font = load(FONT_PATH) as Font
	return _font


## Tema con la fuente redondeada; se aplica a una raíz de UI y lo heredan sus hijos.
static func theme() -> Theme:
	if _theme == null:
		_theme = Theme.new()
		var shared := font()
		if shared != null:
			_theme.default_font = shared
	return _theme


static func box(fill: Color, border: Color, radius: int = 20, border_width: int = 3, bottom: int = -1, shadow_alpha: float = 0.2) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(border_width)
	style.border_width_bottom = border_width if bottom < 0 else bottom
	style.set_corner_radius_all(radius)
	style.anti_aliasing = true
	style.content_margin_left = 12.0
	style.content_margin_right = 12.0
	style.content_margin_top = 6.0
	style.content_margin_bottom = 8.0
	if shadow_alpha > 0.0:
		style.shadow_color = Color(0.27, 0.16, 0.06, shadow_alpha)
		style.shadow_size = 7
		style.shadow_offset = Vector2(0.0, 4.0)
	return style


## Aplica estilos normal/hover/pressed/disabled de botón volumétrico.
static func style_button(button: Button, palette: String, radius: int = 22, font_size: int = 19) -> void:
	var colors: Array = BUTTON_PALETTES.get(palette, BUTTON_PALETTES["cream"])
	var fill := colors[0] as Color
	var border := colors[1] as Color
	var text := colors[2] as Color
	var normal := box(fill, border, radius, 3, 7, 0.24)
	var hover := box(fill.lightened(0.12), border.lightened(0.05), radius, 3, 7, 0.3)
	hover.shadow_size = 10
	var pressed := box(fill.darkened(0.06), border, radius, 3, 3, 0.16)
	pressed.border_width_top = 6
	pressed.content_margin_top = 9.0
	pressed.content_margin_bottom = 5.0
	pressed.shadow_size = 3
	pressed.shadow_offset = Vector2(0.0, 1.0)
	var disabled := box(DISABLED_FILL, DISABLED_BORDER, radius, 3, 6, 0.12)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("hover_pressed", pressed)
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	button.add_theme_stylebox_override("disabled", disabled)
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		button.add_theme_color_override(state, text)
	button.add_theme_color_override("font_disabled_color", DISABLED_TEXT)
	button.add_theme_font_size_override("font_size", font_size)
	var shared := font()
	if shared != null:
		button.add_theme_font_override("font", shared)
	_add_gloss(button, radius)


## Franja de brillo superior que da el aspecto "caramelo" a los botones.
static func _add_gloss(button: Button, radius: int) -> void:
	if button.get_node_or_null("Gloss") != null:
		return
	var gloss := Panel.new()
	gloss.name = "Gloss"
	gloss.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(1.0, 1.0, 1.0, 0.32)
	style.set_corner_radius_all(maxi(radius - 8, 6))
	gloss.add_theme_stylebox_override("panel", style)
	gloss.anchor_right = 1.0
	gloss.offset_left = float(radius) * 0.7
	gloss.offset_right = -float(radius) * 0.7
	gloss.offset_top = 5.0
	gloss.offset_bottom = 13.0
	gloss.show_behind_parent = false
	button.add_child(gloss)
	button.draw.connect(func() -> void:
		gloss.visible = not button.disabled
		gloss.position.y = 8.0 if button.button_pressed or button.get_draw_mode() == BaseButton.DRAW_PRESSED else 5.0
	)
