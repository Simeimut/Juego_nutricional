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
		print("VALIDATION_OK: 3 niveles, huerto de 12 parcelas con monedas, mercado de 13 alimentos, cámara 1280x720, mapeo de arte, layout sin solapes y receta verificados sin errores.")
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
		"huevo": "res://assets/food/huevo.svg",
		"leche": "res://assets/food/leche.svg",
		"manzana": "res://assets/food/food_01.png",
		"pan": "res://assets/food/pan.svg",
		"pastel": "res://assets/food/pastel.svg",
		"pollo": "res://assets/food/pollo.svg",
		"queso": "res://assets/food/queso.svg",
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
		"basket": "res://assets/garden/garden_05.png",
		"farmhouse": "res://assets/garden/farmhouse.svg",
		"well": "res://assets/garden/well.svg",
		"coin": "res://assets/garden/coin.svg"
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
	_check_motion_frames(player.sprite, level_path, "el personaje elegido")


func _check_motion_frames(sprite: AnimatedSprite2D, level_path: String, label: String) -> void:
	var expected := ArtAssets.character_motion_frames("nina")
	if expected == null:
		_fail(level_path, "no se pudo cortar chef_frames.png")
		return
	if sprite == null or sprite.sprite_frames != expected:
		_fail(level_path, "%s no usa la tira animada chef_frames.png" % label)
		return
	for animation_name in ["idle", "walk", "run", "jump", "wave", "surprised", "cheer"]:
		if not sprite.sprite_frames.has_animation(animation_name):
			_fail(level_path, "%s no tiene la animación %s" % [label, animation_name])
	if sprite.sprite_frames.get_frame_count("walk") < 2 or sprite.sprite_frames.get_frame_count("run") < 2:
		_fail(level_path, "%s no tiene ciclo de caminar/correr" % label)


