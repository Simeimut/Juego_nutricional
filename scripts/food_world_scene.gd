extends AdventureWorld

const TOTAL_INGREDIENTS := 12


func _ready() -> void:
	super._ready()
	for node in get_tree().get_nodes_in_group("ingredient_collectibles"):
		if node is IngredientCollectible:
			(node as IngredientCollectible).collected.connect(_on_collected)


func _on_collected(display_name: String) -> void:
	hud.show_message("Guardaste %s en tu canasta." % display_name, 2.6)
	var collected := 0
	for key in GameState.data["collected_ingredients"].keys():
		if String(key).begins_with("market_"):
			collected += 1
	if collected >= TOTAL_INGREDIENTS:
		get_tree().create_timer(1.0).timeout.connect(func() -> void:
			hud.show_message("¡Canasta llena! Ya puedes preparar tu ensalada.", 4.0)
		)
