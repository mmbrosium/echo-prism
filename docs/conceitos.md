# Conceitos — Echo Prism

Mundo, personagens, arenas e progressão. **Tudo aqui é esboço**: serve pra gerar concept no
Gemini e ir ajustando. As regras de desenho (resolução, paleta, animação) estão em
[`arte.md`](arte.md) — os prompts abaixo já seguem elas.

> **Inspiração e limite.** O tom vem de uma banda de metal alternativo mascarada que o
> criador adora (temas: anonimato, devoção, uma entidade que dorme, água, ritual,
> calmaria que vira peso). Usamos **temas e sensações**, nunca: nome da banda, nomes dos
> membros, nome da entidade, títulos ou letras de música, símbolo/logo, desenho das
> máscaras, capas de álbum ou as músicas. **Este arquivo é público**: aqui só entram os
> nossos nomes. Qual música inspirou o quê fica em anotação particular do criador.

## 1. O mundo
Um **templo afundado** onde um culto mascarado serve a algo que dorme lá no fundo. Os
fiéis se entregam ao sono e viram **ecos** — sombras que repetem os mesmos gestos pra
sempre. Você é alguém que **se recusou a dormir**. Carrega um **prisma** no peito que
quebra a luz: é a única luz forte do lugar, e o que fere os ecos.

**Tom:** silêncio, água parada, velas, pedra antiga, ouro gasto. Bonito e triste, nunca
gore. A violência é rápida e limpa (brilho, faísca, a figura se desfaz em luz).

### Calmaria → breakdown (o gancho de gameplay)
As lutas seguem a dinâmica da música: começam **calmas** (poucos inimigos, luz fria, som
baixo) e de repente vem o **breakdown** — a luz muda, a trilha pesa e os inimigos chegam
em onda. No chefe, o breakdown é a fase 2. (Técnica: um "estado da arena" que troca cor
da iluminação, intensidade da trilha e o ritmo de spawn.)

### Decisão pendente: o dourado
A estética do culto pede preto + dourado, mas em `arte.md` o dourado é a cor do **ataque
do player**. Opções: (a) o culto usa dourado só em detalhe pequeno e o corpo dos inimigos
segue coral; (b) o ataque do player vira branco/ciano e o dourado passa a ser do culto.
**Os prompts abaixo assumem (a)** até a decisão.

## 2. Personagens

Todo prompt: anexar `paleta.png` e começar pelo **bloco base**:

```
Pixel art concept sheet for a 2D top-down action game, 3/4 top-down view.
Low resolution, crisp single-size pixels, no anti-aliasing, flat colors,
no black outline (outline with the darkest shade of each color), light from the top-left.
Use ONLY the colors of the attached palette. Plain flat background #0d0b14.
Show front, back and side views of the same character, plus one action pose.
Simple, readable silhouette, minimal detail. No text, no logos, no symbols.
```

### O Desperto (player)
Pequeno, ágil, de capuz e capa curta. **Sem máscara** — é o único rosto do jogo, mas fica
na sombra do capuz; só aparece um brilho. No peito, o **prisma** (ciano). Lâmina de luz
curta e uma arma de disparo pequena presa no braço.
```
<bloco base>
Character: a small agile hooded wanderer with a short tattered cape, face hidden in the
shadow of the hood with only a faint cyan glint, a glowing triangular crystal prism set
in the chest, a short blade made of light, a small arm-mounted light emitter.
Main colors: cyan group (#0f5e66 #1fa3a8 #5ce9e6 #c4fffb) with dark purple cloth
(#2a2340 #3d3459). The prism is the brightest point of the sprite.
Frame: 32x32 pixels, body about 16x26.
```

### Acólito (inimigo básico)
Manto longo até o chão, **máscara lisa sem rosto**, mãos escondidas nas mangas. Lento.
Ataque: um arranhão largo, com preparação bem visível (ergue os braços).
```
<bloco base>
Character: a tall robed cultist, long hooded robe reaching the floor, a smooth blank
featureless mask with no face, hands hidden in long sleeves, slightly hunched, eerie and
calm. Action pose: arms raised high before a wide claw swipe.
Main colors: coral group (#5c1a24 #a8323a #f26659) robe, mask in bone (#c9c2dd),
a small worn gold trim (#8a5a12). Frame: 32x32 pixels.
```

### Coralista (atirador)
Fica longe e **canta**: os projéteis são **anéis de som** que se expandem (magenta); o
player passa pelos vãos com o dash. Máscara com a boca aberta em "O", manto com gola alta.
```
<bloco base>
Character: a thin robed choir cultist, a mask with a round open singing mouth, tall
collar, holding a small bell-like object in front of the chest. Action pose: head tilted
back, singing, with expanding magenta sound rings (#b8459e #f28bd8) around the mouth.
Main colors: coral group robe, bone mask. Frame: 32x32 pixels.
```

