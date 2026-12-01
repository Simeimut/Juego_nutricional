extends Node

const LEVELS := [
	"res://scenes/garden.tscn",
	"res://scenes/food_world.tscn",
	"res://scenes/healthy_kitchen.tscn"
]

const RECIPE_ID := "ensalada_colorida"
const SAVE_PATH := "user://aventura_nutricional_save.json"

var _state: Node
var _errors: Array[String] = []


func _ready() -> void:
	call_deferred("_run")


func _run() -> void:
	await get_tree().process_frame
	_state = get_tree().root.get_node("GameState")
	var original_data: Dictionary = (_state.get("data") as Dictionary).duplicate(true)
	var original_save := _read_save()
	var state_data: Dictionary = _state.get("data")
	state_data["selected_character"] = "nina"
	_check_food_mapping()
	_check_garden_mapping()

	for level_path in LEVELS:
		await _check_level(level_path)

	_state.set("data", original_data)
	_write_save(original_save)

	if _errors.is_empty():
		print("VALIDATION_OK: 3 niveles, cámara 1280x720, mapeo PNG, layout sin solapes y receta verificados sin errores.")
		get_tree().quit(0)
	else:
		for error_message in _errors:
			print("VALIDATION_ERROR: ", error_message)
		get_tree().quit(1)


func _check_level(level_path: String) -> void:
	var packed := load(level_path) as PackedScene
	if packed == null:
		_fail(level_path, "no se pudo cargar la escena")
		return
	var instance := packed.instantiate()
	get_tree().root.add_child(instance)
	await get_tree().process_frame
	await get_tree().process_frame

	_check_camera(instance, level_path)
	match level_path:
		"res://scenes/garden.tscn":
			_check_player_art(instance, level_path)
			_check_garden(instance, level_path)
		"res://scenes/food_world.tscn":
			_check_player_art(instance, level_path)
			_check_market(instance, level_path)
		"res://scenes/healthy_kitchen.tscn":
			await _check_kitchen(instance, level_path)

	instance.queue_free()
	await get_tree().process_frame


func _check_food_mapping() -> void:
	var expected := {
		"avena": "res://assets/food/food_11.png",
		"manzana": "res://assets/food/food_01.png",
		"tomate": "res://assets/food/food_08.png",
		"zanahoria": "res://assets/food/food_05.png"
	}
	for ingredient_id in expected:
		var texture := ArtAssets.food_texture(ingredient_id)
		if texture == null or texture.resource_path != String(expected[ingredient_id]):
			_fail("art_assets.gd", "%s no usa %s" % [ingredient_id, expected[ingredient_id]])


func _check_garden_mapping() -> void:
	var expected := {
		"plot": "res://assets/garden/garden_01.png",
		"watering_can": "res://assets/garden/garden_02.png",
		"shovel": "res://assets/garden/garden_03.png",
		"seeds": "res://assets/garden/garden_04.png",
		"basket": "res://assets/garden/garden_05.png"
	}
	for asset_id in expected:
		var texture := ArtAssets.garden_texture(asset_id)
		if texture == null or texture.resource_path != String(expected[asset_id]):
			_fail("art_assets.gd", "%s no usa %s" % [asset_id, expected[asset_id]])


func _check_camera(instance: Node, level_path: String) -> void:
	var camera := instance.get_viewport().get_camera_2d()
	if camera == null:
		_fail(level_path, "no hay Camera2D activa")
		return
	if not camera.position.is_equal_approx(Vector2(640.0, 360.0)):
		_fail(level_path, "la camara no esta centrada en 1280x720: %s" % camera.position)
	if camera.limit_left != 0 or camera.limit_top != 0 or camera.limit_right != 1280 or camera.limit_bottom != 720:
		_fail(level_path, "limites de camara %d,%d,%d,%d" % [camera.limit_left, camera.limit_top, camera.limit_right, camera.limit_bottom])


