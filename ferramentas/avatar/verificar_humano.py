#!/usr/bin/env python3
"""Verificacao do .dae exportado (007h): Blender limpo, sem MPFB.

Importa App/Resources/Avatar.scnassets/humano-<sexo>.dae, conta malhas e
vertices, confere se as texturas foram achadas, gira upperarm01.L 90 graus e
compara um vertice do braco antes/depois (deve mexer), e renderiza
previas/avatar/importado-<sexo>.png (Workbench com textura).

Na 007h3 tambem confere as FORMAS: as coordenadas do corpo do .dae contra o
.corpo do .blend com os shape keys aplicados (pedidos <= 1 mm), e lista cada
malha importada (nome, vertices, z) para ver se o cabelo esta la.

Uso: ferramentas/blender.sh ferramentas/avatar/verificar_humano.py <sexo>
"""
import math
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
if AQUI not in sys.path:
    sys.path.insert(0, AQUI)

import bpy
from mathutils import Quaternion, Vector

from limpa_geometria import GRUPO_CORPO
from util_humanos import CACHE, PREVIAS, RAIZ, caixa, pontos_com_alvos

PASTA = os.path.join(RAIZ, "App", "Resources", "Avatar.scnassets")
TOLERANCIA = 0.001  # 1 mm (pedido da tarefa)
AMOSTRAS = 8  # vertices conferidos um a um


def texto(ponto):
    return f"({ponto[0]:.4f},{ponto[1]:.4f},{ponto[2]:.4f})"


def pontos_do_blend(corpo):
    """Pontos em mundo do que o exportador leva: `body`, sem `Delete.*`, com alvos."""
    indices = {grupo.index: grupo.name for grupo in corpo.vertex_groups}
    pontos = []
    for indice, ponto in pontos_com_alvos(corpo):
        nomes = {indices[peso.group] for peso in corpo.data.vertices[indice].groups
                 if peso.weight > 0.0}
        if GRUPO_CORPO in nomes and not any(n.startswith("Delete.") for n in nomes):
            pontos.append(ponto)
    return pontos


def referencia(sexo):
    """(vertices, caixa, amostras) do corpo do .blend; le o arquivo e limpa a cena."""
    bpy.ops.wm.open_mainfile(filepath=os.path.join(CACHE, f"humano-{sexo}.blend"))
    corpo = next(obj for obj in bpy.data.objects
                 if obj.type == "MESH"
                 and any(g.name == GRUPO_CORPO for g in obj.vertex_groups))
    pontos = pontos_do_blend(corpo)
    amostras = [pontos[round(eixo * (len(pontos) - 1) / (AMOSTRAS - 1))]
                for eixo in range(AMOSTRAS)]
    bpy.ops.wm.read_homefile(use_empty=True)
    return len(pontos), caixa(pontos), amostras


def confere_formas(malha, esperado):
    """Compara o corpo importado com o .blend: vertices, caixa e amostras (<= 1 mm)."""
    vertices_blend, caixa_blend, amostras = esperado
    pontos = [ponto for _, ponto in pontos_com_alvos(malha)]
    real = caixa(pontos)
    pior_caixa = max(abs(real[lado][eixo] - caixa_blend[lado][eixo])
                     for lado in (0, 1) for eixo in range(3))
    pior = max(min((ponto - amostra).length for ponto in pontos) for amostra in amostras)
    fechou = pior <= TOLERANCIA and pior_caixa <= TOLERANCIA and len(pontos) == vertices_blend
    print(f"  FORMAS corpo {malha.name}: vertices={len(pontos)} (esperado {vertices_blend}) "
          f"caixa={texto(real[0])}..{texto(real[1])} pior caixa={pior_caixa:.4f} m "
          f"pior amostra={pior:.4f} m {'OK' if fechou else 'FORA'}")


def corpo_do_dae(malhas):
    """A malha do corpo no .dae importado (o grupo la se chama `Human.body`)."""
    return next(obj for obj in malhas
                if obj.name == "Human"
                or any(g.name.endswith(".body") for g in obj.vertex_groups))


def conta(malhas):
    """(malhas, vertices) da cena importada e a caixa de cada uma."""
    for obj in malhas:
        pontos = [obj.matrix_world @ vertice.co for vertice in obj.data.vertices]
        minimo, maximo = caixa(pontos)
        print(f"  MALHA {obj.name}: vertices={len(obj.data.vertices)} "
              f"z=[{minimo[2]:.4f}, {maximo[2]:.4f}]")
    return sum(len(obj.data.vertices) for obj in malhas)


