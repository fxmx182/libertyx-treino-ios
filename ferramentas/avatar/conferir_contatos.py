# Contatos medidos na MALHA (adendo da 007f): barra ate o peito (supino),
# barra ate a barriga (remada) e anilhas no chao (terra). So roda dentro do
# Blender (ferramentas/blender.sh): usa bpy e os objetos criados pela previa.
import bpy
from mathutils import Vector

RAIO_TRONCO = 0.25  # vertices do tronco: ate 25 cm do trecho quadril -> pescoco
LIMITE = {"supino-reto": 0.04, "remada-curvada": 0.08}  # barra ate o tronco (m)
CHAO = (-0.01, 0.02)  # z minimo aceito para a anilha tocando o cha (m)


def dist_trecho(ponto, a, b):
    """Distancia de `ponto` ao trecho `a`-`b` (mundo)."""
    trecho = b - a
    if trecho.length < 1e-9:
        return (ponto - a).length
    t = max(0.0, min(1.0, (ponto - a).dot(trecho) / trecho.length_squared))
    return (ponto - (a + trecho * t)).length


def dist_eixo(ponto, centro, eixo):
    """Distancia de `ponto` a reta (centro, direcao `eixo`)."""
    resto = ponto - centro
    return (resto - eixo * resto.dot(eixo)).length


def pontos_do_tronco(depsgraph, corpo, quadril, pescoco):
    """Vertices do corpo (mundo) perto do trecho quadril -> pescoco."""
    obj = bpy.data.objects[corpo]
    pontos = []
    for vertice in obj.evaluated_get(depsgraph).data.vertices:
        ponto = obj.matrix_world @ vertice.co
        if dist_trecho(ponto, quadril, pescoco) <= RAIO_TRONCO:
            pontos.append(ponto)
    return pontos


def eixo_do_objeto(objeto):
    """(ponto central, direcao unitaria) do objeto: o eixo Z local."""
    matriz = objeto.matrix_world
    return matriz.translation, (matriz.to_3x3() @ Vector((0.0, 0.0, 1.0))).normalized()


def mede_contato(identidade, depsgraph, corpo, rig, objetos, dados_json):
    """(rotulo, valor, limite) do contato do exercicio, medido na malha.

    `pose_bones[n].matrix` esta no espaco do armature (conferido em sonda.py),
    entao o mundo sai por `rig.matrix_world @ ponto`.
    """
    mundo = rig.matrix_world
    quadril = mundo @ rig.pose.bones["root"].matrix.translation
    pescoco = mundo @ rig.pose.bones["neck01"].matrix.translation
    if identidade == "levantamento-terra":  # anilhas tocando o cha
        minimo = None
        for objeto in objetos:
            for disco in objeto.children:
                for vertice in disco.evaluated_get(depsgraph).data.vertices:
                    z = (disco.matrix_world @ vertice.co).z
                    minimo = z if minimo is None else min(minimo, z)
        return ("anilha z_min", minimo, CHAO)
    barra = next((obj for obj, dado in zip(objetos, dados_json)
                  if dado.get("tipo") == "barra"), None)
    if barra is None:
        return None
    centro, eixo = eixo_do_objeto(barra)
    distancia = min((dist_eixo(p, centro, eixo)
                     for p in pontos_do_tronco(depsgraph, corpo, quadril, pescoco)),
                    default=None)
    return ("barra ate o tronco", distancia, (0.0, LIMITE[identidade]))