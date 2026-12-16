#!/usr/bin/env python3
"""O `display_type = WIRE` aparece na renderizacao? (prova da 007f)

Abre .cache-avatar/anim-agachamento-livre-homem.blend, poe a barra na mao, liga
o arame e imprime o `display_type` de cada peca. Depois grava um quadro de lado
perto do ombro, em 300x400 sem reducao, para ver na imagem se a anilha sai em
arame ou solida.

Uso: ferramentas/blender.sh ferramentas/avatar/prova_arame.py
"""
import math
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
if AQUI not in sys.path:
    sys.path.insert(0, AQUI)

import bpy
from mathutils import Vector

from anim_core import exercicio
from renderizar_animacao import arame, cria_objetos, posicionar
from util_humanos import CACHE

QUADRO = 0
TAMANHO = (300, 400)
ESCALA = 0.60  # 60 cm de altura na imagem
LADO = (math.pi / 2, 0.0, math.pi / 2)  # olha ao longo de -X


def main():
    bpy.ops.wm.open_mainfile(filepath=os.path.join(CACHE, "anim-agachamento-livre-homem.blend"))
    rig = next(obj for obj in bpy.data.objects if obj.type == "ARMATURE")
    objetos_do_exercicio = exercicio("agachamento-livre")["animacao"].get("objetos", [])
    objetos = cria_objetos(objetos_do_exercicio)
    arame(objetos, objetos_do_exercicio, True)
    for obj in objetos:
        tipos = [obj.display_type] + [filho.display_type for filho in obj.children]
        print("PECA", obj.name, "display_type=", tipos)
    bpy.context.scene.frame_set(QUADRO + 1)
    bpy.context.view_layer.update()
    posicionar(objetos, objetos_do_exercicio, rig)
    bpy.context.scene.render.engine = "BLENDER_WORKBENCH"
    bpy.context.scene.render.resolution_x, bpy.context.scene.render.resolution_y = TAMANHO
    bpy.context.scene.render.resolution_percentage = 100
    bpy.context.scene.display.shading.color_type = "TEXTURE"
    bpy.context.scene.display.shading.light = "STUDIO"
    ombro = rig.matrix_world @ rig.pose.bones["upperarm01.L"].matrix.translation
    dados = bpy.data.cameras.new("prova")
    dados.type = "ORTHO"
    dados.ortho_scale = ESCALA
    camera = bpy.data.objects.new("prova", dados)
    bpy.context.scene.collection.objects.link(camera)
    camera.location = ombro + Vector((1.0, 0.0, 0.0))
    camera.rotation_euler = LADO
    bpy.context.scene.camera = camera
    caminho = os.path.join(CACHE, "prova-arame.png")
    bpy.context.scene.render.filepath = caminho
    bpy.ops.render.render(write_still=True)
    print("PNG", caminho)


main()