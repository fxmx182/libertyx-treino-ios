#!/usr/bin/env python3
"""Diagnostico do contato da remada (tarefa 007g): onde fica a barra e o tronco.

Abre o .blend da animacao, poe a barra nas maos no quadro pedido e imprime:
centro da barra, cabecas de `root`/`neck01`, os vertices do tronco mais
proximos da barra e a distancia deles ao eixo da barra.

Uso: ferramentas/blender.sh ferramentas/avatar/prova_remada.py <id> <sexo> <quadro>
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
if AQUI not in sys.path:
    sys.path.insert(0, AQUI)

import bpy
from mathutils import Vector

from anim_core import exercicio
from conferir_contatos import dist_eixo, dist_trecho, pontos_do_tronco
from objetos_previa import cria_objetos, posicionar
from util_humanos import CACHE


def main():
    argumentos = sys.argv[sys.argv.index("--") + 1:]
    identidade, sexo, quadro = argumentos[0], argumentos[1], int(argumentos[2])
    bpy.ops.wm.open_mainfile(filepath=os.path.join(CACHE, f"anim-{identidade}-{sexo}.blend"))
    rig = next(obj for obj in bpy.data.objects if obj.type == "ARMATURE")
    animacao = exercicio(identidade)["animacao"]
    objetos = cria_objetos(animacao.get("objetos", []))
    for obj in bpy.data.objects:
        for modificador in obj.modifiers:
            if modificador.type == "MASK":
                modificador.show_viewport = False
    corpo = "Human" if "Human" in bpy.data.objects else next(
        obj.name for obj in bpy.data.objects if obj.type == "MESH")

    bpy.context.scene.frame_set(quadro + 1)
    bpy.context.view_layer.update()
    depsgraph = bpy.context.evaluated_depsgraph_get()
    posicionar(objetos, animacao.get("objetos", []), rig)
    bpy.context.view_layer.update()

    mundo = rig.matrix_world
    quadril = mundo @ rig.pose.bones["root"].matrix.translation
    pescoco = mundo @ rig.pose.bones["neck01"].matrix.translation
    barra = objetos[0]
    centro, eixo = barra.matrix_world.translation, (
        barra.matrix_world.to_3x3() @ Vector((0.0, 0.0, 1.0))).normalized()
    print(f"BARRA centro={tuple(round(v, 4) for v in centro)} eixo={tuple(round(v, 3) for v in eixo)}")
    print(f"TRONCO root={tuple(round(v, 4) for v in quadril)} "
          f"neck01={tuple(round(v, 4) for v in pescoco)}")

    tronco = pontos_do_tronco(depsgraph, corpo, quadril, pescoco)
    print(f"VERTICES tronco (raio 0,25): {len(tronco)}")
    por_dist = sorted(tronco, key=lambda p: dist_eixo(p, centro, eixo))
    for ponto in por_dist[:8]:
        print(f"  vertice={tuple(round(v, 4) for v in ponto)} "
              f"ao_eixo={dist_eixo(ponto, centro, eixo):.4f} "
              f"ao_trecho={dist_trecho(ponto, quadril, pescoco):.4f}")


main()