extends Control
## Insania-Terra — playable loop (Phase 2) with Phase 3 polish.
##
## A single scene with screens built in code (title/create hero, dungeon,
## battle, victory/defeat), using the rules from scripts/core/. The save lives
## in user://save.json and is written after every important action.

const SAVE_PATH := "user://save.json"
const FLOOR_COUNT := 3
const ENCOUNTER_RATE := 0.2
const POTION_HEAL := 40
const STARTING_POTIONS := 2

const MONSTER_EMOJI := {
	"Slime": "🟢", "Rat": "🐀", "Bug": "🪲", "Dog": "🐕", "Cat": "🐈",
	"Guardião da Saída": "🐺",
}
const MONSTER_FLAVOR := {
	"Slime": "Uma geleia viva que treme de fome.",
	"Rat": "Olhos vermelhos brilham no escuro.",
	"Bug": "Uma carapaça dura como pedra.",
	"Dog": "Rosna mostrando os dentes.",
	"Cat": "Move-se sem fazer som algum.",
	"Guardião da Saída": "O Dog ancestral. Ninguém passa sem lutar.",
}
const SPRITE_PATHS := {
	"Slime": "res://assets/sprites/slime.png",
	"Rat": "res://assets/sprites/rat.png",
	"Bug": "res://assets/sprites/bug.png",
	"Dog": "res://assets/sprites/dog.png",
	"Cat": "res://assets/sprites/cat.png",
	"Guardião da Saída": "res://assets/sprites/boss.png",
}
const FLOOR_FLAVOR := [
	"O ar cheira a pedra molhada.",
	"Goteiras marcam o ritmo da descida.",
	"O silêncio aqui é pesado demais.",
]

var rng := RandomNumberGenerator.new()
var hero: Unit
var monster: Unit
var floor_index: int = 0
var steps_done: int = 0
var potions: int = STARTING_POTIONS
var fighting_boss: bool = false
var log_lines: Array[String] = []

var root_box: VBoxContainer
var content_box: VBoxContainer
var button_box: VBoxContainer
var sound_players: Array[AudioStreamPlayer] = []
var background_rect: TextureRect


func _ready() -> void:
	rng.randomize()
	for i in 4:
		var player := AudioStreamPlayer.new()
		add_child(player)
		sound_players.append(player)
	background_rect = TextureRect.new()
	background_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	background_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	add_child(background_rect)
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 48)
	margin.add_theme_constant_override("margin_right", 48)
	margin.add_theme_constant_override("margin_top", 40)
	margin.add_theme_constant_override("margin_bottom", 40)
	add_child(margin)
	root_box = VBoxContainer.new()
	root_box.add_theme_constant_override("separation", 14)
	margin.add_child(root_box)
	# Content expands; the button area has a fixed height at the bottom,
	# so buttons sit in the same place on every screen and turn.
	content_box = VBoxContainer.new()
	content_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content_box.add_theme_constant_override("separation", 10)
	root_box.add_child(content_box)
	button_box = VBoxContainer.new()
	button_box.custom_minimum_size = Vector2(0, 4 * 66 + 3 * 14)
	button_box.alignment = BoxContainer.ALIGNMENT_BEGIN
	button_box.add_theme_constant_override("separation", 14)
	root_box.add_child(button_box)
	show_title()


# ---------------------------------------------------------------- screens

func clear_screen() -> void:
	for child in content_box.get_children():
		child.queue_free()
	for child in button_box.get_children():
		child.queue_free()


func show_title() -> void:
	clear_screen()
	_set_background("res://assets/title_art.jpg", 0.9)
	_add_spacer(430)
	_add_label("Desça 3 andares e derrote o Guardião da Saída.", 28, true)
	_add_label("Nome do herói", 26, false)
	var name_input := LineEdit.new()
	name_input.text = "Diego"
	name_input.max_length = 20
	name_input.add_theme_font_size_override("font_size", 36)
	content_box.add_child(name_input)
	_add_button("Começar a descida", func() -> void:
		start_new_game(name_input.text.strip_edges()))
	if FileAccess.file_exists(SAVE_PATH):
		_add_button("Continuar de onde parei", func() -> void:
			if load_game():
				show_dungeon()
			else:
				show_title())


