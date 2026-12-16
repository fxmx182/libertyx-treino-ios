#!/usr/bin/env python3
"""As chaves gravadas reproduzem o que `monta` calcula?

Abre .cache-avatar/anim-<id>-<sexo>.blend, poe cada quadro e compara cada osso
mexido com o que `monta` calcula para o mesmo quadro (espaco do armature).
Tem que dar 0: se nao der, alguma chave se perdeu na gravacao.

Uso: ferramentas/blender.sh ferramentas/avatar/diagnostico.py <exercicio> <sexo>
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
if AQUI not in sys.path:
    sys.path.insert(0, AQUI)

import bpy

from anim_core import exercicio, quadros
from animar import BANCO_SUBE, monta
from util_humanos import CACHE

OSSOS = ["root", "spine05", "spine03", "spine01", "neck01", "head"]
for lado, sufixo in (("E", ".L"), ("D", ".R")):
    OSSOS += [f"{trecho}{sufixo}" for trecho in ("upperleg01", "lowerleg01", "foot",
                                                "upperarm01", "lowerarm01", "wrist")]


def juntas(rig):
    """Matriz de cada osso mexido, no espaco do armature."""
    return {nome: rig.pose.bones[nome].matrix.copy() for nome in OSSOS}


def main():  # roda quando o Blender chama o script
    argumentos = sys.argv[sys.argv.index("--") + 1:]
    identidade, sexo = argumentos[0], argumentos[1]
    bpy.ops.wm.open_mainfile(filepath=os.path.join(CACHE, f"anim-{identidade}-{sexo}.blend"))
    rig = next(obj for obj in bpy.data.objects if obj.type == "ARMATURE")
    dados = quadros(identidade)
    animacao = exercicio(identidade)["animacao"]
    tipo = animacao.get("ancora", "livre")
    subir = BANCO_SUBE if any(o.get("tipo") == "banco" for o in animacao.get("objetos", [])) else 0.0
    pior, pior_quadro = 0.0, 0
    for indice, quadro in enumerate(dados):
        bpy.context.scene.frame_set(indice + 1)
        bpy.context.view_layer.update()
        gravado = juntas(rig)
        _, calculado = monta(rig, quadro, tipo, subir)
        for nome in OSSOS:
            diferenca = (gravado[nome].translation - calculado[nome].translation).length
            if diferenca > pior:
                pior, pior_quadro = diferenca, indice
            if indice == 0:
                print(f"  {nome:14s} gravado={tuple(round(v, 4) for v in gravado[nome].translation)} "
                      f"calculado={tuple(round(v, 4) for v in calculado[nome].translation)} "
                      f"dif={round(diferenca, 6)}")
    print(f"DIAGNOSTICO {identidade}/{sexo} ANCOR={tipo} QUADROS={len(dados)} "
          f"pior dif posicao={pior:.6f} no quadro {pior_quadro}")


main()