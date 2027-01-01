class_name DungeonFloor
extends RefCounted
## Um andar da dungeon, portado do Floor.java de 2011.
##
## Correções: cada encontro cria um monstro novo com HP cheio (o Java reusava
## os mesmos objetos já feridos) e a luta acontece uma vez só (o Java chamava
## `hero.fight(...)` duas vezes e descartava o primeiro resultado).

var floor_index: int  # 0 = primeiro andar
var size: int  # casas a atravessar
var encounter_rate: float  # 0.0 a 1.0


func _init(p_floor_index: int, p_size: int, p_encounter_rate: float = 0.2) -> void:
	floor_index = p_floor_index
	size = p_size
	encounter_rate = p_encounter_rate


## Atravessa o andar inteiro em modo automático e devolve o resumo + log.
## Na Fase 2, a tela vai chamar encontro a encontro; o núcleo já suporta isso
## via `Monsters.random_monster()` + `Unit.fight_auto()`.
func process(hero: Unit, rng: RandomNumberGenerator) -> Dictionary:
	var log_lines: Array[String] = ["— Andar %d —" % (floor_index + 1)]
	var encounters := 0
	var experience_gained := 0
	var gold_gained := 0
	for step in size:
		if not hero.is_alive():
			break
		if rng.randf() >= encounter_rate:
			continue
		encounters += 1
		var monster := Monsters.random_monster(rng, floor_index)
		var result := hero.fight_auto(monster, rng)
		log_lines.append_array(result["log"])
		if hero.is_alive():
			var xp := Monsters.experience_reward(floor_index)
			var gold := Monsters.gold_reward(rng, floor_index)
			experience_gained += xp
			gold_gained += gold
			hero.gold += gold
			var levels := hero.gain_experience(xp)
			log_lines.append("+%d XP, +%d de ouro." % [xp, gold])
			if levels > 0:
				log_lines.append("%s subiu para o nível %d!" % [hero.unit_name, hero.level])
	return {
		"floor": floor_index + 1,
		"encounters": encounters,
		"experience_gained": experience_gained,
		"gold_gained": gold_gained,
		"hero_alive": hero.is_alive(),
		"hero_hit_points": hero.hit_points,
		"log": log_lines,
	}
