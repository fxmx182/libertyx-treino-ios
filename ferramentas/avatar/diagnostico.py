#!/usr/bin/env python3
"""As chaves gravadas reproduzem o que `monta` calcula?

Abre .cache-avatar/anim-<id>-<sexo>.blend, poe cada quadro e compara cada osso
mexido (os que `monta` devolve) com o que o Blender avaliou no .blend (espaco do
armature). Tem que dar 0: se nao der, alguma chave se perdeu na gravacao.

Uso: ferramentas/blender.sh ferramentas/avatar/diagnostico.py <exercicio> <sexo>
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
if AQUI not in sys.path:
    sys.path.insert(0, AQUI)

import bpy

from anim_core import exercicio, quadros
from animar import monta, ponta_do_sapato, subir_do
from util_humanos import CACHE


def gravados(rig):
    """Posicao de todos os ossos posidos, no espaco do armature."""
    return {pb.name: pb.matrix.translation.copy() for pb in rig.pose.bones}


def imprima(indice, nomes, gravado, calculado):
    """O quadro `indice` osso a osso, para ver onde comeca a diferenca."""
    for nome in nomes:
        dif = (gravado[nome] - calculado[nome].translation).length
        print(f"  {nome:16s} gravado={tuple(round(v, 4) for v in gravado[nome])} "
              f"calculado={tuple(round(v, 4) for v in calculado[nome].translation)} "
              f"dif={round(dif, 6)}")


def main():  # roda quando o Blender chama o script
    argumentos = sys.argv[sys.argv.index("--") + 1:]
    identidade, sexo = argumentos[0], argumentos[1]
    bpy.ops.wm.open_mainfile(filepath=os.path.join(CACHE, f"anim-{identidade}-{sexo}.blend"))
    rig = next(obj for obj in bpy.data.objects if obj.type == "ARMATURE")
    dados = quadros(identidade, sexo)
    animacao = exercicio(identidade)["animacao"]
    objetos = animacao.get("objetos", [])
    tipo = animacao.get("ancora", "livre")
    ponta = {s: ponta_do_sapato(rig, s) for s in (".L", ".R")}
    subir = subir_do(rig, dados, ponta, objetos, tipo)

    pior, pior_quadro, pior_nome = 0.0, 0, ""
    for indice, quadro in enumerate(dados):
        bpy.context.scene.frame_set(indice + 1)
        bpy.context.view_layer.update()
        antes = gravados(rig)  # o que o Blender avaliou, antes do monta mexer
        nomes, calculado = monta(rig, quadro, ponta, objetos, subir)
        for nome in nomes:
            diferenca = (antes[nome] - calculado[nome].translation).length
            if diferenca > pior:
                pior, pior_quadro, pior_nome = diferenca, indice, nome
        if indice == 0:
            imprima(indice, nomes, antes, calculado)
    print(f"DIAGNOSTICO {identidade}/{sexo} ANCOR={tipo} QUADROS={len(dados)} "
          f"OSSOS={len(nomes)} SUBE={subir:+.4f} pior dif={pior:.6f} "
          f"em {pior_nome}/{pior_quadro}")


main()