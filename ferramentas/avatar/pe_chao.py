#!/usr/bin/env python3
"""Pe e cha (007f): ponta do sapato, vertices da sola e a constant de subida.

O sapato e rigido ao `foot`, entao a sola se mede girando os vertices pelo delta
do osso (sem depsgraph). Separado do `animar.py` por causa dos 200 linhas.

So roda dentro do Blender (ferramentas/blender.sh).
"""
import bpy
from mathutils import Vector

from anim_rig import herda

SAPATO = "Human.shoes02"


def ponta_do_sapato(rig, sufixo):
    """Cabeca do `foot` -> ponta do sapato: o vertice mais afastado na direcao do pe."""
    para_armature = rig.matrix_world.inverted()
    osso = rig.data.bones[f"foot{sufixo}"]
    direcao = (osso.tail_local - osso.head_local).normalized()
    sapato = bpy.data.objects[SAPATO]
    melhor, afastamento = osso.head_local, -1.0
    for vertice in sapato.data.vertices:
        mundo = sapato.matrix_world @ vertice.co
        if (mundo.x > 0.0) != (sufixo == ".L"):
            continue
        local = para_armature @ mundo
        afastado = (local - osso.head_local).dot(direcao)
        if afastado > afastamento:
            melhor, afastamento = local, afastado
    return osso.head_local, melhor


def vertices_do_sapato(rig):
    """Vertices do sapato no espaco do armature, separados por pe."""
    para_armature = rig.matrix_world.inverted()
    sapato = bpy.data.objects[SAPATO]
    por_pe = {".L": [], ".R": []}
    for vertice in sapato.data.vertices:
        mundo = sapato.matrix_world @ vertice.co
        por_pe[".L" if mundo.x > 0.0 else ".R"].append(para_armature @ mundo)
    return por_pe


def sola_do_pe(rig, poses, vertices):
    """z minimo (mundo) da sola: vertices do sapato rigidamente presos ao `foot`."""
    minimo = None
    for sufixo in (".L", ".R"):
        nome = f"foot{sufixo}"
        delta = herda(rig, poses, nome) @ rig.data.bones[nome].matrix_local.inverted()
        for vertice in vertices[sufixo]:
            z = (rig.matrix_world @ (delta @ vertice)).z
            if minimo is None or z < minimo:
                minimo = z
    return minimo