### Ofertante (kamikaze)
Corcunda, carrega uma **oferenda** brilhante nos braços (um cesto/urna com luz magenta).
Corre até o player e explode depois de um aviso (a oferenda pisca).
```
<bloco base>
Character: a small hunched cultist carrying a glowing urn of offerings in both arms,
running posture, rags instead of a full robe, a cracked simple mask. The urn glows
magenta (#b8459e #f28bd8). Main colors: coral group. Frame: 32x32 pixels.
```

### Sentinela (escudo)
Grande, pesada, **máscara com chifres** e um escudo de pedra na frente. Só leva dano pelas
costas/lados — obriga o dash pra contornar.
```
<bloco base>
Character: a large heavy temple guardian, a horned mask, thick layered robe over stone
armor, a big rectangular stone shield held in front. Slow and imposing.
Main colors: coral group robe, stone shield in purples (#2a2340 #3d3459 #5a4f7a),
horns in bone (#c9c2dd). Frame: 48x48 pixels.
```

### Chefe 1 — O Arauto
Rápido e agressivo logo de cara: é o chefe que **ensina a lutar contra chefe**.
Ciclo: avança com dash → **combo de 3 cortes** (horizontal, horizontal, vertical forte) →
**brecha curta** (fica ofegante 1 s) → repete. Com metade da vida vem o **breakdown**:
acelera e emenda o combo com um corte giratório. Cada golpe tem preparação clara
(arte.md, "4 pilares").
```
<bloco base>
Character: a tall slender herald of a temple cult, long flowing robe split at the sides
for movement, an elegant mask with long vertical lines and a crown of thin spikes, two
long curved ceremonial blades. Fast, aggressive, dancer-like. Action pose: lunging
forward with both blades crossed. Main colors: coral group with dark purple robe,
bone mask, gold accents (#8a5a12 #e0a526) on the blades only. Frame: 64x64 pixels.
```

## 3. Arenas

Bloco base de arena:
```
Pixel art environment concept for a 2D top-down action game, 3/4 top-down view,
a single square combat arena seen from above, 16x16 pixel tiles.
Low resolution, crisp pixels, flat colors, light from the top-left.
Use ONLY the colors of the attached palette. Dark and quiet, the floor must stay
dark and low-contrast so characters stand out. No characters, no text, no logos.
```

| Arena | Ideia | Pedaço do prompt |
|-------|-------|------------------|
| **Templo Submerso** | água pela canela, colunas quebradas, velas acesas em cima das pedras | `a sunken temple hall, ankle-deep still water over stone tiles, broken pillars, lit candles on stones, soft ripples` |
| **Jardim Afogado** | um jardim sagrado que afundou: árvores mortas, flores pálidas, raízes | `a drowned sacred garden, dead trees, pale flowers, roots breaking through flooded stone paths` |
| **Salão dos Ecos** | espelhos e cristais; seus tiros **refletem** | `a hall of tall mirrors and crystal prisms, geometric floor patterns, faint reflections` |
| **O Fundo** | onde a coisa dorme: escuro quase total, uma forma enorme ao fundo | `the deepest chamber, almost total darkness, a colossal sleeping silhouette in the background, faint gold light` |

## 4. Progressão: a descida (andares 1 a 115)
Luta **contínua**: você desce andar por andar sem voltar pra um menu entre eles.
Proposta de estrutura (a ajustar):

| Andares | Arena | Novidade |
|---------|-------|----------|
| 1–29 | Templo Submerso | Acólito, Coralista; **Arauto no 10** (e de novo mais forte no 20) |
| 30 | Templo Submerso | chefe da arena |
| 31–59 | Jardim Afogado | Ofertante |
| 60 | Jardim Afogado | chefe da arena |
| 61–89 | Salão dos Ecos | Sentinela, tiros refletem |
| 90 | Salão dos Ecos | chefe da arena |
| 91–114 | O Fundo | todos misturados, breakdowns mais longos |
| 115 | O Fundo | **a coisa que dorme** acorda |

- **Todo andar:** calmaria → breakdown → andar limpo → escada pro próximo.
- **A cada 5 andares:** uma **oferenda** (upgrade com custo, ex.: "+50 % de dano, dash
  recarrega mais devagar") — o "ficar forte".
- **A cada 10:** chefe ou mini-chefe + ponto de retorno (morreu, volta pra cá).
- A dificuldade sobe por **números** (vida/dano/quantidade) e por **mistura** de inimigos.

> Referência de ritmo citada pelo criador: a progressão de masmorra de "Sword x Staff".
> Detalhes (o que acontece ao morrer, se a vida passa de um andar pro outro) a confirmar.
