#!/usr/bin/env python3
"""Renderiza a previa do humano: frente e lado lado a lado, 900x900.

Uso: ferramentas/blender.sh ferramentas/avatar/renderizar_parado.py mulher
     (le .cache-avatar/humano-<sexo>.blend e grava previas/avatar/humano-<sexo>.png)
"""
import math
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
if AQUI not in sys.path:
    sys.path.insert(0, AQUI)

import bpy
import numpy

from util_humanos import CACHE, PREVIAS

LARGURA, ALTURA = 450, 900  # cada vista; as duas juntas dao 900 x 900
CAIXA = 1.95                # altura do quadro em metros (o corpo tem 1,75)
CINZA = (0.85, 0.85, 0.85)  # fundo cinza claro (rgb)
# (nome, posicao da camera em x/y, rotacao da camera)
VISTAS = [("frente", (0.0, -4.0), (math.pi / 2, 0.0, 0.0)),
          ("lado", (4.0, 0.0), (math.pi / 2, 0.0, math.pi / 2))]


def prepara_cena():
    """Motor rapido (workbench), texturas nas cores e fundo transparente.

    O workbench sem janela ignora a cor do mundo (fica sempre no cinza escuro
    do tema), entao renderizamos com o filme transparente e o fundo cinza claro
    entra na juncao, pelo alpha.
    """
    cena = bpy.context.scene
    cena.render.engine = "BLENDER_WORKBENCH"
    cena.render.resolution_x = LARGURA
    cena.render.resolution_y = ALTURA
    cena.render.resolution_percentage = 100
    cena.render.film_transparent = True
    cena.display.shading.color_type = "TEXTURE"
    cena.display.shading.light = "STUDIO"
    return cena


def camera_de(nome, x, y, rotacao):
    dados = bpy.data.cameras.new(nome)
    dados.type = "ORTHO"
    dados.ortho_scale = CAIXA
    camera = bpy.data.objects.new(nome, dados)
    bpy.context.scene.collection.objects.link(camera)
    camera.location = (x, y, 1.75 / 2)  # olha na altura do meio do corpo
    camera.rotation_euler = rotacao
    bpy.context.scene.camera = camera
    return camera


def junta_esquerda_direita(caminhos, saida_png):
    """Cola as duas metades 450x900 num quadro unico de 900x900, sobre o cinza.

    Tudo em "Non-Color": os pixels saem e voltam como estao no arquivo, sem
    a gerenciador de cor reconverter (senao a previa fica escura).
    """
    tela = numpy.full((ALTURA, LARGURA * 2, 3), CINZA, dtype=numpy.float32)
    for indice, caminho in enumerate(caminhos):
        imagem = bpy.data.images.load(caminho)
        imagem.colorspace_settings.name = "Non-Color"
        pixels = numpy.empty(len(imagem.pixels), dtype=numpy.float32)
        imagem.pixels.foreach_get(pixels)
        metade = pixels.reshape(ALTURA, LARGURA, 4)
        recorte = tela[:, indice * LARGURA:(indice + 1) * LARGURA, :]
        recorte[:] = metade[:, :, :3] * metade[:, :, 3:4] + recorte * (1.0 - metade[:, :, 3:4])
        bpy.data.images.remove(imagem)
    quadro = bpy.data.images.new("Previa", width=LARGURA * 2, height=ALTURA, alpha=True)
    quadro.colorspace_settings.name = "Non-Color"
    quadro.pixels.foreach_set(numpy.dstack([tela, numpy.ones_like(tela[:, :, :1])]).ravel())
    quadro.filepath_raw = saida_png
    quadro.file_format = "PNG"
    quadro.save()
    bpy.data.images.remove(quadro)


def main():
    sexo = sys.argv[sys.argv.index("--") + 1]
    blend = os.path.join(CACHE, f"humano-{sexo}.blend")
    bpy.ops.wm.open_mainfile(filepath=blend)
    cena = prepara_cena()
    caminhos = [os.path.join(CACHE, f"previa-{sexo}-{nome}.png") for nome, _, _ in VISTAS]
    for indice, (nome, (x, y), rotacao) in enumerate(VISTAS):
        camera_de(nome, x, y, rotacao)
        cena.render.filepath = caminhos[indice]
        bpy.ops.render.render(write_still=True)
    os.makedirs(PREVIAS, exist_ok=True)
    png = os.path.join(PREVIAS, f"humano-{sexo}.png")
    junta_esquerda_direita(caminhos, png)
    for caminho in caminhos:
        os.remove(caminho)
    print("PNG", png)


main()