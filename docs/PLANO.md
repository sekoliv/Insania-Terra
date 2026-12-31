# Plano para reviver o Insania-Terra

> Objetivo: transformar o protótipo Android de 2011 (sekoliv/Insania-Terra) em um game mobile simples, jogável de ponta a ponta e publicável — aprendendo o pipeline completo, do conceito ao lançamento, sem cair em escopo infinito.

## A ideia em uma frase

Um RPG de dungeon curto e direto: você cria um herói, desce andares cada vez mais perigosos, enfrenta monstros em combates por turno rápidos, ganha XP e itens, e tenta chegar ao chefe do último andar antes de ficar sem HP.

O que se mantém do original: herói com força/vitalidade/destreza/espírito/magia, HP/MP, monstros Slime/Rat/Bug/Dog/Cat, andares com chance de encontro, log de batalha e a sensação de protótipo feito à mão — agora com acabamento.

O que sai do original: login com usuário/senha, save em caminho fixo de Windows, combate 100% automático sem decisão do jogador e os bugs conhecidos (destreza não atribuída, log com dano sorteado de novo, luta duplicada no encontro).

## Decisão de stack (a primeira escolha)

| Opção | Prós | Contras | Ideal se… |
|---|---|---|---|
| **Godot 4** (recomendado) | Grátis, ótimo para 2D, exporta Android/iOS, aprende pipeline de game de verdade (cenas, sinais, animação, áudio) | GDScript é linguagem nova; export iOS exige Mac/Xcode | o objetivo é aprender a fazer jogos e publicar |
| Flutter + Flame | Um código para Android/iOS, UI de menus/perfil muito fácil, Dart é familiar para quem vem de Java | Menos “motor de jogo”, animação/partículas mais trabalhosas | o objetivo é lançar rápido um RPG de menus |
| Unity | Padrão da indústria, C#, muitos tutoriais | Pesado para um jogo simples, licenciamento/termos para acompanhar | você quer mirar mercado de trabalho em games |

Recomendação: **Godot 4**, porque o seu interesse declarado é aprender o pipeline criativo até o lançamento — e o Insania-Terra é pequeno o bastante para você dominar cada etapa sem se perder na engine.

## Escopo do MVP (versão 1.0 publicável)

Entra:
- Criar herói (nome) e tela de perfil com HP/MP e atributos.
- Dungeon com 3 andares + chefe final; cada andar é uma grade/mapa simples para avançar casas, com chance de encontro.
- Combate por turno com escolha: atacar, habilidade (custa MP), usar poção, fugir. Modo automático opcional, como homenagem ao original.
- Os 5 monstros originais com atributos próprios + 1 chefe.
- XP, level up (+2 nos atributos, como no original, mas recalculando HP/MP), ouro e poções como loot.
- Save local automático (continuar de onde parou), tela de vitória/derrota e recomeçar.
- Som simples (ataque, dano, vitória), vibração leve no dano e arte 2D consistente (sprites livres, ex. Kenney, com crédito).

Não entra na 1.0: multiplayer, conta/login, loja/monetização, inventário complexo, crafting, história longa, rankings online. Tudo isso é “depois que publicar”.

## Fases e marcos

### Fase 0 — Preservar e arrumar a casa (1 sessão)
- Criar tag/branch `legacy-2011` com o código original intacto.
- Novo projeto na branch principal, README contando a história do jogo, `.gitignore` de verdade (nada de `bin/`/`gen/`).
- Pronto quando: o original está preservado e o repositório novo abre limpo.

### Fase 1 — Núcleo do jogo sem tela (1–2 sessões)
- Portar `Unit`, `Floor` e `Dungeon` corrigindo os bugs: destreza aplicada, dano usa a defesa do alvo, dano mínimo 1, log registra o dano real, encontro luta uma vez só, monstros nascem com HP cheio.
- Testes/simulação de balanceamento: rodar 1.000 lutas simuladas e conferir se o herói nível 1 vence Slime/Rat, sofre com Dog/Cat e precisa curar entre andares.
- Pronto quando: a simulação mostra progressão justa sem tocar na interface.

### Fase 2 — Loop jogável (2–4 sessões)
- Telas: início → criar herói → dungeon (andar atual, casas restantes) → batalha → resultado/loot → próximo andar ou chefe.
- Perfil com HP/MP, curar com poção, fugir, game over e vitória.
- Save local a cada ação importante.
- Pronto quando: uma pessoa joga do início ao chefe sem ajuda e sem travar.

### Fase 3 — Conteúdo e polimento (2–3 sessões)
- Balancear os 3 andares e o chefe, nomes/descrições dos monstros, ícone do app, telas com identidade visual simples e consistente.
- Áudio, animações curtas de ataque/dano, acessibilidade básica (texto legível, botões grandes).
- Pronto quando: parece um jogo, não um formulário — e roda bem no seu iPhone.

### Fase 4 — Pipeline de publicação (2 sessões + prazos das lojas)
- Android: conta Google Play Console, build assinado (AAB), teste interno, ficha da loja, política de privacidade, classificação etária.
- iOS: Apple Developer, TestFlight, ficha na App Store, capturas de tela.
- Pronto quando: você instala a versão de teste vinda das lojas, não só do cabo/USB.

### Fase 5 — Lançamento e aprendizado (contínuo, leve)
- Publicar como jogo gratuito sem anúncios na 1.0 (o objetivo é o pipeline, não receita).
- Coletar feedback de 5–10 pessoas, corrigir o que travar, lançar 1.0.1.
- Só depois decidir: mais andares, itens equipáveis (o `Item.java` finalmente ganha vida), classes de herói ou monetização.

Ritmo sugerido: 2 sessões curtas por semana colocam o MVP jogável em cerca de 4–6 semanas, sem virar um segundo emprego.

## Riscos e como evitar

- **Escopo crescer**: qualquer ideia nova vai para uma lista “pós-1.0”, não para o código.
- **Arte travar o projeto**: usar assets livres consistentes desde o início; arte própria é fase posterior.
- **Balanceamento no escuro**: simulação automática antes de ajustar “no feeling”.
- **Burocracia das lojas no fim**: criar as contas de desenvolvedor já na Fase 2, em paralelo.

## Primeira sessão prática

1. Escolher a stack (Godot 4, salvo preferência sua).
2. Preservar o legado (`legacy-2011`) e criar a estrutura nova do projeto.
3. Portar o núcleo (`Unit`/`Floor`/`Dungeon`) com os bugs corrigidos e uma simulação de lutas rodando.
