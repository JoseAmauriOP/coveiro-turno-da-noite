# Prompts de arte – COVEIRO: Turno da Noite

## Como usar (passo a passo)

1. Abra o Nano Banana.
2. Copie **um bloco inteiro** abaixo (tudo que está dentro da caixa cinza) e cole no Nano Banana.
3. Baixe a imagem gerada e **renomeie** com o nome que está no título (ex.: `zumbi.png`).
4. Coloque o arquivo na pasta `arte/bruto/` do projeto.
5. Repita para as outras imagens. Pode fazer só algumas: as que faltarem continuam com a arte provisória.
6. No terminal, dentro da pasta do projeto, rode: `./ferramentas/construir.sh`

**Importante:** só anexe o `jogador.png` onde o título disser **"anexe o jogador.png"** (personagens grandes).
Nos objetos pequenos **não anexe nada**: o Nano Banana acaba desenhando o coveiro junto.

Pode salvar em `.jpeg`, `.jpg`, `.png` ou `.webp`, o script aceita todos.

Se a imagem vier com sombra no chão ou sem o fundo verde liso, peça de novo escrevendo:
`remove the ground shadow and make the background solid pure green #00FF00`

---

## Personagens e objetos (fundo verde)

### 1. `jogador.png` — o Coveiro (FAÇA ESTE PRIMEIRO)
```
16-bit pixel art game sprite, top-down 3/4 view like Stardew Valley, single character centered, full body, facing right, thick dark outline, limited palette, crisp pixels, no anti-aliasing, no ground shadow, no text. Background: solid flat pure green #00FF00, nothing else. Do not use bright green on the character. A grumpy old gravedigger, wide-brimmed black hat with red band, grey stubble, long dark blue coat, holding a shovel over his shoulder and a sawed-off shotgun in the other hand.
```

### 2. `zumbi.png` — Zumbi  ➜ **anexe o jogador.png**
```
16-bit pixel art game sprite, top-down 3/4 view like Stardew Valley, single character centered, full body, facing right, thick dark outline, limited palette, crisp pixels, no anti-aliasing, no ground shadow, no text. Background: solid flat pure green #00FF00, nothing else. Do not use bright green on the character. A shambling zombie, pale grey-blue skin, torn purple shirt, arms stretched forward, glowing yellow eyes. Small and cute-creepy. Use the same pixel art style, palette and outline thickness as the attached image.
```

### 3. `zumbi_grande.png` — Zumbi gigante  ➜ **anexe o jogador.png**
```
16-bit pixel art game sprite, top-down 3/4 view like Stardew Valley, single character centered, full body, facing right, thick dark outline, limited palette, crisp pixels, no anti-aliasing, no ground shadow, no text. Background: solid flat pure green #00FF00, nothing else. Do not use bright green on the character. A huge hulking zombie brute, grey-blue skin, ripped brown vest, enormous arms, red glowing eyes, stitches on the face. Use the same pixel art style, palette and outline thickness as the attached image.
```

### 4. `morcego.png` — Morcego  ➜ **NÃO anexe nada** (refazer)
```
16-bit pixel art game sprite, top-down 3/4 view like Stardew Valley, single character centered, full body, facing right, thick dark outline, limited palette, crisp pixels, no anti-aliasing, no ground shadow, no text. Background: solid flat pure green #00FF00, nothing else. Do not use bright green on the character. A small purple bat with wings fully spread, red eyes, seen from above. Only this single object on the green background: no person, no character, no hands.
```

### 5. `esqueleto.png` — Esqueleto  ➜ **anexe o jogador.png**
```
16-bit pixel art game sprite, top-down 3/4 view like Stardew Valley, single character centered, full body, facing right, thick dark outline, limited palette, crisp pixels, no anti-aliasing, no ground shadow, no text. Background: solid flat pure green #00FF00, nothing else. Do not use bright green on the character. A skeleton warrior holding a bone ready to throw, cracked skull, dark empty eye sockets. Use the same pixel art style, palette and outline thickness as the attached image.
```

