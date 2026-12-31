# Insania-Terra

Um RPG de dungeon curto para celular: crie um herói, desça andares cada vez
mais perigosos, enfrente monstros em combates por turno rápidos, ganhe XP e
itens — e tente chegar ao chefe do último andar antes de ficar sem HP.

## História

Este projeto nasceu em **2011** como um protótipo Android (Eclipse/ADT,
SDK 7), com herói de cinco atributos (força, vitalidade, destreza, espírito
e magia), monstros como Slime, Rat, Bug, Dog e Cat, e uma dungeon de andares
com chance de encontro. O código original está preservado, intacto, na
branch [`legacy-2011`](../../tree/legacy-2011).

Em 2026 o jogo renasce em **Godot 4**, mantendo a ideia original e corrigindo
os bugs da época, com o objetivo de ir até o fim do pipeline: publicar nas
lojas.

## Estrutura

- `scenes/` — cenas do Godot (telas e batalha)
- `scripts/` — código GDScript; `scripts/core/` guarda as regras do jogo
  (herói, monstros, dungeon) separadas da interface
- `assets/` — arte, áudio e fontes
- `tests/` — testes e simulação de balanceamento
- `docs/` — plano de revival e decisões de design

## Como rodar

1. Instale o [Godot 4](https://godotengine.org/download) (versão padrão, não .NET).
2. Abra o Godot, clique em **Import** e selecione o `project.godot` desta pasta.
3. Aperte **F5** (Play).

## Roadmap

Veja [docs/PLANO.md](docs/PLANO.md). Resumo: núcleo do jogo testável →
loop jogável → conteúdo e polimento → teste interno nas lojas → lançamento.