func show_dungeon() -> void:
	clear_screen()
	_set_background("res://assets/dungeon_bg.jpg", 0.55)
	_add_label("Andar %d de %d" % [floor_index + 1, FLOOR_COUNT], 48, true)
	_add_label("Casas atravessadas: %d/%d" % [steps_done, _floor_size()], 28, true)
	if not _add_sprite("res://assets/sprites/hero.png", 150):
		_add_label("🧙", 72, true)
	_add_label(FLOOR_FLAVOR[floor_index], 26, true)
	_add_hero_status()
	_add_log()
	_add_button("Avançar", advance)
	_add_button("Usar poção (+%d HP) — restam %d" % [POTION_HEAL, potions], func() -> void:
		if use_potion():
			show_dungeon(), potions > 0 and hero.hit_points < hero.max_hit_points)
	_add_button("Salvar e voltar ao título", func() -> void:
		save_game()
		show_title())


func show_battle() -> void:
	clear_screen()
	_set_background("res://assets/dungeon_bg.jpg", 0.55)
	if not _add_sprite(SPRITE_PATHS.get(monster.unit_name, ""), 155):
		_add_label(MONSTER_EMOJI.get(monster.unit_name, "👾"), 110, true)
	_add_label("⚔ %s" % monster.unit_name, 52, true)
	_add_label(MONSTER_FLAVOR.get(monster.unit_name, ""), 26, true)
	_add_label("Nível %d" % monster.level, 26, true)
	_add_bar(monster.hit_points, monster.max_hit_points, Color(0.85, 0.3, 0.3))
	_add_label("HP do monstro: %d/%d" % [monster.hit_points, monster.max_hit_points], 26, true)
	_add_hero_status()
	_add_log()
	_add_button("Atacar", battle_attack)
	_add_button("Habilidade mágica (%d MP)" % Unit.SKILL_MAGIC_COST, battle_skill,
		hero.magic_points >= Unit.SKILL_MAGIC_COST)
	_add_button("Usar poção (+%d HP) — restam %d" % [POTION_HEAL, potions], battle_potion,
		potions > 0 and hero.hit_points < hero.max_hit_points)
	if not fighting_boss:
		_add_button("Fugir", battle_flee)


func show_end(victory: bool) -> void:
	clear_screen()
	_set_background("res://assets/dungeon_bg.jpg", 0.55)
	_add_spacer(140)
	_add_label("🏆 Vitória!" if victory else "💀 Você caiu na dungeon", 56, true)
	if victory:
		_add_label("%s derrotou o Guardião da Saída no nível %d,\ncom %d de ouro no bolso.\n\nA dungeon de 2011 finalmente foi vencida." % [
			hero.unit_name, hero.level, hero.gold], 30, true)
	else:
		_add_label("%s caiu no andar %d, nível %d.\nA dungeon continua esperando." % [
			hero.unit_name, floor_index + 1, hero.level], 30, true)
	_add_spacer(40)
	_add_button("Jogar de novo", show_title)


# ---------------------------------------------------------------- flow

func start_new_game(hero_name: String) -> void:
	hero = Unit.new(hero_name if hero_name != "" else "Herói")
	floor_index = 0
	steps_done = 0
	potions = STARTING_POTIONS
	fighting_boss = false
	monster = null
	log_lines = ["%s entra na dungeon. Boa sorte!" % hero.unit_name]
	save_game()
	show_dungeon()


func advance() -> void:
	steps_done += 1
	if steps_done >= _floor_size():
		_finish_floor()
		return
	if rng.randf() < 0.1:
		_random_event()
		save_game()
		show_dungeon()
	elif rng.randf() < ENCOUNTER_RATE:
		_play_sound("encounter")
		monster = Monsters.random_monster(rng, floor_index)
		fighting_boss = false
		_push_log("Um %s selvagem aparece!" % monster.unit_name)
		save_game()
		show_battle()
	else:
		_play_sound("step")
		_push_log("Você avança em silêncio... (%d/%d)" % [steps_done, _floor_size()])
		save_game()
		show_dungeon()


func _finish_floor() -> void:
	if floor_index + 1 < FLOOR_COUNT:
		floor_index += 1
		steps_done = 0
		hero.magic_points = mini(hero.max_magic_points, hero.magic_points + 30)
		_push_log("Você desce para o andar %d. Os monstros ficam mais fortes..." % (floor_index + 1))
		save_game()
		show_dungeon()
	else:
		monster = Monsters.create_boss()
		fighting_boss = true
		_push_log("O Guardião da Saída bloqueia o caminho!")
		save_game()
		show_battle()


func battle_attack() -> void:
	_play_sound("attack")
	var hit := hero.attack(monster, rng)
	_push_log("%s causa %d de dano em %s." % [hero.unit_name, hit["damage"], monster.unit_name])
	_after_player_action()


