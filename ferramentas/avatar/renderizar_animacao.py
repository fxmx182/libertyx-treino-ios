#!/usr/bin/env python3
"""Previa da animacao (007f): grade de 6 quadros, lado e frente.

Abre .cache-avatar/anim-<id>-<sexo>.blend, poe os objetos do exercicio (barra e
halter nas maos do humano; banco e barra fixa parados) e grava
previas/avatar/<id>-<sexo>.png. A camera ortografica e FIXA e enquadra o corpo
e os objetos em TODOS os quadros (10% de margem) — nada cortado; na vista de
lado as anilhas e os halteres vao em arame para nao tapar o corpo.

Uso: ferramentas/blender.sh ferramentas/avatar/renderizar_animacao.py <id> <sexo>
"""
import math
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
if AQUI not in sys.path:
    sys.path.insert(0, AQUI)

import bpy
import numpy
from mathutils import Vector

from anim_core import exercicio, quadros
from objetos_previa import cria_objetos, posicionar
from util_humanos import CACHE, PREVIAS

LARGURA, ALTURA = 300, 400  # cada quadro da grade (6 colunas x 2 linhas)
PROP = LARGURA / ALTURA
MARGEM = 0.10  # folga em volta do recorte (pedido da 007f)
GUARDAR_QUADROS = False  # guarda os PNG de cada quadro (debug)
CINZA = (0.85, 0.85, 0.85)
# (vista, deslocamento da camera, eixo horizontal no mundo, eixo vertical)
VISTAS = [("lado", Vector((4.0, 0.0)), 1, 2), ("frente", Vector((0.0, -4.0)), 0, 2)]


def prepara_cena():
    """Workbench rapido, texturas nas cores e fundo transparente."""
    cena = bpy.context.scene
    cena.render.engine = "BLENDER_WORKBENCH"
    cena.render.resolution_x = LARGURA
    cena.render.resolution_y = ALTURA
    cena.render.resolution_percentage = 100
    cena.render.film_transparent = True
    cena.display.shading.color_type = "TEXTURE"
    cena.display.shading.light = "STUDIO"
    return cena


def limites_do_objeto(obj):
    """(minimo, maximo) da caixa do objeto e dos filhos no mundo.

    Cada filho ja tem o `matrix_world` com o pai dentro, entao nao se multiplica
    a matriz do pai duas vezes (o erro dava uma caixa duas vezes maior).
    """
    minimo, maximo = Vector((1e9,) * 3), Vector((-1e9,) * 3)
    for alvo in [obj] + list(obj.children):
        matriz = numpy.array([list(linha) for linha in alvo.matrix_world])
        for canto in alvo.bound_box:
            ponto = matriz @ Vector((*canto, 1.0))
            for eixo in range(3):
                minimo[eixo] = min(minimo[eixo], ponto[eixo])
                maximo[eixo] = max(maximo[eixo], ponto[eixo])
    return minimo, maximo


def limites_da_malha(obj):
    """(minimo, maximo) dos vertices avaliados da malha, no mundo."""
    malha = obj.evaluated_get(bpy.context.evaluated_depsgraph_get()).data
    quantidade = len(malha.vertices)
    coordenadas = numpy.empty(quantidade * 3, dtype=numpy.float64)
    malha.vertices.foreach_get("co", coordenadas)
    matriz = numpy.array([list(linha) for linha in obj.matrix_world])
    pontos = coordenadas.reshape(-1, 3) @ matriz[:3, :3].T + matriz[:3, 3]
    return numpy.array(pontos.min(axis=0)), numpy.array(pontos.max(axis=0))


def limites(dados, objetos, objetos_do_exercicio, rig, malhas):
    """(minimo, maximo) do corpo e dos objetos em TODOS os quadros."""
    minimo, maximo = Vector((1e9,) * 3), Vector((-1e9,) * 3)
    for indice in range(len(dados)):
        bpy.context.scene.frame_set(indice + 1)
        bpy.context.view_layer.update()
        posicionar(objetos, objetos_do_exercicio, rig)
        amostras = [limites_da_malha(obj) for obj in malhas]
        amostras += [limites_do_objeto(obj) for obj in objetos]
        for baixo, alto in amostras:
            for eixo in range(3):
                minimo[eixo] = min(minimo[eixo], float(baixo[eixo]))
                maximo[eixo] = max(maximo[eixo], float(alto[eixo]))
    return minimo, maximo


def camera_fixa(vista, offset, eixo_h, eixo_v, minimo, maximo):
    """Camera ortografica fixa que enquadra o recorte em todos os quadros."""
    meio_h = (minimo[eixo_h] + maximo[eixo_h]) / 2.0
    meio_v = (minimo[eixo_v] + maximo[eixo_v]) / 2.0
    largura = maximo[eixo_h] - minimo[eixo_h]
    altura = maximo[eixo_v] - minimo[eixo_v]
    # A imagem e retrato (400 > 300) e o `ortho_scale` vale para o lado maior:
    # a altura. A largura sai por `escala * PROP` (conferido na previa: com a
    # outra convencao a barra cortava nas duas pontas).
    escala = max(altura, largura / PROP) * (1.0 + MARGEM)
    dados = bpy.data.cameras.new(f"cam-{vista}")
    dados.type = "ORTHO"
    dados.ortho_scale = escala
    camera = bpy.data.objects.new(f"cam-{vista}", dados)
    bpy.context.scene.collection.objects.link(camera)
    camera.location = (offset.x + (meio_h if eixo_h == 0 else 0.0),
                       offset.y + (meio_h if eixo_h == 1 else 0.0), meio_v)
    camera.rotation_euler = (math.pi / 2, 0.0, 0.0 if eixo_h == 0 else math.pi / 2)
    bpy.context.scene.camera = camera
    return camera


