class_name Unit
extends RefCounted
## Character/monster core, ported from the 2011 Unit.java.
##
## Fixes compared to the original:
## - dexterity is actually assigned now (the Java code forgot `this.dexterity`);
## - damage uses the target's defense, not the attacker's, with a minimum of 1;
## - the log records the damage that actually happened (Java rolled it again);
## - leveling up recalculates max HP/MP.
##
## Balance tweak (Phase 1): defense = dexterity / 2, truncated.
## With defense = dexterity, the hero (dexterity 10) nullified every monster.

const HERO_INITIAL_STRENGTH := 10
const HERO_INITIAL_VITALITY := 10
const HERO_INITIAL_DEXTERITY := 10
const HERO_INITIAL_SPIRIT := 10
const HERO_INITIAL_MAGIC := 10
const HERO_INITIAL_LEVEL := 1
const LEVEL_UP_BONUS := 2

var unit_name: String
var level: int
var strength: int
var vitality: int
var dexterity: int
var spirit: int
var magic: int

var experience: int = 0
var gold: int = 0

# Derived attributes
var min_attack: int
var max_attack: int
var max_hit_points: int
var max_magic_points: int
var defense: int
var magic_attack: int
var magic_defense: int

# Current state
var hit_points: int
var magic_points: int


func _init(
		p_name: String,
		p_strength: int = HERO_INITIAL_STRENGTH,
		p_vitality: int = HERO_INITIAL_VITALITY,
		p_dexterity: int = HERO_INITIAL_DEXTERITY,
		p_spirit: int = HERO_INITIAL_SPIRIT,
		p_magic: int = HERO_INITIAL_MAGIC,
		p_level: int = HERO_INITIAL_LEVEL) -> void:
	unit_name = p_name
	strength = p_strength
	vitality = p_vitality
	dexterity = p_dexterity
	spirit = p_spirit
	magic = p_magic
	level = p_level
	calculate_attributes()
	full_heal()


func calculate_attributes() -> void:
	min_attack = int(round(strength * 0.5))
	max_attack = strength
	max_hit_points = vitality * 10
	defense = int(dexterity * 0.5)
	magic_attack = magic * 3
	magic_defense = spirit
	max_magic_points = magic * 10
	hit_points = mini(hit_points, max_hit_points)
	magic_points = mini(magic_points, max_magic_points)


func full_heal() -> void:
	hit_points = max_hit_points
	magic_points = max_magic_points


func heal(amount: int) -> int:
	var before := hit_points
	hit_points = mini(max_hit_points, hit_points + amount)
	return hit_points - before


func is_alive() -> bool:
	return hit_points > 0


func experience_to_next_level() -> int:
	return 25 * level


## Gains XP and levels up as many times as it fits. Returns levels gained.
func gain_experience(amount: int) -> int:
	experience += amount
	var levels_gained := 0
	while experience >= experience_to_next_level():
		experience -= experience_to_next_level()
		level_up()
		levels_gained += 1
	return levels_gained


func level_up() -> void:
	level += 1
	strength += LEVEL_UP_BONUS
	vitality += LEVEL_UP_BONUS
	dexterity += LEVEL_UP_BONUS
	spirit += LEVEL_UP_BONUS
	magic += LEVEL_UP_BONUS
	calculate_attributes()
	# Subir de nível devolve um fôlego, sem curar tudo.
	heal(20)
	magic_points = mini(max_magic_points, magic_points + 20)


## Rolled raw damage, before the target's defense.
func roll_attack(rng: RandomNumberGenerator) -> int:
	return rng.randi_range(min_attack, max_attack)


## Takes raw damage, applies own defense and returns the real damage.
func take_damage(raw_damage: int) -> int:
	var damage := maxi(1, raw_damage - defense)
	hit_points = maxi(0, hit_points - damage)
	return damage


## A physical attack against the target. Returns what happened, for UI/log.
func attack(target: Unit, rng: RandomNumberGenerator) -> Dictionary:
	var raw := roll_attack(rng)
	var damage := target.take_damage(raw)
	return {
		"attacker": unit_name,
		"defender": target.unit_name,
		"raw_damage": raw,
		"damage": damage,
		"defender_hit_points": target.hit_points,
		"defender_max_hit_points": target.max_hit_points,
	}


const SKILL_MAGIC_COST := 15


## Magic skill: damage between magic and 2x magic, reduced by the target's
## magic defense. Returns {} if there is not enough MP.
func cast_skill(target: Unit, rng: RandomNumberGenerator) -> Dictionary:
	if magic_points < SKILL_MAGIC_COST:
		return {}
	magic_points -= SKILL_MAGIC_COST
	var raw := rng.randi_range(magic, magic * 2)
	var damage := maxi(1, raw - target.magic_defense)
	target.hit_points = maxi(0, target.hit_points - damage)
	return {
		"attacker": unit_name,
		"defender": target.unit_name,
		"raw_damage": raw,
		"damage": damage,
		"defender_hit_points": target.hit_points,
		"defender_max_hit_points": target.max_hit_points,
		"magic_cost": SKILL_MAGIC_COST,
	}


## Auto combat until someone falls, like the original — but with a faithful log.
func fight_auto(target: Unit, rng: RandomNumberGenerator, max_rounds: int = 100) -> Dictionary:
	var log_lines: Array[String] = ["Luta contra: %s" % target.unit_name]
	var rounds := 0
	while is_alive() and target.is_alive() and rounds < max_rounds:
		rounds += 1
		var hit := attack(target, rng)
		log_lines.append("%s causa %d de dano em %s." % [unit_name, hit["damage"], target.unit_name])
		if not target.is_alive():
			break
		var counter := target.attack(self, rng)
		log_lines.append("%s causa %d de dano em %s." % [target.unit_name, counter["damage"], unit_name])
	if not target.is_alive():
		log_lines.append("%s foi derrotado." % target.unit_name)
	if not is_alive():
		log_lines.append("%s caiu." % unit_name)
	return {
		"winner": unit_name if is_alive() and not target.is_alive() else (target.unit_name if target.is_alive() and not is_alive() else ""),
		"rounds": rounds,
		"log": log_lines,
	}


func to_dict() -> Dictionary:
	return {
		"name": unit_name,
		"level": level,
		"strength": strength,
		"vitality": vitality,
		"dexterity": dexterity,
		"spirit": spirit,
		"magic": magic,
		"experience": experience,
		"gold": gold,
		"hit_points": hit_points,
		"magic_points": magic_points,
	}


static func from_dict(data: Dictionary) -> Unit:
	var unit := Unit.new(
		data.get("name", "Herói"),
		data.get("strength", HERO_INITIAL_STRENGTH),
		data.get("vitality", HERO_INITIAL_VITALITY),
		data.get("dexterity", HERO_INITIAL_DEXTERITY),
		data.get("spirit", HERO_INITIAL_SPIRIT),
		data.get("magic", HERO_INITIAL_MAGIC),
		data.get("level", HERO_INITIAL_LEVEL))
	unit.experience = data.get("experience", 0)
	unit.gold = data.get("gold", 0)
	unit.hit_points = clampi(data.get("hit_points", unit.max_hit_points), 0, unit.max_hit_points)
	unit.magic_points = clampi(data.get("magic_points", unit.max_magic_points), 0, unit.max_magic_points)
	return unit
