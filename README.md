# COVEIRO: Turno da Noite (Trabalho Final)
*Arena roguelite (gênero "survivors") em Godot 4.7. Equipe: José Amauri Patrício e João Lucas Pinto Taveira*

**Jogue no navegador:** https://joaolucasptaveira.itch.io/jogo-coveiro-turno-d

Você é o coveiro e os mortos estão levantando. Suas armas **miram sozinhas**: seu trabalho
é se movimentar, pegar as gemas de XP e escolher melhorias. Aguente **5 minutos** e derrote o **Ceifador**.

**Controles:** WASD/setas andam · Espaço/Shift/botão direito dão dash (invencível) · 1/2/3 escolhem melhoria · Esc/P pausa

## Pastas
| Pasta | O que tem |
|---|---|
| `jogo/` | O projeto Godot. É a pasta que se abre no Godot (Importar → `jogo/project.godot`) |
| `docs/` | GDD ([`GDD.pdf`](docs/GDD.pdf)), prompts usados para gerar a arte e capturas das telas |
| `arte_bruta/` | Imagens originais geradas no Nano Banana (inclui as folhas de animação) |
| `utils/` | Scripts que geraram a arte processada, o tileset e a arena (só como registro) |

## Divisão da equipe
Cada um apresenta e explica a sua parte.

| Área | Responsável | Arquivos |
|---|---|---|
| **Jogabilidade**: jogador, armas, melhorias, inimigos, Ceifador, diretor de ondas, colisões, animações dos personagens | José Amauri Patrício | `scripts/jogador.gd`, `scripts/armas/`, `scripts/inimigos/`, `scripts/diretor.gd`, `scripts/gema.gd`, `scripts/melhoria.gd`, `scripts/tela_nivel.gd`, `scripts/componentes/`, `cenas/inimigos/`, `cenas/armas/`, `arte/quadros/`, `dados/melhorias/` |
| **Telas e sistemas**: 8 telas e navegação, configurações, canais de áudio, HUD, shader, exportação web/itch.io | João Lucas Pinto Taveira | `cenas/telas/`, `scripts/telas/`, `scripts/hud.gd`, `scripts/jogo.gd` (configurações e música), `default_bus_layout.tres`, `shaders/`, `export_presets.cfg` |
| GDD | os dois | [`docs/GDD.pdf`](docs/GDD.pdf) |

## Requisitos do professor
| Exigência | Onde |
|---|---|
| Tela inicial + Iniciar jogo | `cenas/telas/inicial.tscn` (primeira cena, com AnimationPlayer no título) → `cenas/telas/escolha_personagem.tscn` (escolha entre Francisco e Maria) → `cenas/arena.tscn` |
| Créditos, Comandos, Configurações (voltam à inicial) | `cenas/telas/creditos.tscn`, `comandos.tscn` e `configuracoes.tscn` (botão Voltar ou Esc) |
| Vitória e Derrota (voltam à inicial) | `cenas/telas/vitoria.tscn` e `derrota.tscn`, abertas por `scripts/jogo.gd` (`terminar`) |
| Áudio: canais Master, Música, SFX | `default_bus_layout.tres` + `scripts/jogo.gd` (`aplicar_configuracoes`), ajustados na tela de configurações |
| **3+ animações (AnimatedSprite2D)** | `arte/quadros/*.tres`: Francisco e Maria **parado** e **andar**, zumbi e zumbi gigante **andar**, morcego **voar**, Ceifador **flutuar**. O jogador troca entre parado/andar em `jogador.gd` (`_animar`) |
| **Colisão em camadas diferentes** | 1 mundo · 2 jogador · 3 inimigo · 4 ataque_jogador · 5 ataque_inimigo · 6 coletável (Projeto → Configurações → Nomes de camadas 2D Physics) |
| Shader (optativo) | `shaders/nevoa.gdshader`: névoa e vinheta na arena |
| Trilha + SFX | `audio/`: música da partida, música do Ceifador (troca com fade em `jogo.gd` → `trocar_musica`), som de vento na arena (`arena.gd`) e 8 efeitos (sal, arremesso e vidro da água benta, acerto, dano, dash, botões, vitória e derrota). Fontes na seção "Créditos de áudio" |
| Perder ou vencer | Perde quando os corações acabam (`jogador.gd` → `_morrer`). Vence ao derrotar o Ceifador, que aparece aos 5:00 (`ceifador.gd` → `morrer`) |

## Como a jogabilidade funciona
- **Loop principal:** matar → XP → subir de nível → escolher 1 de 3 melhorias → ficar mais forte → enfrentar mais inimigos.
- **Diretor de ondas** (`diretor.gd`): o intervalo entre inimigos cai de 1,0 s para 0,18 s; um cerco aos 0:15 e morcegos aos 0:20 ensinam a jogar; hordas em momentos fixos (45 s, 2:00, 3:20, 4:20); elites (zumbi gigante) e o chefe aos 5:00. Uma marca no chão avisa onde cada inimigo vai nascer (menos os zumbis invocados pelo Ceifador).
- **Inimigos:** a classe base `Inimigo` anda até o jogador. `morcego.gd` e `ceifador.gd` herdam dela. O morcego só muda o movimento (`_velocidade_desejada()` e a animação); o Ceifador também tem os ataques e sobrescreve `receber_dano()` e `morrer()`.
- **Ceifador:** máquina de estados (perseguir → aviso → investida / rajada de foices / invocar zumbis). Abaixo de 50% de vida fica furioso.
- **HitBox/HurtBox** (`scripts/componentes/`): componentes reutilizáveis. Projéteis, velas, poças e o corpo dos inimigos são HitBox; quem recebe dano tem HurtBox.
- **Melhorias orientadas a dados:** cada melhoria é um `Resource` em `dados/melhorias/*.tres`.
- **Game feel:** hitstop, tremor de tela, flash ao levar dano, números de dano, partículas e rastro do dash.

## Créditos de áudio
Todos os sons são CC0 (domínio público), baixados do OpenGameArt.org, cortados e com o volume ajustado pela equipe.

| Som no jogo | Arquivo | Obra original | Autor |
|---|---|---|---|
| Música da partida | `audio/musica.ogg` | Grave Creepy 1 | Tozan |
| Música do Ceifador | `audio/chefe.ogg` | Boss Battle #2 (V1) | nene |
| Vento na arena | `audio/ambiente.ogg` | Mild Wind Background Noise | Bashar3A |
| Sal, arremesso, dash | `audio/tiro.wav`, `arremesso.wav`, `dash.wav` | Swishes Sound Pack | artisticdude |
| Vidro, acerto | `audio/vidro.wav`, `acerto.wav` | 75 CC0 breaking / falling / hit sfx | rubberduck |
| Dano no jogador | `audio/dano.wav` | 80 CC0 creature SFX | rubberduck |
| Botões | `audio/escolha.wav` | Button Click Sound Effect | qubodup |
| Vitória | `audio/vitoria.wav` | Classic fanfare lick | fvcalderan |
| Derrota | `audio/derrota.wav` | Game Over Trumpet SFX | 0new4y |
