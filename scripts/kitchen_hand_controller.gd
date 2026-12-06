class_name KitchenHandController
extends Control

# Individual hand assets (selected by GameState.selected_character()).
const IDLE := {
	"nina": [
		"res://nuevo_diseño_cocina/characters/manos_nina_individuales/manos_nina_01.png",
		"res://nuevo_diseño_cocina/characters/manos_nina_individuales/manos_nina_02.png"
	],
	"nino": [
		"res://nuevo_diseño_cocina/characters/manos_nino_individuales/manos_nino_01.png",
		"res://nuevo_diseño_cocina/characters/manos_nino_individuales/manos_nino_02.png"
	]
}
# Action poses (individual). Index-based; inspected by size/usage, tuned for safe composition.
const ACTION := {
	"nina": [
		"res://nuevo_diseño_cocina/characters/acciones_manos_nina_individuales/acciones_manos_nina_01.png",
		"res://nuevo_diseño_cocina/characters/acciones_manos_nina_individuales/acciones_manos_nina_02.png",
		"res://nuevo_diseño_cocina/characters/acciones_manos_nina_individuales/acciones_manos_nina_03.png",
		"res://nuevo_diseño_cocina/characters/acciones_manos_nina_individuales/acciones_manos_nina_04.png",
		"res://nuevo_diseño_cocina/characters/acciones_manos_nina_individuales/acciones_manos_nina_05.png",
		"res://nuevo_diseño_cocina/characters/acciones_manos_nina_individuales/acciones_manos_nina_06.png",
		"res://nuevo_diseño_cocina/characters/acciones_manos_nina_individuales/acciones_manos_nina_07.png",
		"res://nuevo_diseño_cocina/characters/acciones_manos_nina_individuales/acciones_manos_nina_08.png",
		"res://nuevo_diseño_cocina/characters/acciones_manos_nina_individuales/acciones_manos_nina_09.png",
		"res://nuevo_diseño_cocina/characters/acciones_manos_nina_individuales/acciones_manos_nina_10.png"
	],
	"nino": [
		"res://nuevo_diseño_cocina/characters/acciones_manos_nino_individuales/acciones_manos_nino_01.png",
		"res://nuevo_diseño_cocina/characters/acciones_manos_nino_individuales/acciones_manos_nino_02.png",
		"res://nuevo_diseño_cocina/characters/acciones_manos_nino_individuales/acciones_manos_nino_03.png",
		"res://nuevo_diseño_cocina/characters/acciones_manos_nino_individuales/acciones_manos_nino_04.png",
		"res://nuevo_diseño_cocina/characters/acciones_manos_nino_individuales/acciones_manos_nino_05.png",
		"res://nuevo_diseño_cocina/characters/acciones_manos_nino_individuales/acciones_manos_nino_06.png",
		"res://nuevo_diseño_cocina/characters/acciones_manos_nino_individuales/acciones_manos_nino_07.png",
		"res://nuevo_diseño_cocina/characters/acciones_manos_nino_individuales/acciones_manos_nino_08.png",
		"res://nuevo_diseño_cocina/characters/acciones_manos_nino_individuales/acciones_manos_nino_09.png",
		"res://nuevo_diseño_cocina/characters/acciones_manos_nino_individuales/acciones_manos_nino_10.png"
	]
}

var left_hand: TextureRect
var right_hand: TextureRect
var _tween: Tween
var _character := ""

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	left_hand = _make_hand("LeftHand")
	right_hand = _make_hand("RightHand")
	add_child(left_hand)
	add_child(right_hand)
	refresh_character(true)

func _make_hand(n: String) -> TextureRect:
	var tr := TextureRect.new()
	tr.name = n
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tr.visible = false
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	return tr

func refresh_character(force: bool = false) -> void:
	var c := GameState.selected_character()
	if c != "nino" and c != "nina":
		c = "nina"
	if not force and c == _character:
		return
	_character = c
	idle()

func _tex(path: String) -> Texture2D:
	return ArtAssets.cached_texture(path)

