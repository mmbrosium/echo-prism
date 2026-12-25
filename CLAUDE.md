# CLAUDE.md — contexto do projeto (leia primeiro)

Este arquivo existe pra que **qualquer sessão** (do Claude ou de outra pessoa) pegue o
projeto do ponto onde parou. Atualize "Estado atual" e "Próximos passos" a cada bloco de
trabalho.

## Visão
**Echo Prism** é um jogo 2D **top-down** (câmera de cima), inspirado na *vibe* e na câmera de
Hyper Light Drifter — sem copiar história, arte, personagens ou música. É um **combat
sandbox** (arena): enfrentar inimigos, dar upgrade no personagem, ficar forte.
**Sem história por enquanto** — foco total em deixar o combate gostoso.

- Engine: **Godot 4.7.2** (Standard, GDScript). Renderer **Compatibility** (leve, roda em PC
  fraco e prepara pro mobile).
- Plataforma: PC primeiro, mobile depois.
- Repo público (portfólio).
- Papel do Claude: mentor dev sênior — explica o porquê das coisas, dá as calls de
  arquitetura; o criador está aprendendo Godot, então código **claro e comentado** vale mais
  que código esperto.

## Decisões travadas
- **Top-down puro, sem pulo.** O **dash** é a mobilidade principal. "Cair em buraco/escada"
  é level design, não platforming.
- **Vertical slice / incremental:** fatia fininha jogável e vai engordando.
- **Mira no mouse** (twin-stick). Controle de gamepad/toque vem com o mobile.
- **Arte por último.** Placeholders em `Polygon2D` (formas coloridas, fundo escuro). Quando
  chegar a hora, começar minimalista. Arte feita com apoio do **Gemini** (concept/base) e
  limpa/animada à mão — regras em **[`docs/arte.md`](docs/arte.md)** (resolução, paleta de
  26 cores em `ferramentas/paleta.py`, animações, modelo de prompt).
- **Mundo (esboço):** templo afundado, culto mascarado que serve a algo que dorme; o player
  é quem se recusou a dormir e carrega um prisma. Tom inspirado numa banda de metal
  mascarada — **só temas**; nome da banda, membros, músicas, letras, logo e máscaras NUNCA
  entram no repo nem nos prompts (o repo é público). Detalhes em
  **[`docs/conceitos.md`](docs/conceitos.md)**: personagens, arenas, chefe 1 (o Arauto),
  calmaria → breakdown, descida de 115 andares com oferendas (upgrades com custo).
- **Combos estilo Tekken** (X, XX, Xs, XD...): existe um design doc do criador (ainda não
  está no repo — trazer pra `docs/combos.md`). Vai virar uma **máquina de estados** do player.
- Código (nomes de variáveis/funções/nós) em **inglês**; comentários, textos do jogo,
  commits e docs em **português**.

## Arquitetura
```
project.godot          Input Map, camadas de física, janela (640x360 escalado pra 1280x720)
components/            peças reutilizáveis de combate
  health.gd            Health (Node): max_health, take_damage(), signals changed / died
  hitbox.gd            Hitbox (Area2D): QUEM BATE — damage, knockback, signal hit
  hurtbox.gd           Hurtbox (Area2D): QUEM APANHA — detecta Hitbox, signal hurt
effects/
  game_feel.gd         AUTOLOAD "GameFeel": hit_stop(seg), shake(0..1), signal shake_requested
  shake_camera.gd      Camera2D do player: trauma² + ruído; escuta GameFeel.shake_requested
  slash_trail.gd       rastro (smear) em meia-lua do golpe, mistura ADD (neon)
  hit_spark.gd         HitSpark.spawn(parent, pos, dir, cor): faísca de acerto
  damage_number.gd     DamageNumber.spawn(parent, pos, valor): número que sobe e some
scenes/
  world/world.tscn     CENA PRINCIPAL: arena + inimigos + player + HUD (R recomeça)
  world/arena.gd       chão quadriculado + paredes (@tool: aparece no editor)
  player/              movimento, dash (com rastro), mira, espada em arco, tiro
  bullet/              bala = Hitbox que anda; some ao acertar, na parede ou em 2 s
  enemies/training_dummy.*  saco de pancada: pisca, é empurrado, volta, morre e renasce
testes/test_combat.gd  teste automático sem janela
docs/                  arte.md (guia de arte), conceitos.md (mundo/personagens/arenas/
                       progressão + prompts), paleta.png  (.gdignore: a Godot ignora)
ferramentas/           scripts Python fora do jogo (paleta.py = paleta oficial;
                       video_para_sprites.py = vídeo do Veo → folha de sprites na paleta)
```

### Como o dano funciona (signals)
1. A **Hitbox** (lâmina/bala) fica na camada `ataque_player` com `monitorable` ligado.
2. A **Hurtbox** do inimigo tem `collision_mask = ataque_player` e escuta `area_entered`.
3. Quando encosta: a Hurtbox emite `hitbox.hit(self)` (a bala usa pra sumir) e `hurt(hitbox)`.
4. O dono (ex.: `training_dummy.gd`) recebe `hurt`, chama `Health.take_damage()`, pisca,
   toma empurrão e solta o número de dano. `Health` emite `changed` (barra) e `died`.

Ninguém precisa conhecer ninguém: a bala não sabe o que é um inimigo, o inimigo não sabe o
que é uma bala. Pra um inimigo novo: Hurtbox + Health + conectar os signals.

**Impacto:** a Hitbox também diz o peso do golpe (`hit_stop`, `shake`, `spark_color`) e a
Hurtbox, ao ser acertada, chama `GameFeel.hit_stop()` / `GameFeel.shake()` e solta a faísca.
Espada: 0,07 s de congelada + tremida 0,35. Bala: sem congelada (rajada travaria o jogo),
tremida 0,12. O hit-stop baixa o `Engine.time_scale` pra 0,05 e o GameFeel confere o relógio
real a cada frame pra voltar ao normal (não use timer comum: ele também fica lento).

A espada só fica "ligada" durante o golpe (`Hitbox.set_active`, que usa `set_deferred` —
mexer em física dentro de callback de física dá erro).

### Camadas de física (`[layer_names]` no project.godot)
| # | nome | valor bit | quem está nela |
|---|------|-----------|----------------|
| 1 | mundo | 1 | paredes da arena |
| 2 | player | 2 | corpo do player (máscara: mundo + inimigo = 5) |
| 3 | inimigo | 4 | corpo dos inimigos (máscara: mundo = 1) |
| 4 | ataque_player | 8 | lâmina, bala (bala tem máscara 1 pra bater na parede) |
| 5 | ataque_inimigo | 16 | reservado (ataques de inimigo) |

Hurtbox do inimigo: camada 0, máscara 8.

### Input Map
`move_left/right/up/down` (WASD + setas), `dash` (Shift ou Espaço), `shoot` (botão esq.,
segurar = rajada), `melee` (botão dir.), `restart` (R).

## Estado atual (v0.2.0)
- Base: movimento 8 direções, dash com cooldown e rastro, mira no mouse, espada em arco
  (3 de dano, empurrão forte), tiro (1 de dano, cadência 0,2 s).
- **Dano de verdade** via componentes + signals. Arena com 3 sacos de pancada (20 de vida),
  barra de vida, flash branco, knockback, número de dano, morte e renascimento em 2 s.
- **Game feel:** rastro do golpe, hit-stop, tremida de tela e faísca de acerto (v0.2.0).
- Teste automático cobre: hit-stop/tremida/rastro da espada, bala sem hit-stop, bala acerta/empurra/some, espada acerta uma vez por golpe,
  bala some na parede, morte/renascimento, dash.

## Como rodar / testar
- Abrir a pasta no Godot 4.7.2 e apertar **F5** (cena principal: `world.tscn`).
- Teste sem janela: `godot --headless --path . -s res://testes/test_combat.gd`
  (na primeira vez, rode antes `godot --headless --path . --import`).
  Na sessão do Claude o Godot fica no scratchpad; se não tiver, baixar
  `Godot_v4.7.2-stable_linux.x86_64.zip` dos releases do GitHub (godotengine/godot).
  **No script de teste, não use tipos `class_name` (Health, Hitbox...)**: com `-s` o teste é
  compilado antes do autoload GameFeel existir e tudo quebra. Use `get_node(...)` sem tipo.
- Print do jogo na nuvem: `xvfb-run -a godot --path . --rendering-driver opengl3 -s <script>`
  salvando `root.get_texture().get_image()`.

## Próximos passos
0. Arte (em paralelo): concept no Gemini → vídeo curto no Veo → `video_para_sprites.py` →
   retoque à mão. Regras e prompts em `docs/arte.md` (estudar HLD/Katana Zero sim, copiar não).
   Personagens/arenas e prompts em `docs/conceitos.md`. Pendente: decidir o dourado (culto
   ou ataque do player) e confirmar as regras da descida (morte, vida entre andares).
1. Ajustar o game feel jogando (valores no Inspector do player: `sword_hit_stop`,
   `sword_shake`, `bullet_shake`); som de golpe (jsfxr) quando tiver.
2. **Inimigo que reage:** persegue o player e bate (usa `ataque_inimigo`); player ganha
   Health + Hurtbox + invencibilidade curta (i-frames) e no dash.
3. HUD do player (vida, dash pronto) e tela de morte/recomeço.
4. Trazer o doc de combos pra `docs/combos.md` e montar a **máquina de estados** do player
   (idle / andando / dash / atacando X, XX...).
5. Ondas de inimigos na arena + upgrades entre ondas (o "ficar forte").
6. Gamepad; depois controles de toque (mobile).
