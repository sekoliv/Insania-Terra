extends SceneTree
## Captura a tela inicial para mostrar o jogo rodando sem precisar do editor.
## Rodar (com display, ex. Xvfb):
##   godot --path . --resolution 720x1280 --script tests/capture_screenshot.gd -- <saida.png>

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var output_path: String = args[0] if args.size() > 0 else "screenshot.png"
	var scene: PackedScene = load("res://scenes/main.tscn")
	root.add_child(scene.instantiate())
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	var error := image.save_png(output_path)
	if error == OK:
		print("Captura salva em ", output_path, " (", image.get_width(), "x", image.get_height(), ")")
	else:
		printerr("Falha ao salvar captura: ", error)
	quit(0 if error == OK else 1)