func battle_skill() -> void:
	var hit := hero.cast_skill(monster, rng)
	if hit.is_empty():
		_push_log("MP insuficiente!")
		show_battle()
		return
	_play_sound("skill")
	_push_log("✨ %s lança uma habilidade e causa %d de dano em %s!" % [
		hero.unit_name, hit["damage"], monster.unit_name])
	_after_player_action()


func battle_potion() -> void:
	if use_potion():
		_after_player_action()


func battle_flee() -> void:
	if rng.randf() < 0.7:
		_push_log("Você fugiu do %s." % monster.unit_name)
		monster = null
		save_game()
		show_dungeon()
	else:
		_push_log("Não conseguiu fugir!")
		_monster_counterattack()


func _after_player_action() -> void:
	if not monster.is_alive():
		_win_battle()
	else:
		_monster_counterattack()


func _monster_counterattack() -> void:
	_play_sound("hurt")
	var hit := monster.attack(hero, rng)
	_push_log("%s causa %d de dano em %s." % [monster.unit_name, hit["damage"], hero.unit_name])
	if hero.is_alive():
		save_game()
		show_battle()
	else:
		_play_sound("defeat")
		_delete_save()
		show_end(false)


func _win_battle() -> void:
	var was_boss := fighting_boss
	var xp := 60 if was_boss else Monsters.experience_reward(floor_index)
	var gold := 50 if was_boss else Monsters.gold_reward(rng, floor_index)
	hero.gold += gold
	var levels := hero.gain_experience(xp)
	_push_log("%s foi derrotado! +%d XP, +%d de ouro." % [monster.unit_name, xp, gold])
	if levels > 0:
		_play_sound("levelup")
		_push_log("⭐ %s subiu para o nível %d!" % [hero.unit_name, hero.level])
	if not was_boss and rng.randf() < 0.25:
		potions += 1
		_push_log("O monstro deixou uma poção! (total: %d)" % potions)
	monster = null
	fighting_boss = false
	if was_boss:
		_play_sound("victory")
		_delete_save()
		show_end(true)
	else:
		save_game()
		show_dungeon()


func use_potion() -> bool:
	if potions <= 0 or hero.hit_points >= hero.max_hit_points:
		return false
	_play_sound("potion")
	potions -= 1
	var healed := hero.heal(POTION_HEAL)
	_push_log("🧪 Poção usada: +%d HP." % healed)
	return true


func _floor_size() -> int:
	return (3 + floor_index) * (3 + floor_index)


func _random_event() -> void:
	match rng.randi_range(0, 2):
		0:
			var healed := hero.heal(20)
			_push_log("💧 Uma fonte cristalina! +%d HP." % healed)
		1:
			var damage := mini(hero.hit_points - 1, rng.randi_range(5, 12))
			hero.hit_points -= damage
			_push_log("🕸 Uma armadilha! -%d HP." % damage)
		_:
			var gold := rng.randi_range(5, 15)
			hero.gold += gold
			_push_log("🪙 Você achou %d de ouro esquecido." % gold)


# Sounds are synthesized in code (no binary assets): each entry is a list of
# [frequency_hz, duration_seconds, slide_hz_per_second] notes.
const SOUNDS := {
	"attack": [[220.0, 0.15, -800.0]],
	"skill": [[600.0, 0.3, 1200.0]],
	"hurt": [[160.0, 0.2, -300.0]],
	"potion": [[500.0, 0.12, 0.0], [750.0, 0.18, 0.0]],
	"levelup": [[523.0, 0.12, 0.0], [659.0, 0.12, 0.0], [784.0, 0.25, 0.0]],
	"victory": [[523.0, 0.15, 0.0], [659.0, 0.15, 0.0], [784.0, 0.15, 0.0], [1047.0, 0.4, 0.0]],
	"defeat": [[392.0, 0.25, 0.0], [330.0, 0.25, 0.0], [262.0, 0.5, 0.0]],
	"step": [[90.0, 0.07, 0.0]],
	"encounter": [[880.0, 0.1, 0.0], [880.0, 0.15, 0.0]],
}


func _play_sound(sound_name: String) -> void:
	for player in sound_players:
		if not player.playing:
			player.stream = _synth_sound(sound_name)
			player.play()
			return


func _synth_sound(sound_name: String) -> AudioStreamWAV:
	var sample_rate := 22050
	var data := PackedByteArray()
	for note in SOUNDS.get(sound_name, []):
		var frequency: float = note[0]
		var duration: float = note[1]
		var slide: float = note[2]
		var frames := int(sample_rate * duration)
		for i in frames:
			var time := float(i) / sample_rate
			var envelope := 1.0 - float(i) / frames
			var value := sin(TAU * (frequency + slide * time) * time) * envelope * 0.5
			data.append(int(clampf(value, -1.0, 1.0) * 127.0) & 0xFF)
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_8_BITS
	stream.mix_rate = sample_rate
	stream.data = data
	return stream


