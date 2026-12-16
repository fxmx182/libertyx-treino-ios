#!/usr/bin/env python3
"""Pegada da mao (007f): dedos fechados e antebraco girado para a barra.

Angulos da 007f: dedo 2..5 nas tres falanges (55/80/50) e o polegar nas duas
(35), com `SINAL_FLEXAO = -1` (flexao para dentro da palma; o sinal confere na
imagem, conferido em prova_mao.py). O `lowerarm01` gira no proprio eixo para a
linha dos nos (`finger5-1` -> `finger2-1`) ficar paralela a barra (`maoE - maoD`)
ou ao eixo do halter (X do mundo). Separado do `animar.py` por causa dos 200.

So roda dentro do Blender (ferramentas/blender.sh).
"""
import math

from mathutils import Quaternion, Vector

from anim_rig import LADO, girar, girar_no_eixo, herda, ponto

FALANGE = (55.0, 80.0, 50.0)
DEDOS = [f"{dedo}{falange}" for dedo in ("finger2", "finger3", "finger4", "finger5")
         for falange in ("-1", "-2", "-3")] + ["finger1-2", "finger1-3"]
POLEGAR = 35.0
SINAL_FLEXAO = -1  # flexao para dentro da palma (sinal confere na imagem)
PEGADA = ("barra", "halter", "puxador", "kettlebell")


def dobra(rig, poses, nome, graus, sinal):
    """Gira a falange `nome` em torno do proprio eixo X (sinal = para a palma)."""
    eixo = herda(rig, poses, nome).to_3x3() @ Vector((1.0, 0.0, 0.0))
    girar(rig, poses, nome, Quaternion(eixo.normalized(), sinal * math.radians(graus)))


def ma_fechada(rig, poses, sufixo):
    """Dedos dobrados na pegada (55/80/50 e o polegar 35)."""
    for dedo in ("finger2", "finger3", "finger4", "finger5"):
        for falange, graus in zip(("-1", "-2", "-3"), FALANGE):
            dobra(rig, poses, f"{dedo}{falange}{sufixo}", graus, SINAL_FLEXAO)
    for falange in ("-2", "-3"):
        dobra(rig, poses, f"finger1{falange}{sufixo}", POLEGAR, SINAL_FLEXAO)


def nos_dedos(rig, poses, sufixo):
    """Direcao da linha dos nos dos dedos: `finger5-1` -> `finger2-1`."""
    return (ponto(rig, poses, f"finger2-1{sufixo}")
            - ponto(rig, poses, f"finger5-1{sufixo}")).normalized()


def pegada(rig, poses, pontos, objetos):
    """Fecha quem segura algo e gira o antebraco para a barra (ou o halter).

    Devolve os ossos dos dedos fechados (para gravar os keyframes).
    """
    nomes = []
    for lado, sufixo in LADO.items():
        tipo = None
        for objeto in objetos:
            if objeto.get("tipo") == "barraFixa":
                tipo = "barraFixa"
            elif f"mao{lado}" in objeto.get("presoEm", []):
                tipo = objeto.get("tipo")
        if tipo not in PEGADA + ("barraFixa",):
            continue
        ma_fechada(rig, poses, sufixo)
        nomes += [f"{nome}{sufixo}" for nome in DEDOS]
        antebraco = (ponto(rig, poses, f"lowerarm01{sufixo}", True)
                     - ponto(rig, poses, f"lowerarm01{sufixo}")).normalized()
        if tipo == "halter":  # eixo do halter: X do mundo fora do antebraco
            eixo = Vector((1.0, 0.0, 0.0))
            eixo -= antebraco * eixo.dot(antebraco)
        else:  # barra (e a barra fixa): paralela a maoE - maoD
            eixo = pontos["maoE"] - pontos["maoD"]
        girar_no_eixo(rig, poses, f"lowerarm01{sufixo}", nos_dedos(rig, poses, sufixo), eixo)
    return nomes