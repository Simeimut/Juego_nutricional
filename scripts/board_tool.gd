class_name BoardTool
extends Interactable

@export var tool_id: String = ""
@export var tool_name: String = "herramienta"

@onready var icon: Sprite2D = $Icon

var equipped := false
var _frame: Control
var _label: Label


func _ready() -> void:
	super._ready()
	add_to_group("garden_tools")
	_frame = get_node_or_null("Frame") as Control
	_label = get_node_or_null("Label") as Label
	var texture := ArtAssets.garden_texture(tool_id)
	if texture == null:
		texture = icon.texture
	if texture != null:
		icon.texture = texture
		ArtAssets.add_shadow(icon, texture)
	set_highlight(false)


func get_prompt() -> String:
	return ("Usar " if equipped else "Equipar ") + tool_name


func set_equipped(active: bool) -> void:
	equipped = active
	set_highlight(active)


func set_highlight(active: bool) -> void:
	var highlighted := active or equipped
	if _frame != null:
		_frame.visible = highlighted
	if _label != null:
		_label.modulate = Color(1.0, 1.0, 0.82) if highlighted else Color.WHITE
