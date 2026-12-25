"""Transforma um vídeo (ex.: gerado pelo Gemini/Veo) numa folha de sprites
na paleta do Echo Prism.

O que ele faz:
  1. tira os quadros do vídeo (com ffmpeg) no trecho que você escolher;
  2. pega N quadros espaçados por igual (ou os que você mandar);
  3. apaga o fundo (cor de fundo lisa, tirada dos cantos do quadro);
  4. corta TODOS os quadros com o MESMO recorte (o personagem não "treme");
  5. reduz pro tamanho do quadro (32 px por padrão) e prende na paleta;
  6. salva a folha (quadros lado a lado) e uma prévia ampliada (PNG + GIF).

O resultado é uma BASE: ainda precisa de retoque à mão (Aseprite/LibreSprite).

Exemplos:
  python3 ferramentas/video_para_sprites.py golpe.mp4 --nome player/slash_side --quadros 4
  python3 ferramentas/video_para_sprites.py golpe.mp4 --nome player/slash_side \
      --inicio 1.2 --fim 2.0 --quadros 6
  python3 ferramentas/video_para_sprites.py golpe.mp4 --nome teste --escolher 3,7,9,12

Use --listar primeiro pra gerar uma folha de contato numerada com os quadros
do trecho e escolher a dedo com --escolher.
"""

from __future__ import annotations

import argparse
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

sys.path.insert(0, str(Path(__file__).resolve().parent))
from paleta import cores  # noqa: E402

RAIZ = Path(__file__).resolve().parent.parent
FPS_EXTRACAO = 24


def extrair_quadros(video: Path, inicio: float | None, fim: float | None, pasta: Path) -> list[Path]:
    if shutil.which("ffmpeg") is None:
        sys.exit("Precisa do ffmpeg instalado (https://ffmpeg.org).")
    cmd = ["ffmpeg", "-loglevel", "error", "-y"]
    if inicio is not None:
        cmd += ["-ss", str(inicio)]
    cmd += ["-i", str(video)]
    if fim is not None:
        cmd += ["-t", str(fim - (inicio or 0.0))]
    cmd += ["-vf", f"fps={FPS_EXTRACAO}", str(pasta / "q%04d.png")]
    subprocess.run(cmd, check=True)
    quadros = sorted(pasta.glob("q*.png"))
    if not quadros:
        sys.exit("Nenhum quadro saiu do vídeo. Confira --inicio/--fim.")
    return quadros


def cor_de_fundo(img: np.ndarray) -> np.ndarray:
    """Mediana dos 4 cantos (8x8 px cada)."""
    k = 8
    cantos = np.concatenate([
        img[:k, :k].reshape(-1, 3), img[:k, -k:].reshape(-1, 3),
        img[-k:, :k].reshape(-1, 3), img[-k:, -k:].reshape(-1, 3),
    ])
    return np.median(cantos, axis=0)


def mascara(img: np.ndarray, fundo: np.ndarray, tolerancia: float) -> np.ndarray:
    dist = np.linalg.norm(img.astype(np.float32) - fundo, axis=2)
    return dist > tolerancia


def recorte_comum(mascaras: list[np.ndarray], margem: float) -> tuple[int, int, int, int]:
    """Quadrado que contém o personagem em todos os quadros."""
    uniao = np.logical_or.reduce(mascaras)
    ys, xs = np.nonzero(uniao)
    if len(xs) == 0:
        sys.exit("Não achei o personagem: o fundo é liso? Tente --tolerancia menor.")
    x0, x1, y0, y1 = xs.min(), xs.max(), ys.min(), ys.max()
    lado = max(x1 - x0, y1 - y0) * (1.0 + margem)
    cx, cy = (x0 + x1) / 2.0, (y0 + y1) / 2.0
    return (int(cx - lado / 2), int(cy - lado / 2), int(cx + lado / 2), int(cy + lado / 2))


def na_paleta(rgb: np.ndarray, pal: np.ndarray) -> np.ndarray:
    """Troca cada pixel pela cor mais próxima da paleta (distância com peso
    de luminância, sem dithering)."""
    pesos = np.array([0.30, 0.59, 0.11], dtype=np.float32)
    plano = rgb.reshape(-1, 3).astype(np.float32)
    dif = plano[:, None, :] - pal[None, :, :].astype(np.float32)
    idx = np.argmin((dif ** 2 * pesos).sum(axis=2), axis=1)
    return pal[idx].reshape(rgb.shape).astype(np.uint8)