def texturas():
    """(achadas, faltando) das imagens da cena importada."""
    achadas, faltando = 0, []
    for imagem in bpy.data.images:
        caminho = bpy.path.abspath(imagem.filepath)
        if imagem.packed_file or os.path.exists(caminho):
            achadas += 1
        else:
            faltando.append(f"{imagem.name}({imagem.filepath})")
    return achadas, faltando


def braco_mexe(rig):
    """Gira upperarm01.L 90 graus e mede o deslocamento de um vertice do braco."""
    malha = next(obj for obj in bpy.data.objects
                 if obj.type == "MESH" and "upperarm01.L" in obj.vertex_groups)
    indice = malha.vertex_groups["upperarm01.L"].index
    vertice = max(malha.data.vertices,
                  key=lambda vertice: next(
                      (grupo.weight for grupo in vertice.groups if grupo.group == indice),
                      0.0))
    antes = malha.matrix_world @ vertice.co
    print(f"  imagens importadas: {[im.name for im in bpy.data.images]}")
    rig.pose.bones["upperarm01.L"].rotation_mode = "QUATERNION"
    rig.pose.bones["upperarm01.L"].rotation_quaternion = Quaternion((0.0, 0.0, 1.0),
                                                                    math.pi / 2)
    bpy.context.view_layer.update()
    aval = malha.evaluated_get(bpy.context.evaluated_depsgraph_get())
    depois = malha.matrix_world @ aval.data.vertices[vertice.index].co
    return (depois - antes).length, malha.name


def renderiza():
    """Workbench com textura, camera 3/4 (frente e lado de uma vez).

    Mesma receita do renderizar_parado (que faz a previa de referencia): o
    Workbench nao tem transparencia, entao o cabelo sai opaco nos dois lados. A
    camera fica de tres quartos para o cabelo dar para ver tambem.
    """
    cena = bpy.context.scene
    cena.render.engine = "BLENDER_WORKBENCH"
    cena.render.resolution_x = cena.render.resolution_y = 512
    cena.render.resolution_percentage = 100
    cena.display.shading.color_type = "TEXTURE"
    cena.display.shading.light = "STUDIO"
    dados = bpy.data.cameras.new("cam")
    dados.type = "ORTHO"
    dados.ortho_scale = 2.0
    camera = bpy.data.objects.new("cam", dados)
    camera.location = (2.83, -2.83, 0.9)
    camera.rotation_euler = (math.pi / 2, 0.0, math.pi / 4)
    cena.collection.objects.link(camera)
    cena.camera = camera
    os.makedirs(PREVIAS, exist_ok=True)


def main():
    argumento = sys.argv[sys.argv.index("--") + 1]
    esperado = referencia(argumento)
    bpy.ops.wm.collada_import(filepath=os.path.join(PASTA, f"humano-{argumento}.dae"))
    malhas = [obj for obj in bpy.data.objects if obj.type == "MESH"]
    vertices = conta(malhas)
    achadas, faltando = texturas()
    corpo = corpo_do_dae(malhas)
    print(f"VERIFICACAO {argumento}: malhas={len(malhas)} vertices={vertices} "
          f"ossos={len(next(obj for obj in bpy.data.objects if obj.type == 'ARMATURE').data.bones)} "
          f"texturas={achadas} faltando={faltando}")
    print(f"  ESPERADO (.blend com alvos): vertices={esperado[0]} "
          f"caixa={texto(esperado[1][0])}..{texto(esperado[1][1])}")
    confere_formas(corpo, esperado)
    renderiza()  # antes do teste do braco: a previa sai na pose de descanso
    saida = os.path.join(PREVIAS, f"importado-{argumento}.png")
    bpy.context.scene.render.filepath = saida
    bpy.ops.render.render(write_still=True)
    print(f"  PNG {saida}")
    rig = next(obj for obj in bpy.data.objects if obj.type == "ARMATURE")
    mexeu, malha = braco_mexe(rig)
    print(f"  BRACO upperarm01.L 90deg: vertice de {malha} mexeu {mexeu:.4f} m "
          f"{'OK' if mexeu > 0.05 else 'FORA'}")


main()