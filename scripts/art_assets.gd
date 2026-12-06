class_name ArtAssets
extends RefCounted

const SHADOW_SHADER_PATH := "res://assets/ui/drop_shadow.gdshader"
const CHARACTER_REFERENCE_HEIGHT := 160.0

const CHARACTER_PNGS := {
	"nina": "res://assets/characters/characters_01.png",
	"nino": "res://assets/characters/characters_02.png"
}

# Tiras de animación (ver tools/extract_character_frames.py): 11 poses en orden
# 0 quieto, 1-2 caminar, 3-4 correr, 5 agacharse, 6 aire, 7 aterrizar,
# 8 saludar, 9 sorpresa, 10 festejar.
const CHARACTER_MOTION_PNGS := {
	"nina": "res://assets/characters/chef_frames.png",
	"nino": "res://assets/characters/explorador_frames.png"
}
const CHARACTER_MOTION_FRAME_COUNT := 11
const CHARACTER_MOTION_ANIMATIONS := {
	"idle": {"frames": [0], "fps": 1.0, "loop": true},
	"walk": {"frames": [1, 2], "fps": 6.5, "loop": true},
	"run": {"frames": [3, 4], "fps": 9.5, "loop": true},
	"jump": {"frames": [5, 6, 7], "fps": 8.5, "loop": false},
	"crouch": {"frames": [5], "fps": 1.0, "loop": false},
	"wave": {"frames": [8, 0], "fps": 3.0, "loop": true},
	"surprised": {"frames": [9], "fps": 1.0, "loop": false},
	"cheer": {"frames": [10, 8], "fps": 4.0, "loop": true}
}

const FOOD_PNGS := {
	"agua": "res://nuevo_diseño_cocina/food/alimentos_faltantes_individuales/agua.png",
	"almendras_nueces": "res://nuevo_diseño_cocina/food/alimentos_faltantes_individuales/Almendraz y nueces.png",
	"arroz": "res://assets/food/food_10.png",
	"avena": "res://assets/food/food_11.png",
	"brocoli": "res://assets/food/food_07.png",
	"crema": "res://nuevo_diseño_cocina/food/lacteos_individuales/lacteos_05.png",
	"filete_pescado": "res://nuevo_diseño_cocina/food/alimentos_faltantes_individuales/filete_pescado.png",
	"fresa": "res://assets/food/food_02.png",
	"frijoles": "res://assets/food/food_12.png",
	"huevo": "res://nuevo_diseño_cocina/food/proteinas_individuales/proteinas_01.png",
	"lechuga": "res://assets/food/food_06.png",
	"leche": "res://nuevo_diseño_cocina/food/lacteos_individuales/lacteos_01.png",
	"lentejas": "res://nuevo_diseño_cocina/food/alimentos_faltantes_individuales/lenteja.png",
	"maiz": "res://assets/food/food_09.png",
	"mantequilla": "res://nuevo_diseño_cocina/food/lacteos_individuales/lacteos_04.png",
	"manzana": "res://assets/food/food_01.png",
	"naranja": "res://assets/food/food_03.png",
	"pan": "res://nuevo_diseño_cocina/food/cereales_y_tuberculos_individuales/pan_integral.png",
	"papa": "res://nuevo_diseño_cocina/food/alimentos_faltantes_individuales/papa.png",
	"pastel": "res://assets/food/pastel.svg",
	"pechuga_pollo": "res://nuevo_diseño_cocina/food/alimentos_faltantes_individuales/pechuga.png",
	"platano": "res://assets/food/food_04.png",
	"pollo": "res://nuevo_diseño_cocina/food/proteinas_individuales/proteinas_02.png",
	"queso": "res://nuevo_diseño_cocina/food/lacteos_individuales/lacteos_02.png",
	"queso_panela": "res://nuevo_diseño_cocina/food/lacteos_individuales/lacteos_06.png",
	"tomate": "res://assets/food/food_08.png",
	"tortilla": "res://nuevo_diseño_cocina/food/cereales_y_tuberculos_individuales/tortilla_maiz.png",
	"tortillas": "res://nuevo_diseño_cocina/food/alimentos_faltantes_individuales/tortilla_maiz.png",
	"yogur": "res://nuevo_diseño_cocina/food/lacteos_individuales/lacteos_03.png",
	"zanahoria": "res://assets/food/food_05.png"
}

const KITCHEN_PNGS := {
	"empty_plate": "res://assets/kitchen/kitchen_01.png",
	"cutting_board": "res://assets/kitchen/kitchen_02.png",
	"dressing_bowl": "res://assets/kitchen/kitchen_03.png",
	"tongs": "res://assets/kitchen/kitchen_04.png",
	"finished_salad": "res://assets/kitchen/kitchen_05.png"
}

const GARDEN_PNGS := {
	"plot": "res://assets/garden/garden_01.png",
	"watering_can": "res://assets/garden/garden_02.png",
	"shovel": "res://assets/garden/garden_03.png",
	"seeds": "res://assets/garden/garden_04.png",
	"basket": "res://assets/garden/garden_05.png",
	"farmhouse": "res://assets/garden/farmhouse.svg",
	"well": "res://assets/garden/well.svg",
	"coin": "res://assets/garden/coin.svg"
}

static var _texture_cache: Dictionary = {}
static var _shader_cache: Dictionary = {}
static var _frames_cache: Dictionary = {}
static var _motion_frames_cache: Dictionary = {}


