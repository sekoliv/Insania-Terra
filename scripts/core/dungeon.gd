class_name Dungeon
extends RefCounted
## The whole dungeon, ported from the 2011 Dungeon.java.
## Floors grow like the original: sizes 9, 16, 25, ... ((3+i)^2 tiles).

var floors: Array[DungeonFloor] = []


func _init(floor_count: int = 3, encounter_rate: float = 0.2) -> void:
	for i in floor_count:
		floors.append(DungeonFloor.new(i, (3 + i) * (3 + i), encounter_rate))


## Runs through every floor in auto mode and returns the summary + log.
func process_all(hero: Unit, rng: RandomNumberGenerator) -> Dictionary:
	var log_lines: Array[String] = []
	var encounters := 0
	var experience_gained := 0
	var gold_gained := 0
	var floors_cleared := 0
	for dungeon_floor in floors:
		if not hero.is_alive():
			break
		var result := dungeon_floor.process(hero, rng)
		log_lines.append_array(result["log"])
		encounters += result["encounters"]
		experience_gained += result["experience_gained"]
		gold_gained += result["gold_gained"]
		if hero.is_alive():
			floors_cleared += 1
	return {
		"floors_cleared": floors_cleared,
		"encounters": encounters,
		"experience_gained": experience_gained,
		"gold_gained": gold_gained,
		"hero_alive": hero.is_alive(),
		"hero_hit_points": hero.hit_points,
		"hero_level": hero.level,
		"log": log_lines,
	}