### 6. `ceifador.png` — Ceifador (chefe)  ➜ **anexe o jogador.png**
```
16-bit pixel art game sprite, top-down 3/4 view like Stardew Valley, single character centered, full body, facing right, thick dark outline, limited palette, crisp pixels, no anti-aliasing, no ground shadow, no text. Background: solid flat pure green #00FF00, nothing else. Do not use bright green on the character. The Grim Reaper boss: tall figure in a tattered black hooded robe, glowing purple eyes in the darkness of the hood, holding a huge scythe. Imposing. Use the same pixel art style, palette and outline thickness as the attached image.
```

### 7. `gema.png` — Gema de XP  ➜ **NÃO anexe nada** (refazer)
```
16-bit pixel art game sprite, top-down 3/4 view like Stardew Valley, single character centered, full body, facing right, thick dark outline, limited palette, crisp pixels, no anti-aliasing, no ground shadow, no text. Background: solid flat pure green #00FF00, nothing else. Do not use bright green on the character. A small shiny white crystal gem, diamond shape, game icon. Only this single object on the green background: no person, no character, no hands.
```

### 8. `vela.png` — Vela  ➜ **NÃO anexe nada** (refazer)
```
16-bit pixel art game sprite, top-down 3/4 view like Stardew Valley, single character centered, full body, facing right, thick dark outline, limited palette, crisp pixels, no anti-aliasing, no ground shadow, no text. Background: solid flat pure green #00FF00, nothing else. Do not use bright green on the character. A small white church candle with a bright orange flame, game icon. Only this single object on the green background: no person, no character, no hands.
```

### 9. `frasco.png` — Frasco de água benta  ➜ **NÃO anexe nada** (refazer)
```
16-bit pixel art game sprite, top-down 3/4 view like Stardew Valley, single character centered, full body, facing right, thick dark outline, limited palette, crisp pixels, no anti-aliasing, no ground shadow, no text. Background: solid flat pure green #00FF00, nothing else. Do not use bright green on the character. A small glass bottle of holy water with a cork and a tiny cross label, game icon. Only this single object on the green background: no person, no character, no hands.
```

### 10. `osso.png` — Osso  ➜ **NÃO anexe nada** (refazer)
```
16-bit pixel art game sprite, top-down 3/4 view like Stardew Valley, single character centered, full body, facing right, thick dark outline, limited palette, crisp pixels, no anti-aliasing, no ground shadow, no text. Background: solid flat pure green #00FF00, nothing else. Do not use bright green on the character. A single cartoon bone, horizontal, game icon. Only this single object on the green background: no person, no character, no hands.
```

### 11. `foice.png` — Foice mágica  ➜ **NÃO anexe nada** (refazer)
```
16-bit pixel art game sprite, top-down 3/4 view like Stardew Valley, single character centered, full body, facing right, thick dark outline, limited palette, crisp pixels, no anti-aliasing, no ground shadow, no text. Background: solid flat pure green #00FF00, nothing else. Do not use bright green on the character. A small spinning purple magic scythe blade, game icon. Only this single object on the green background: no person, no character, no hands.
```

### 12. `lapide.png` — Lápide  ➜ **anexe o jogador.png**
```
16-bit pixel art game sprite, top-down 3/4 view like Stardew Valley, single character centered, full body, facing right, thick dark outline, limited palette, crisp pixels, no anti-aliasing, no ground shadow, no text. Background: solid flat pure green #00FF00, nothing else. Do not use bright green on the character. A rounded grey stone tombstone with a carved cross, slightly cracked, front view. Use the same pixel art style, palette and outline thickness as the attached image.
```

### 13. `arvore.png` — Árvore seca  ➜ **anexe o jogador.png**
```
16-bit pixel art game sprite, top-down 3/4 view like Stardew Valley, single character centered, full body, facing right, thick dark outline, limited palette, crisp pixels, no anti-aliasing, no ground shadow, no text. Background: solid flat pure green #00FF00, nothing else. Do not use bright green on the character. A dead, leafless, twisted tree with dark bark, spooky. Use the same pixel art style, palette and outline thickness as the attached image.
```

