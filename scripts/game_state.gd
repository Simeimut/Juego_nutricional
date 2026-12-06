extends Node

signal progress_changed
signal settings_changed

const SAVE_PATH := "user://aventura_nutricional_save.json"
const GARDEN_PLOTS := 12
const KITCHEN_RECIPE := "ensalada_colorida"

var data: Dictionary = {}


func _ready() -> void:
	data = _default_data()
	load_game()
	_ensure_integrity()


func _default_plot() -> Dictionary:
	return {
		"state": "empty",
		"seed": "",
		"water": 0,
		"harvests": 0
	}


func _default_data() -> Dictionary:
	var plots: Array = []
	for i in GARDEN_PLOTS:
		plots.append(_default_plot())
	return {
		"selected_character": "",
		"coins": 0,
		"inventory": {},
		"collected_ingredients": {},
		"garden": {"plots": plots},
		"cooked_recipes": {},
		"medals": {},
		"market_shop_ready": false,
		"tutorial": {"completed": false},
		"settings": {"music": true, "sfx": true, "reduced_motion": false}
	}


func _merge_dict(base: Dictionary, incoming: Dictionary) -> Dictionary:
	var result: Dictionary = base.duplicate(true)
	for key in incoming.keys():
		if result.has(key) and typeof(result[key]) == TYPE_DICTIONARY and typeof(incoming[key]) == TYPE_DICTIONARY:
			result[key] = _merge_dict(result[key], incoming[key])
		else:
			result[key] = incoming[key]
	return result


func _ensure_integrity() -> void:
	var defaults := _default_data()
	var valid_keys := defaults.keys()
	for key in data.keys():
		if not valid_keys.has(key):
			data.erase(key)
	for key in valid_keys:
		if not data.has(key):
			data[key] = defaults[key]

	var character_id := String(data.get("selected_character", ""))
	if character_id != "nino" and character_id != "nina":
		character_id = ""
	data["selected_character"] = character_id
	data["coins"] = maxi(int(data.get("coins", 0)), 0)

	if typeof(data.get("inventory")) != TYPE_DICTIONARY:
		data["inventory"] = {}
	var clean_inventory: Dictionary = {}
	for key in data["inventory"].keys():
		var nid := normalize_ingredient_id(String(key))
		var amount := int(data["inventory"][key])
		if nid != "" and amount > 0:
			clean_inventory[nid] = int(clean_inventory.get(nid, 0)) + amount
	data["inventory"] = clean_inventory

	if typeof(data.get("collected_ingredients")) != TYPE_DICTIONARY:
		data["collected_ingredients"] = {}
	var clean_pickups: Dictionary = {}
	for key in data["collected_ingredients"].keys():
		clean_pickups[String(key)] = normalize_ingredient_id(String(data["collected_ingredients"][key]))
	data["collected_ingredients"] = clean_pickups

	if typeof(data.get("cooked_recipes")) != TYPE_DICTIONARY:
		data["cooked_recipes"] = {}
	if typeof(data.get("medals")) != TYPE_DICTIONARY:
		data["medals"] = {}

	var tutorial: Dictionary = data.get("tutorial", {})
	if typeof(tutorial) != TYPE_DICTIONARY:
		tutorial = {}
	tutorial["completed"] = bool(tutorial.get("completed", false))
	data["tutorial"] = tutorial

	var settings: Dictionary = data.get("settings", {})
	if typeof(settings) != TYPE_DICTIONARY:
		settings = {}
	settings["music"] = bool(settings.get("music", true))
	settings["sfx"] = bool(settings.get("sfx", true))
	settings["reduced_motion"] = bool(settings.get("reduced_motion", false))
	data["settings"] = settings

	if typeof(data.get("garden")) != TYPE_DICTIONARY:
		data["garden"] = {"plots": []}
	var plots_raw: Variant = data["garden"].get("plots", [])
	var plots: Array = plots_raw if typeof(plots_raw) == TYPE_ARRAY else []
	while plots.size() < GARDEN_PLOTS:
		plots.append(_default_plot())
	while plots.size() > GARDEN_PLOTS:
		plots.pop_back()
	for i in plots.size():
		var raw: Variant = plots[i]
		var plot: Dictionary = raw if typeof(raw) == TYPE_DICTIONARY else {}
		var state := String(plot.get("state", "empty"))
		if state != "empty" and state != "prepared" and state != "planted":
			state = "empty"
		plots[i] = {
			"state": state,
			"seed": String(plot.get("seed", "")),
			"water": clampi(int(plot.get("water", 0)), 0, 3),
			"harvests": maxi(int(plot.get("harvests", 0)), 0)
		}
	data["garden"]["plots"] = plots

	# Keep purchased market inventory; do not wipe it on load.
	data["market_shop_ready"] = true


