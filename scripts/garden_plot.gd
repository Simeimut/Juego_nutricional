class_name GardenPlot
extends Interactable

signal harvested(crop_name: String, crop_id: String)

const PLOT_SCALE := Vector2(0.30, 0.24)
const HARVEST_COINS := 5

@export var plot_index: int = 0
@export var crop_id: String = "zanahoria"
@export var crop_name: String = "Zanahoria"
@export var crop_texture: Texture2D

@onready var sprout: Sprite2D = $Sprout
@onready var growing: Sprite2D = $Growing
@onready var leafy: Sprite2D = $Leafy
@onready var crop_icon: Sprite2D = $CropIcon
@onready var plot_sprite: Sprite2D = $Plot
@onready var name_label: Label = $NameLabel

var _bump_tween: Tween


func _ready() -> void:
	super._ready()
	add_to_group("garden_plots")
	name_label.text = crop_name
	var garden_art := ArtAssets.garden_texture("plot")
	if garden_art != null:
		plot_sprite.texture = garden_art
	ArtAssets.add_shadow(plot_sprite, plot_sprite.texture)
	var icon := ArtAssets.food_texture(crop_id)
	if icon == null:
		icon = crop_texture
	if icon != null:
		var reference_height := crop_texture.get_size().y if crop_texture != null else 96.0
		crop_icon.texture = icon
		if icon != crop_texture:
			ArtAssets.fit_sprite(crop_icon, icon, reference_height)
		ArtAssets.add_shadow(crop_icon, icon)
	for stage in [sprout, growing, leafy]:
		ArtAssets.add_shadow(stage, stage.texture)
	_refresh()


func get_prompt() -> String:
	var plot: Dictionary = GameState.get_plot(plot_index)
	match String(plot.get("state", "empty")):
		"empty":
			return "Preparar tierra"
		"prepared":
			return "Sembrar " + crop_name
		"planted":
			if int(plot.get("water", 0)) >= 3:
				return "Cosechar " + crop_name
			return "Regar " + crop_name
	return "Trabajar la tierra"


func interact(actor: Node2D) -> void:
	if not can_harvest():
		return
	var plot: Dictionary = GameState.get_plot(plot_index)
	_harvest(plot)
	interacted.emit(actor)
	_refresh()
	_bump()


func use_tool(tool_id: String, actor: Node2D) -> bool:
	var plot: Dictionary = GameState.get_plot(plot_index)
	var state := String(plot.get("state", "empty"))
	var water := int(plot.get("water", 0))
	var success := false
	match tool_id:
		"shovel":
			if state == "empty":
				plot["state"] = "prepared"
				success = true
		"seeds":
			if state == "prepared":
				plot["state"] = "planted"
				plot["seed"] = crop_id
				plot["water"] = 0
				success = true
		"watering_can":
			if state == "planted" and water < 3:
				plot["water"] = water + 1
				success = true
	if not success:
		return false
	GameState.set_plot(plot_index, plot)
	interacted.emit(actor)
	_refresh()
	_bump()
	AudioManager.play_pop()
	return true


func get_state() -> String:
	return String((GameState.get_plot(plot_index) as Dictionary).get("state", "empty"))


func get_water() -> int:
	return int((GameState.get_plot(plot_index) as Dictionary).get("water", 0))


func can_harvest() -> bool:
	return get_state() == "planted" and get_water() >= 3


func _bump() -> void:
	if _bump_tween != null and _bump_tween.is_valid():
		_bump_tween.kill()
	plot_sprite.scale = PLOT_SCALE
	_bump_tween = create_tween()
	_bump_tween.tween_property(plot_sprite, "scale", PLOT_SCALE * 1.06, 0.1).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_bump_tween.tween_property(plot_sprite, "scale", PLOT_SCALE, 0.16)



func _harvest(plot: Dictionary) -> void:
	plot["state"] = "empty"
	plot["seed"] = ""
	plot["water"] = 0
	plot["harvests"] = int(plot.get("harvests", 0)) + 1

	GameState.set_plot(plot_index, plot)

	# Agregar una unidad del cultivo cosechado al inventario.
	GameState.add_ingredient(crop_id, 1)

	# Recompensa por cosechar.
	GameState.add_coins(HARVEST_COINS)

	AudioManager.play_success()
	harvested.emit(crop_name, crop_id)



func _refresh() -> void:
	var plot: Dictionary = GameState.get_plot(plot_index)
	var state := String(plot.get("state", "empty"))
	var water := int(plot.get("water", 0))
	var planted := state == "planted"
	sprout.visible = planted and water < 2
	growing.visible = planted and water == 2
	leafy.visible = planted and water >= 3
	crop_icon.visible = planted and water >= 3
