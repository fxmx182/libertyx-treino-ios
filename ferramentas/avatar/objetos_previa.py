#!/usr/bin/env python3
"""Os objetos do exercicio na previa (007f): barra, halter, banco, barra fixa.

Um objeto por entrada do `animacao.objetos` do JSON, na pose de descanso, e
depois move barra/halter para as maos do humano. Ficam separados de
`renderizar_animacao.py` (camera e grade) porque cada um tem mais de 100 linhas
e a regra da 007f e arquivos pequenos.
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
if AQUI not in sys.path:
    sys.path.insert(0, AQUI)

import bpy
from mathutils import Vector

FERRO = (0.30, 0.30, 0.33, 1.0)
COR_BANCO = (0.22, 0.30, 0.48, 1.0)
MAO = 0.09  # a mao humana e a cabeca do `wrist` mais 9 cm (o trecho do Core)


def material(nome, cor):
    mat = bpy.data.materials.new(nome)
    mat.diffuse_color = cor
    return mat


def cilindro(nome, raio, profundidade, cor):
    bpy.ops.mesh.primitive_cylinder_add(radius=raio, depth=profundidade, vertices=20)
    obj = bpy.context.active_object
    obj.name = nome
    obj.data.materials.append(material(nome, cor))
    return obj


def barra(nome, comprimento, raio, anilha):
    """Cilindro + 2 anilhas nas pontas (eixo Z local, como os cilindros do Blender)."""
    obj = cilindro(nome, raio, comprimento, FERRO)
    if anilha <= 0:
        return obj
    for sinal in (-1, 1):
        disco = cilindro(f"{nome}-anilha{sinal}", anilha, 0.03, FERRO)
        disco.location = (0.0, 0.0, sinal * (comprimento / 2 - 0.03))
        disco.parent = obj
    return obj


def halter(nome):
    obj = cilindro(nome, 0.018, 0.16, FERRO)
    for sinal in (-1, 1):
        disco = cilindro(f"{nome}-disco{sinal}", 0.055, 0.025, FERRO)
        disco.location = (0.0, 0.0, sinal * 0.07)
        disco.parent = obj
    return obj


def caixa_objeto(nome, largura, altura, comprimento, cor):
    bpy.ops.mesh.primitive_cube_add(size=1.0)
    obj = bpy.context.active_object
    obj.name = nome
    obj.scale = (largura, comprimento, altura)
    obj.data.materials.append(material(nome, cor))
    return obj


def cria_objetos(objetos_do_exercicio):
    """Um objeto por entrada do JSON do exercicio (na pose de descanso)."""
    criados = []
    for indice, objeto in enumerate(objetos_do_exercicio):
        tipo = objeto.get("tipo")
        if tipo == "barra":
            criados.append(barra(f"objeto{indice}", 1.8, 0.014, 0.22))
        elif tipo == "halter":
            criados.append(halter(f"objeto{indice}"))
        elif tipo == "banco":
            posicao = objeto.get("posicao") or [0.0, 0.45, -0.10]
            tamanho = objeto.get("tamanho") or [0.30, posicao[1], 1.20]
            obj = caixa_objeto(f"objeto{indice}", tamanho[0], posicao[1], tamanho[2], COR_BANCO)
            obj.location = (posicao[0], -posicao[2], posicao[1] / 2.0)
            criados.append(obj)
        elif tipo == "barraFixa":
            posicao = objeto.get("posicao") or [0.0, 2.25, 0.0]
            obj = barra(f"objeto{indice}", 1.2, 0.02, 0.0)
            obj.rotation_mode = "QUATERNION"
            obj.rotation_quaternion = Vector((1.0, 0.0, 0.0)).to_track_quat("Z", "Y")
            obj.location = (posicao[0], -posicao[2], posicao[1])
            criados.append(obj)
    return criados


def maos(rig):
    """Posicao no mundo de cada mao humana (`wrist` + 9 cm).

    `pose_bones[n].matrix` esta no espaco do armature (conferido em sonda.py),
    e os objetos do Blender vao na posicao do mundo.
    """
    saida = {}
    for lado, sufixo in (("E", ".L"), ("D", ".R")):
        matriz = rig.pose.bones[f"wrist{sufixo}"].matrix
        direcao = (matriz @ Vector((0.0, MAO, 0.0)) - matriz.translation).normalized()
        saida[f"mao{lado}"] = rig.matrix_world @ (matriz.translation + direcao * MAO)
    return saida


def posicionar(objetos, objetos_do_exercicio, rig):
    """Move barra/halter para as maos do humano; banco e barra fixa ficam parados."""
    pontos = maos(rig)
    for obj, objeto in zip(objetos, objetos_do_exercicio):
        alvos = [pontos[nome] for nome in (objeto.get("presoEm") or []) if nome in pontos]
        if not alvos:
            continue
        obj.location = sum(alvos, Vector()) / len(alvos)
        if len(alvos) == 2:
            obj.rotation_mode = "QUATERNION"
            obj.rotation_quaternion = (alvos[0] - alvos[1]).normalized().to_track_quat("Z", "Y")