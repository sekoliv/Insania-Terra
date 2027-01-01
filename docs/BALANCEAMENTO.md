# Balanceamento — Fase 1

Simulação rodada em 1º de janeiro de 2027 com o Godot 4.3 headless
(`tests/run_tests.gd`, semente fixa): 10.000 lutas por monstro, herói nível 1
(atributos 10, HP 100, ataque 5–10, defesa 5), combate automático.

Decisão do Diego: **escalar os monstros por andar**. Os cinco monstros de 2011
mantêm a identidade, mas com atributos na escala do herói; cada andar além do
primeiro soma +2 força, +1 vitalidade, +1 destreza, +1 espírito e +1 magia.
A defesa passou a ser destreza/2 (truncado) — com defesa = destreza, o herói
anulava qualquer monstro e todo golpe caía no dano mínimo de 1.

| Andar | Monstro | Vitória do herói | HP perdido (média) | Rodadas (média) |
|---|---|---|---|---|
| 1 | Slime | 100% | 3,2 | 3,5 |
| 1 | Rat | 100% | 8,6 | 4,9 |
| 1 | Bug | 100% | 7,8 | 5,9 |
| 1 | Dog | 100% | 16,4 | 7,1 |
| 1 | Cat | 100% | 11,4 | 6,2 |
| 2 | Slime | 100% | 10,7 | 5,9 |
| 2 | Rat | 100% | 21,4 | 7,1 |
| 2 | Bug | 100% | 18,0 | 7,7 |
| 2 | Dog | 100% | 43,7 | 11,9 |
| 2 | Cat | 100% | 28,2 | 9,1 |
| 3 | Slime | 100% | 23,6 | 7,7 |
| 3 | Rat | 100% | 54,6 | 11,9 |
| 3 | Bug | 100% | 42,4 | 11,6 |
| 3 | Dog | 96,0% | 75,3 | 14,7 |
| 3 | Cat | 97,3% | 72,2 | 15,4 |

Dungeon completa (3 andares, 20% de encontro, 10.000 descidas em modo
automático, 2 poções de +40 usadas entre andares quando o HP cai abaixo de
60): **74,3% de sobrevivência**, HP final médio 57,2 e nível final médio
3,72. Como o jogador de verdade terá habilidade, poção durante a luta e
fuga, o modo automático é o piso de dificuldade — um bom ponto de partida.