func _idle_pair() -> Array[Texture2D]:
	var arr: Array = IDLE.get(_character, IDLE["nina"])
	var out: Array[Texture2D] = []
	for p in arr:
		out.append(_tex(String(p)))
	return out

func _action_tex(index: int) -> Texture2D:
	var arr: Array = ACTION.get(_character, ACTION["nina"])
	if index < 0 or index >= arr.size():
		return null
	return _tex(String(arr[index]))

func _kill_tween() -> void:
	if _tween and _tween.is_valid():
		_tween.kill()
	_tween = null

func _new_tween() -> Tween:
	_kill_tween()
	_tween = create_tween()
	return _tween

func _reset(tr: TextureRect) -> void:
	tr.rotation_degrees = 0
	tr.scale = Vector2.ONE
	tr.modulate = Color.WHITE
	tr.pivot_offset = tr.size * 0.5

func hide_hands() -> void:
	_kill_tween()
	left_hand.visible = false
	right_hand.visible = false

func idle() -> void:
	_kill_tween()
	var pair := _idle_pair()
	if pair.size() < 2 or pair[0] == null or pair[1] == null:
		hide_hands(); return
	left_hand.texture = pair[0]
	right_hand.texture = pair[1]
	left_hand.visible = true
	right_hand.visible = true
	left_hand.size = Vector2(290, 250)
	right_hand.size = Vector2(290, 250)
	left_hand.position = Vector2(330, 430)
	right_hand.position = Vector2(650, 430)
	_reset(left_hand); _reset(right_hand)

func _pose_single(index: int, pos: Vector2, size: Vector2) -> void:
	_kill_tween()
	left_hand.visible = true
	right_hand.visible = false
	left_hand.texture = _action_tex(index)
	left_hand.size = size
	left_hand.position = pos
	_reset(left_hand)