func _check_player_art(instance: Node, level_path: String) -> void:
	var player := instance.get_node("Player") as PlayerCharacter
	if player == null or player.sprite == null:
		_fail(level_path, "falta el personaje jugable")
		return
	var texture := player.sprite.sprite_frames.get_frame_texture("idle", 0)
	if texture == null or texture.resource_path != "res://assets/characters/characters_01.png":
		_fail(level_path, "el personaje elegido no usa characters_01.png")


func _check_garden(instance: Node, level_path: String) -> void:
	var plots := instance.get_tree().get_nodes_in_group("garden_plots")
	if plots.size() != 6:
		_fail(level_path, "esperadas 6 parcelas, hay %d" % plots.size())
	var tools := instance.get_tree().get_nodes_in_group("garden_tools")
	if tools.size() != 3:
		_fail(level_path, "esperadas 3 herramientas, hay %d" % tools.size())
	var expected_crops := ["zanahoria", "tomate", "lechuga", "maiz", "brocoli", "fresa"]
	var columns := {}
	var rows := {}
	for index in plots.size():
		var plot := plots[index] as GardenPlot
		if plot == null:
			_fail(level_path, "parcela %d no es GardenPlot" % index)
			continue
		if plot.plot_index != index or plot.crop_id != expected_crops[index]:
			_fail(level_path, "parcela %d tiene cultivo incorrecto" % index)
		if not plot.contains_point(plot.global_position):
			_fail(level_path, "area tactil de parcela %d no cubre su centro" % index)
		columns[plot.global_position.x] = true
		rows[plot.global_position.y] = true
		var plot_sprite := plot.get_node("Plot") as Sprite2D
		if plot_sprite == null or plot_sprite.texture == null:
			_fail(level_path, "parcela %d sin textura garden_01.png" % index)
		else:
			if plot_sprite.texture.resource_path != "res://assets/garden/garden_01.png":
				_fail(level_path, "parcela %d no usa garden_01.png" % index)
			if not plot_sprite.scale.is_equal_approx(Vector2(0.36, 0.30)):
				_fail(level_path, "parcela %d tiene escala %s" % [index, plot_sprite.scale])
			if not plot_sprite.material is ShaderMaterial:
				_fail(level_path, "parcela %d sin drop_shadow.gdshader" % index)
		if ArtAssets.food_texture(plot.crop_id) == null:
			_fail(level_path, "falta PNG del cultivo %s" % plot.crop_id)
	if columns.size() != 3 or rows.size() != 2:
		_fail(level_path, "la cuadricula no es 2 filas x 3 columnas")
	_state.call("set_plot", 0, {"state": "empty", "seed": "", "water": 0, "harvests": 0})
	var player := instance.get_node("Player") as PlayerCharacter
	var first_plot := plots[0] as GardenPlot
	if first_plot.use_tool("watering_can", player):
		_fail(level_path, "la regadera actuo sobre tierra vacia")
	if String((_state.call("get_plot", 0) as Dictionary).get("state", "")) != "empty":
		_fail(level_path, "un uso invalido cambio el estado de la parcela")
	if not first_plot.use_tool("shovel", player):
		_fail(level_path, "la pala no preparo la tierra")
	if not first_plot.use_tool("seeds", player):
		_fail(level_path, "las semillas no plantaron el cultivo")
	for step in range(3):
		if not first_plot.use_tool("watering_can", player):
			_fail(level_path, "la regadera no riego en el paso %d" % step)
	if not first_plot.can_harvest():
		_fail(level_path, "la parcela no quedo lista para cosechar")
	first_plot.interact(player)
	var harvested_plot: Dictionary = _state.call("get_plot", 0)
	if String(harvested_plot.get("state", "")) != "empty" or int(harvested_plot.get("harvests", 0)) != 1:
		_fail(level_path, "el ciclo preparar/sembrar/regar/cosechar no termina correctamente")
	if int(_state.call("ingredient_count", "zanahoria")) < 1:
		_fail(level_path, "la cosecha no entro en GameState")
	var tool_sprites: Array[Sprite2D] = []
	var expected_tool_art := {
		"shovel": ["res://assets/garden/garden_03.png", Vector2(0.2, 0.2), "Pala"],
		"watering_can": ["res://assets/garden/garden_02.png", Vector2(0.21, 0.21), "Regadera"],
		"seeds": ["res://assets/garden/garden_04.png", Vector2(0.2, 0.2), "Semillas"]
	}
	for tool in tools:
		if not tool is BoardTool:
			continue
		var board_tool := tool as BoardTool
		if not board_tool.contains_point(board_tool.global_position):
			_fail(level_path, "area tactil de herramienta %s no cubre su centro" % board_tool.tool_id)
		var icon := board_tool.get_node("Icon") as Sprite2D
		if icon == null or icon.texture == null:
			_fail(level_path, "herramienta %s sin PNG" % board_tool.tool_id)
			continue
		if not icon.material is ShaderMaterial:
			_fail(level_path, "herramienta %s sin drop_shadow.gdshader" % board_tool.tool_id)
		if expected_tool_art.has(board_tool.tool_id):
			var art: Array = expected_tool_art[board_tool.tool_id]
			if icon.texture.resource_path != String(art[0]):
				_fail(level_path, "herramienta %s no usa %s" % [board_tool.tool_id, art[0]])
			if not icon.scale.is_equal_approx(art[1] as Vector2):
				_fail(level_path, "herramienta %s tiene escala %s" % [board_tool.tool_id, icon.scale])
			var frame := board_tool.get_node_or_null("Frame") as Control
			if frame == null or frame.visible:
				_fail(level_path, "herramienta %s sin marco oculto inicialmente" % board_tool.tool_id)
			var label := board_tool.get_node_or_null("Label") as Label
			if label == null or label.text != String(art[2]):
				_fail(level_path, "herramienta %s sin etiqueta %s" % [board_tool.tool_id, art[2]])
		tool_sprites.append(icon)

	var shovel_tool := _find_node(instance, "Shovel") as BoardTool
	var equipped_icon := _find_node(instance, "EquippedIcon") as Sprite2D
	if shovel_tool != null:
		instance.call("_select_tool", shovel_tool)
		if not shovel_tool.equipped:
			_fail(level_path, "la pala no quedo equipada")
		var frame := shovel_tool.get_node_or_null("Frame") as Control
		if frame == null or not frame.visible:
			_fail(level_path, "el marco de la pala no se muestra al equipar")
		if equipped_icon == null or not equipped_icon.visible or equipped_icon.texture == null:
			_fail(level_path, "no aparece el icono de herramienta equipada")
		instance.call("_clear_tool")
		if shovel_tool.equipped or (equipped_icon != null and equipped_icon.visible):
			_fail(level_path, "la herramienta no se desequipa al soltar")

	var basket := _find_node(instance, "Basket") as Sprite2D
	if basket != null:
		tool_sprites.append(basket)
	for index in range(tool_sprites.size()):
		var first_rect := _sprite_rect(tool_sprites[index])
		if not Rect2(0.0, 0.0, 1280.0, 720.0).encloses(first_rect):
			_fail(level_path, "%s sale del viewport: %s" % [tool_sprites[index].name, first_rect])
		for other_index in range(index + 1, tool_sprites.size()):
			if first_rect.intersects(_sprite_rect(tool_sprites[other_index]), true):
				_fail(level_path, "%s se solapa con %s" % [tool_sprites[index].name, tool_sprites[other_index].name])

	var scarecrow := _find_node(instance, "Scarecrow") as Sprite2D
	var info_panel := instance.get_node_or_null("HUD/Root/InfoPanel") as Control
	if scarecrow != null and info_panel != null:
		var scarecrow_rect := _sprite_rect(scarecrow)
		var info_rect := info_panel.get_global_rect()
		if info_rect.intersects(scarecrow_rect, true):
			_fail(level_path, "el cartel superior derecho tapa el espantapajaros: %s vs %s" % [info_rect, scarecrow_rect])


