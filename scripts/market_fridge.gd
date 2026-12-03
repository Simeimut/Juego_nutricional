class_name MarketFridge
extends Interactable

const FRAME := Color("#B9D8D2")
const DOOR_FILL := Color(0.86, 0.95, 0.94, 0.94)
const DOOR_OPEN := Color(0.90, 0.97, 0.96, 0.98)
const HANDLE := Color("#8FB8B2")

var _open := false
var _items: Array[IngredientCollectible] = []


func _ready() -> void:
	super._ready()
	for child in get_children():
		var item := child as IngredientCollectible
		if item == null:
			continue
		_items.append(item)
		item.visible = false
		item.set_process(false)
	queue_redraw()


func get_prompt() -> String:
	return "Cerrar refrigerador" if _open else "Abrir refrigerador"


func interact(_actor: Node2D) -> void:
	_set_open(not _open)
	queue_redraw()


func is_open() -> bool:
	return _open


func _set_open(value: bool) -> void:
	_open = value
	for item in _items:
		if not is_instance_valid(item):
			continue
		var available := _open and not GameState.has_collected_pickup(item.pickup_id)
		item.visible = available
		item.set_process(available)
		if available:
			item.modulate.a = 1.0
			item.cancel_drag()
	if _open:
		AudioManager.play_pop()
		_toast("Refrigerador abierto: compra lácteos y proteínas.", 3.0)
	else:
		AudioManager.play_click()
		_toast("Refrigerador cerrado.", 2.2)


func _draw() -> void:
	var interior := Rect2(-64.0, -127.0, 128.0, 282.0)
	if _open:
		draw_rect(Rect2(64.0, -127.0, 26.0, 282.0), DOOR_OPEN)
		draw_rect(Rect2(64.0, -127.0, 26.0, 282.0), FRAME, false, 3.0)
		draw_rect(Rect2(80.0, -34.0, 7.0, 68.0), HANDLE)
		draw_line(Vector2(68.0, -118.0), Vector2(68.0, 146.0), Color(1.0, 1.0, 1.0, 0.6), 3.0, true)
		return
	draw_rect(interior, DOOR_FILL)
	draw_rect(interior, FRAME, false, 3.0)
	draw_rect(Rect2(34.0, -42.0, 8.0, 84.0), HANDLE)
	draw_line(Vector2(-56.0, -118.0), Vector2(-56.0, 146.0), Color(1.0, 1.0, 1.0, 0.7), 4.0, true)
	draw_line(Vector2(48.0, -118.0), Vector2(48.0, 146.0), Color(1.0, 1.0, 1.0, 0.35), 2.0, true)


func _toast(message: String, duration: float) -> void:
	var node := get_parent()
	while node != null:
		if node.has_method("show_toast"):
			node.call("show_toast", message, duration)
			return
		node = node.get_parent()