func play_open_fridge() -> void:
	refresh_character()
	_kill_tween()
	var pair := _idle_pair()
	if pair.size() < 2: idle(); return
	left_hand.visible = true; right_hand.visible = true
	left_hand.texture = pair[0]; right_hand.texture = pair[1]
	left_hand.size = Vector2(280, 240); right_hand.size = Vector2(280, 240)
	left_hand.position = Vector2(260, 430); right_hand.position = Vector2(700, 430)
	_reset(left_hand); _reset(right_hand)
	var t := _new_tween()
	t.tween_property(left_hand, "position", Vector2(470, 340), 0.22).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	t.tween_property(left_hand, "position", Vector2(560, 330), 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_property(left_hand, "position", Vector2(360, 410), 0.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	t.tween_callback(idle)

func play_take_item() -> void:
	refresh_character()
	_kill_tween()
	var pair := _idle_pair()
	if pair.size() < 2: idle(); return
	left_hand.visible = true; right_hand.visible = true
	left_hand.texture = pair[0]; right_hand.texture = pair[1]
	left_hand.size = Vector2(260, 230); right_hand.size = Vector2(290, 250)
	left_hand.position = Vector2(330, 430); right_hand.position = Vector2(820, 420)
	_reset(left_hand); _reset(right_hand)
	var t := _new_tween()
	t.tween_property(right_hand, "position", Vector2(560, 320), 0.22).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	t.tween_property(right_hand, "position", Vector2(560, 290), 0.1)
	t.tween_interval(0.05)
	t.tween_property(right_hand, "position", Vector2(700, 420), 0.22).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	t.tween_callback(idle)

func play_wash() -> void:
	refresh_character()
	# use action poses that read as two-hand activity; animate by swap + motion
	left_hand.visible = true; right_hand.visible = false
	left_hand.size = Vector2(520, 340); left_hand.position = Vector2(380, 330); _reset(left_hand)
	left_hand.texture = _action_tex(6) # wide two-hand pose
	var t := _new_tween()
	t.set_loops(2)
	t.tween_property(left_hand, "position:x", 410.0, 0.1)
	t.tween_callback(func(): left_hand.texture = _action_tex(4))
	t.tween_property(left_hand, "position:x", 350.0, 0.1)
	t.tween_callback(func(): left_hand.texture = _action_tex(6))
	t.tween_property(left_hand, "position:x", 380.0, 0.08)
	t.tween_callback(idle)

func play_cut() -> void:
	refresh_character()
	left_hand.visible = true; right_hand.visible = false
	left_hand.size = Vector2(520, 360); left_hand.position = Vector2(380, 320); _reset(left_hand)
	left_hand.texture = _action_tex(7) # holding/cutting pose candidate
	var t := _new_tween()
	for i in range(3):
		t.tween_property(left_hand, "position:y", 360.0, 0.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		t.parallel().tween_property(left_hand, "rotation_degrees", -3.0, 0.1)
		t.tween_property(left_hand, "position:y", 320.0, 0.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		t.parallel().tween_property(left_hand, "rotation_degrees", 0.0, 0.1)
	t.tween_callback(idle)

func play_stir() -> void:
	refresh_character()
	left_hand.visible = true; right_hand.visible = false
	left_hand.size = Vector2(500, 340); left_hand.position = Vector2(390, 320); _reset(left_hand)
	left_hand.texture = _action_tex(4)
	var t := _new_tween()
	t.set_loops(3)
	t.tween_property(left_hand, "rotation_degrees", -8.0, 0.1)
	t.tween_property(left_hand, "position:x", 420.0, 0.1)
	t.tween_property(left_hand, "rotation_degrees", 8.0, 0.1)
	t.tween_property(left_hand, "position:x", 360.0, 0.1)
	t.tween_property(left_hand, "rotation_degrees", 0.0, 0.08)
	t.tween_property(left_hand, "position:x", 390.0, 0.08)
	t.tween_callback(idle)

func play_pour_or_squeeze() -> void:
	refresh_character()
	left_hand.visible = true; right_hand.visible = false
	left_hand.size = Vector2(480, 340); left_hand.position = Vector2(400, 320); _reset(left_hand)
	left_hand.texture = _action_tex(5)
	var t := _new_tween()
	t.tween_property(left_hand, "rotation_degrees", -10.0, 0.12)
	t.tween_property(left_hand, "rotation_degrees", 0.0, 0.12)
	t.tween_property(left_hand, "rotation_degrees", -10.0, 0.12)
	t.tween_property(left_hand, "rotation_degrees", 0.0, 0.12)
	t.tween_callback(idle)

func play_serve() -> void:
	refresh_character()
	left_hand.visible = true; right_hand.visible = false
	left_hand.size = Vector2(500, 340); left_hand.position = Vector2(390, 360); _reset(left_hand)
	left_hand.texture = _action_tex(0)
	var t := _new_tween()
	t.tween_property(left_hand, "position", Vector2(390, 310), 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	t.tween_property(left_hand, "position", Vector2(390, 350), 0.12)
	t.tween_callback(idle)

func play_press_button() -> void:
	refresh_character()
	left_hand.visible = true; right_hand.visible = false
	left_hand.size = Vector2(480, 340); left_hand.position = Vector2(420, 340); _reset(left_hand)
	left_hand.texture = _action_tex(3)
	var t := _new_tween()
	t.tween_property(left_hand, "position", Vector2(470, 300), 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	t.tween_property(left_hand, "position", Vector2(470, 320), 0.08)
	t.tween_property(left_hand, "position", Vector2(420, 350), 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	t.tween_callback(idle)

func play_place_item() -> void:
	refresh_character()
	left_hand.visible = true; right_hand.visible = false
	left_hand.size = Vector2(480, 340); left_hand.position = Vector2(420, 300); _reset(left_hand)
	left_hand.texture = _action_tex(1)
	var t := _new_tween()
	t.tween_property(left_hand, "position", Vector2(420, 350), 0.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	t.tween_property(left_hand, "position", Vector2(420, 380), 0.1)
	t.tween_property(left_hand, "position", Vector2(420, 330), 0.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	t.tween_callback(idle)