#!/usr/bin/env python3
"""Gera assets/demo.gif e assets/print.png (820x460) a partir da
saída REAL de `./bin/ara374 demo`, desenhada como folha de
partitura: pauta de cinco linhas, notas do espectro do Petersen
e barra final. Só PIL + fontes DejaVu do sistema.
"""
import os
import subprocess

from PIL import Image, ImageDraw, ImageFont

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LARGURA, ALTURA = 820, 460
PAPEL = (247, 241, 222)
PAUTA = (201, 185, 141)
TINTA = (38, 50, 74)
SEPIA = (107, 93, 63)
VERMELHO = (166, 60, 48)

FONTE_MONO = "/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf"
FONTE_SERIF = "/usr/share/fonts/truetype/dejavu/DejaVuSerif-Bold.ttf"
FONTE_SERIF_IT = "/usr/share/fonts/truetype/dejavu/DejaVuSerif-Italic.ttf"

# espectro de A do Petersen: as notas da pauta do cabeçalho
ESPECTRO_PETERSEN = [3, 1, 1, 1, 1, 1, -2, -2, -2, -2]


def folha():
    img = Image.new("RGB", (LARGURA, ALTURA), PAPEL)
    d = ImageDraw.Draw(img)
    # pautas de cinco linhas ao fundo, como papel de partitura
    for topo in range(18, ALTURA, 92):
        for i in range(5):
            y = topo + i * 11
            if y < ALTURA:
                d.line([(0, y), (LARGURA, y)], fill=PAUTA, width=1)
    return img


def nota(d, cx, cy, cor=TINTA):
    """Nota: cabeça elíptica inclinada e haste."""
    d.ellipse([cx - 8, cy - 6, cx + 8, cy + 6], fill=cor)
    d.line([(cx + 7, cy), (cx + 7, cy - 30)], fill=cor, width=2)


def cabecalho(d):
    fonte = ImageFont.truetype(FONTE_SERIF, 20)
    d.text((36, 12), "PARTITURA — o espectro do Petersen", font=fonte,
           fill=TINTA)
    fonte2 = ImageFont.truetype(FONTE_MONO, 13)
    d.text((36, 40), "$ ./bin/ara374 demo", font=fonte2, fill=SEPIA)
    # as dez notas do espectro, à direita do título:
    # λ=3 acima da pauta, λ=1 na linha, λ=-2 abaixo
    centro = 40
    for i, lam in enumerate(ESPECTRO_PETERSEN):
        cx = 520 + i * 28
        cy = centro - lam * 7
        if lam > 2:
            d.line([(cx - 12, centro - 21), (cx + 12, centro - 21)],
                   fill=SEPIA, width=1)
        nota(d, cx, cy)


def desenha_linhas(img, linhas, y0=72, passo=16, tamanho=14):
    d = ImageDraw.Draw(img)
    fonte = ImageFont.truetype(FONTE_MONO, tamanho)
    for i, linha in enumerate(linhas):
        d.text((36, y0 + i * passo), linha, font=fonte, fill=TINTA)


def barra_final(img):
    """Barra final de partitura e assinatura em vermelho."""
    d = ImageDraw.Draw(img)
    x = LARGURA - 42
    d.line([(x, 96), (x, 400)], fill=TINTA, width=2)
    d.line([(x + 8, 96), (x + 8, 400)], fill=TINTA, width=6)
    fonte = ImageFont.truetype(FONTE_SERIF_IT, 17)
    texto = "fim — λ = 3, 1, 1, 1, 1, 1, -2, -2, -2, -2"
    caixa = d.textbbox((0, 0), texto, font=fonte)
    d.text((LARGURA - 60 - (caixa[2] - caixa[0]), ALTURA - 26), texto,
           font=fonte, fill=VERMELHO)


def main():
    demo = subprocess.run([os.path.join(RAIZ, "bin", "ara374"), "demo"],
                          capture_output=True, text=True,
                          encoding="utf-8", check=True).stdout
    linhas = demo.rstrip("\n").split("\n")

    # print.png: a demo inteira na folha de partitura
    img = folha()
    cabecalho(ImageDraw.Draw(img))
    desenha_linhas(img, linhas, y0=70, passo=13, tamanho=13)
    barra_final(img)
    img.save(os.path.join(RAIZ, "assets", "print.png"))

    # demo.gif: as linhas vão sendo escritas na pauta (janela
    # rolante de 22 linhas) e a barra final entra no fim; ~15 s.
    visiveis = 22
    quadros = []
    reveladas = list(range(2, len(linhas) + 1, 2))
    if reveladas[-1] != len(linhas):
        reveladas.append(len(linhas))
    for n in reveladas:
        img = folha()
        cabecalho(ImageDraw.Draw(img))
        janela = linhas[max(0, n - visiveis):n]
        desenha_linhas(img, janela, y0=76, passo=16, tamanho=14)
        quadros.append(img)
    for _ in range(4):
        img = folha()
        cabecalho(ImageDraw.Draw(img))
        desenha_linhas(img, linhas[-visiveis:], y0=76, passo=16,
                       tamanho=14)
        barra_final(img)
        quadros.append(img)
    duracao = round(15000 / len(quadros))
    quadros[0].save(os.path.join(RAIZ, "assets", "demo.gif"),
                    save_all=True, append_images=quadros[1:],
                    duration=duracao, loop=0)
    print("demo.gif: %d quadros de %d ms (%.1f s); print.png ok"
          % (len(quadros), duracao, len(quadros) * duracao / 1000))


if __name__ == "__main__":
    main()
