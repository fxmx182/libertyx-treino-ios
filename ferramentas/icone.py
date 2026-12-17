#!/usr/bin/env python3
"""Gera o icone do app: um halter em ouro sobre o fundo da familia LibertyX.

Uso: ferramentas/blender.sh ferramentas/icone.py
     Renderiza a silhueta (workbench, filme transparente, 4x maior para o
     antialias) e grava o PNG RGB SEM alfa no appiconset. As cores do fundo e
     do ouro saem de externos/marca/icone-player.png (a familia LibertyX).
"""
import math
import os
import struct
import zlib

import bpy
import numpy

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TAM = 1024          # lado do icone
SS = 4              # superamostragem: o antialias e a media de blocos SSxSS
PASTA = os.path.join(RAIZ, "App/Resources/Assets.xcassets/AppIcon.appiconset")
MARCA = os.path.join(RAIZ, "externos/marca/icone-player.png")
CAIXA = 1.39        # lado do quadro em metros (o halter tem 1,0 de largura)
GOLFO = 0.09        # quanto o brilho radial clareia o fundo no centro-alto
LUM = numpy.array([0.30, 0.59, 0.11])


# MARK: - Cena do Blender

def limpa_cena():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def cilindro(raio, profundidade, x):
    """Um cilindro deitado (eixo X) com as quinas arredondadas."""
    bpy.ops.mesh.primitive_cylinder_add(vertices=64, radius=raio, depth=profundidade,
                                        location=(x, 0, 0), rotation=(0, math.pi / 2, 0))
    quinas = bpy.context.object.modifiers.new("Arredonda", "BEVEL")
    quinas.width = 0.05
    quinas.segments = 4


def halter():
    """Barra fina + um disco grande e uma trava pequena em cada ponta."""
    cilindro(0.055, 0.86, 0.0)                      # barra
    for sinal in (-1, 1):
        cilindro(0.27, 0.18, sinal * 0.36)          # disco
        cilindro(0.09, 0.06, sinal * 0.475)         # trava


def renderiza():
    """Silhueta do halter: workbench sem luz, fundo transparente, 4x maior."""
    cena = bpy.context.scene
    cena.render.engine = "BLENDER_WORKBENCH"
    cena.render.resolution_x = TAM * SS
    cena.render.resolution_y = TAM * SS
    cena.render.resolution_percentage = 100
    cena.render.film_transparent = True
    cena.display.shading.color_type = "SINGLE"
    cena.display.shading.single_color = (1.0, 1.0, 1.0)
    camera = bpy.data.cameras.new("Camera")
    camera.type = "ORTHO"
    camera.ortho_scale = CAIXA
    no = bpy.data.objects.new("Camera", camera)
    cena.collection.objects.link(no)
    no.location = (0, 0, 3)          # rotacao identidade: olha para -Z, Y para cima
    cena.camera = no
    caminho = os.path.join(RAIZ, ".cache-avatar", "icone-silueta.png")
    os.makedirs(os.path.dirname(caminho), exist_ok=True)
    cena.render.filepath = caminho
    bpy.ops.render.render(write_still=True)
    return caminho


# MARK: - Pixels

def le_pixels(caminho):
    """RGBA de um PNG nos valores do arquivo (sem conversao de cor), de cima."""
    imagem = bpy.data.images.load(caminho)
    imagem.colorspace_settings.name = "Non-Color"
    largura, altura = imagem.size
    pixels = numpy.empty(len(imagem.pixels), dtype=numpy.float32)
    imagem.pixels.foreach_get(pixels)
    tela = pixels.reshape(altura, largura, 4)[::-1].copy()  # no Blender a 0 e embaixo
    bpy.data.images.remove(imagem)
    return tela


def mascara():
    """Silhueta do halter em 1024x1024, com o antialias da media dos blocos."""
    silhueta = le_pixels(renderiza())[:, :, 3]
    return silhueta.reshape(TAM, SS, TAM, SS).mean(axis=(1, 3))


def cores_da_marca():
    """(fundo, ouro_claro, ouro_escuro) medidos no icone da familia."""
    marca = le_pixels(MARCA)[:, :, :3]
    brilho = marca @ LUM
    fundo = marca[brilho < 0.22].mean(axis=0)
    quente = marca[(marca[:, :, 0] > marca[:, :, 2] + 0.15) & (brilho > 0.35)]
    ordem = numpy.argsort(quente @ LUM)
    quarto = max(len(ordem) // 4, 1)
    return fundo, quente[ordem[-quarto:]].mean(axis=0), quente[ordem[:quarto]].mean(axis=0)


def desenha():
    """Fundo escuro com brilho radial + halter em ouro com degradê."""
    eixo = numpy.arange(TAM, dtype=numpy.float32) / (TAM - 1)
    x, y = eixo[None, :], eixo[:, None]            # 0 a 1; y = 0 no topo
    d = numpy.sqrt((x - 0.5) ** 2 + (y - 0.22) ** 2)
    fundo, claro, escuro = cores_da_marca()
    tela = fundo + GOLFO * numpy.clip(1.0 - d / 0.62, 0.0, 1.0)[:, :, None] ** 1.5
    # degradê do ouro: claro no alto a esquerda -> âmbar embaixo a direita
    t = numpy.clip(0.5 + ((x + (1.0 - y)) / 2.0 - 0.5) * 1.6, 0.0, 1.0)
    ouro = claro * (1.0 - t[:, :, None]) + escuro * t[:, :, None]
    alpha = mascara()[:, :, None]
    return numpy.clip(tela * (1.0 - alpha) + ouro * alpha, 0.0, 1.0)


# MARK: - PNG (RGB, sem alfa; nada de PIL)

def escreve_png(rgb, caminho):
    # cada linha do PNG comeca com o byte de filtro (0 = sem filtro)
    linhas = (rgb * 255.0).astype(numpy.uint8).reshape(rgb.shape[0], -1)
    bruto = zlib.compress(numpy.concatenate(
        [numpy.zeros((rgb.shape[0], 1), numpy.uint8), linhas], axis=1).tobytes(), 9)

    def pedaco(tipo, conteudo):
        # o CRC cobre tipo + conteudo (o tamanho fica de fora)
        return (struct.pack(">I", len(conteudo)) + tipo + conteudo
                + struct.pack(">I", zlib.crc32(tipo + conteudo) & 0xFFFFFFFF))

    with open(caminho, "wb") as arq:
        arq.write(b"\x89PNG\r\n\x1a\n")
        arq.write(pedaco(b"IHDR", struct.pack(">IIBBBBB", rgb.shape[1], rgb.shape[0], 8, 2, 0, 0, 0)))
        arq.write(pedaco(b"IDAT", bruto))
        arq.write(pedaco(b"IEND", b""))


def reduz(rgb, lado):
    """Amostra o quadro para `lado x lado` (o icone tem 1024, o aviso 120)."""
    passo = rgb.shape[0] / lado
    indice = (numpy.arange(lado) * passo).astype(int)
    return rgb[indice][:, indice]


def main():
    limpa_cena()
    halter()
    tela = desenha()
    os.makedirs(PASTA, exist_ok=True)
    os.makedirs(os.path.join(RAIZ, "previas"), exist_ok=True)
    escreve_png(tela, os.path.join(PASTA, "icone-1024.png"))
    escreve_png(reduz(tela, 120), os.path.join(RAIZ, "previas", "icone-120.png"))
    print("ICONE", os.path.join(PASTA, "icone-1024.png"), TAM, "x", TAM, "RGB sem alfa")


main()