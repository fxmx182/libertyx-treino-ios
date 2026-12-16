#!/usr/bin/env python3
"""Sonda: como o Blender le os canais de um osso SEM pai (o `root`).

Escreve localizacao e rotacao no `root` e imprime a matriz da pose, a matriz de
descanso e o produto descanso @ canais. Com isso se ve se os canais valem no
espaco do armature (pose = canais) ou relativos ao descanso (pose = descanso @
canais) — a duvida que o `aplica` de anim_rig.py precisa responder.

Uso: ferramentas/blender.sh ferramentas/avatar/sonda.py <sexo>
"""
import math
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
if AQUI not in sys.path:
    sys.path.insert(0, AQUI)

import bpy
from mathutils import Quaternion, Vector

from util_humanos import CACHE


def linhas(matriz):
    return [tuple(round(v, 4) for v in linha) for linha in matriz]


def main():
    sexo = sys.argv[sys.argv.index("--") + 1]
    bpy.ops.wm.open_mainfile(filepath=os.path.join(CACHE, f"humano-{sexo}.blend"))
    rig = next(obj for obj in bpy.data.objects if obj.type == "ARMATURE")
    bpy.context.view_layer.update()
    pb = rig.pose.bones["root"]
    pb.rotation_mode = "QUATERNION"
    pb.location = (0.10, 0.20, 0.30)
    pb.rotation_quaternion = Quaternion(Vector((0.0, 0.0, 1.0)), math.radians(30.0))
    bpy.context.view_layer.update()
    descanso = rig.data.bones["root"].matrix_local
    canais = rig.matrix_world.inverted() @ pb.matrix  # espaco do armature
    print("DESCANSAO", linhas(descanso))
    print("POSE    ", linhas(canais))
    print("REST@CANAIS", linhas(descanso @ canais))


main()