# ---------------------------------------------------------------- save

func save_game() -> void:
	if hero == null:
		return
	var data := {
		"version": 1,
		"hero": hero.to_dict(),
		"floor_index": floor_index,
		"steps_done": steps_done,
		"potions": potions,
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data))


func load_game() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
	if typeof(parsed) != TYPE_DICTIONARY:
		return false
	hero = Unit.from_dict(parsed.get("hero", {}))
	floor_index = clampi(parsed.get("floor_index", 0), 0, FLOOR_COUNT - 1)
	steps_done = clampi(parsed.get("steps_done", 0), 0, _floor_size() - 1)
	potions = maxi(0, parsed.get("potions", STARTING_POTIONS))
	monster = null
	fighting_boss = false
	log_lines = ["Bem-vindo de volta, %s." % hero.unit_name]
	return true


func _delete_save() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))


# ---------------------------------------------------------------- UI helpers

func _set_background(path: String, brightness: float) -> void:
	if ResourceLoader.exists(path):
		background_rect.texture = load(path)
		background_rect.modulate = Color(brightness, brightness, brightness)
	else:
		background_rect.texture = null


# Shows an image centered at the given height. Returns false when the file
# is missing so callers can fall back to an emoji.
func _add_sprite(path: String, height: int) -> bool:
	if path == "" or not ResourceLoader.exists(path):
		return false
	var rect := TextureRect.new()
	rect.texture = load(path)
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rect.custom_minimum_size = Vector2(0, height)
	content_box.add_child(rect)
	return true


func _push_log(line: String) -> void:
	log_lines.append(line)
	if log_lines.size() > 6:
		log_lines = log_lines.slice(log_lines.size() - 6)


func _add_label(text: String, font_size: int, centered: bool) -> Label:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if centered else HORIZONTAL_ALIGNMENT_LEFT
	label.add_theme_font_size_override("font_size", font_size)
	content_box.add_child(label)
	return label


func _add_button(text: String, action: Callable, enabled: bool = true) -> Button:
	var button := Button.new()
	button.text = text
	button.disabled = not enabled
	button.custom_minimum_size = Vector2(0, 66)
	button.add_theme_font_size_override("font_size", 34)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.16, 0.13, 0.28)
	normal.corner_radius_top_left = 16
	normal.corner_radius_top_right = 16
	normal.corner_radius_bottom_left = 16
	normal.corner_radius_bottom_right = 16
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color(0.25, 0.2, 0.42)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", hover)
	button.pressed.connect(action)
	button_box.add_child(button)
	return button


func _add_bar(value: int, maximum: int, color: Color) -> void:
	var bar := ProgressBar.new()
	bar.min_value = 0
	bar.max_value = maximum
	bar.value = value
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(0, 24)
	bar.modulate = color
	content_box.add_child(bar)


func _add_spacer(height: int) -> void:
	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, height)
	content_box.add_child(spacer)


func _add_hero_status() -> void:
	_add_label("%s — nível %d   ⭐ %d/%d XP   🪙 %d" % [
		hero.unit_name, hero.level, hero.experience, hero.experience_to_next_level(), hero.gold], 30, true)
	_add_bar(hero.hit_points, hero.max_hit_points, Color(0.35, 0.8, 0.4))
	_add_label("HP %d/%d" % [hero.hit_points, hero.max_hit_points], 26, true)
	_add_bar(hero.magic_points, hero.max_magic_points, Color(0.35, 0.55, 0.95))
	_add_label("MP %d/%d" % [hero.magic_points, hero.max_magic_points], 26, true)
	_add_label("For %d · Vit %d · Des %d · Esp %d · Mag %d" % [
		hero.strength, hero.vitality, hero.dexterity, hero.spirit, hero.magic], 26, true)


func _add_log() -> void:
	# Fixed-height box: buttons below never move, whatever the log says.
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(0, 150)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0, 0, 0, 0.55)
	style.corner_radius_top_left = 12
	style.corner_radius_top_right = 12
	style.corner_radius_bottom_left = 12
	style.corner_radius_bottom_right = 12
	style.content_margin_left = 16
	style.content_margin_right = 16
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	panel.add_theme_stylebox_override("panel", style)
	var label := Label.new()
	label.text = "\n".join(log_lines.slice(maxi(0, log_lines.size() - 4)))
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.clip_text = true
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	label.add_theme_font_size_override("font_size", 26)
	panel.add_child(label)
	content_box.add_child(panel)
