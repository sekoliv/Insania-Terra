extends SceneTree
## Testes do núcleo + simulação de balanceamento da Fase 1.
## Rodar: godot --headless --path . --script tests/run_tests.gd

var failures := 0


func check(condition: bool, label: String) -> void:
	if condition:
		print("  ok  ", label)
	else:
		failures += 1
		printerr("FALHOU ", label)


func _init() -> void:
	print("== Testes do núcleo ==")
	var rng := RandomNumberGenerator.new()
	rng.seed = 20111004

	var hero := Unit.new("Herói")
	check(hero.dexterity == 10, "destreza do herói é atribuída (bug de 2011 corrigido)")
	check(hero.max_hit_points == 100 and hero.hit_points == 100, "HP inicial 100/100")
	check(hero.defense == 5, "defesa = destreza/2")
	check(hero.min_attack == 5 and hero.max_attack == 10, "ataque 5-10 como no original")

	var slime := Monsters.create("Slime", 0)
	var hp_before := slime.hit_points
	var hit := hero.attack(slime, rng)
	check(slime.hit_points == hp_before - hit["damage"], "log/dano bate com o HP real do alvo")
	check(hit["damage"] >= 1, "dano mínimo 1")

	var weak := Unit.new("Fraco", 2, 2, 2, 2, 2, 2)
	var damage := hero.take_damage(weak.roll_attack(rng))
	check(damage == 1, "golpe fraco contra defesa alta cai no mínimo 1")
	hero.full_heal()

	var levels := hero.gain_experience(25)
	check(levels == 1 and hero.level == 2, "25 XP sobe para o nível 2")
	check(hero.max_hit_points == 120, "level up recalcula HP máximo")

	var restored := Unit.from_dict(hero.to_dict())
	check(restored.level == hero.level and restored.hit_points == hero.hit_points, "save/load via dicionário preserva o herói")

	var dog_floor1 := Monsters.create("Dog", 0)
	var dog_floor3 := Monsters.create("Dog", 2)
	check(dog_floor3.strength > dog_floor1.strength and dog_floor3.max_hit_points > dog_floor1.max_hit_points,
		"monstros escalam por andar")

	var dungeon := Dungeon.new(3)
	check(dungeon.floors[0].size == 9 and dungeon.floors[1].size == 16 and dungeon.floors[2].size == 25,
		"andares 9/16/25 casas como no original")

	var boss := Monsters.create_boss()
	check(boss.unit_name == "Guardião da Saída" and boss.max_hit_points == 80, "chefe Guardião da Saída com 80 HP")
	var mp_before := hero.magic_points
	var skill_hit := hero.cast_skill(boss, rng)
	check(not skill_hit.is_empty() and hero.magic_points == mp_before - Unit.SKILL_MAGIC_COST,
		"habilidade consome MP e causa dano")
	hero.magic_points = 0
	check(hero.cast_skill(boss, rng).is_empty(), "sem MP, habilidade não sai")

	print("")
	print("== Simulação de balanceamento (10.000 lutas por monstro, herói nível 1) ==")
	for floor_index in 3:
		for monster_name in Monsters.names():
			var wins := 0
			var hp_lost := 0.0
			var rounds_total := 0.0
			for i in 10000:
				var sim_hero := Unit.new("Herói")
				var monster := Monsters.create(monster_name, floor_index)
				var result := sim_hero.fight_auto(monster, rng)
				if sim_hero.is_alive():
					wins += 1
				hp_lost += 100 - sim_hero.hit_points
				rounds_total += result["rounds"]
			print("Andar %d  %-6s vitória %5.1f%%  HP perdido médio %5.1f  rodadas médias %.1f" % [
				floor_index + 1, monster_name, wins / 100.0, hp_lost / 10000.0, rounds_total / 10000.0])

	print("")
	print("== Simulação da dungeon completa (10.000 descidas, 2 poções de +40 entre andares) ==")
	var survivals := 0
	var final_hp := 0.0
	var final_level := 0.0
	for i in 10000:
		var sim_hero := Unit.new("Herói")
		var potions := 2
		for dungeon_floor in Dungeon.new(3).floors:
			if not sim_hero.is_alive():
				break
			dungeon_floor.process(sim_hero, rng)
			while potions > 0 and sim_hero.is_alive() and sim_hero.hit_points < 60:
				sim_hero.heal(40)
				potions -= 1
		if sim_hero.is_alive():
			survivals += 1
		final_hp += sim_hero.hit_points
		final_level += sim_hero.level
	print("Sobrevivência %.1f%%  HP final médio %.1f  nível final médio %.2f" % [
		survivals / 100.0, final_hp / 10000.0, final_level / 10000.0])

	print("")
	if failures == 0:
		print("Todos os testes passaram.")
	else:
		printerr("%d teste(s) falharam." % failures)
	quit(1 if failures > 0 else 0)
