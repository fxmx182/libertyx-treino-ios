#!/usr/bin/env python3
"""Gera os 16 JSON de animacao (007h2) e confere cada um no .blend de origem.

Le a pose do rig em .cache-avatar/anim-<id>-<sexo>.blend quadro a quadro e guarda
a transformacao LOCAL de cada osso (relativa ao osso pai). Grava
App/Resources/Animacoes/anim-<id>-<sexo>.json com so os ossos que mudam em
relacao ao repouso do modelo (humano-<sexo>.dae); osso com a mesma matriz em
todos os quadros vale 1 so, com "constante": true.

Espaco: o .dae de animacao e o .blend concordam (medido em sonda_espaco.py), e
aqui a concordancia sai no numero `dae`: as matrizes locais do JSON x as do
.canal do anim .dae no quadro do meio. A verificacao do pedido reconstruoi a
cadeia a partir do JSON e comparou com a pose do .blend (<= 1 cm).

Uso: ferramentas/blender.sh ferramentas/avatar/exportar_animacoes.py
"""
import json
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
if AQUI not in sys.path:
    sys.path.insert(0, AQUI)

import bpy
from mathutils import Matrix

from anim_core import quadros
from anim_json import animacoes_de, entrada_de, ossos_de, reconstrui
from util_humanos import CACHE, RAIZ

FPS = 30
LIMITE = 0.01  # 1 cm (pedido da tarefa)
EPS_T = 1e-5   # m; o quanto a translacao local pode mudar para valer a pena
EPS_Q = 1e-8   # 1 - dot dos quaternions
PULSO = ("wrist.L", "foot.L")  # os ossos que a tarefa pede para conferir
ANIMACOES = os.path.join(RAIZ, "App", "Resources", "Animacoes")
MODELO = os.path.join(RAIZ, "App", "Resources", "Avatar.scnassets")
EXERCICIOS = sorted(arquivo[:-len(".json")]
                    for arquivo in os.listdir(os.path.join(RAIZ, "Dados", "exercicios"))
                    if arquivo.endswith(".json"))


def locais_do_quadro(rig):
    """{osso: Matrix} local (relativa ao osso pai) na pose atual do rig."""
    locais = {}
    for osso in rig.pose.bones:
        anterior = osso.parent.matrix if osso.parent else Matrix.Identity(4)
        locais[osso.name] = anterior.inverted() @ osso.matrix
    return locais


def exporta(rig, caminho):
    bpy.ops.object.select_all(action="DESELECT")
    rig.select_set(True)
    bpy.context.view_layer.objects.active = rig
    bpy.ops.wm.collada_export(filepath=caminho, selected=True,
                              include_animations=True, deform_bones_only=True)


def muda(matriz, repouso):
    """True se a matriz local muda em relacao ao repouso do modelo."""
    return ((matriz.translation - repouso.translation).length > EPS_T
            or matriz.to_quaternion().dot(repouso.to_quaternion()) < 1.0 - EPS_Q)


def gera(identidade, sexo):
    bpy.ops.wm.open_mainfile(filepath=os.path.join(CACHE, f"anim-{identidade}-{sexo}.blend"))
    rig = next(obj for obj in bpy.data.objects if obj.type == "ARMATURE")
    dados = quadros(identidade, sexo)
    meio = len(dados) // 2  # indice 0-based do quadro do meio
    bpy.context.scene.render.fps = FPS
    bpy.context.scene.frame_start = 1
    bpy.context.scene.frame_end = len(dados)
    por_osso = {}
    for quadro in range(1, len(dados) + 1):
        bpy.context.scene.frame_set(quadro)
        bpy.context.view_layer.update()
        for nome, matriz in locais_do_quadro(rig).items():
            por_osso.setdefault(nome, []).append(matriz)
    dae = os.path.join(CACHE, f"anim-{identidade}-{sexo}.dae")
    exporta(rig, dae)

    cadeia = ossos_de(os.path.join(MODELO, f"humano-{sexo}.dae"))
    repouso = {nome: matriz for _, nome, matriz, _ in cadeia}
    id_de = {nome: id_no for id_no, nome, _, _ in cadeia}
    ossos = [entrada_de(id_de.get(nome, nome), nome, matrizes)
             for nome, matrizes in sorted(por_osso.items())
             if repouso.get(nome) and any(muda(m, repouso[nome]) for m in matrizes)]
    caminho = os.path.join(ANIMACOES, f"anim-{identidade}-{sexo}.json")
    with open(caminho, "w") as arquivo:
        json.dump({"fps": FPS, "quadros": len(dados), "ossos": ossos}, arquivo)

    bpy.context.scene.frame_set(meio + 1)
    bpy.context.view_layer.update()
    mundo = reconstrui(cadeia, por_osso, meio)
    erros = {nome: (mundo[nome].translation - rig.pose.bones[nome].matrix.translation).length
             for nome in mundo}
    fora = sum(1 for erro in erros.values() if erro > LIMITE)
    pior = max(erros.items(), key=lambda par: par[1])
    no_dae = animacoes_de(dae)
    concorda = max(((no_dae[id_de[nome]][meio].translation - por_osso[nome][meio].translation).length
                    for nome in por_osso if id_de.get(nome) in no_dae), default=0.0)
    status = "OK" if fora == 0 else "FORA"
    print(f"JSON {identidade}/{sexo}: ossos={len(ossos)} "
          f"constantes={sum(1 for osso in ossos if osso['constante'])} "
          f"quadros={len(dados)} KB={os.path.getsize(caminho) // 1024} "
          f"pior={pior[1]:.4f} ({pior[0]}) fora_de_{LIMITE}={fora} "
          f"pulso={ {n: round(erros[n], 4) for n in PULSO} } dae={concorda:.4f} {status}")


os.makedirs(ANIMACOES, exist_ok=True)
for identidade in EXERCICIOS:
    for sexo in ("homem", "mulher"):
        gera(identidade, sexo)