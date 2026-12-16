#!/usr/bin/env python3
"""Poe o humano como o Core poe o avatar nos quadros do exercicio (007f).

Tudo no espaco do armature (o rig esta escalado): os pontos do Core vao do mundo
para o armature com `rig.matrix_world.inverted()`. Sem IK e sem BANCO_SUBE: cada
osso gira em volta da propria cabeca para o vetor junta -> junta do Core (a mesa
da 007f), e a cabeca do `root` vai para o ponto do quadril do Core mais o
deslocamento do `root` em relacao as articulacoes do quadril, girado pela bacia
(adendo da 007f; `MODO_QUADRIL` diz de qual ponto do Core se parte).

Uso: ferramentas/blender.sh ferramentas/avatar/animar.py <exercicio> <sexo> [meio|ponto]
Saida: .cache-avatar/anim-<exercicio>-<sexo>.blend
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
if AQUI not in sys.path:
    sys.path.insert(0, AQUI)

import bpy
from mathutils import Vector

from anim_core import base, exercicio, quadros
from anim_rig import (LADO, bacia, cria_action, girar_no_eixo, grava, mirar,
                      mirar_entre, mirar_local, nova_pose, ponto, translada,
                      zera_pose)
from pe_chao import ponta_do_sapato, sola_do_pe, vertices_do_sapato
from pegada_mao import pegada
from util_humanos import CACHE
# De qual ponto do Core se parte para colocar a cabeca do `root`:
#   "ponto" = o `quadril` do Core (literal do adendo);
#   "meio"  = o meio de `coxaE`/`coxaD` (as articulacoes do quadril do Core).
# Medido nos 105 quadros (casamento.py/conferencia.py) o "meio" e melhor em
# toda a cadeia: quadril 0,007 (contra 0,077), coluna 0,013 (contra 0,069).
MODO_QUADRIL = "meio"
# Osso -> (ponto A, ponto B) do Core: o humano gira para o vetor A -> B.
TRONCO = (("spine05", "quadril", "coluna"), ("spine03", "coluna", "peito"),
          ("spine01", "peito", "pescoco"), ("neck01", "pescoco", "cabeca"),
          ("head", "cabeca", "topoCabeca"))
# O braco tem a mesma forma da perna: dois ossos por trecho, com a junta na
# cauda do de baixo (upperarm01+upperarm02 = 0,301 contra 0,29 do Core). O
# `wrist` mira punho -> mao e nao tem osso de baixo para endireitar.
BRACO = (("upperarm01", "upperarm02", "ombro", "cotovelo"),
         ("lowerarm01", "lowerarm02", "cotovelo", "punho"))
PERNA = (("upperleg01", "upperleg02", "coxa", "joelho"),
         ("lowerleg01", "lowerleg02", "joelho", "tornozelo"))
# Cada trecho tem dois ossos e a junta fica na cauda do de baixo: o de cima mira
# o vetor do Core (a mesa da 007f) e o de baixo mira a junta, o que endireita o
# trecho — o repouso do rig curva a coxa 16 graus, e herdar essa curva por
# `upperleg02` deixa o joelho 9 cm fora da linha do Core.
# Angulos da pegada (graus): dedo 2..5 nas tres falanges e o polegar nas duas.
FALANGE = (55.0, 80.0, 50.0)
DEDOS = [f"{dedo}{falange}" for dedo in ("finger2", "finger3", "finger4", "finger5")
         for falange in ("-1", "-2", "-3")] + ["finger1-2", "finger1-3"]
POLEGAR = 35.0
SINAL_FLEXAO = -1  # flexao para dentro da palma (sinal confere na imagem)
PEGADA = ("barra", "halter", "puxador", "kettlebell")
SAPATO = "Human.shoes02"


def pontos_do_quadro(rig, quadro):
    """Os pontos do Core no espaco do armature."""
    para_armature = rig.matrix_world.inverted()
    return {nome: para_armature @ ponto for nome, ponto in quadro["pontos"].items()}




def ponta_do_sapato(rig, sufixo):
    """Cabeca do `foot` -> ponta do sapato: o vertice mais afastado na direcao do pe."""
    para_armature = rig.matrix_world.inverted()
    osso = rig.data.bones[f"foot{sufixo}"]
    direcao = (osso.tail_local - osso.head_local).normalized()
    sapato = bpy.data.objects[SAPATO]
    melhor, afastamento = osso.head_local, -1.0
    for vertice in sapato.data.vertices:
        mundo = sapato.matrix_world @ vertice.co
        if (mundo.x > 0.0) != (sufixo == ".L"):
            continue
        local = para_armature @ mundo
        afastado = (local - osso.head_local).dot(direcao)
        if afastado > afastamento:
            melhor, afastamento = local, afastado
    return osso.head_local, melhor


def vertices_do_sapato(rig):
    """Vertices do sapato no espaco do armature, separados por pe."""
    para_armature = rig.matrix_world.inverted()
    sapato = bpy.data.objects[SAPATO]
    por_pe = {".L": [], ".R": []}
    for vertice in sapato.data.vertices:
        mundo = sapato.matrix_world @ vertice.co
        por_pe[".L" if mundo.x > 0.0 else ".R"].append(para_armature @ mundo)
    return por_pe


def sola_do_pe(rig, poses, vertices):
    """z minimo (mundo) da sola: vertices do sapato rigidamente presos ao `foot`."""
    minimo = None
    for sufixo in (".L", ".R"):
        nome = f"foot{sufixo}"
        delta = herda(rig, poses, nome) @ rig.data.bones[nome].matrix_local.inverted()
        for vertice in vertices[sufixo]:
            z = (rig.matrix_world @ (delta @ vertice)).z
            if minimo is None or z < minimo:
                minimo = z
    return minimo


def bacia_e_tronco(rig, poses, pontos):
    """Bacia (root) e a coluna/pescoco/cabeca mirando os trechos do Core."""
    ossos = rig.data.bones
    meio = sum((ossos[f"upperleg01{s}"].matrix_local.translation
                for s in (".L", ".R")), Vector()) / 2.0
    descanso = base(ossos["upperleg01.L"].matrix_local.translation
                    - ossos["upperleg01.R"].matrix_local.translation,
                    ossos["spine03"].matrix_local.translation
                    - ossos["spine05"].matrix_local.translation)
    rotacao = (base(pontos["coxaE"] - pontos["coxaD"], pontos["coluna"] - pontos["quadril"])
               @ descanso.inverted())
    base_core = pontos["quadril"] if MODO_QUADRIL == "ponto" else (
        pontos["coxaE"] + pontos["coxaD"]) / 2.0
    bacia(rig, poses, base_core + rotacao.to_3x3()
          @ (ossos["root"].matrix_local.translation - meio), rotacao)
    for nome, de, para in TRONCO:
        mirar_entre(rig, poses, nome, pontos[de], pontos[para])
    # Girar o `spine01` no proprio eixo para a linha dos ombros bater.
    referencia = (ossos["shoulder01.L"].matrix_local.translation
                  - ossos["shoulder01.R"].matrix_local.translation)
    relativo = poses["spine01"] @ ossos["spine01"].matrix_local.inverted()
    girar_no_eixo(rig, poses, "spine01", relativo.to_3x3() @ referencia,
                  pontos["ombroE"] - pontos["ombroD"])


def perna(rig, poses, pontos, lado, ponta):
    """Coxa, canela e pe mirando coxa -> joelho -> tornozelo -> ponta do pe."""
    sufixo = LADO[lado]
    for cima, baixo, de, para in PERNA:
        mirar_entre(rig, poses, f"{cima}{sufixo}", pontos[f"{de}{lado}"],
                    pontos[f"{para}{lado}"])
        mirar(rig, poses, f"{baixo}{sufixo}",
               pontos[f"{para}{lado}"] - ponto(rig, poses, f"{baixo}{sufixo}"))
    cabeca, ponta_pe = ponta[sufixo]
    local = (rig.data.bones[f"foot{sufixo}"].matrix_local.inverted().to_3x3()
             @ (ponta_pe - cabeca))
    mirar_local(rig, poses, f"foot{sufixo}",
                pontos[f"pontaPe{lado}"] - pontos[f"tornozelo{lado}"], local)


def braco(rig, poses, pontos, lado):
    """Braco e mao mirando ombro -> cotovelo -> punho -> mao."""
    sufixo = LADO[lado]
    for cima, baixo, de, para in BRACO:
        mirar_entre(rig, poses, f"{cima}{sufixo}", pontos[f"{de}{lado}"],
                    pontos[f"{para}{lado}"])
        mirar(rig, poses, f"{baixo}{sufixo}",
               pontos[f"{para}{lado}"] - ponto(rig, poses, f"{baixo}{sufixo}"))
    mirar_entre(rig, poses, f"wrist{sufixo}", pontos[f"punho{lado}"],
                pontos[f"mao{lado}"])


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


def monta(rig, quadro, ponta, objetos, subir):
    """Um quadro: zera, poe bacia/tronco/membros/pegada e desce pelo cha."""
    pontos = pontos_do_quadro(rig, quadro)
    zera_pose(rig)
    poses = nova_pose()
    bacia_e_tronco(rig, poses, pontos)
    nomes = ["root"] + [nome for nome, _, _ in TRONCO]
    for lado in ("E", "D"):
        sufixo = LADO[lado]
        perna(rig, poses, pontos, lado, ponta)
        braco(rig, poses, pontos, lado)
        nomes += [f"{nome}{sufixo}" for par in PERNA for nome in par[:2]]
        nomes += [f"{nome}{sufixo}" for par in BRACO for nome in par[:2]]
        nomes += [f"foot{sufixo}", f"wrist{sufixo}"]
    nomes += pegada(rig, poses, pontos, objetos)
    if subir:  # o `subir` e mundo; o rig esta escalado, entao vai pelo inverso
        # traslada (e nao bacia de novo): a rotacao do `root` ja vale no armature
        translada(rig, poses, ["root"],
                  rig.matrix_world.inverted().to_3x3() @ Vector((0.0, 0.0, subir)))
    return nomes, poses


def subir_do(rig, dados, ponta, objetos, tipo):
    """Constante do exercicio que poe a sola em z = 0 (ancora `pes`; senao 0)."""
    if tipo != "pes":
        return 0.0
    vertices = vertices_do_sapato(rig)
    soles = [sola_do_pe(rig, monta(rig, quadro, ponta, objetos, 0.0)[1], vertices)
             for quadro in dados]
    return -sum(soles) / len(soles)


def main():  # roda quando o Blender chama o script; importavel para conferir
    global MODO_QUADRIL
    argumentos = sys.argv[sys.argv.index("--") + 1:]
    identidade, sexo = argumentos[0], argumentos[1]
    if len(argumentos) > 2:
        MODO_QUADRIL = argumentos[2]
    bpy.ops.wm.open_mainfile(filepath=os.path.join(CACHE, f"humano-{sexo}.blend"))
    rig = next(obj for obj in bpy.data.objects if obj.type == "ARMATURE")
    bpy.context.view_layer.update()
    cria_action(rig, identidade)
    ponta = {s: ponta_do_sapato(rig, s) for s in (".L", ".R")}
    dados = quadros(identidade, sexo)
    animacao = exercicio(identidade)["animacao"]
    objetos = animacao.get("objetos", [])
    tipo = animacao.get("ancora", "livre")
    subir = subir_do(rig, dados, ponta, objetos, tipo)

    for indice, quadro in enumerate(dados):
        nomes, _ = monta(rig, quadro, ponta, objetos, subir)
        grava(rig, nomes, indice + 1)
    caminho = os.path.join(CACHE, f"anim-{identidade}-{sexo}.blend")
    bpy.ops.wm.save_as_mainfile(filepath=caminho)
    print(f"GRAVADO {caminho} QUADROS={len(dados)} ANCOR={tipo} "
          f"MODO={MODO_QUADRIL} SUBE={subir:+.4f}")


if __name__ == "__main__":
    main()