#!/usr/bin/env python3
"""Ícone do app: barra prateada com anilhas pretas sobre fundo colorido.
Uso: icone-classico.py <fundo: dourado|vermelho|azul|verde> <saida.png>"""
import sys
from PIL import Image, ImageDraw, ImageFilter, ImageChops

ESC = 4                      # desenha em 4096 e reduz (bordas lisas)
L = 1024 * ESC
FUNDOS = {  # (centro, borda) do degradê radial
    "dourado": ((255, 214, 92), (201, 138, 11)),
    "vermelho": ((196, 38, 44), (92, 10, 16)),
    "azul": ((40, 86, 160), (10, 26, 62)),
    "verde": ((30, 120, 84), (6, 46, 32)),
}

def s(v): return int(v * ESC)

def radial(centro, borda):
    m = Image.radial_gradient("L").resize((L, L))           # 0 no centro → 255 na borda
    m = m.point(lambda v: min(255, int(v * 1.25)))
    a = Image.new("RGB", (L, L), centro); b = Image.new("RGB", (L, L), borda)
    return Image.composite(b, a, m)

def metal(caixa, claro=(244, 246, 250), escuro=(120, 126, 136), raio=0):
    """Retângulo cromado: degradê vertical claro-escuro-claro-escuro."""
    x0, y0, x1, y1 = caixa; w, h = x1 - x0, y1 - y0
    faixa = Image.new("RGB", (1, h))
    paradas = [(0, escuro), (0.18, claro), (0.45, (200, 204, 212)), (0.62, escuro), (0.85, (180, 184, 192)), (1, (90, 94, 102))]
    for y in range(h):
        t = y / max(1, h - 1)
        for (t0, c0), (t1, c1) in zip(paradas, paradas[1:]):
            if t0 <= t <= t1:
                k = (t - t0) / (t1 - t0); faixa.putpixel((0, y), tuple(int(c0[i] + (c1[i] - c0[i]) * k) for i in range(3))); break
    img = faixa.resize((w, h)); mask = Image.new("L", (w, h), 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, w - 1, h - 1), radius=raio, fill=255)
    return img, mask, (x0, y0)

def anilha(caixa, raio):
    """Anilha preta vista de lado, com brilho fino na borda de cima."""
    x0, y0, x1, y1 = caixa; w, h = x1 - x0, y1 - y0
    img = Image.new("RGB", (w, h)); d = ImageDraw.Draw(img)
    for x in range(w):  # leve volume horizontal
        t = abs(x / (w - 1) - 0.42) * 2
        c = int(38 - 22 * t); d.line([(x, 0), (x, h)], fill=(c, c, c + 2))
    mask = Image.new("L", (w, h), 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, w - 1, h - 1), radius=raio, fill=255)
    brilho = Image.new("L", (w, h), 0)
    ImageDraw.Draw(brilho).rounded_rectangle((0, 0, w - 1, h - 1), radius=raio, outline=110, width=s(3))
    interno = Image.new("L", (w, h), 0)
    ImageDraw.Draw(interno).rounded_rectangle((s(6), s(6), w - 1 - s(6), h - 1 - s(6)), radius=max(1, raio - s(6)), outline=40, width=s(2))
    img = Image.composite(Image.new("RGB", (w, h), (150, 152, 158)), img, brilho)
    img = Image.composite(Image.new("RGB", (w, h), (70, 72, 78)), img, interno)
    return img, mask, (x0, y0)

def desenhar(fundo):
    base = radial(*FUNDOS[fundo])
    camada = Image.new("RGBA", (L, L), (0, 0, 0, 0))
    def colar(trio):
        img, mask, pos = trio; camada.paste(img.convert("RGBA"), pos, mask)
    cy = s(512)
    colar(metal((s(200), cy - s(22), s(824), cy + s(22)), raio=s(8)))               # barra
    for lado in (-1, 1):
        def x(v): return s(512 + lado * v)
        def caixa(a, b, h): return (min(x(a), x(b)), cy - s(h), max(x(a), x(b)), cy + s(h))
        colar(metal(caixa(196, 218, 52), raio=s(7)))                                # trava interna
        colar(anilha(caixa(218, 290, 236), s(26)))                                  # anilha grande
        colar(anilha(caixa(293, 345, 182), s(22)))                                  # anilha média
        colar(anilha(caixa(348, 382, 126), s(16)))                                  # anilha pequena
        colar(metal(caixa(382, 400, 42), raio=s(6)))                                # presilha
        colar(metal(caixa(400, 446, 30), raio=s(9)))                                # ponta da barra
    sombra = camada.split()[3].filter(ImageFilter.GaussianBlur(s(18)))
    sombra = ImageChops.offset(sombra, 0, s(22)).point(lambda v: int(v * 0.55))
    base.paste(Image.new("RGB", (L, L), (0, 0, 0)), (0, 0), sombra)
    base.paste(camada, (0, 0), camada)
    return base.resize((1024, 1024), Image.LANCZOS)

if __name__ == "__main__":
    desenhar(sys.argv[1]).save(sys.argv[2], optimize=True)