def arame(objetos, objetos_do_exercicio, ligado):
    """Na vista de lado, as anilhas nao tapam o corpo.

    O WIRE e o que a 007f pede, mas o Workbench 4.2 ignora o `display_type` na
    renderizacao (conferido em prova_arame.py: as anilhas ficam com WIRE e ainda
    assim saem solidas, cobrindo o tronco). O `hide_render` e o que resolve na
    imagem; a barra fica visivel e os halteres, que sao pequenos, tambem.
    """
    for obj, objeto in zip(objetos, objetos_do_exercicio):
        tipo = objeto.get("tipo")
        for alvo in [obj] + list(obj.children):
            alvo.display_type = "WIRE" if ligado else "TEXTURED"
            if tipo == "barra" and alvo != obj:
                alvo.hide_render = ligado


def junta_grade_por_vista(caminhos_por_vista, saida_png):
    """Cola as linhas (uma por vista, 6 quadros cada) num PNG unico, sobre o cinza."""
    tela = numpy.full((ALTURA * len(caminhos_por_vista), LARGURA * 6, 3), CINZA, dtype=numpy.float32)
    for linha, caminhos in enumerate(caminhos_por_vista):
        for coluna, caminho in enumerate(caminhos):
            imagem = bpy.data.images.load(caminho)
            imagem.colorspace_settings.name = "Non-Color"
            pixels = numpy.empty(len(imagem.pixels), dtype=numpy.float32)
            imagem.pixels.foreach_get(pixels)
            quadro = pixels.reshape(ALTURA, LARGURA, 4)
            recorte = tela[linha * ALTURA:(linha + 1) * ALTURA,
                           coluna * LARGURA:(coluna + 1) * LARGURA, :]
            recorte[:] = quadro[:, :, :3] * quadro[:, :, 3:4] + recorte * (1.0 - quadro[:, :, 3:4])
            bpy.data.images.remove(imagem)
    saida = bpy.data.images.new("Previa", width=LARGURA * 6, height=ALTURA * len(VISTAS), alpha=True)
    saida.colorspace_settings.name = "Non-Color"
    saida.pixels.foreach_set(numpy.dstack([tela, numpy.ones_like(tela[:, :, :1])]).ravel())
    saida.filepath_raw = saida_png
    saida.file_format = "PNG"
    saida.save()
    bpy.data.images.remove(saida)


def main():
    argumentos = sys.argv[sys.argv.index("--") + 1:]
    identidade, sexo = argumentos[0], argumentos[1]
    bpy.ops.wm.open_mainfile(filepath=os.path.join(CACHE, f"anim-{identidade}-{sexo}.blend"))
    rig = next(obj for obj in bpy.data.objects if obj.type == "ARMATURE")
    dados = quadros(identidade, sexo)
    exercicio_do_json = exercicio(identidade)["animacao"]
    objetos = cria_objetos(exercicio_do_json.get("objetos", []))
    malhas = [obj for obj in bpy.data.objects if obj.type == "MESH"]
    minimo, maximo = limites(dados, objetos, exercicio_do_json.get("objetos", []), rig, malhas)
    cena = prepara_cena()
    os.makedirs(PREVIAS, exist_ok=True)
    escolhidos = [round(t * (len(dados) - 1)) for t in (0, 1 / 6, 2 / 6, 3 / 6, 4 / 6, 5 / 6)]
    caminhos_por_vista = []
    for nome, offset, eixo_h, eixo_v in VISTAS:
        camera_fixa(nome, offset, eixo_h, eixo_v, minimo, maximo)
        arame(objetos, exercicio_do_json.get("objetos", []), nome == "lado")
        caminhos = []
        for indice in escolhidos:
            bpy.context.scene.frame_set(indice + 1)
            bpy.context.view_layer.update()
            posicionar(objetos, exercicio_do_json.get("objetos", []), rig)
            caminho = os.path.join(CACHE, f"previa-{identidade}-{sexo}-{nome}-{indice}.png")
            cena.render.filepath = caminho
            bpy.ops.render.render(write_still=True)
            caminhos.append(caminho)
        caminhos_por_vista.append(caminhos)
    png = os.path.join(PREVIAS, f"{identidade}-{sexo}.png")
    junta_grade_por_vista(caminhos_por_vista, png)
    for caminhos in caminhos_por_vista:
        for caminho in caminhos:
            if GUARDAR_QUADROS:
                continue
            os.remove(caminho)
    print("PNG", png, "QUADROS", escolhidos)


if __name__ == "__main__":
    main()