func _check_market(instance: Node, level_path: String) -> void:
	var pickups := instance.get_tree().get_nodes_in_group("ingredient_collectibles")
	if pickups.size() != 12:
		_fail(level_path, "esperados 12 ingredientes, hay %d" % pickups.size())
	var expected_ids := [
		"manzana", "platano", "naranja", "fresa",
		"tomate", "lechuga", "zanahoria", "brocoli",
		"maiz", "arroz", "avena", "frijoles"
	]
	for index in pickups.size():
		var pickup := pickups[index] as IngredientCollectible
		if pickup == null:
			_fail(level_path, "ingrediente %d no es IngredientCollectible" % index)
			continue
		if pickup.ingredient_id != expected_ids[index]:
			_fail(level_path, "ingrediente %d incorrecto: %s" % [index, pickup.ingredient_id])
		if not pickup.contains_point(pickup.global_position):
			_fail(level_path, "area tactil de %s no cubre su centro" % pickup.ingredient_id)
		if ArtAssets.food_texture(pickup.ingredient_id) == null:
			_fail(level_path, "falta PNG de %s" % pickup.ingredient_id)
		var icon := pickup.get_node("Icon") as Sprite2D
		if icon != null and not icon.material is ShaderMaterial:
			_fail(level_path, "ingrediente %s sin drop_shadow.gdshader" % pickup.ingredient_id)
	var pickups_data: Dictionary = (_state.get("data") as Dictionary)["collected_ingredients"]
	pickups_data.erase("market_manzana")
	var before_count := int(_state.call("ingredient_count", "manzana"))
	(pickups[0] as IngredientCollectible).visible = true
	(pickups[0] as IngredientCollectible).interact(instance.get_node("Player"))
	if int(_state.call("ingredient_count", "manzana")) != before_count + 1:
		_fail(level_path, "recoger un alimento no actualiza GameState")


