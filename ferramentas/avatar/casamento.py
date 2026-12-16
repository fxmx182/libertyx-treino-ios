#!/usr/bin/env python3
"""Qual ponto do humano corresponde a cada junta do Core (apoio da 007f).

Para cada junta do Core mede, em TODOS os quadros, a distancia ate a cabeca e a
cauda de todos os ossos do rig e imprime os 3 mais proximos. E o jeito de ver
no numero onde fica cada junta do humano, sem chute.

Uso: ferramentas/blender.sh ferramentas/avatar/casamento.py <exercicio> <sexo>
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
if AQUI not in sys.path:
    sys.path.insert(0, AQUI)

import bpy
from mathutils import Vector

from anim_core import quadros
from util_humanos import CACHE

def pontos_do_rig(rig, mundo):
    """(nome, cabeca, cauda) de cada osso, no mundo, na pose avaliada."""
    saida = []
    for osso in rig.data.bones:
        matriz = rig.pose.bones[osso.name].matrix
        cabeca = matriz.translation
        cauda = matriz @ Vector((0.0, osso.length, 0.0))
        saida.append((f"{osso.name}", mundo @ cabeca, mundo @ cauda))
    return saida


def main():
    argumentos = sys.argv[sys.argv.index("--") + 1:]
    identidade, sexo = argumentos[0], argumentos[1]
    bpy.ops.wm.open_mainfile(filepath=os.path.join(CACHE, f"anim-{identidade}-{sexo}.blend"))
    rig = next(obj for obj in bpy.data.objects if obj.type == "ARMATURE")
    mundo = rig.matrix_world
    dados = quadros(identidade, sexo)
    soma, contagem = {}, len(dados)
    for indice, quadro in enumerate(dados):
        bpy.context.scene.frame_set(indice + 1)
        bpy.context.view_layer.update()
        candidatos = pontos_do_rig(rig, mundo)
        for junta, ponto in quadro["pontos"].items():
            for nome, cabeca, cauda in candidatos:
                for rotulo, real in (("cabeca", cabeca), ("cauda", cauda)):
                    chave = (junta, f"{nome}.{rotulo}")
                    distancia = (real - ponto).length
                    soma[chave] = soma.get(chave, 0.0) + distancia
    print(f"CASAMENTO {identidade}/{sexo} QUADROS={contagem}")
    juntas = []
    for junta in sorted({chave[0] for chave in soma}):
        melhores = sorted(((valor / contagem, nome)
                           for (nome_junta, nome), valor in soma.items()
                           if nome_junta == junta), key=lambda par: par[0])[:3]
        juntas.append(junta)
        print(f"  {junta:14s} " + "  ".join(f"{nome}={valor:.4f}" for valor, nome in melhores))


main()