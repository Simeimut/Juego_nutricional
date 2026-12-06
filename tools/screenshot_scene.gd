extends SceneTree
## Captura una escena a 1280x720.
## Uso: Godot --path . -s tools/screenshot_scene.gd -- res://scenes/x.tscn salida.png [seleccion]

func _initialize() -> void:
	await process_frame
	var args := OS.get_cmdline_user_args()
	var scene_path := args[0] if args.size() > 0 else "res://scenes/character_selection.tscn"
	var out_path := args[1] if args.size() > 1 else "user://shot.png"
	if args.size() > 2:
		# Solo en memoria: no toca la partida guardada.
		var state: Node = root.get_node("GameState")
		state.data["selected_character"] = "" if args[2] == "none" else args[2]
	root.size = Vector2i(1280, 720)
	var scene := (load(scene_path) as PackedScene).instantiate()
	root.add_child(scene)
	for i in 90:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out_path)
	quit()
