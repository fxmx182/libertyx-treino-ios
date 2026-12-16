#!/usr/bin/env python3
"""Sonda da pose: o que `monta` calcula x o que o Blender le do .blend gravado.

Dois modos:
  humano  — monta o quadro na memoria e compara o analytico com a matriz avaliada;
  anim    — abre o .blend da animacao, poe o quadro e imprime os canais e a matriz.

Uso: ferramentas/blender.sh ferramentas/avatar/sonda_pose.py <id> <sexo> <quadro> <humano|anim>
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
if AQUI not in sys.path:
    sys.path.insert(0, AQUI)

import bpy
from mathutils import Vector

import animar
from anim_core import exercicio, quadros
from anim_rig import cria_action, grava, nova_pose, ponto, zera_pose
from util_humanos import CACHE

OSSOS = ("root", "spine05", "head", "upperleg01.L", "lowerleg01.L", "foot.L")


def eixo(pb, local):
    """O eixo `local` do osso (0,1,0 = cauda) no espaco do armature."""
    return pb.matrix.to_3x3() @ Vector(local)


def imprima(rig, quadro):
    bpy.context.scene.frame_set(quadro + 1)
    bpy.context.view_layer.update()
    for nome in OSSOS:
        pb = rig.pose.bones[nome]
        print(f"  {nome:14s} matriz={tuple(round(v, 4) for v in pb.matrix.translation)} "
              f"loc={tuple(round(v, 4) for v in pb.location)} "
              f"escala={tuple(round(v, 4) for v in pb.scale)} "
              f"quat={tuple(round(v, 4) for v in pb.rotation_quaternion)} "
              f"cauda={tuple(round(v, 4) for v in eixo(pb, (0.0, 1.0, 0.0)))} "
              f"x={tuple(round(v, 4) for v in eixo(pb, (1.0, 0.0, 0.0)))}")


def cura(rig, quadro):
    """As curvas do `root` (localizacao e quat) perto do quadro `N`."""
    for curva in rig.animation_data.action.fcurves:
        if 'bones["root"]' in curva.data_path:
            chaves = [(int(k.co[0]), round(k.co[1], 4)) for k in curva.keyframe_points[:3]]
            print(f"  {curva.data_path[-40:]}[{curva.array_index}] "
                  f"aval={round(curva.evaluate(quadro + 1), 4)} chaves={chaves}")


def acao(rig, identidade, sexo, quadro):
    """Grava como o `main` do animar (action nova + keyframes) e le de volta."""
    dados = quadros(identidade, sexo)
    objetos = exercicio(identidade)["animacao"].get("objetos", [])
    ponta = {s: animar.ponta_do_sapato(rig, s) for s in (".L", ".R")}
    cria_action(rig, identidade)
    nomes, _ = animar.monta(rig, dados[quadro], ponta, objetos, 0.0)
    print(f"  canais do root apos monta: quat={tuple(round(v, 4) for v in rig.pose.bones['root'].rotation_quaternion)}")
    grava(rig, nomes, quadro + 1)
    print(f"  canais do root apos grava: quat={tuple(round(v, 4) for v in rig.pose.bones['root'].rotation_quaternion)}")
    cura(rig, quadro)


def main():
    argumentos = sys.argv[sys.argv.index("--") + 1:]
    identidade, sexo, quadro, modo = argumentos[0], argumentos[1], int(argumentos[2]), argumentos[3]
    arquivo = f"anim-{identidade}-{sexo}" if modo == "anim" else f"humano-{sexo}"
    bpy.ops.wm.open_mainfile(filepath=os.path.join(CACHE, f"{arquivo}.blend"))
    rig = next(obj for obj in bpy.data.objects if obj.type == "ARMATURE")
    dados = quadros(identidade, sexo)
    if modo == "acao":
        acao(rig, identidade, sexo, quadro)
        return
    if modo == "anim":
        print(f"SONDA {identidade}/{sexo} quadro={quadro} action="
              f"{rig.animation_data.action.name if rig.animation_data else None}")
        imprima(rig, quadro)
        cura(rig, quadro)
        return
    bpy.context.view_layer.update()
    objetos = exercicio(identidade)["animacao"].get("objetos", [])
    ponta = {s: animar.ponta_do_sapato(rig, s) for s in (".L", ".R")}
    quadro_dados = dados[quadro]
    zera_pose(rig)
    _, poses = animar.monta(rig, quadro_dados, ponta, objetos, 0.0)
    bpy.context.view_layer.update()  # so depois a matriz dos canais e avaliada
    print(f"SONDA {identidade}/{sexo} quadro={quadro} "
          f"core_quadril={tuple(round(v, 4) for v in animar.pontos_do_quadro(rig, quadro_dados)['quadril'])}")
    for nome in OSSOS:
        pb = rig.pose.bones[nome]
        print(f"  {nome:14s} analytico={tuple(round(v, 4) for v in ponto(rig, poses, nome))} "
              f"matriz={tuple(round(v, 4) for v in pb.matrix.translation)} "
              f"loc={tuple(round(v, 4) for v in pb.location)} "
              f"quat={tuple(round(v, 4) for v in pb.rotation_quaternion)} "
              f"cauda={tuple(round(v, 4) for v in eixo(pb, (0.0, 1.0, 0.0)))} "
              f"x={tuple(round(v, 4) for v in eixo(pb, (1.0, 0.0, 0.0)))}")


main()