extends SceneTree
## Recorre la receta de la cocina con entradas simuladas (clics y arrastre real
## de ratón) y comprueba que la lógica sigue conectada. Respalda y restaura la
## partida guardada para no alterarla.
## Uso: Godot --path . -s tools/test_kitchen_flow.gd -- [captura.png]

var _failures := 0
var _scene: Node
var _last_position := Vector2.ZERO


func _initialize() -> void:
	await process_frame
	var state: Node = root.get_node("GameState")
	var save_path: String = state.get("SAVE_PATH")
	var backup := FileAccess.get_file_as_string(save_path) if FileAccess.file_exists(save_path) else ""
	var saved_data: Dictionary = (state.data as Dictionary).duplicate(true)
	root.size = Vector2i(1280, 720)
	_scene = (load("res://scenes/healthy_kitchen.tscn") as PackedScene).instantiate()
	root.add_child(_scene)
	await _frames(30)
	await _run(state)
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(args[0])
	# Restaurar partida.
	state.data = saved_data
	if backup != "":
		var file := FileAccess.open(save_path, FileAccess.WRITE)
		file.store_string(backup)
		file.close()
	elif FileAccess.file_exists(save_path):
		DirAccess.remove_absolute(save_path)
	print("RESULTADO: ", "OK" if _failures == 0 else "%d fallos" % _failures)
	quit(1 if _failures > 0 else 0)


func _run(state: Node) -> void:
	var ui := _scene.get_node("FlatlayCanvas/FlatlayUI")
	var wash := ui.get_node("Layout_Button_Wash") as Button
	var cut := ui.get_node("Layout_Button_Cut") as Button
	var eat := ui.get_node("Layout_Button_Eat") as Button
	var lemon := ui.get_node("Layout_Button_Lemon") as Button
	var fridge := ui.get_node("Layout_FridgeButton") as Button
	var lettuce := ui.get_node("Layout_Card_lechuga") as Button
	var plate := ui.get_node("Layout_Plate") as Control
	for id in ["lechuga", "tomate", "zanahoria", "maiz", "arroz"]:
		state.data["inventory"][id] = 0
	state.progress_changed.emit()
	await _frames(2)
	_check(cut.disabled and eat.disabled, "Cortar y Comer empiezan desactivados")
	for i in 4:
		await _click(fridge)
	_check(state.call("ingredient_count", "maiz") == 1, "El refrigerador entrega ingredientes")
	_check(lettuce.disabled, "Las tarjetas esperan a lavar")
	await _click(wash)
	_check(not lettuce.disabled, "Lavar habilita las tarjetas")
	# Arrastre real con el ratón desde la tarjeta de lechuga hasta el plato.
	await _drag(lettuce.get_global_rect().get_center(), plate.get_global_rect().get_center())
	_check(_scene.get("_placed_ingredients").has("lechuga"), "Arrastrar y soltar la lechuga en el plato")
	for id in ["tomate", "zanahoria", "maiz"]:
		await _click(ui.get_node("Layout_Card_%s" % id) as Button)
	_check(_scene.get("_placed_ingredients").size() == 4, "Los cuatro ingredientes están en el plato")
	var basket_label := _scene.get("_basket_label") as Label
	_check(basket_label.text.begins_with("Canasta:"), "Contador de canasta visible: %s" % basket_label.text)
	var dots: Array = _scene.get("_progress_dots")
	var filled := 0
	for dot in dots:
		if ((dot as Panel).get_theme_stylebox("panel") as StyleBoxFlat).bg_color == Color("#5fb83a"):
			filled += 1
	_check(filled == 4, "Progreso: %d/4 puntos llenos" % filled)
	state.call("add_ingredient", "arroz", 1)
	await _frames(2)
	var rice := ui.find_child("Extra_arroz", true, false) as Button
	await _drag(rice.get_global_rect().get_center(), plate.get_global_rect().get_center())
	_check(_scene.get("_extra_placed").has("arroz"), "Arrastrar un ingrediente extra al plato")
	await _click(lemon)
	_check(lemon.text == "Terminar trazo", "Trazar limón activa el modo de trazo")
	await _click(lemon)
	var utensils := _scene.get_node("UtensilCanvas/KitchenUtensils")
	var knife: Control = utensils.get("_cards")["knife"]
	await _drag(knife.get_global_rect().get_center(), knife.get_global_rect().get_center() + Vector2(0, 120))
	_check(utensils.get("_used").has("knife"), "Arrastrar un utensilio lo activa")
	_check(not cut.disabled, "Cortar se habilita con los cuatro ingredientes")
	await _click(cut)
	_check(_scene.get("_salad_finished"), "Cortar termina la ensalada")
	_check(not eat.disabled, "Comer se habilita")
	await _frames(40)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://kitchen_flow_mid.png")
	await _click(eat)
	var reward := _scene.get("_reward_overlay") as Control
	for i in 900:
		if reward.visible:
			break
		await process_frame
	_check(reward.visible, "Comer muestra la tarjeta de recompensa")
	await _frames(30)


func _click(button: Button) -> void:
	var center := button.get_global_rect().get_center()
	var fired := [false]
	var probe := func() -> void: fired[0] = true
	button.pressed.connect(probe)
	await _motion(center, false)
	await _mouse(center, true)
	await _mouse(center, false)
	await _frames(3)
	button.pressed.disconnect(probe)
	if not fired[0]:
		var hovered := root.gui_get_hovered_control()
		print("    [diag] clic perdido en %s (disabled=%s) bajo el ratón: %s" % [button.name, button.disabled, hovered.get_path() if hovered else "nada"])


func _drag(from: Vector2, to: Vector2) -> void:
	await _motion(from, false)
	await _mouse(from, true)
	for step in range(1, 13):
		await _motion(from.lerp(to, float(step) / 12.0), true)
	var dragging := root.gui_is_dragging()
	var hovered := root.gui_get_hovered_control()
	await _mouse(to, false)
	if not dragging:
		print("    [diag] el arrastre no empezó desde %s; bajo el ratón al soltar: %s" % [from, hovered.get_path() if hovered else "nada"])
	await _frames(4)


func _motion(position: Vector2, held: bool) -> void:
	var event := InputEventMouseMotion.new()
	event.position = position
	event.global_position = position
	event.relative = position - _last_position
	_last_position = position
	event.button_mask = MOUSE_BUTTON_MASK_LEFT if held else 0
	Input.parse_input_event(event)
	await _frames(1)


func _mouse(position: Vector2, pressed: bool) -> void:
	_last_position = position
	var event := InputEventMouseButton.new()
	event.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
	event.position = position
	event.global_position = position
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = pressed
	Input.parse_input_event(event)
	await _frames(1)


func _frames(count: int) -> void:
	for i in count:
		await process_frame


func _check(condition: bool, label: String) -> void:
	print(("  ✔ " if condition else "  ✘ ") + label)
	if not condition:
		_failures += 1