func _reset_market_basket() -> void:
	var collected: Dictionary = data.get("collected_ingredients", {})
	var inventory: Dictionary = data.get("inventory", {})
	var keys := collected.keys()
	for key in keys:
		var pickup_id := String(key)
		if not pickup_id.begins_with("market_"):
			continue
		var ingredient_id := String(collected[pickup_id])
		var remaining := int(inventory.get(ingredient_id, 0)) - 1
		if remaining > 0:
			inventory[ingredient_id] = remaining
		else:
			inventory.erase(ingredient_id)
		collected.erase(pickup_id)
	data["collected_ingredients"] = collected
	data["inventory"] = inventory
	data["market_shop_ready"] = true
	save_game()


func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return
	var text := file.get_as_text()
	file.close()
	var parsed: Variant = JSON.parse_string(text)
	if typeof(parsed) == TYPE_DICTIONARY:
		data = _merge_dict(_default_data(), parsed)


func save_game() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		return
	file.store_string(JSON.stringify(data, "\t"))
	file.close()


func selected_character() -> String:
	return String(data.get("selected_character", ""))


func has_selected_character() -> bool:
	var character_id := selected_character()
	return character_id == "nino" or character_id == "nina"


func set_selected_character(character_id: String) -> void:
	if character_id != "nino" and character_id != "nina":
		return
	if selected_character() == character_id:
		return
	data["selected_character"] = character_id
	save_game()
	progress_changed.emit()


func coin_count() -> int:
	return int(data.get("coins", 0))


func add_coins(amount: int) -> void:
	if amount <= 0:
		return
	data["coins"] = coin_count() + amount
	save_game()
	progress_changed.emit()


func normalize_ingredient_id(ingredient_id: String) -> String:
	var id := String(ingredient_id).strip_edges().to_lower()
	id = id.replace("á", "a").replace("é", "e").replace("í", "i").replace("ó", "o").replace("ú", "u")
	id = id.replace("ñ", "n").replace("ü", "u")
	match id:
		"brocoli":
			id = "brocoli"
		"platano":
			id = "platano"
		"limon":
			id = "limon"
		"maiz":
			id = "maiz"
		"pan integral", "pan_integral":
			id = "pan_integral"
		"tortilla", "tortillas", "tortillas de maiz", "tortillas_de_maiz":
			id = "tortilla"
		"almendras y nueces", "almendras_nueces":
			id = "almendras_nueces"
		"pechuga de pollo", "pechuga_pollo":
			id = "pechuga_pollo"
		"filete de pescado", "filete_pescado":
			id = "filete_pescado"
		"queso panela", "queso_panela":
			id = "queso_panela"
	return id

func ingredient_count(ingredient_id: String) -> int:
	var id := normalize_ingredient_id(ingredient_id)
	return int(data["inventory"].get(id, 0))


func total_ingredients_collected() -> int:
	var total := 0
	for value in data["inventory"].values():
		total += int(value)
	return total


func has_collected_pickup(pickup_id: String) -> bool:
	return data["collected_ingredients"].has(pickup_id)


func collect_ingredient(ingredient_id: String, pickup_id: String) -> bool:
	var id := normalize_ingredient_id(ingredient_id)
	if id == "" or pickup_id == "":
		return false
	if data["collected_ingredients"].has(pickup_id):
		return false
	data["collected_ingredients"][pickup_id] = id
	data["inventory"][id] = int(data["inventory"].get(id, 0)) + 1
	save_game()
	progress_changed.emit()
	return true


func add_ingredient(ingredient_id: String, amount: int = 1) -> void:
	var id := normalize_ingredient_id(ingredient_id)
	if id == "" or amount <= 0:
		return
	data["inventory"][id] = int(data["inventory"].get(id, 0)) + amount
	save_game()
	progress_changed.emit()

func add_ingredients_bulk(items: Dictionary) -> void:
	var changed := false
	for ingredient_id: Variant in items.keys():
		var id := normalize_ingredient_id(String(ingredient_id))
		var amount := int(items[ingredient_id])
		if id == "" or amount <= 0:
			continue
		data["inventory"][id] = int(data["inventory"].get(id, 0)) + amount
		changed = true
	if changed:
		save_game()
		progress_changed.emit()


func use_ingredients(requirements: Dictionary) -> bool:
	for ingredient_id: Variant in requirements.keys():
		var id := normalize_ingredient_id(String(ingredient_id))
		if ingredient_count(id) < int(requirements[ingredient_id]):
			return false
	for ingredient_id: Variant in requirements.keys():
		var id := normalize_ingredient_id(String(ingredient_id))
		var remaining: int = ingredient_count(id) - int(requirements[ingredient_id])
		if remaining <= 0:
			data["inventory"].erase(id)
		else:
			data["inventory"][id] = remaining
	save_game()
	progress_changed.emit()
	return true


