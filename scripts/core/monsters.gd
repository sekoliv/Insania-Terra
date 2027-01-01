class_name Monsters
extends RefCounted
## The five original 2011 monsters, with scaled numbers (Phase 1 decision).
##
## In the original they had strength 2-3 against a hero with attributes of 10: with the
## fixed formula, every hit of theirs fell to the minimum damage of 1 and the hero
## won 100% of the fights. Here each monster keeps its 2011 identity
## (Bug is the tank, Dog is the strongest, Cat is the agile/magic one), but with
## attributes on the hero's scale — and each floor adds a step.

# name -> [strength, vitality, dexterity, spirit, magic] on the 1st floor
const BASE_STATS := {
	"Slime": [7, 2, 3, 2, 2],
	"Rat": [9, 2, 6, 2, 2],
	"Bug": [8, 3, 4, 2, 2],
	"Dog": [10, 3, 7, 2, 2],
	"Cat": [9, 2, 8, 4, 3],
}

# What each floor beyond the first adds: [str, vit, dex, spi, mag]
const PER_FLOOR_BONUS := [2, 1, 1, 1, 1]


static func names() -> Array:
	return BASE_STATS.keys()


## Creates a fresh monster (full HP) for the given floor (0 = first floor).
static func create(monster_name: String, floor_index: int = 0) -> Unit:
	var base: Array = BASE_STATS[monster_name]
	var stats: Array[int] = []
	for i in base.size():
		stats.append(base[i] + PER_FLOOR_BONUS[i] * floor_index)
	return Unit.new(monster_name, stats[0], stats[1], stats[2], stats[3], stats[4], 2 + floor_index)


static func random_monster(rng: RandomNumberGenerator, floor_index: int = 0) -> Unit:
	var options := names()
	return create(options[rng.randi_range(0, options.size() - 1)], floor_index)


## The boss after the 3rd floor: an ancestral Dog guarding the exit.
static func create_boss() -> Unit:
	return Unit.new("Guardião da Saída", 16, 8, 8, 8, 8, 5)


## XP awarded for defeating a monster on this floor.
static func experience_reward(floor_index: int) -> int:
	return 12 + 6 * floor_index


## Gold awarded for defeating a monster on this floor.
static func gold_reward(rng: RandomNumberGenerator, floor_index: int) -> int:
	return rng.randi_range(3, 8) + 4 * floor_index