static func cached_texture(resource_path: String) -> Texture2D:
	if resource_path == "":
		return null
	if _texture_cache.has(resource_path):
		return _texture_cache[resource_path] as Texture2D
	if not ResourceLoader.exists(resource_path):
		return null
	var texture := load(resource_path) as Texture2D
	_texture_cache[resource_path] = texture
	return texture


static func shader(shader_path: String) -> Shader:
	if shader_path == "":
		return null
	if _shader_cache.has(shader_path):
		return _shader_cache[shader_path] as Shader
	var loaded_shader := load(shader_path) as Shader
	if loaded_shader != null:
		_shader_cache[shader_path] = loaded_shader
	return loaded_shader


static func texture(png_path: String, fallback_path: String = "") -> Texture2D:
	var png := cached_texture(png_path)
	if png != null:
		return png
	return cached_texture(fallback_path)


static func food_texture(ingredient_id: String, fallback_path: String = "") -> Texture2D:
	return texture(String(FOOD_PNGS.get(ingredient_id, "")), fallback_path)


static func character_texture(character_id: String) -> Texture2D:
	return texture(String(CHARACTER_PNGS.get(character_id, "")))


static func kitchen_texture(asset_id: String, fallback_path: String = "") -> Texture2D:
	return texture(String(KITCHEN_PNGS.get(asset_id, "")), fallback_path)


static func garden_texture(asset_id: String, fallback_path: String = "") -> Texture2D:
	return texture(String(GARDEN_PNGS.get(asset_id, "")), fallback_path)


static func character_frames(character_id: String) -> SpriteFrames:
	if _frames_cache.has(character_id):
		return _frames_cache[character_id] as SpriteFrames
	var png := character_texture(character_id)
	if png == null:
		return null
	var frames := SpriteFrames.new()
	for animation_name in ["idle", "walk", "jump"]:
		frames.add_animation(animation_name)
		frames.add_frame(animation_name, png)
	frames.set_animation_speed("idle", 2.0)
	frames.set_animation_speed("walk", 7.0)
	frames.set_animation_speed("jump", 1.0)
	frames.set_animation_loop("idle", true)
	frames.set_animation_loop("walk", true)
	frames.set_animation_loop("jump", false)
	_frames_cache[character_id] = frames
	return frames


## Frames animados (caminar, correr, saltar, saludar...) a partir de la tira de
## poses. Cada pose se corta en su propia textura para que la sombra del shader
## no tome píxeles de la pose vecina.
static func character_motion_frames(character_id: String) -> SpriteFrames:
	if _motion_frames_cache.has(character_id):
		return _motion_frames_cache[character_id] as SpriteFrames
	var strip := cached_texture(String(CHARACTER_MOTION_PNGS.get(character_id, "")))
	if strip == null:
		return null
	var strip_image := strip.get_image()
	if strip_image == null:
		return null
	if strip_image.is_compressed():
		strip_image.decompress()
	var cell_width := strip_image.get_width() / CHARACTER_MOTION_FRAME_COUNT
	var cell_height := strip_image.get_height()
	var poses: Array[Texture2D] = []
	for index in range(CHARACTER_MOTION_FRAME_COUNT):
		var region := strip_image.get_region(Rect2i(index * cell_width, 0, cell_width, cell_height))
		poses.append(ImageTexture.create_from_image(region))
	var frames := SpriteFrames.new()
	if frames.has_animation("default"):
		frames.remove_animation("default")
	for animation_name in CHARACTER_MOTION_ANIMATIONS:
		var definition: Dictionary = CHARACTER_MOTION_ANIMATIONS[animation_name]
		frames.add_animation(animation_name)
		for pose_index in definition["frames"]:
			frames.add_frame(animation_name, poses[int(pose_index)])
		frames.set_animation_speed(animation_name, float(definition["fps"]))
		frames.set_animation_loop(animation_name, bool(definition["loop"]))
	_motion_frames_cache[character_id] = frames
	return frames


static func apply_character_art(sprite: AnimatedSprite2D, character_id: String, animated: bool = false) -> void:
	var resolved_id := character_id if character_id != "" else "nina"
	var frames: SpriteFrames = null
	if animated:
		frames = character_motion_frames(resolved_id)
	if frames == null:
		frames = character_frames(resolved_id)
	if frames == null:
		return
	sprite.sprite_frames = frames
	var texture := frames.get_frame_texture("idle", 0)
	if texture != null:
		fit_sprite(sprite, texture, CHARACTER_REFERENCE_HEIGHT)
		add_shadow(sprite, texture)


static func fit_sprite(node: Node2D, new_texture: Texture2D, reference_height: float) -> void:
	if new_texture == null or reference_height <= 0.0:
		return
	var new_height := new_texture.get_size().y
	if new_height <= 0.0:
		return
	node.scale *= reference_height / new_height


static func add_shadow(node: CanvasItem, texture: Texture2D = null) -> void:
	if node.material != null:
		return
	var shadow_shader := shader(SHADOW_SHADER_PATH)
	if shadow_shader == null:
		return
	var material := ShaderMaterial.new()
	material.shader = shadow_shader
	var rendered_scale := 1.0
	if node is Node2D:
		rendered_scale = absf((node as Node2D).scale.x)
	elif node is Control and texture != null:
		var control := node as Control
		var texture_size := texture.get_size()
		rendered_scale = minf(
			control.size.x / maxf(texture_size.x, 1.0),
			control.size.y / maxf(texture_size.y, 1.0)
		)
	rendered_scale = maxf(rendered_scale, 0.01)
	material.set_shader_parameter("shadow_offset", Vector2(3.0, 5.0) / rendered_scale)
	material.set_shader_parameter("shadow_softness", 4.0 / rendered_scale)
	node.material = material