func spend_coins(amount: int) -> bool:
	var cost := maxi(amount, 0)
	if coin_count() < cost:
		return false
	if cost > 0:
		data["coins"] = coin_count() - cost
		save_game()
		progress_changed.emit()
	return true

func can_afford(amount: int) -> bool:
	return coin_count() >= maxi(amount, 0)

func purchase_cart(items: Dictionary, total_cost: int) -> bool:
	if total_cost < 0 or coin_count() < total_cost:
		return false
	var cost := total_cost
	# validate items
	var clean: Dictionary = {}
	for ingredient_id: Variant in items.keys():
		var id := normalize_ingredient_id(String(ingredient_id))
		var amount := int(items[ingredient_id])
		if id == "" or amount <= 0:
			continue
		clean[id] = int(clean.get(id, 0)) + amount
	if clean.is_empty():
		return false
	# atomic-ish: deduct then add then single save/emit
	data["coins"] = coin_count() - cost
	for id_v: Variant in clean.keys():
		var id := String(id_v)
		data["inventory"][id] = int(data["inventory"].get(id, 0)) + int(clean[id])
	save_game()
	progress_changed.emit()
	return true


func purchase_ingredient(ingredient_id: String, pickup_id: String, price: int) -> bool:
	var id := normalize_ingredient_id(ingredient_id)
	if id == "":
		return false
	if pickup_id != "" and data["collected_ingredients"].has(pickup_id):
		return false
	var cost: int = maxi(price, 0)
	if coin_count() < cost:
		return false
	data["coins"] = coin_count() - cost
	if pickup_id != "":
		data["collected_ingredients"][pickup_id] = id
	data["inventory"][id] = int(data["inventory"].get(id, 0)) + 1
	save_game()
	progress_changed.emit()
	return true


func recipe_cooked(recipe_id: String) -> bool:
	return data["cooked_recipes"].has(recipe_id)


func mark_recipe_cooked(recipe_id: String) -> void:
	data["cooked_recipes"][recipe_id] = true
	save_game()
	progress_changed.emit()


func has_medal(medal_id: String) -> bool:
	return bool(data.get("medals", {}).get(medal_id, false))


func award_medal(medal_id: String) -> void:
	var normalized_id := medal_id.strip_edges()
	if normalized_id.is_empty() or has_medal(normalized_id):
		return
	data["medals"][normalized_id] = true
	save_game()
	progress_changed.emit()


func tutorial_completed() -> bool:
	return bool((data.get("tutorial", {}) as Dictionary).get("completed", false))


func mark_tutorial_completed() -> void:
	if tutorial_completed():
		return
	var tutorial: Dictionary = data.get("tutorial", {})
	tutorial["completed"] = true
	data["tutorial"] = tutorial
	save_game()


func music_enabled() -> bool:
	return bool(data.get("settings", {}).get("music", true))


func sfx_enabled() -> bool:
	return bool(data.get("settings", {}).get("sfx", true))


func reduce_motion_enabled() -> bool:
	return bool(data.get("settings", {}).get("reduced_motion", false))


func set_reduce_motion_enabled(value: bool) -> void:
	data["settings"]["reduced_motion"] = value
	save_game()
	settings_changed.emit()


func set_music_enabled(value: bool) -> void:
	data["settings"]["music"] = value
	save_game()
	settings_changed.emit()


func set_sfx_enabled(value: bool) -> void:
	data["settings"]["sfx"] = value
	save_game()
	settings_changed.emit()


func get_plot(index: int) -> Dictionary:
	var plots_raw: Variant = data["garden"].get("plots", [])
	if typeof(plots_raw) != TYPE_ARRAY:
		return _default_plot()
	var plots: Array = plots_raw
	if index < 0 or index >= plots.size():
		return _default_plot()
	var plot: Variant = plots[index]
	return plot if typeof(plot) == TYPE_DICTIONARY else _default_plot()


func set_plot(index: int, plot: Dictionary) -> void:
	var plots_raw: Variant = data["garden"].get("plots", [])
	if typeof(plots_raw) != TYPE_ARRAY:
		return
	var plots: Array = plots_raw
	if index < 0 or index >= plots.size():
		return
	plots[index] = plot
	save_game()
	progress_changed.emit()


func harvest_count() -> int:
	var total := 0
	var plots_raw: Variant = data["garden"].get("plots", [])
	if typeof(plots_raw) != TYPE_ARRAY:
		return 0
	var plots: Array = plots_raw
	for plot in plots:
		if typeof(plot) == TYPE_DICTIONARY:
			total += int(plot.get("harvests", 0))
	return total
