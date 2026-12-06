extends RefCounted
## Estilo 3D tipo píldora (igual que los botones "Explorar" del menú inicial).
## Reutilizable en Nivel 1, 2 y 3: solo cambia el número de nivel.
## Se usa con: const PillStyle = preload("res://scripts/pill_style.gd")

const RAISED_BOTTOM := 5
const TEXT_COLOR := Color("#FFFFFF")
const OUTLINE_COLOR := Color(0.15, 0.25, 0.10, 0.85)
const OUTLINE_SIZE := 3

const LEVELS := {
	# Nivel 1 · Verde · Mi huerto
	1: {
		"fill": Color("#66C446"),
		"hover": Color("#78D658"),
		"pressed": Color("#4EA332"),
		"border": Color("#3A8222")
	},
	# Nivel 2 · Naranja · Mundo de alimentos
	2: {
		"fill": Color("#FA9626"),
		"hover": Color("#FFAA45"),
		"pressed": Color("#DF7C12"),
		"border": Color("#BA5808")
	},
	# Nivel 3 · Azul · Cocina saludable
	3: {
		"fill": Color("#45A1F2"),
		"hover": Color("#63B4FA"),
		"pressed": Color("#2B84D4"),
		"border": Color("#1A60A8")
	}
}


static func palette(level: int) -> Dictionary:
	return LEVELS.get(level, LEVELS[1])


## Crea el StyleBoxFlat de la píldora.
## bottom_width: grosor del borde inferior (5 = botón levantado, 2 = apretado).
## raised_bottom: grosor "de reposo" del botón; sirve para que la altura total
## no cambie al apretar y el contenido baje unos píxeles (efecto presionable).
static func button_style(
	fill: Color,
	border: Color,
	bottom_width: int = RAISED_BOTTOM,
	raised_bottom: int = RAISED_BOTTOM,
	pad_h: float = 14.0,
	pad_v: float = 5.0
) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill

	style.border_width_left = 2
	style.border_width_top = 2
	style.border_width_right = 2
	style.border_width_bottom = bottom_width
	style.border_color = border

	style.set_corner_radius_all(20)

	var shift: int = maxi(raised_bottom - bottom_width, 0)
	style.content_margin_left = pad_h
	style.content_margin_right = pad_h
	style.content_margin_top = 2.0 + pad_v + float(shift)
	style.content_margin_bottom = float(bottom_width) + pad_v

	style.shadow_color = Color(0.15, 0.25, 0.10, 0.25)
	style.shadow_size = 3
	style.shadow_offset = Vector2(0, 2)
	return style


## Botón de acción clásico: relleno de color, texto blanco en negrita con contorno.
## Úsalo para "Volver" y cualquier botón principal del nivel.
static func apply_pill_button(
	button: Button,
	level: int,
	font_size: int = 15,
	bold_font: Font = null
) -> void:
	var colors: Dictionary = palette(level)
	var border: Color = colors["border"] as Color

	var normal: StyleBoxFlat = button_style(colors["fill"] as Color, border)
	var hover: StyleBoxFlat = button_style(colors["hover"] as Color, border)
	var pressed: StyleBoxFlat = button_style(colors["pressed"] as Color, border, 2)
	var disabled: StyleBoxFlat = button_style(Color("#C9C4B8"), Color("#A59F91"))

	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("hover_pressed", pressed)
	button.add_theme_stylebox_override("disabled", disabled)
	button.add_theme_stylebox_override("focus", normal)

	for color_name in [
		"font_color", "font_hover_color", "font_pressed_color",
		"font_hover_pressed_color", "font_focus_color"
	]:
		button.add_theme_color_override(color_name, TEXT_COLOR)
	button.add_theme_color_override("font_disabled_color", Color("#F4F1EA"))
	button.add_theme_color_override("font_outline_color", OUTLINE_COLOR)
	button.add_theme_constant_override("outline_size", OUTLINE_SIZE)
	button.add_theme_font_size_override("font_size", font_size)
	if bold_font != null:
		button.add_theme_font_override("font", bold_font)

	button.focus_mode = Control.FOCUS_NONE
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND