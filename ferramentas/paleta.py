"""Paleta oficial do Echo Prism (fonte única).

Rodar `python3 ferramentas/paleta.py` regera docs/paleta.png, a imagem
pra anexar nos prompts de arte. O futuro script de limpeza de sprites
também vai ler a paleta daqui.
"""

from pathlib import Path

# (grupo, [(nome, hex), ...]) — do mais escuro pro mais claro em cada grupo.
PALETA = [
    ("Fundo e sombra", [
        ("noite", "#0d0b14"),
        ("chao", "#1a1626"),
        ("pedra", "#2a2340"),
        ("parede", "#3d3459"),
        ("borda", "#5a4f7a"),
    ]),
    ("Neutros e luz", [
        ("nevoa", "#8c84a8"),
        ("osso", "#c9c2dd"),
        ("brilho", "#f4f1ff"),
    ]),
    ("Player (ciano)", [
        ("ciano_1", "#0f5e66"),
        ("ciano_2", "#1fa3a8"),
        ("ciano_3", "#5ce9e6"),
        ("ciano_4", "#c4fffb"),
    ]),
    ("Inimigos (coral)", [
        ("coral_1", "#5c1a24"),
        ("coral_2", "#a8323a"),
        ("coral_3", "#f26659"),
        ("coral_4", "#ffb3a1"),
    ]),
    ("Ataque do player (ouro)", [
        ("ouro_1", "#8a5a12"),
        ("ouro_2", "#e0a526"),
        ("ouro_3", "#f2d95a"),
        ("ouro_4", "#fff6c2"),
    ]),
    ("Perigo inimigo (magenta)", [
        ("magenta_1", "#5a1f5c"),
        ("magenta_2", "#b8459e"),
        ("magenta_3", "#f28bd8"),
    ]),
    ("Vida e cura (verde)", [
        ("verde_1", "#1f4d3a"),
        ("verde_2", "#3fa56b"),
        ("verde_3", "#9de3a1"),
    ]),
]


def cores() -> list[str]:
    return [h for _, grupo in PALETA for _, h in grupo]


def gerar_png(destino: Path) -> None:
    from PIL import Image, ImageDraw

    amostra, margem, titulo = 48, 12, 18
    largura = margem + max(len(g) for _, g in PALETA) * (amostra + 6) + 140
    altura = margem + len(PALETA) * (amostra + titulo + 10)
    img = Image.new("RGB", (largura, altura), "#0d0b14")
    d = ImageDraw.Draw(img)
    y = margem
    for nome_grupo, grupo in PALETA:
        d.text((margem, y), nome_grupo, fill="#c9c2dd")
        y += titulo
        x = margem
        for _, h in grupo:
            d.rectangle([x, y, x + amostra - 1, y + amostra - 1], fill=h, outline="#5a4f7a")
            d.text((x + 2, y + amostra - 12), h[1:],
                   fill="#0d0b14" if _clara(h) else "#f4f1ff")
            x += amostra + 6
        y += amostra + 10
    img.save(destino)


def _clara(h: str) -> bool:
    r, g, b = (int(h[i:i + 2], 16) for i in (1, 3, 5))
    return 0.299 * r + 0.587 * g + 0.114 * b > 140


if __name__ == "__main__":
    saida = Path(__file__).resolve().parent.parent / "docs" / "paleta.png"
    gerar_png(saida)
    print(f"{len(cores())} cores -> {saida}")
