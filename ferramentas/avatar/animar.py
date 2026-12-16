#!/usr/bin/env python3
"""Poe o humano exatamente como o Core poe o avatar nos quadros do exercicio.

Tudo no espaco do armature (o rig esta escalado): os pontos do Core vao do mundo
para o armature com `rig.matrix_world.inverted()`.

NOTA 007e2: o ponto `quadril` dos JSON novos nao e a cabeca do `root` (ela fica
~8 cm atras). Para a 007f, posicione a cabeca do `root` em
`quadril_core + R_bacia · (cabeca_root − quadril_humano)`, com os dois vetores
medidos no repouso (cabeca de `root` menos o ponto medio de `upperleg01.L/.R`,
ambos no espaco do armature).

Uso: ferramentas/blender.sh ferramentas/avatar/animar.py <exercicio> <sexo>
Saida: .cache-avatar/anim-<exercicio>-<sexo>.blend
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
if AQUI not in sys.path:
    sys.path.insert(0, AQUI)

import bpy
from mathutils import Vector

from anim_core import base, exercicio, ik_dois, media, quadros
from anim_rig import (bacia, cria_action, girar_no_eixo, grava, herda, mirar,
                      nova_pose, translada, zera_pose)
from util_humanos import CACHE

LADO = {"E": ".L", "D": ".R"}
# O humano olha para -Y: o joelho dobra para frente, o cotovelo para tras.
POLO_PERNA = Vector((0.0, -1.0, 0.0))
POLO_BRACO = Vector((0.0, 1.0, -0.35))
MAO = 0.05  # a mao humana e a cabeca do `wrist` mais 5 cm na direcao do osso
# O Core e um boneco sem volume: a coluna fica 6 cm acima do banco e as costas do
# humano afundam ~6 cm na caixa. Sobe o root para o afundar ficar <= 2 cm (007b).
BANCO_SUBE = 0.048
TRONCO = (("spine05", "quadril", "coluna"), ("spine03", "coluna", "peito"),
          ("spine01", "peito", "pescoco"), ("neck01", "pescoco", "cabeca"),
          ("head", "cabeca", "topoCabeca"))


def tronco(rig, poses, pontos):
    """Coluna, pescoco e cabeca apontando para os trechos do Core."""
    for nome, de, para in TRONCO:
        mirar(rig, poses, nome, pontos[para] - pontos[de])
    # Girar o `spine01` no proprio eixo para a linha dos ombros bater.
    ossos = rig.data.bones
    referencia = (ossos["shoulder01.L"].matrix_local.translation
                  - ossos["shoulder01.R"].matrix_local.translation)
    relativo = poses["spine01"] @ ossos["spine01"].matrix_local.inverted()
    girar_no_eixo(rig, poses, "spine01", relativo.to_3x3() @ referencia,
                  pontos["ombroE"] - pontos["ombroD"])


def perna(rig, poses, pontos, lado, ancora):
    """Coxa, canela e pe do lado `lado`; na ancora `pes` o pe e IK exato."""
    ossos = rig.data.bones
    sufixo = LADO[lado]
    coxa = ossos[f"upperleg01{sufixo}"].length + ossos[f"upperleg02{sufixo}"].length
    canela = ossos[f"lowerleg01{sufixo}"].length + ossos[f"lowerleg02{sufixo}"].length
    cabeca = herda(rig, f"upperleg01{sufixo}", poses).translation
    tornozelo = pontos[f"tornozelo{lado}"]
    if ancora == "pes":
        joelho, tornozelo = ik_dois(cabeca, tornozelo, coxa, canela, POLO_PERNA)
    else:
        joelho = pontos[f"joelho{lado}"]
    mirar(rig, poses, f"upperleg01{sufixo}", joelho - cabeca)
    mirar(rig, poses, f"lowerleg01{sufixo}", tornozelo - joelho)
    mirar(rig, poses, f"foot{sufixo}", pontos[f"pontaPe{lado}"] - tornozelo)


def braco(rig, poses, pontos, lado, ancora):
    """Braco e mao do lado `lado`; na ancora `maos` a mao e IK exato."""
    ossos = rig.data.bones
    sufixo = LADO[lado]
    braco = ossos[f"upperarm01{sufixo}"].length + ossos[f"upperarm02{sufixo}"].length
    ante = ossos[f"lowerarm01{sufixo}"].length + ossos[f"lowerarm02{sufixo}"].length
    ombro = herda(rig, f"upperarm01{sufixo}", poses).translation
    mao = pontos[f"mao{lado}"]
    if ancora == "maos":
        cotovelo, mao = ik_dois(ombro, mao, braco, ante + MAO, POLO_BRACO)
    else:
        cotovelo = pontos[f"cotovelo{lado}"]
    direcao = (mao - cotovelo).normalized()
    punho = cotovelo + direcao * ante
    mirar(rig, poses, f"upperarm01{sufixo}", cotovelo - ombro)
    mirar(rig, poses, f"lowerarm01{sufixo}", punho - cotovelo)
    mirar(rig, poses, f"wrist{sufixo}", mao - punho)


def mao_humana(rig, poses, sufixo):
    matriz = herda(rig, f"wrist{sufixo}", poses)
    cauda = matriz @ Vector((0.0, 0.05, 0.0))
    return matriz.translation + (cauda - matriz.translation).normalized() * MAO


def ancora(rig, poses, nomes, pontos, tipo):
    """Translada o `root` para o ponto de apoio do humano bater com o do Core."""
    if tipo == "pes":
        humano = media([herda(rig, "foot.L", poses).translation,
                        herda(rig, "foot.R", poses).translation])
        core = media([pontos["tornozeloE"], pontos["tornozeloD"]])
    elif tipo == "maos":
        humano = media([mao_humana(rig, poses, ".L"), mao_humana(rig, poses, ".R")])
        core = media([pontos["maoE"], pontos["maoD"]])
    else:
        return
    translada(rig, poses, nomes, core - humano)


def monta(rig, quadro, tipo, subir=0.0):
    """Um quadro: zera, poe bacia/tronco/membros, ancora; devolve os ossos mexidos."""
    para_armature = rig.matrix_world.inverted()
    pontos = {nome: para_armature @ ponto for nome, ponto in quadro["pontos"].items()}
    zera_pose(rig)
    poses = nova_pose()
    ossos = rig.data.bones
    x_descanso = (ossos["upperleg01.L"].matrix_local.translation
                  - ossos["upperleg01.R"].matrix_local.translation)
    cima_descanso = (ossos["spine03"].matrix_local.translation
                     - ossos["spine05"].matrix_local.translation)
    bacia(rig, poses, pontos["quadril"],
          base(pontos["coxaE"] - pontos["coxaD"], pontos["coluna"] - pontos["quadril"])
          @ base(x_descanso, cima_descanso).inverted())
    nomes = ["root"] + [nome for nome, _, _ in TRONCO]
    tronco(rig, poses, pontos)
    for lado in ("E", "D"):
        sufixo = LADO[lado]
        nomes += [f"upperleg01{sufixo}", f"lowerleg01{sufixo}", f"foot{sufixo}",
                  f"upperarm01{sufixo}", f"lowerarm01{sufixo}", f"wrist{sufixo}"]
        perna(rig, poses, pontos, lado, tipo)
        braco(rig, poses, pontos, lado, tipo)
    ancora(rig, poses, nomes, pontos, tipo)
    if subir:  # o `subir` e mundo; o rig esta escalado, entao vai pelo inverso
        translada(rig, poses, nomes, rig.matrix_world.inverted().to_3x3()
                  @ Vector((0.0, 0.0, subir)))
    return nomes, poses


def main():  # roda quando o Blender chama o script; importavel para conferir
    argumentos = sys.argv[sys.argv.index("--") + 1:]
    identidade, sexo = argumentos[0], argumentos[1]
    bpy.ops.wm.open_mainfile(filepath=os.path.join(CACHE, f"humano-{sexo}.blend"))
    rig = next(obj for obj in bpy.data.objects if obj.type == "ARMATURE")
    bpy.context.view_layer.update()
    cria_action(rig, identidade)

    quadros_do_exercicio = quadros(identidade)
    animacao = exercicio(identidade)["animacao"]
    tipo = animacao.get("ancora", "livre")
    subir = BANCO_SUBE if any(o.get("tipo") == "banco" for o in animacao.get("objetos", [])) else 0.0
    for indice, quadro in enumerate(quadros_do_exercicio):
        nomes, _ = monta(rig, quadro, tipo, subir)
        grava(rig, nomes, indice + 1)
    caminho = os.path.join(CACHE, f"anim-{identidade}-{sexo}.blend")
    bpy.ops.wm.save_as_mainfile(filepath=caminho)
    print(f"GRAVADO {caminho} QUADROS={len(quadros_do_exercicio)} ANCOR={tipo} SUBE={subir}")


if __name__ == "__main__":
    main()