def processar(quadros: list[Path], tamanho: int, tolerancia: float, margem: float) -> list[Image.Image]:
    imgs = [np.asarray(Image.open(q).convert("RGB")) for q in quadros]
    fundo = cor_de_fundo(imgs[0])
    mascaras = [mascara(i, fundo, tolerancia) for i in imgs]
    caixa = recorte_comum(mascaras, margem)
    pal = np.array([[int(h[i:i + 2], 16) for i in (1, 3, 5)] for h in cores()], dtype=np.uint8)

    saida = []
    for img, masc in zip(imgs, mascaras):
        rgba = np.dstack([img, (masc * 255).astype(np.uint8)])
        quadro = Image.fromarray(rgba, "RGBA").crop(caixa)
        # Reduz com média (BOX): cada pixel final resume um bloco do vídeo.
        pequeno = np.asarray(quadro.resize((tamanho, tamanho), Image.Resampling.BOX))
        cor = na_paleta(pequeno[:, :, :3], pal)
        alfa = np.where(pequeno[:, :, 3] >= 128, 255, 0).astype(np.uint8)
        saida.append(Image.fromarray(np.dstack([cor, alfa]), "RGBA"))
    return saida


def folha(quadros: list[Image.Image]) -> Image.Image:
    t = quadros[0].width
    img = Image.new("RGBA", (t * len(quadros), t), (0, 0, 0, 0))
    for i, q in enumerate(quadros):
        img.paste(q, (i * t, 0))
    return img


def ampliar(img: Image.Image, fator: int, fundo: str = "#1a1626") -> Image.Image:
    base = Image.new("RGBA", img.size, fundo)
    base.alpha_composite(img)
    return base.resize((img.width * fator, img.height * fator), Image.Resampling.NEAREST)


def folha_de_contato(quadros: list[Path], destino: Path) -> None:
    miniaturas = [Image.open(q).convert("RGB") for q in quadros]
    largura = 160
    alt = int(miniaturas[0].height * largura / miniaturas[0].width)
    colunas = 8
    linhas = (len(miniaturas) + colunas - 1) // colunas
    img = Image.new("RGB", (colunas * largura, linhas * (alt + 14)), "#0d0b14")
    d = ImageDraw.Draw(img)
    for i, m in enumerate(miniaturas):
        x, y = (i % colunas) * largura, (i // colunas) * (alt + 14)
        img.paste(m.resize((largura, alt)), (x, y + 14))
        d.text((x + 3, y + 1), str(i + 1), fill="#f2d95a")
    img.save(destino)


def main() -> None:
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("video", type=Path)
    p.add_argument("--nome", default="teste", help="caminho dentro de assets/sprites, sem .png (ex.: player/slash_side)")
    p.add_argument("--inicio", type=float, help="segundo onde começa o trecho")
    p.add_argument("--fim", type=float, help="segundo onde termina o trecho")
    p.add_argument("--quadros", type=int, default=4, help="quantos quadros pegar, espaçados por igual")
    p.add_argument("--escolher", help="números dos quadros a usar (da folha de contato), ex.: 3,7,9")
    p.add_argument("--tamanho", type=int, default=32, help="lado do quadro em px (padrão 32)")
    p.add_argument("--tolerancia", type=float, default=40.0, help="o quanto uma cor pode diferir do fundo e ainda ser fundo")
    p.add_argument("--margem", type=float, default=0.08, help="folga em volta do personagem (0.08 = 8%%)")
    p.add_argument("--listar", action="store_true", help="só gera a folha de contato numerada")
    a = p.parse_args()

    with tempfile.TemporaryDirectory() as tmp:
        todos = extrair_quadros(a.video, a.inicio, a.fim, Path(tmp))
        destino = RAIZ / "assets" / "sprites" / f"{a.nome}.png"
        destino.parent.mkdir(parents=True, exist_ok=True)

        if a.listar:
            contato = destino.with_name(destino.stem + "_contato.png")
            folha_de_contato(todos, contato)
            print(f"{len(todos)} quadros -> {contato}")
            return

        if a.escolher:
            idx = [int(n) - 1 for n in a.escolher.split(",")]
        else:
            n = min(a.quadros, len(todos))
            idx = [round(i * (len(todos) - 1) / max(n - 1, 1)) for i in range(n)]
        escolhidos = [todos[i] for i in idx]

        sprites = processar(escolhidos, a.tamanho, a.tolerancia, a.margem)
        f = folha(sprites)
        f.save(destino)
        ampliar(f, 8).save(destino.with_name(destino.stem + "_previa.png"))
        gif = [ampliar(s, 8).convert("RGB") for s in sprites]
        gif[0].save(destino.with_name(destino.stem + "_previa.gif"), save_all=True,
                    append_images=gif[1:], duration=100, loop=0)
        print(f"{len(sprites)} quadros de {a.tamanho}px -> {destino}")
        print("prévias: *_previa.png e *_previa.gif (só pra olhar, não vão pro jogo)")


if __name__ == "__main__":
    main()