func _check_garden(instance: Node, level_path: String) -> void:
	var plots := instance.get_tree().get_nodes_in_group("garden_plots")
	if plots.size() != 12:
		_fail(level_path, "esperadas 12 parcelas, hay %d" % plots.size())
	var expected_crops := [
		"zanahoria", "tomate", "lechuga", "maiz",
		"brocoli", "fresa", "manzana", "platano",
		"naranja", "frijoles", "arroz", "avena"
	]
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
			if not plot_sprite.scale.is_equal_approx(Vector2(0.30, 0.24)):
				_fail(level_path, "parcela %d tiene escala %s" % [index, plot_sprite.scale])
			if not plot_sprite.material is ShaderMaterial:
				_fail(level_path, "parcela %d sin drop_shadow.gdshader" % index)
		if ArtAssets.food_texture(plot.crop_id) == null:
			_fail(level_path, "falta PNG del cultivo %s" % plot.crop_id)
	if columns.size() != 4 or rows.size() != 3:
		_fail(level_path, "la cuadricula no es 3 filas x 4 columnas")

	var toolbar := instance.get_node_or_null("GardenToolbar") as GardenToolbar
	var bottom_bar: Control = null
	if toolbar == null:
		_fail(level_path, "falta la barra inferior GardenToolbar")
	else:
		var tool_buttons: Dictionary = toolbar.get("_tool_buttons")
		if tool_buttons.size() != 3:
			_fail(level_path, "esperadas 3 herramientas en la barra, hay %d" % tool_buttons.size())
		var expected_tool_art := {
			"shovel": "res://assets/garden/garden_03.png",
			"watering_can": "res://assets/garden/garden_02.png",
			"seeds": "res://assets/garden/garden_04.png"
		}
		for tool_id in expected_tool_art:
			var button := tool_buttons.get(tool_id) as Button
			if button == null or button.icon == null:
				_fail(level_path, "herramienta %s sin icono en la barra" % tool_id)
			elif button.icon.resource_path != String(expected_tool_art[tool_id]):
				_fail(level_path, "herramienta %s no usa %s" % [tool_id, expected_tool_art[tool_id]])
		var coin_label := toolbar.get_node_or_null("Root/BottomBar/Columns/Status/CoinsPanel/CoinsRow/CoinLabel") as Label
		var task_label := toolbar.get_node_or_null("Root/BottomBar/Columns/Status/TaskPanel/TaskRows/TaskLabel") as Label
		var crop_grid := toolbar.get_node_or_null("Root/BottomBar/Columns/BasketPanel/BasketRows/CropGrid") as GridContainer
		if coin_label == null:
			_fail(level_path, "falta el contador de monedas")
		if task_label == null or task_label.text == "":
			_fail(level_path, "falta la tarjeta de tareas")
		if crop_grid == null or crop_grid.get_child_count() != 12:
			_fail(level_path, "la barra no muestra los 12 objetos del huerto")
		bottom_bar = toolbar.get_node_or_null("Root/BottomBar") as Control
		if bottom_bar == null:
			_fail(level_path, "falta el panel inferior")
		var watering_button := tool_buttons.get("watering_can") as Button
		if watering_button == null:
			_fail(level_path, "falta el boton de la regadera")
		else:
			watering_button.pressed.emit()
			if String(instance.get("_selected_tool")) != "watering_can":
				_fail(level_path, "el boton de la regadera no activa la herramienta")
			watering_button.pressed.emit()
			if String(instance.get("_selected_tool")) != "":
				_fail(level_path, "el boton de la regadera no desactiva la herramienta")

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
	var coins_before := int(_state.call("coin_count"))
	first_plot.interact(player)
	var harvested_plot: Dictionary = _state.call("get_plot", 0)
	if String(harvested_plot.get("state", "")) != "empty" or int(harvested_plot.get("harvests", 0)) != 1:
		_fail(level_path, "el ciclo preparar/sembrar/regar/cosechar no termina correctamente")
	if int(_state.call("ingredient_count", "zanahoria")) < 1:
		_fail(level_path, "la cosecha no entro en GameState")
	if int(_state.call("coin_count")) != coins_before + GardenPlot.HARVEST_COINS:
		_fail(level_path, "la cosecha no sumo monedas")

	var equipped_icon := _find_node(instance, "EquippedIcon") as Sprite2D
	instance.call("_select_tool", "shovel")
	if toolbar != null and String(toolbar.get("_selected_tool")) != "shovel":
		_fail(level_path, "la barra no marco la pala como herramienta activa")
	if equipped_icon == null or not equipped_icon.visible or equipped_icon.texture == null:
		_fail(level_path, "no aparece el icono de herramienta equipada")
	instance.call("_clear_tool")
	if equipped_icon != null and equipped_icon.visible:
		_fail(level_path, "la herramienta no se desequipa")

	var farmhouse := _find_node(instance, "Farmhouse") as Sprite2D
	if farmhouse == null or farmhouse.texture == null or farmhouse.texture.resource_path != "res://assets/garden/farmhouse.svg":
		_fail(level_path, "falta la casita de granja")
	var well := _find_node(instance, "Well") as Sprite2D
	if well == null or well.texture == null or well.texture.resource_path != "res://assets/garden/well.svg":
		_fail(level_path, "falta el pozo de la granja")

	var viewport_rect := instance.get_viewport().get_visible_rect()
	var bar_rect := Rect2()
	if bottom_bar != null:
		bar_rect = Rect2(bottom_bar.position, bottom_bar.size)
		if not viewport_rect.encloses(bar_rect) or viewport_rect.end.y - bar_rect.end.y > 30.0:
			_fail(level_path, "la barra inferior no esta anclada abajo: %s" % bar_rect)
	for plot in plots:
		var plot_node := plot as GardenPlot
		if plot_node == null:
			continue
		var plot_rect := _sprite_rect(plot_node.get_node("Plot") as Sprite2D)
		if not viewport_rect.encloses(plot_rect):
			_fail(level_path, "la parcela %d sale del viewport" % plot_node.plot_index)
		if bottom_bar != null and bar_rect.intersects(plot_rect, true):
			_fail(level_path, "la barra inferior tapa la parcela %d" % plot_node.plot_index)
	var decor_root := instance.get_node_or_null("Decor")
	if decor_root != null:
		for decor in decor_root.get_children():
			if decor is Sprite2D:
				var decor_rect := _sprite_rect(decor as Sprite2D)
				if not viewport_rect.encloses(decor_rect):
					_fail(level_path, "%s sale del viewport: %s" % [decor.name, decor_rect])
				if bottom_bar != null and bar_rect.intersects(decor_rect, true):
					_fail(level_path, "la barra inferior tapa %s: %s" % [decor.name, decor_rect])

	var prompt_panel := instance.get_node_or_null("HUD/Root/PromptPanel") as Control
	var info_panel := instance.get_node_or_null("HUD/Root/InfoPanel") as Control
	var touch_controls := instance.get_node_or_null("HUD/Root/TouchControls") as Control
	if prompt_panel != null and info_panel != null:
		if prompt_panel.get_global_rect().intersects(info_panel.get_global_rect(), true):
			_fail(level_path, "el aviso superior se solapa con el panel de informacion")
	if touch_controls != null and bottom_bar != null:
		if touch_controls.get_global_rect().intersects(bar_rect, true):
			_fail(level_path, "los controles tactiles se solapan con la barra inferior")
	var scarecrow := _find_node(instance, "Scarecrow") as Sprite2D
	if scarecrow != null and info_panel != null:
		var scarecrow_rect := _sprite_rect(scarecrow)
		var info_rect := info_panel.get_global_rect()
		if info_rect.intersects(scarecrow_rect, true):
			_fail(level_path, "el cartel superior derecho tapa el espantapajaros: %s vs %s" % [info_rect, scarecrow_rect])