---
## Texturas do chão e do muro (SEM fundo verde, não precisa anexar nada)

### 14. `textura_chao.png` — Chão de grama
```
Seamless tileable texture, viewed straight from above, 16-bit pixel art, flat even lighting, no shadows, no objects, no perspective, no text, square image. The left edge must continue into the right edge and the top into the bottom. Dark night graveyard grass, short blue-green grass with tiny dirt patches. Muted, slightly desaturated.
```

### 15. `textura_caminho.png` — Caminho de terra
```
Seamless tileable texture, viewed straight from above, 16-bit pixel art, flat even lighting, no shadows, no objects, no perspective, no text, square image. The left edge must continue into the right edge and the top into the bottom. Old dirt path with small embedded pebbles, brown-grey.
```

### 16. `textura_muro.png` — Muro de pedra
```
Seamless tileable texture, viewed straight from above, 16-bit pixel art, flat even lighting, no shadows, no objects, no perspective, no text, square image. The left edge must continue into the right edge and the top into the bottom. Top of an old cemetery stone wall, grey-lavender stone bricks with moss in the gaps.
```

---
## Capa do menu (SEM fundo verde)

### 17. `capa.png`
```
16-bit pixel art, wide 16:9 landscape. A spooky cemetery at night: huge full moon top right, purple-blue sky with stars, rows of tombstone silhouettes, a crooked iron gate, a dead tree, pairs of glowing yellow eyes in the dark. Big empty space in the upper center for the title. No text.
```

---
## Maria, a segunda personagem jogável (fundo verde)

Faça na ordem: primeiro a Maria parada, depois as duas folhas de animação usando a Maria como referência.

### 18. `maria.png` — Maria  ➜ **anexe o jogador.jpeg**
```
16-bit pixel art game sprite, top-down 3/4 view like Stardew Valley, single character centered, full body, facing right, thick dark outline, limited palette, crisp pixels, no anti-aliasing, no ground shadow, no text. Background: solid flat pure green #00FF00, nothing else. Do not use bright green on the character. A young woman gravedigger with a determined expression, long dark brown hair in a single thick braid, dark brown wide-brimmed hat with a mustard-yellow band, long burgundy work coat, dark trousers and heavy boots, holding a shovel over her shoulder and a sawed-off shotgun in the other hand. Same pose, body proportions, height and framing as the attached character. Use the same pixel art style, palette and outline thickness as the attached image.
```

### 19. `maria_parado.png` — folha "parado", 2 quadros  ➜ **anexe o maria.png e o jogador_parado.jpeg**
```
Pixel art sprite sheet: 2 frames side by side in a single horizontal row, evenly spaced, same size and same baseline. Idle breathing animation of the character in the first attached image: frame 1 neutral pose, frame 2 shoulders and chest one pixel lower, everything else identical. Facing right. Keep exactly the same character design, colors, size, pixel art style and outline thickness. Follow the layout of the second attached image, but draw only the character from the first image. Background: solid flat pure green #00FF00, no ground shadow, no text, no numbers, no frame borders.
```

### 20. `maria_andar.png` — folha "andar", 4 quadros  ➜ **anexe o maria.png e o jogador_andar.jpeg**
```
Pixel art sprite sheet: 4 frames side by side in a single horizontal row, evenly spaced, same size and same baseline. Walk cycle of the character in the first attached image, walking to the right: frame 1 right foot forward, frame 2 legs passing, frame 3 left foot forward, frame 4 legs passing. The body bobs slightly, the upper body, shovel and shotgun stay almost still. Keep exactly the same character design, colors, size, pixel art style and outline thickness. Follow the layout of the second attached image, but draw only the character from the first image. Background: solid flat pure green #00FF00, no ground shadow, no text, no numbers, no frame borders.
```
