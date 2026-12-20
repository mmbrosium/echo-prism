# Guia de arte — Echo Prism

Este guia é a **base de todo pedido de arte** (pro Gemini ou pra quem for desenhar).
Se um sprite não segue estas regras, ele vai destoar do resto, por mais bonito que seja
sozinho. Quando uma regra mudar, mude aqui primeiro.

> **Lembrete:** arte entra no jogo **por último**, depois que o combate estiver gostoso com os
> placeholders. Concept pode ser feito a qualquer hora.

## 1. A vibe em uma frase
Pixel art de baixa resolução, **cores neon e saturadas sobre um mundo escuro e quieto**,
silhuetas simples que se leem num relance, ruínas de uma tecnologia antiga.
Referência de *sensação*: Hyper Light Drifter. **Não copiamos** personagens, formas, cenários
nem paleta de jogo nenhum, e nunca mandamos print de outro jogo como referência pra IA.

## 2. Resolução
| Item | Tamanho |
|------|---------|
| Tela do jogo (resolução interna) | **640 × 360** (escala inteira: 2× em 720p, 3× em 1080p, 6× em 4K) |
| Tile de chão/parede | **16 × 16** |
| Quadro do personagem | **32 × 32** (o corpo ocupa uns 16 × 26; o resto é folga pra capa/arma) |
| Inimigo pequeno | quadro 32 × 32 |
| Inimigo grande | quadro 48 × 48 ou 64 × 64 |
| Projétil | 4 a 8 px |
| Ícone de upgrade/HUD | 16 × 16 |

- **1 pixel do sprite = 1 pixel da tela interna.** Nada de sprite desenhado em 64 px e
  diminuído pela metade: isso cria pixels de tamanhos diferentes ("mixels").
- A grade da arena hoje tem 32 px (= 2 tiles de 16).

## 3. Paleta
**26 cores, fixas.** Nenhum sprite usa cor fora dela. A imagem [`paleta.png`](paleta.png) é
pra **anexar em todo prompt**. A fonte oficial é [`ferramentas/paleta.py`](../ferramentas/paleta.py)
(mudou lá, rode `python3 ferramentas/paleta.py` pra regerar a imagem).

| Grupo | Cores (escuro → claro) | Uso |
|-------|------------------------|-----|
| Fundo e sombra | `#0d0b14` `#1a1626` `#2a2340` `#3d3459` `#5a4f7a` | chão, paredes, sombras, contornos do cenário |
| Neutros e luz | `#8c84a8` `#c9c2dd` `#f4f1ff` | pedra iluminada, metal, brilhos |
| Player (ciano) | `#0f5e66` `#1fa3a8` `#5ce9e6` `#c4fffb` | **só o player** e coisas dele |
| Inimigos (coral) | `#5c1a24` `#a8323a` `#f26659` `#ffb3a1` | corpo dos inimigos |
| Ataque do player (ouro) | `#8a5a12` `#e0a526` `#f2d95a` `#fff6c2` | bala, rastro da espada, faíscas de acerto |
| Perigo inimigo (magenta) | `#5a1f5c` `#b8459e` `#f28bd8` | projéteis e áreas de ataque **dos inimigos** |
| Vida e cura (verde) | `#1f4d3a` `#3fa56b` `#9de3a1` | vida, cura, plantas |

### Linguagem das cores (regra de gameplay, não só estética)
- **Ciano = você. Coral = inimigo. Magenta = vai te machucar. Ouro = seu ataque.**
- O cenário fica nos roxos escuros e **nunca** usa ciano, coral ou magenta fortes: o fundo é
  palco, quem brilha são os personagens e os ataques.
- Em qualquer momento da luta, um print em preto e branco ainda tem que mostrar onde está
  o player e onde está o perigo (teste de contraste).

## 4. Regras de desenho
- **Luz vem de cima à esquerda.** Lado iluminado com o tom mais claro do grupo, lado oposto
  com o mais escuro.
- **Sem contorno preto.** O contorno usa o tom mais escuro do próprio grupo de cor
  (ex.: player contornado com `#0f5e66`). Partes viradas pra luz podem ficar sem contorno.
- **Sombra no chão:** uma elipse `#0d0b14` com 50 % de opacidade embaixo de cada personagem
  (o jogo desenha; o sprite não precisa trazer).