func _check_market(instance: Node, level_path: String) -> void:
	var market_backdrop := instance.get_node_or_null("MarketBackdrop") as Node2D
	if market_backdrop == null or market_backdrop.get_script() == null or market_backdrop.get_script().resource_path != "res://scripts/market_backdrop.gd":
		_fail(level_path, "falta el fondo ilustrado del mercado")
	var market_ambient := instance.get_node_or_null("MarketAmbient") as Node2D
	if market_ambient == null or market_ambient.get_script() == null or market_ambient.get_script().resource_path != "res://scripts/market_ambient.gd":
		_fail(level_path, "falta el ambiente cálido del mercado")
	for label_name in ["FruitsLabel", "VegetablesLabel", "GrainsLabel", "BakeryLabel", "DairyLabel"]:
		var zone_label := _find_node(instance, label_name) as Label
		if zone_label == null or zone_label.text == "":
			_fail(level_path, "falta la etiqueta %s" % label_name)
	var display_root := instance.get_node_or_null("DisplayFood") as Node2D
	if display_root == null or display_root.get_child_count() != 16:
		_fail(level_path, "las vitrinas no muestran los 16 alimentos de apoyo")
	var pastel_content := _find_node(instance, "Content_pastel") as Sprite2D
	if pastel_content == null or pastel_content.texture == null or pastel_content.texture.resource_path != "res://assets/food/pastel.svg":
		_fail(level_path, "la canasta no tiene el espacio del pastel")
	var wallet := _find_node(instance, "MarketWallet") as Control
	if wallet == null or not wallet.visible:
		_fail(level_path, "falta el marcador de monedas y canasta")
	var info_panel := _find_node(instance, "InfoPanel") as Control
	if info_panel != null and info_panel.visible:
		_fail(level_path, "el panel informativo tapa las zonas del mercado")
	var pickups := instance.get_tree().get_nodes_in_group("ingredient_collectibles")
	if pickups.size() != 13:
		_fail(level_path, "esperados 13 ingredientes, hay %d" % pickups.size())
	var expected_ids := [
		"manzana", "platano", "naranja", "fresa",
		"tomate", "lechuga", "zanahoria", "brocoli",
		"maiz", "arroz", "avena", "frijoles", "pastel"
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
	var cake := _find_node(instance, "Cake") as IngredientCollectible
	if cake == null:
		_fail(level_path, "falta el pastel en el mercado")
	else:
		pickups_data.erase("market_pastel")
		var before_cake := int(_state.call("ingredient_count", "pastel"))
		cake.visible = true
		cake.interact(instance.get_node("Player"))
		if int(_state.call("ingredient_count", "pastel")) != before_cake + 1:
			_fail(level_path, "el pastel no entra en la canasta")


func _check_kitchen(instance: Node, level_path: String) -> void:
	var kitchen_backdrop := instance.get_node_or_null("KitchenBackdrop") as Node2D
	if kitchen_backdrop == null or kitchen_backdrop.get_script() == null or kitchen_backdrop.get_script().resource_path != "res://scripts/kitchen_backdrop.gd":
		_fail(level_path, "falta el fondo ilustrado de la cocina")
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
	elif cloth.size.x >= 1200.0 or cloth.size.y >= 700.0:
		_fail(level_path, "el mantel tapa todo el fondo de la cocina")
	var table_frame := _find_node(instance, "TableFrame") as Panel
	if table_frame == null or table_frame.size.x < cloth.size.x or table_frame.size.y < cloth.size.y:
		_fail(level_path, "falta el marco de madera bajo el mantel")
	var chef := _find_node(instance, "KitchenChef") as KitchenChef
	if chef == null:
		_fail(level_path, "falta el personaje animado en la cocina")
	else:
		_check_motion_frames(chef.sprite, level_path, "el chef de la cocina")
		var start_x := chef.position.x
		chef.walk_to(170.0, "wave", -1)
		for frame_index in range(10):
			await instance.get_tree().process_frame
		if not chef.position.x < start_x:
			_fail(level_path, "el chef no camina hacia el fregadero")
		elif chef.sprite.animation != "walk" and chef.sprite.animation != "run":
			_fail(level_path, "el chef no anima al caminar (%s)" % chef.sprite.animation)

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
		"fresa": 1,
		"pastel": 1
	}
	instance.call("_refresh_inventory")
	if bool(instance.call("can_accept_ingredient", {"ingredient_id": "lechuga"})):
		_fail(level_path, "el plato acepta ingredientes antes de lavar")
	instance.call("_wash_ingredients")
	instance.call("add_extra_to_plate", "arroz")
	if not (instance._extra_placed as Array).has("arroz") or int(_state.call("ingredient_count", "arroz")) != 0:
		_fail(level_path, "el ingrediente extra no se agrego o no consumo 1 unidad")
	instance.call("add_extra_to_plate", "pastel")
	if not (instance._extra_placed as Array).has("pastel") or int(_state.call("ingredient_count", "pastel")) != 0:
		_fail(level_path, "el pastel no se agrego o no consumo 1 unidad")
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
	while not instance._reward_overlay.visible and Time.get_ticks_msec() - start < 20000:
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
		"Layout_BackPill": Rect2(20.0, 16.0, 292.0, 52.0),
		"Layout_RecipeBoard": Rect2(470.0, 4.0, 340.0, 92.0),
		"Layout_BasketPill": Rect2(1006.0, 12.0, 250.0, 52.0),
		"Layout_FridgeButton": Rect2(1028.0, 72.0, 212.0, 48.0),
		"Layout_SinkIcon": Rect2(120.0, 180.0, 110.0, 64.0),
		"Layout_SinkLabel": Rect2(118.0, 246.0, 114.0, 22.0),
		"Layout_Card_lechuga": Rect2(24.0, 272.0, 220.0, 108.0),
		"Layout_Card_tomate": Rect2(24.0, 394.0, 220.0, 108.0),
		"Layout_Plate": Rect2(490.0, 200.0, 300.0, 300.0),
		"Layout_Card_zanahoria": Rect2(1036.0, 272.0, 220.0, 108.0),
		"Layout_Card_maiz": Rect2(1036.0, 394.0, 220.0, 108.0),
		"Layout_ExtraTray": Rect2(252.0, 506.0, 776.0, 56.0),
		"Layout_Instruction": Rect2(384.0, 568.0, 512.0, 40.0),
		"Layout_Button_Lemon": Rect2(300.0, 620.0, 166.0, 54.0),
		"Layout_Button_Wash": Rect2(476.0, 620.0, 166.0, 54.0),
		"Layout_Button_Cut": Rect2(652.0, 620.0, 166.0, 54.0),
		"Layout_Button_Eat": Rect2(828.0, 620.0, 166.0, 54.0)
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
		# Texto oscuro y legible sobre el botón claro (cada color tiene su tinta oscura).
		if action_button == null or action_button.get_theme_color("font_color").get_luminance() > 0.3:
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
	if extra_buttons.size() != 9:
		_fail(level_path, "esperados 9 ingredientes extra, hay %d" % extra_buttons.size())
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
