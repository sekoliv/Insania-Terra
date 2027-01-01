class_name Monsters
extends RefCounted
## Os cinco monstros originais de 2011, com números escalados (decisão da Fase 1).
##
## No original eles tinham força 2–3 contra um herói de atributos 10: com a
## fórmula corrigida, todo golpe deles caía no dano mínimo de 1 e o herói
## vencia 100% das lutas. Aqui cada monstro mantém a identidade de 2011
## (Bug é o tanque, Dog é o mais forte, Cat é o ágil/mágico), mas com
## atributos na mesma escala do herói — e cada andar soma um degrau.

# nome -> [força, vitalidade, destreza, espírito, magia] no 1º andar
const BASE_STATS := {
	"Slime": [7, 2, 3, 2, 2],
	"Rat": [9, 2, 6, 2, 2],
	"Bug": [8, 3, 4, 2, 2],
	"Dog": [10, 3, 7, 2, 2],
	"Cat": [9, 2, 8, 4, 3],
}

# Quanto cada andar além do primeiro adiciona: [for, vit, des, esp, mag]
const PER_FLOOR_BONUS := [2, 1, 1, 1, 1]


static func names() -> Array:
	return BASE_STATS.keys()


## Cria um monstro novo (HP cheio) para o andar dado (0 = primeiro andar).
static func create(monster_name: String, floor_index: int = 0) -> Unit:
	var base: Array = BASE_STATS[monster_name]
	var stats: Array[int] = []
	for i in base.size():
		stats.append(base[i] + PER_FLOOR_BONUS[i] * floor_index)
	return Unit.new(monster_name, stats[0], stats[1], stats[2], stats[3], stats[4], 2 + floor_index)


static func random_monster(rng: RandomNumberGenerator, floor_index: int = 0) -> Unit:
	var options := names()
	return create(options[rng.randi_range(0, options.size() - 1)], floor_index)


## O chefe depois do 3º andar: um Dog ancestral guardando a saída.
static func create_boss() -> Unit:
	return Unit.new("Guardião da Saída", 16, 8, 8, 8, 8, 5)


## XP concedido ao derrotar um monstro neste andar.
static func experience_reward(floor_index: int) -> int:
	return 12 + 6 * floor_index


## Ouro concedido ao derrotar um monstro neste andar.
static func gold_reward(rng: RandomNumberGenerator, floor_index: int) -> int:
	return rng.randi_range(3, 8) + 4 * floor_index
