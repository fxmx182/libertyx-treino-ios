#!/usr/bin/env python3
"""Sonda: as fcurves da animacao importada tem valores que variam?"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
if AQUI not in sys.path:
    sys.path.insert(0, AQUI)

import bpy

from util_humanos import RAIZ

caminho = os.path.join(RAIZ, "App", "Resources", "Avatar.scnassets",
                       "anim-supino-reto-mulher.dae")
bpy.ops.wm.read_homefile(use_empty=True)
bpy.ops.wm.collada_import(filepath=caminho)
rig = next(obj for obj in bpy.data.objects if obj.type == "ARMATURE")
anim = rig.animation_data
print(f"action={anim.action.name if anim and anim.action else None}")
print(f"nla=[{[fa.name for fa in anim.nla_tracks]}]")
acoes = [anim.action] if anim and anim.action else []
acoes += [fa.action for fa in anim.nla_tracks if fa.action]
for acao in acoes:
    print(f"acao={acao.name} range={acao.frame_range} fcurves={len(acao.fcurves)}")
    ossos = sorted({c.data_path.split('"')[1] for c in acao.fcurves})
    print(f"ossos={len(ossos)} {ossos}")
    for curva in acao.fcurves[:6]:
        valores = [round(curva.evaluate(q), 4) for q in (1, 46, 90)]
        print(f"  {curva.data_path} valores(1,46,90)={valores}")