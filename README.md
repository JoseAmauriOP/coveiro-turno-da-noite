# COVEIRO: Turno da Noite (Trabalho Final)
*Arena roguelite (gênero "survivors") em Godot 4.7. Equipe: José Amauri Patrício e NOME_DO_COLEGA*

Você é o coveiro e os mortos estão levantando. Suas armas **miram sozinhas**: seu trabalho
é se movimentar, pegar as gemas de XP e escolher melhorias. Aguente **5 minutos** e derrote o **Ceifador**.

**Controles:** WASD/setas andam · Espaço/Shift/botão direito dão dash (invencível) · 1/2/3 escolhem melhoria · Esc/P pausa

## Pastas
| Pasta | O que tem |
|---|---|
| `jogo/` | O projeto Godot. É a pasta que se abre no Godot (Importar → `jogo/project.godot`) |
| `docs/` | GDD, prompts usados para gerar a arte e notas |
| `arte_bruta/` | Imagens originais geradas no Nano Banana (inclui as folhas de animação) |
| `utils/` | Scripts que geraram a arte processada, o tileset e a arena (só como registro) |

## Divisão da equipe
Cada um apresenta e explica a sua parte.

| Área | Responsável | Arquivos |
|---|---|---|
| **Jogabilidade**: jogador, armas, melhorias, inimigos, Ceifador, diretor de ondas, colisões, animações dos personagens | José Amauri Patrício | `scripts/jogador.gd`, `scripts/armas/`, `scripts/inimigos/`, `scripts/diretor.gd`, `scripts/gema.gd`, `scripts/melhoria.gd`, `scripts/tela_nivel.gd`, `scripts/componentes/`, `cenas/inimigos/`, `cenas/armas/`, `arte/quadros/`, `dados/melhorias/` |
| **Telas e sistemas**: 7 telas e navegação, configurações, canais de áudio, HUD, shader, exportação web/itch.io | NOME_DO_COLEGA | `cenas/telas/`, `scripts/telas/`, `scripts/hud.gd`, `scripts/jogo.gd` (configurações e música), `default_bus_layout.tres`, `shaders/`, `export_presets.cfg` |
| GDD | os dois | `docs/` |

## Requisitos do professor
| Exigência | Onde |
|---|---|
| Tela inicial + Iniciar jogo | *(parte de telas)* |
| Créditos, Comandos, Configurações (voltam à inicial) | *(parte de telas)* |
| Vitória e Derrota (voltam à inicial) | *(parte de telas)* |
| Áudio: canais Master, Música, SFX | *(parte de sistemas)* |
| **3+ animações (AnimatedSprite2D)** | `arte/quadros/*.tres`: coveiro **parado** e **andar**, zumbi e zumbi gigante **andar**, morcego **voar**, Ceifador **flutuar**. O jogador troca entre parado/andar em `jogador.gd` (`_animar`) |
| **Colisão em camadas diferentes** | 1 mundo · 2 jogador · 3 inimigo · 4 ataque_jogador · 5 ataque_inimigo · 6 coletável (Projeto → Configurações → Nomes de camadas 2D Physics) |
| Shader (optativo) | *(parte de sistemas)* |
| Trilha + SFX | `audio/`: música e 15 efeitos (tiro, acerto, dash, XP, nível, dano...) |
| Perder ou vencer | Perde quando os corações acabam (`jogador.gd` → `_morrer`). Vence ao derrotar o Ceifador, que aparece aos 5:00 (`ceifador.gd` → `morrer`) |

## Como a jogabilidade funciona
- **Loop principal:** matar → XP → subir de nível → escolher 1 de 3 melhorias → ficar mais forte → enfrentar mais inimigos.
- **Diretor de ondas** (`diretor.gd`): o intervalo entre inimigos cai de 1,0 s para 0,18 s; hordas em momentos fixos (45 s, 2:00, 3:20, 4:20); elites (zumbi gigante) e o chefe aos 5:00. Uma marca no chão avisa onde cada inimigo vai nascer.
- **Inimigos:** a classe base `Inimigo` anda até o jogador. `morcego.gd` e `ceifador.gd` herdam dela e só mudam `_velocidade_desejada()`.
- **Ceifador:** máquina de estados (perseguir → aviso → investida / rajada de foices / invocar zumbis). Abaixo de 50% de vida fica furioso.
- **HitBox/HurtBox** (`scripts/componentes/`): componentes reutilizáveis. Projéteis, velas, poças e o corpo dos inimigos são HitBox; quem recebe dano tem HurtBox.
- **Melhorias orientadas a dados:** cada melhoria é um `Resource` em `dados/melhorias/*.tres`.
- **Game feel:** hitstop, tremor de tela, flash ao levar dano, números de dano, partículas e rastro do dash.
