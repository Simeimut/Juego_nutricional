class_name MarketSeat
extends Interactable

const FRUIT_IDS := ["manzana", "platano", "naranja", "fresa"]

@export var sit_offset: Vector2 = Vector2(0.0, -8.0)
@export var sit_prompt: String = "Sentarse a comer"
@export var stand_prompt: String = "Levantarse"

var _sitter: Node2D
var _ate := false


func get_prompt() -> String:
	return stand_prompt if _sitter != null else sit_prompt


func interact(actor: Node2D) -> void:
	if actor == null:
		return
	if _sitter != null:
		if _sitter == actor:
			_stand(actor)
		return
	_sit(actor)


func _sit(actor: Node2D) -> void:
	_sitter = actor
	_ate = false
	if actor.has_method("sit_at"):
		actor.call("sit_at", global_position + sit_offset, self)
	AudioManager.play_click()
	_eat(actor)


func _stand(actor: Node2D) -> void:
	_sitter = null
	_ate = false
	if actor.has_method("stand_up"):
		actor.call("stand_up")
	AudioManager.play_click()


func release_seat(actor: Node2D) -> void:
	if _sitter == actor:
		_sitter = null
		_ate = false


func _eat(actor: Node2D) -> void:
	if _ate:
		return
	_ate = true
	if GameState.ingredient_count("pastel") > 0:
		GameState.use_ingredients({"pastel": 1})
		if actor.has_method("apply_health_effect"):
			actor.call("apply_health_effect", false)
		AudioManager.play_wrong()
		_toast("Comiste un pastelito: te salió acné y subiste de peso. ¡La fruta es más sana!", 3.6)
		return
	var fruit := _first_fruit()
	if fruit != "":
		GameState.use_ingredients({fruit: 1})
		if actor.has_method("apply_health_effect"):
			actor.call("apply_health_effect", true)
		AudioManager.play_correct()
		_toast("Comiste %s: ¡buena salud!" % fruit.capitalize(), 3.0)
		return
	_toast("No tienes nada para comer. Compra un pastelito o fruta en el mercado.", 3.4)


func _first_fruit() -> String:
	for ingredient_id in FRUIT_IDS:
		if GameState.ingredient_count(ingredient_id) > 0:
			return ingredient_id
	return ""


func _toast(message: String, duration: float) -> void:
	var node := get_parent()
	while node != null:
		if node.has_method("show_toast"):
			node.call("show_toast", message, duration)
			return
		node = node.get_parent()
