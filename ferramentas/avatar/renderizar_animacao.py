#!/usr/bin/env python3
"""Previa da animacao: 6 quadros (t = 0, 1/6, ...) em 2 linhas, lado e frente.

Abre .cache-avatar/anim-<id>-<sexo>.blend, poe os objetos do exercicio (barra e
halter no meio das maos do humano; banco e barra fixa parados) e grava
previas/avatar/<id>-<sexo>.png. Workbench com textura, 300x400 por quadro.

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
from mathutils import Matrix, Vector

from anim_core import exercicio, quadros
from util_humanos import CACHE, PREVIAS

LARGURA, ALTURA = 300, 400  # cada quadro da grade (6 colunas x 2 linhas)
CAIXA_ALTA = 2.6            # quadro em metros quando tem barra fixa (2,25 m)
CAIXA_COMUM = 2.0
CINZA = (0.85, 0.85, 0.85)
FERRO = (0.30, 0.30, 0.33, 1.0)
COR_BANCO = (0.22, 0.30, 0.48, 1.0)
MAO = 0.05  # a mao humana e a cabeca do `wrist` mais 5 cm na direcao do osso
VISTAS = [("lado", (4.0, 0.0), (math.pi / 2, 0.0, math.pi / 2)),
          ("frente", (0.0, -4.0), (math.pi / 2, 0.0, 0.0))]


def prepara_cena(caixa, altura_camera):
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


def camera_de(nome, x, y, caixa, altura):
    dados = bpy.data.cameras.new(nome)
    dados.type = "ORTHO"
    dados.ortho_scale = caixa
    camera = bpy.data.objects.new(nome, dados)
    bpy.context.scene.collection.objects.link(camera)
    camera.location = (x, y, altura / 2.0)
    camera.rotation_euler = (math.pi / 2, 0.0, 0.0 if y < 0 else math.pi / 2)
    bpy.context.scene.camera = camera


def material(nome, cor):
    mat = bpy.data.materials.new(nome)
    mat.diffuse_color = cor
    return mat


def cilindro(nome, raio, profundidade, cor):
    bpy.ops.mesh.primitive_cylinder_add(radius=raio, depth=profundidade, vertices=20)
    obj = bpy.context.active_object
    obj.name = nome
    obj.data.materials.append(material(nome, cor))
    return obj


def barra(nome, comprimento, raio, anilha):
    """Cilindro + 2 anilhas nas pontas (eixo Z local, como os cilindros do Blender)."""
    obj = cilindro(nome, raio, comprimento, FERRO)
    if anilha <= 0:
        return obj
    for sinal in (-1, 1):
        disco = cilindro(f"{nome}-anilha{sinal}", anilha, 0.03, FERRO)
        disco.location = (0.0, 0.0, sinal * (comprimento / 2 - 0.03))
        disco.parent = obj
    return obj


def halter(nome):
    obj = cilindro(nome, 0.018, 0.16, FERRO)
    for sinal in (-1, 1):
        disco = cilindro(f"{nome}-disco{sinal}", 0.055, 0.025, FERRO)
        disco.location = (0.0, 0.0, sinal * 0.07)
        disco.parent = obj
    return obj


def caixa_objeto(nome, largura, altura, comprimento, cor):
    bpy.ops.mesh.primitive_cube_add(size=1.0)
    obj = bpy.context.active_object
    obj.name = nome
    obj.scale = (largura, comprimento, altura)
    obj.data.materials.append(material(nome, cor))
    return obj


def cria_objetos(objetos_do_exercicio):
    """Um objeto por entrada do JSON do exercicio (na pose de descanso)."""
    criados = []
    for indice, objeto in enumerate(objetos_do_exercicio):
        tipo = objeto.get("tipo")
        if tipo == "barra":
            criados.append(barra(f"objeto{indice}", 1.8, 0.014, 0.22))
        elif tipo == "halter":
            criados.append(halter(f"objeto{indice}"))
        elif tipo == "banco":
            posicao = objeto.get("posicao") or [0.0, 0.45, -0.10]
            tamanho = objeto.get("tamanho") or [0.30, posicao[1], 1.20]
            obj = caixa_objeto(f"objeto{indice}", tamanho[0], posicao[1], tamanho[2], COR_BANCO)
            obj.location = (posicao[0], -posicao[2], posicao[1] / 2.0)
            criados.append(obj)
        elif tipo == "barraFixa":
            posicao = objeto.get("posicao") or [0.0, 2.25, 0.0]
            obj = barra(f"objeto{indice}", 1.2, 0.02, 0.0)
            obj.rotation_mode = "QUATERNION"
            obj.rotation_quaternion = Vector((1.0, 0.0, 0.0)).to_track_quat("Z", "Y")
            obj.location = (posicao[0], -posicao[2], posicao[1])
            criados.append(obj)
    return criados


def maos(rig, mundo):
    """Posicao no mundo de cada mao humana (`wrist` + 5 cm)."""
    saida = {}
    for lado, sufixo in (("E", ".L"), ("D", ".R")):
        matriz = mundo @ rig.pose.bones[f"wrist{sufixo}"].matrix
        direcao = (matriz @ Vector((0.0, MAO, 0.0)) - matriz.translation).normalized()
        saida[f"mao{lado}"] = matriz.translation + direcao * MAO
    return saida


def posicionar(objetos, objetos_do_exercicio, rig, mundo):
    """Move barra/halter para as maos do humano; banco e barra fixa ficam parados."""
    pontos = maos(rig, mundo)
    for obj, objeto in zip(objetos, objetos_do_exercicio):
        preso = objeto.get("presoEm") or []
        if not preso:
            continue
        alvos = [pontos[nome] for nome in preso if nome in pontos]
        if not alvos:
            continue
        obj.location = sum(alvos, Vector()) / len(alvos)
        if len(alvos) == 2:
            direcao = (alvos[0] - alvos[1]).normalized()
            obj.rotation_mode = "QUATERNION"
            obj.rotation_quaternion = direcao.to_track_quat("Z", "Y")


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
    mundo = rig.matrix_world
    dados = quadros(identidade)
    exercicio_do_json = exercicio(identidade)
    objetos = cria_objetos(exercicio_do_json["animacao"].get("objetos", []))
    alta = any(o.get("tipo") == "barraFixa" for o in exercicio_do_json["animacao"]["objetos"])
    caixa = CAIXA_ALTA if alta else CAIXA_COMUM
    cena = prepara_cena(caixa, 1.75)
    quadros_escolhidos = [min(len(dados) - 1, round(t * len(dados))) for t in (0, 1 / 6, 2 / 6,
                                                                               3 / 6, 4 / 6, 5 / 6)]
    os.makedirs(PREVIAS, exist_ok=True)
    caminhos_por_vista = [[] for _ in VISTAS]
    for indice in quadros_escolhidos:
        bpy.context.scene.frame_set(indice + 1)
        bpy.context.view_layer.update()
        posicionar(objetos, exercicio_do_json["animacao"]["objetos"], rig, mundo)
        for linha, (vista, (x, y), _) in enumerate(VISTAS):
            camera_de(f"cam-{vista}-{indice}", x, y, caixa, 1.75)
            caminho = os.path.join(CACHE, f"previa-{identidade}-{sexo}-{vista}-{indice}.png")
            cena.render.filepath = caminho
            bpy.ops.render.render(write_still=True)
            caminhos_por_vista[linha].append(caminho)
    png = os.path.join(PREVIAS, f"{identidade}-{sexo}.png")
    junta_grade_por_vista(caminhos_por_vista, png)
    for caminhos in caminhos_por_vista:
        for caminho in caminhos:
            os.remove(caminho)
    print("PNG", png, "QUADROS", quadros_escolhidos)


main()