#!/usr/bin/env python3
"""Exporta a animacao de um exercicio para o app (007h).

Abre .cache-avatar/anim-<id>-<sexo>.blend (a action ja tem chave nos quadros
gravados pelo animar.py) e exporta so o rig (sem malha) em Collada para
App/Resources/Avatar.scnassets/anim-<id>-<sexo>.dae, com os mesmos nomes de
osso do modelo.

O exporter Collada do Blender 4.2 so guarda os ossos cuja matriz de pose MUDA
entre os quadros: os ossos parados (perna no chao, dedos fechados) sao
descartados, e com isso se perde a pose base do corpo (deitado no banco).
Para segurar todos os ossos, poe em cada quadro um tremorzim minimo
(0,001 rad) na rotacao de todos eles — o exporter passa a ve-los mudando, a
pose base e preservada e o erro do tremorzim e invisible no app.

Uso: ferramentas/blender.sh ferramentas/avatar/exportar_animacao.py <id> <sexo>
"""
import math
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
if AQUI not in sys.path:
    sys.path.insert(0, AQUI)

import bpy
from mathutils import Quaternion

from anim_core import quadros
from util_humanos import CACHE, RAIZ

FPS = 24  # o frame rate do .blend de origem; 30 atrasaria o relogio na importacao
TREMOR = 0.001  # rad; o suficiente para o exporter guardar o osso parado


def assa_tremor(rig, dados):
    """Chave em todos os quadros, todos os ossos, com um tremorzim minimo."""
    for indice in range(len(dados)):
        quadro = indice + 1  # os quadros do .blend comecam em 1
        bpy.context.scene.frame_set(quadro)
        tremor = Quaternion((0.0, 0.0, 1.0), TREMOR * math.sin(indice))
        for osso in rig.data.bones:
            pb = rig.pose.bones[osso.name]
            pb.rotation_mode = "QUATERNION"
            pb.rotation_quaternion = pb.rotation_quaternion @ tremor
            pb.keyframe_insert("rotation_quaternion", frame=quadro)


def main():
    argumentos = sys.argv[sys.argv.index("--") + 1:]
    identidade, sexo = argumentos[0], argumentos[1]
    bpy.ops.wm.open_mainfile(filepath=os.path.join(CACHE, f"anim-{identidade}-{sexo}.blend"))
    rig = next(obj for obj in bpy.data.objects if obj.type == "ARMATURE")
    dados = quadros(identidade, sexo)
    bpy.context.scene.render.fps = FPS
    bpy.context.scene.frame_start = 1
    bpy.context.scene.frame_end = len(dados)
    ossos = {osso.name for osso in rig.data.bones if osso.use_deform}
    assert ossos, "rig sem ossos que deformam"
    assa_tremor(rig, dados)
    bpy.ops.object.select_all(action="DESELECT")
    rig.select_set(True)
    bpy.context.view_layer.objects.active = rig
    caminho = os.path.join(RAIZ, "App", "Resources", "Avatar.scnassets",
                           f"anim-{identidade}-{sexo}.dae")
    bpy.ops.wm.collada_export(filepath=caminho, selected=True,
                              include_animations=True, deform_bones_only=True)
    print(f"DAE {caminho} QUADROS={len(dados)} FPS={FPS} OSSOS={len(ossos)}")


main()