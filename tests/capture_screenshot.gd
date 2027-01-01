extends SceneTree
## Captures the game screens to show it running without the editor.
## Run (with a display, e.g. Xvfb):
##   godot --path . --resolution 720x1280 --script tests/capture_screenshot.gd -- <prefix>
## Generates <prefix>-titulo.png, -dungeon.png, -batalha.png and -vitoria.png.

var game: Control
var prefix: String


func _capture(suffix: String) -> void:
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	var path := "%s-%s.png" % [prefix, suffix]
	var error := image.save_png(path)
	print("Captura ", path, ": ", "ok" if error == OK else "erro %s" % error)


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	prefix = args[0] if args.size() > 0 else "screenshot"
	var scene: PackedScene = load("res://scenes/main.tscn")
	game = scene.instantiate()
	root.add_child(game)
	await _capture("titulo")
	game.start_new_game("Diego")
	game.log_lines.assign(["Diego entra na dungeon. Boa sorte!", "Você avança em silêncio... (3/9)"])
	game.steps_done = 3
	game.show_dungeon()
	await _capture("dungeon")
	game.monster = Monsters.create("Dog", 1)
	game.fighting_boss = false
	game.log_lines.assign(["Um Dog selvagem aparece!", "Diego causa 7 de dano em Dog.", "Dog causa 6 de dano em Diego."])
	game.monster.hit_points -= 7
	game.hero.hit_points -= 6
	game.show_battle()
	await _capture("batalha")
	game.hero.level = 4
	game.hero.gold = 137
	game.show_end(true)
	await _capture("vitoria")
	quit(0)
