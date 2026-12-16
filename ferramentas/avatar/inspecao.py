#!/usr/bin/env python3
"""Lista os ossos e as malhas do humano (apoio da 007f).

Imprime a hierarquia completa e, para os ossos que a animacao usa (tronco,
membros, maos e pes), a cabeca/cauda no espaco do armature.

Uso: ferramentas/blender.sh ferramentas/avatar/inspecao.py <sexo>
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
if AQUI not in sys.path:
    sys.path.insert(0, AQUI)

import bpy

from util_humanos import CACHE

PREFIXOS = ("root", "spine", "neck", "head", "shoulder", "upperarm", "lowerarm",
            "wrist", "finger", "thumb", "upperleg", "lowerleg", "foot", "toe",
            "shoe", "breast")


def abre(sexo):
    bpy.ops.wm.open_mainfile(filepath=os.path.join(CACHE, f"humano-{sexo}.blend"))
    rig = next(obj for obj in bpy.data.objects if obj.type == "ARMATURE")
    bpy.context.view_layer.update()
    return rig


def hierarquia(rig):
    """Nomes com o pai, para ver a ordem de quem herda de quem."""
    for osso in rig.data.bones:
        print(f"OSSO {osso.name} pai={osso.parent.name if osso.parent else '-'}")


def detalhes(rig):
    """Cabeca e cauda dos ossos que a animacao mexe (espaco do armature)."""
    for osso in rig.data.bones:
        if not osso.name.startswith(PREFIXOS):
            continue
        print(f"  {osso.name:16s} cabeca={tuple(round(v, 4) for v in osso.head_local)} "
              f"cauda={tuple(round(v, 4) for v in osso.tail_local)} "
              f"compr={osso.length:.4f}")


def malhas():
    for obj in bpy.data.objects:
        if obj.type == "MESH":
            mods = ",".join(m.type for m in obj.modifiers)
            print(f"MALHA {obj.name} vertices={len(obj.data.vertices)} mods=[{mods}]")


def main():
    argumentos = sys.argv[sys.argv.index("--") + 1:]
    sexo, filtro = argumentos[0], (argumentos[1] if len(argumentos) > 1 else "")
    rig = abre(sexo)
    print(f"RIG {rig.name} escala={rig.scale[0]:.4f} z={rig.location.z:.4f} "
          f"ossos={len(rig.data.bones)}")
    if filtro:
        for osso in rig.data.bones:
            if filtro in osso.name:
                pai = osso.parent.name if osso.parent else "-"
                print(f"  {osso.name:16s} pai={pai:14s} "
                      f"cabeca={tuple(round(v, 4) for v in osso.head_local)} "
                      f"cauda={tuple(round(v, 4) for v in osso.tail_local)} "
                      f"compr={osso.length:.4f}")
        return
    hierarquia(rig)
    detalhes(rig)
    malhas()


main()