func _check_kitchen(instance: Node, level_path: String) -> void:
	var flatlay := _find_node(instance, "FlatlayUI")
	if flatlay == null:
		_fail(level_path, "falta la mesa flatlay")
		return
	var plate := _find_node(instance, "Layout_Plate") as Control
	if plate == null:
		_fail(level_path, "falta el area de la ensalada")
	else:
		var plate_end := plate.position + plate.size
		if plate.position.x < 0.0 or plate.position.y < 0.0 or plate_end.x > 1280.0 or plate_end.y > 720.0:
			_fail(level_path, "el plato sale del viewport")
	var cloth := _find_node(instance, "GinghamTablecloth") as ColorRect
	if cloth == null or not cloth.material is ShaderMaterial:
		_fail(level_path, "falta el mantel gingham.gdshader")
	var character := _find_node(instance, "CharacterReaction") as TextureRect
	if character == null or character.texture == null:
		_fail(level_path, "falta el personaje animado en la cocina")
	elif character.texture.resource_path != "res://assets/characters/characters_01.png":
		_fail(level_path, "el personaje de la cocina no usa characters_01.png")

	var cards: Dictionary = instance._ingredient_cards
	if cards.size() != 4:
		_fail(level_path, "esperadas 4 tarjetas de ingredientes, hay %d" % cards.size())
	_check_kitchen_layout(instance, level_path)

	var state_data: Dictionary = _state.get("data")
	state_data["inventory"] = {
		"lechuga": 1,
		"tomate": 1,
		"zanahoria": 1,
		"maiz": 1,
		"arroz": 1,
		"frijoles": 1,
		"brocoli": 1,
		"avena": 1,
		"manzana": 1,
		"platano": 1,
		"naranja": 1,
		"fresa": 1
	}
	instance.call("_refresh_inventory")
	if bool(instance.call("can_accept_ingredient", {"ingredient_id": "lechuga"})):
		_fail(level_path, "el plato acepta ingredientes antes de lavar")
	instance.call("_wash_ingredients")
	instance.call("add_extra_to_plate", "arroz")
	if not (instance._extra_placed as Array).has("arroz") or int(_state.call("ingredient_count", "arroz")) != 0:
		_fail(level_path, "el ingrediente extra no se agrego o no consumo 1 unidad")
	for ingredient_id in ["lechuga", "tomate", "zanahoria", "maiz"]:
		instance.call("add_ingredient_to_plate", ingredient_id)
	if (instance._placed_ingredients as Array).size() != 4:
		_fail(level_path, "no se colocaron los 4 ingredientes")
	instance.call("_cut_ingredients")
	var finished_salad := instance.finished_salad as Sprite2D
	if finished_salad == null or not finished_salad.visible:
		_fail(level_path, "no aparecio la ensalada terminada")
	elif finished_salad.texture == null or finished_salad.texture.resource_path != "res://assets/kitchen/kitchen_05.png":
		_fail(level_path, "la ensalada terminada no usa kitchen_05.png")
	if (instance._eat_button as Button).disabled:
		_fail(level_path, "Comer sigue desactivado con la ensalada lista")
	instance.call("_eat_salad")

	var start := Time.get_ticks_msec()
	while not instance._reward_overlay.visible and Time.get_ticks_msec() - start < 12000:
		await get_tree().process_frame
	if not instance._reward_overlay.visible:
		_fail(level_path, "no aparecio la tarjeta de felicitacion")
	var completion_layer := _find_node(instance, "CompletionLayer") as CanvasLayer
	if completion_layer == null or completion_layer.layer < 20:
		_fail(level_path, "la tarjeta no tiene un CanvasLayer superior")
	var reward_parent: Node = instance._reward_overlay.get_parent()
	if reward_parent == null or not completion_layer.is_ancestor_of(reward_parent):
		_fail(level_path, "la tarjeta no cuelga del CanvasLayer superior")
	var reward_empty_plate := _find_node(instance, "EmptyPlate") as Sprite2D
	if reward_empty_plate == null or reward_empty_plate.visible:
		_fail(level_path, "el plato vacio sigue visible tras la felicitacion")
	var dressing_overlay = instance.get("_dressing_overlay")
	var dressing_points: PackedVector2Array = dressing_overlay.get("points") if dressing_overlay != null else PackedVector2Array()
	if dressing_overlay == null or dressing_overlay.visible or not dressing_points.is_empty():
		_fail(level_path, "el trazo de limon sigue visible tras la felicitacion")
	instance.call("_repeat_recipe")
	if instance._reward_overlay.visible:
		_fail(level_path, "la tarjeta no se cierra al preparar otra")
	if reward_empty_plate == null or not reward_empty_plate.visible or dressing_overlay == null or not dressing_overlay.visible:
		_fail(level_path, "el plato y el trazo no vuelven al preparar otra")
	var repeated_points: PackedVector2Array = dressing_overlay.get("points")
	if not repeated_points.is_empty():
		_fail(level_path, "el trazo de limon no se limpio al preparar otra")
	if not bool(_state.call("recipe_cooked", RECIPE_ID)):
		_fail(level_path, "no se guardo la receta en GameState")


