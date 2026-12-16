#!/usr/bin/env python3
"""Close da mao na previa (007f): a pegada e a flexao dos dedos.

Abre .cache-avatar/anim-<id>-<sexo>.blend, poe o quadro e renderiza duas cameras
de perto (frente e lado) com a mao direita no centro, em 300x300. Serve para
confere o sinal da flexao na imagem, como a 007f pede.

Uso: ferramentas/blender.sh ferramentas/avatar/prova_mao.py <id> <sexo> <quadro>
"""
import math
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
if AQUI not in sys.path:
    sys.path.insert(0, AQUI)

import bpy
from mathutils import Vector

from anim_core import exercicio, quadros
from renderizar_animacao import cria_objetos, posicionar
from util_humanos import CACHE

TAMANHO = 300
ESCALA = 0.50  # cada imagem cobre 50 cm (a mao tem ~18 cm)
LADO = (math.pi / 2, 0.0, 0.0)  # frente: olha ao longo de -Y
PERFIL = (math.pi / 2, 0.0, math.pi / 2)  # lado: olha ao longo de -X


def close(nome, rotacao, meio, offset):
    """Camera ortografica de perto no ponto `meio` (mundo)."""
    dados = bpy.data.cameras.new(nome)
    dados.type = "ORTHO"
    dados.ortho_scale = ESCALA
    camera = bpy.data.objects.new(nome, dados)
    bpy.context.scene.collection.objects.link(camera)
    camera.location = meio + offset
    camera.rotation_euler = rotacao
    bpy.context.scene.camera = camera


def main():
    argumentos = sys.argv[sys.argv.index("--") + 1:]
    identidade, sexo, quadro = argumentos[0], argumentos[1], int(argumentos[2])
    bpy.ops.wm.open_mainfile(filepath=os.path.join(CACHE, f"anim-{identidade}-{sexo}.blend"))
    rig = next(obj for obj in bpy.data.objects if obj.type == "ARMATURE")
    dados = quadros(identidade, sexo)
    objetos = cria_objetos(exercicio(identidade)["animacao"].get("objetos", []))
    bpy.context.scene.frame_set(quadro + 1)
    bpy.context.view_layer.update()
    posicionar(objetos, exercicio(identidade)["animacao"].get("objetos", []), rig)
    cena = bpy.context.scene
    cena.render.engine = "BLENDER_WORKBENCH"
    cena.render.resolution_x = TAMANHO
    cena.render.resolution_y = TAMANHO
    cena.render.resolution_percentage = 100
    cena.display.shading.light = "STUDIO"
    mao = rig.matrix_world @ rig.pose.bones["wrist.R"].matrix.translation
    for nome, rotacao, offset in (("frente", LADO, Vector((0.0, -0.5, 0.0))),
                                  ("lado", PERFIL, Vector((0.5, 0.0, 0.0)))):
        close(f"close-{nome}", rotacao, mao, offset)
        caminho = os.path.join(CACHE, f"close-{identidade}-{sexo}-{nome}.png")
        cena.render.filepath = caminho
        bpy.ops.render.render(write_still=True)
        print("PNG", caminho)


main()