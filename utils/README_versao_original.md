# COVEIRO: Turno da Noite
*Arena roguelite (gênero "survivors") em Godot 4.7*

Você é o coveiro e os mortos estão levantando. Sua espingarda de sal **mira sozinha**: seu trabalho
é se movimentar, pegar as gemas de XP e escolher melhorias. Aguente **5 minutos** e derrote o **Ceifador**.

**Controles:** WASD/setas andam · Espaço/Shift/botão direito dão dash (invencível) · 1/2/3 escolhem melhoria · Esc/P pausa

## Requisitos do professor
| Requisito | Onde |
|---|---|
| **CharacterBody2D** | `cenas/jogador.tscn` (aceleração, dash com i-frames, empurrão) e todos os inimigos |
| **Camera2D** | filha do Jogador: suavização, tremor de tela e limites calculados a partir do TileMap (`arena.gd`) |
| **TileMap** (TileMapLayer) | `cenas/arena.tscn`: camadas `Chao`, `Caminho` e `Muro` |
| **Física** | o muro tem colisão (camada "mundo"), lápides e árvores são StaticBody2D, os inimigos colidem entre si |
| **Auto TileSet** | `tileset/tileset.tres`: Terrain Set *Match Corners and Sides*, terrenos **Muro** e **Caminho** (47 peças cada). Pinte pela aba TileMap → Terrains |
| Inimigo com **HurtBox/HitBox** | `scripts/componentes/hitbox.gd` e `hurtbox.gd`. Todo inimigo tem as duas; os projéteis, as velas e a poça são HitBox; o jogador tem HurtBox |

## Padrões de design de jogos usados
- **Loop principal (core loop):** matar → XP → level up → escolher 1 de 3 → ficar mais forte → enfrentar mais inimigos.
- **Curva de dificuldade:** a vida dos inimigos sobe em degraus a cada minuto e o intervalo de spawn cai de 1,0 s para 0,18 s (`diretor.gd`).
- **Ritmo (pacing):** hordas em momentos fixos (45 s, 2:00, 3:20, 4:20), elites e o chefe aos 5:00.
- **Telegraphing:** marca no chão antes de um inimigo nascer, o esqueleto treme e fica vermelho antes de jogar o osso, e o chefe mostra uma linha vermelha antes da investida e brilha antes da rajada.
- **Chefe com padrões e fases:** ciclo investida/rajada/invocação; abaixo de 50% de vida ele fica furioso e acelera.
- **Game feel ("juice"):** hitstop, tremor de tela, flash branco, números de dano, partículas, rastro do dash, squash & stretch, o tom do som de XP subindo em sequência e o "pulinho" das gemas antes de serem puxadas.
- **Risco × recompensa:** as gemas caem onde os inimigos morreram, então para crescer você precisa se aproximar.
- **Meta-progressão simples:** recorde de abates salvo em `user://recorde.cfg`.

## Padrões de código
- **Componentes:** HitBox/HurtBox reutilizáveis em qualquer entidade.
- **Herança:** `Inimigo` é a base; `morcego`, `esqueleto` e `ceifador` só sobrescrevem `_velocidade_desejada()`.
- **Máquina de estados:** esqueleto e Ceifador (`enum Estado`).
- **Orientado a dados:** cada melhoria é um `Resource` (`dados/melhorias/*.tres`). Para criar uma nova, basta duplicar o arquivo.
- **Event bus:** o autoload `Jogo` emite sinais globais (`tremer`, `chefe_apareceu`, `mensagem`).

## Camadas de colisão
1 mundo · 2 jogador · 3 inimigo · 4 ataque_jogador · 5 ataque_inimigo · 6 coletável

## Trocar a arte
1. Gere as imagens com `PROMPTS_NANO_BANANA.md`.
2. Salve em `arte/bruto/` (ex.: `arte/bruto/zumbi.png`).
3. Rode `./ferramentas/construir.sh` (tira o fundo verde, redimensiona e refaz o tileset).

Para mudar o mapa: edite no editor, ou edite o mapa em texto em `ferramentas/montar_arena.gd` e rode
`./ferramentas/construir.sh --refazer-arena`. Esse comando **sobrescreve** a arena.