func _check_kitchen_layout(instance: Node, level_path: String) -> void:
	var layout_nodes: Array = instance.get("_layout_nodes")
	var expected := {
		"Layout_BackPill": Rect2(40.0, 24.0, 250.0, 44.0),
		"Layout_RecipeBoard": Rect2(520.0, 16.0, 240.0, 85.0),
		"Layout_BasketPill": Rect2(1030.0, 24.0, 210.0, 42.0),
		"Layout_FridgeButton": Rect2(1030.0, 74.0, 210.0, 38.0),
		"Layout_SinkIcon": Rect2(95.0, 150.0, 130.0, 76.0),
		"Layout_SinkLabel": Rect2(40.0, 230.0, 200.0, 26.0),
		"Layout_Card_lechuga": Rect2(40.0, 280.0, 200.0, 90.0),
		"Layout_Card_tomate": Rect2(40.0, 420.0, 200.0, 90.0),
		"Layout_Plate": Rect2(490.0, 200.0, 300.0, 300.0),
		"Layout_Card_zanahoria": Rect2(1040.0, 280.0, 200.0, 90.0),
		"Layout_Card_maiz": Rect2(1040.0, 420.0, 200.0, 90.0),
		"Layout_CharacterFrame": Rect2(1150.0, 120.0, 70.0, 70.0),
		"Layout_ReactionLabel": Rect2(950.0, 126.0, 180.0, 42.0),
		"Layout_ExtraTray": Rect2(300.0, 510.0, 680.0, 48.0),
		"Layout_Instruction": Rect2(390.0, 566.0, 500.0, 34.0),
		"Layout_Button_Lemon": Rect2(362.0, 630.0, 130.0, 46.0),
		"Layout_Button_Wash": Rect2(504.0, 630.0, 130.0, 46.0),
		"Layout_Button_Cut": Rect2(646.0, 630.0, 130.0, 46.0),
		"Layout_Button_Eat": Rect2(788.0, 630.0, 130.0, 46.0)
	}
	if layout_nodes.size() != expected.size():
		_fail(level_path, "esperados %d nodos de layout, hay %d" % [expected.size(), layout_nodes.size()])

	var by_name := {}
	for entry in layout_nodes:
		var control := entry as Control
		if control == null:
			_fail(level_path, "un nodo de layout no es Control")
			continue
		by_name[control.name] = control
		if not expected.has(control.name):
			_fail(level_path, "nodo de layout inesperado: %s" % control.name)
			continue
		var rect := Rect2(control.position, control.size)
		var target: Rect2 = expected[control.name]
		if not rect.position.is_equal_approx(target.position) or not rect.size.is_equal_approx(target.size):
			_fail(level_path, "%s tiene rect %s, esperado %s" % [control.name, rect, target])
		if not Rect2(0.0, 0.0, 1280.0, 720.0).encloses(rect):
			_fail(level_path, "%s sale del viewport" % control.name)
	for node_name in expected:
		if not by_name.has(node_name):
			_fail(level_path, "falta el nodo de layout %s" % node_name)
	for node_name in ["Layout_Button_Lemon", "Layout_Button_Wash", "Layout_Button_Cut", "Layout_Button_Eat"]:
		if not by_name.has(node_name):
			continue
		var action_button := by_name[node_name] as Button
		if action_button == null or action_button.get_theme_color("font_color") != Color("#2D3A2E"):
			_fail(level_path, "%s no usa texto oscuro legible" % node_name)

	for index in range(layout_nodes.size()):
		var first := layout_nodes[index] as Control
		if first == null:
			continue
		var first_rect := Rect2(first.position, first.size)
		for other_index in range(index + 1, layout_nodes.size()):
			var second := layout_nodes[other_index] as Control
			if second == null:
				continue
			if first_rect.intersects(Rect2(second.position, second.size), true):
				_fail(level_path, "%s se solapa con %s" % [first.name, second.name])

	var empty_plate := _find_node(instance, "EmptyPlate") as Sprite2D
	if empty_plate == null or empty_plate.texture == null or empty_plate.texture.resource_path != "res://assets/kitchen/kitchen_01.png":
		_fail(level_path, "el plato no usa kitchen_01.png")
	elif not empty_plate.material is ShaderMaterial:
		_fail(level_path, "el plato no usa drop_shadow.gdshader")
	elif by_name.has("Layout_Plate"):
		var plate_rect := _sprite_rect(empty_plate)
		var drop_rect := Rect2((by_name["Layout_Plate"] as Control).position, (by_name["Layout_Plate"] as Control).size)
		if absf(plate_rect.position.x - drop_rect.position.x) > 12.0 or absf(plate_rect.position.y - drop_rect.position.y) > 12.0:
			_fail(level_path, "el sprite del plato no centra el area de entrega")
	var finished_salad := _find_node(instance, "FinishedSalad") as Sprite2D
	if finished_salad == null or finished_salad.texture == null or finished_salad.texture.resource_path != "res://assets/kitchen/kitchen_05.png":
		_fail(level_path, "falta la ensalada terminada kitchen_05.png")
	elif finished_salad.visible:
		_fail(level_path, "la ensalada terminada no empieza oculta")

	var art_paths := {
		"CuttingBoard": "res://assets/kitchen/kitchen_02.png",
		"DressingBowl": "res://assets/kitchen/kitchen_03.png",
		"Tongs": "res://assets/kitchen/kitchen_04.png"
	}
	for art_name in art_paths:
		var sprite := _find_node(instance, art_name) as Sprite2D
		if sprite == null or sprite.texture == null or sprite.texture.resource_path != String(art_paths[art_name]):
			_fail(level_path, "%s no usa %s" % [art_name, art_paths[art_name]])
			continue
		if not sprite.material is ShaderMaterial:
			_fail(level_path, "%s sin drop_shadow.gdshader" % art_name)
		var rect := _sprite_rect(sprite)
		if not Rect2(0.0, 0.0, 1280.0, 720.0).encloses(rect):
			_fail(level_path, "%s sale del viewport" % art_name)
		for layout_node in layout_nodes:
			var control := layout_node as Control
			if control == null:
				continue
			if Rect2(control.position, control.size).intersects(rect, true):
				_fail(level_path, "%s se solapa con %s" % [art_name, control.name])

	var extra_buttons: Dictionary = instance.get("_extra_buttons")
	if extra_buttons.size() != 8:
		_fail(level_path, "esperados 8 ingredientes extra, hay %d" % extra_buttons.size())
	for ingredient_id in extra_buttons:
		var button := extra_buttons[ingredient_id] as Button
		var food_texture := ArtAssets.food_texture(String(ingredient_id))
		if button == null or button.icon == null or food_texture == null or button.icon.resource_path != food_texture.resource_path:
			_fail(level_path, "el boton extra %s no usa su PNG real" % ingredient_id)

	var dots: Array = instance.get("_progress_dots")
	if dots.size() != 4:
		_fail(level_path, "esperados 4 puntos de progreso, hay %d" % dots.size())

	var texture_paths := {}
	_collect_texture_paths(instance, texture_paths)
	for forbidden in [
		"res://assets/kitchen/plate.svg",
		"res://assets/kitchen/utensils.svg",
		"res://assets/kitchen/recipe_board.svg",
		"res://assets/garden/garden_05.png"
	]:
		if texture_paths.has(forbidden):
			_fail(level_path, "queda decoración borrosa: %s" % forbidden)


func _collect_texture_paths(node: Node, paths: Dictionary) -> void:
	if node is TextureRect:
		var texture := (node as TextureRect).texture
		if texture != null:
			paths[texture.resource_path] = true
	elif node is Sprite2D:
		var sprite_texture := (node as Sprite2D).texture
		if sprite_texture != null:
			paths[sprite_texture.resource_path] = true
	for child in node.get_children():
		_collect_texture_paths(child, paths)


func _find_node(node: Node, node_name: String) -> Node:
	if node.name == node_name:
		return node
	for child in node.get_children():
		var found := _find_node(child, node_name)
		if found != null:
			return found
	return null


func _sprite_rect(sprite: Sprite2D) -> Rect2:
	var size := Vector2.ZERO
	if sprite.texture != null:
		size = sprite.texture.get_size() * sprite.global_scale
	return Rect2(sprite.global_position - size * 0.5, size)


func _fail(level_path: String, message: String) -> void:
	_errors.append("%s: %s" % [level_path.get_file(), message])


func _read_save() -> String:
	if not FileAccess.file_exists(SAVE_PATH):
		return ""
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return ""
	var text := file.get_as_text()
	file.close()
	return text


func _write_save(text: String) -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		return
	file.store_string(text)
	file.close()