- **Pouco detalhe.** Se o detalhe some quando o sprite está a 2× na tela, ele não precisa
  existir. Rosto: no máximo um ponto de luz (olho/visor).
- **Silhueta primeiro.** Cada personagem tem que ser reconhecível só pela sombra
  preenchida. Inimigos diferentes = silhuetas diferentes, não só cores diferentes.
- **Sem antisserrilhado/degradê** (nada de cores intermediárias "borradas" nas bordas).
  Degradê, quando precisar, é em degraus de cor da paleta (dithering com moderação).

## 5. Direções e animações
**4 direções desenhadas:** baixo, cima e lado (a outra lateral é o lado espelhado).
Diagonais usam a mais próxima. Poucos quadros, movimento rápido — como nos jogos de
referência, a animação é curta e "estalada".

| Animação | Quadros | Observação |
|----------|---------|------------|
| `idle` (parado) | 4 | respiração/capa balançando, bem sutil |
| `run` (correndo) | 6 | |
| `dash` | 3 | esticado na direção do movimento; o rastro o jogo faz |
| `slash` (espada) | 4 | 1 preparação, 2 golpe, 1 recuperação |
| `shoot` (tiro) | 2 | braço estendido + recuo |
| `hurt` (apanhando) | 2 | o flash branco o jogo faz |
| `death` | 6 | |

Velocidade padrão: 10–12 quadros por segundo (o `slash` mais rápido, ~20).

## 6. Fluxo de trabalho com IA (Gemini)
1. **Concept:** gerar ideias do personagem/inimigo/cenário. Pode ser grande e "falso pixel".
   Salvar em `assets/concept/` (não é usado no jogo, é só referência).
2. **Escolher uma versão** e fazer a *folha de referência* dela (frente, costas, lado),
   ainda pela IA.
3. **Limpeza** (vamos automatizar com um script em `ferramentas/`):
   reduzir pro tamanho do quadro (seção 2) → prender na paleta (seção 3) →
   apagar fundo → retoque à mão no Aseprite ou LibreSprite (grátis).
4. **Animação à mão** em cima do quadro limpo. A IA não mantém consistência entre quadros;
   não vale a pena gerar quadro por quadro.
5. Sprite final em `assets/sprites/<entidade>/<animacao>.png` (folha horizontal, um quadro
   do lado do outro, sem espaço entre eles). Ex.: `assets/sprites/player/run_side.png`.

### Modelo de prompt (inglês costuma dar resultado melhor)
Anexe `paleta.png` e troque o que está entre `<>`:

```
Pixel art game sprite, top-down 3/4 view, <descrição do personagem>.
Character fits a 32x32 pixel frame, body about 16x26 pixels.
Low resolution, crisp single-size pixels, no anti-aliasing, no gradients,
no black outline (outline with the darkest shade of the character's own color).
Light from the top-left. Simple, readable silhouette, minimal detail.
Use ONLY the colors of the attached palette. <Grupo de cor principal>: <hex do grupo>.
Plain flat background in #0d0b14. Show <front, back and side views / one pose>.
```

Exemplo de `<descrição>`: *"a small hooded wanderer with a flowing short cape and a light
blade, mysterious, no visible face except a single glowing visor dot"*.

**Não usar** nos prompts: nome de jogo, de estúdio ou de artista ("in the style of ...").

## 7. Na Godot (quando a primeira arte entrar)
- `project.godot`: trocar a escala da janela pra `stretch/mode="viewport"` e
  `stretch/scale_mode="integer"` (pixel nítido, sem pixels de tamanho diferente).
- Filtro de textura padrão **Nearest** (`rendering/textures/canvas_textures/default_texture_filter=0`).
- Personagens viram `AnimatedSprite2D` com as animações da seção 5; os `Polygon2D` de
  placeholder saem, as colisões **ficam como estão** (o sprite se ajusta à hitbox, não o
  contrário).

## 8. Transparência (portfólio e lojas)
A arte tem participação de IA generativa (concept e base dos sprites), com limpeza e
animação feitas à mão. Isso fica declarado no README e, se o jogo for pra uma loja,
no formulário dela (a Steam, por exemplo, pede essa informação).
