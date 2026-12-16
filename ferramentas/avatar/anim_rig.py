# Mexer o rig do humano sem depsgraph a cada osso: a animacao guarda as matrizes
# dos ossos mexidos (espaco do armature) e so escreve os canais do Blender.
#
# Blender: pose(osso) = pose(pai) @ descanso(pai)^-1 @ descanso(osso) @ base
# (conferido no rig: para o root, pose = descanso @ base). Entao a base que
# faz o osso valer M no armature e:
#     base = descanso(osso)^-1 @ descanso(pai) @ pose(pai)^-1 @ M
# `poses` guarda so os ossos mexidos; os outros herdam do pai (recursivo).
# NOTA 007e2: o `root` do rig NAO fica no ponto `quadril` do Core. Na animacao,
# posicione a cabeca do `root` em `quadril_core + R_bacia · (cabeca_root −
# quadril_humano)` (vetores medidos no repouso, no espaco do armature).
# So roda dentro do Blender (ferramentas/blender.sh).
import bpy
import math
from mathutils import Matrix, Quaternion, Vector

IDENTIDADE = (1.0, 0.0, 0.0, 0.0)


def zera_pose(rig):
    """Toda a pose de volta ao descanso (sem restricao, modo quaternion)."""
    for pb in rig.pose.bones:
        for restricao in list(pb.constraints):
            pb.constraints.remove(restricao)
        pb.rotation_mode = "QUATERNION"
        pb.location = (0.0, 0.0, 0.0)
        pb.rotation_quaternion = IDENTIDADE
        pb.scale = (1.0, 1.0, 1.0)


def nova_pose():
    """{} — comeca sem ossos mexidos."""
    return {}


def herda(rig, nome, poses):
    """Matriz do osso no armature: a escrita em `poses` ou a herdada do pai."""
    osso = rig.data.bones[nome]
    if nome in poses:
        return poses[nome]
    if osso.parent is None:
        return osso.matrix_local
    pai = herda(rig, osso.parent.name, poses)
    return pai @ osso.parent.matrix_local.inverted() @ osso.matrix_local


def aplica(rig, nome, matriz, poses):
    """Escreve os canais do osso para valer `matriz` no espaco do armature."""
    osso = rig.data.bones[nome]
    if osso.parent is None:
        base = osso.matrix_local.inverted() @ matriz
    else:
        base = (osso.matrix_local.inverted() @ osso.parent.matrix_local
                @ herda(rig, osso.parent.name, poses).inverted() @ matriz)
    pb = rig.pose.bones[nome]
    pb.location = base.translation
    pb.rotation_quaternion = base.to_quaternion()
    pb.scale = base.to_scale()
    poses[nome] = matriz


def bacia(rig, poses, posicao, rotacao):
    """O `root` (cabeca do osso) vai para `posicao` com a `rotacao` dada."""
    matriz = rotacao.to_4x4() @ rig.data.bones["root"].matrix_local
    matriz.translation = posicao
    aplica(rig, "root", matriz, poses)


def mirar(rig, poses, nome, direcao):
    """Gira o osso em volta da cabeca para a cauda apontar para `direcao`."""
    matriz = herda(rig, nome, poses)
    cauda = matriz @ Vector((0.0, rig.data.bones[nome].length, 0.0))
    atual = cauda - matriz.translation
    if atual.length < 1e-9:
        return
    atual.normalize()
    alvo = direcao.normalized()
    if atual.dot(alvo) > 0.999999:
        return
    girar(rig, poses, nome, atual.rotation_difference(alvo))


def girar(rig, poses, nome, diferenca):
    """Aplica a rotacao (quaternion) ao osso, em volta da propria cabeca."""
    matriz = herda(rig, nome, poses)
    novo = diferenca.to_matrix().to_4x4() @ matriz
    novo.translation = matriz.translation
    aplica(rig, nome, novo, poses)


def girar_no_eixo(rig, poses, nome, atual, alvo):
    """Gira o osso em volta do proprio eixo (a direcao nao muda) para `alvo`."""
    matriz = herda(rig, nome, poses)
    eixo = matriz @ Vector((0.0, rig.data.bones[nome].length, 0.0)) - matriz.translation
    if eixo.length < 1e-9:
        return
    eixo.normalize()
    a = _no_plano(atual, eixo)
    b = _no_plano(alvo, eixo)
    if a.length < 1e-9 or b.length < 1e-9:
        return
    angulo = math.atan2(eixo.dot(a.cross(b)), a.dot(b))
    girar(rig, poses, nome, Quaternion(eixo, angulo))


def _no_plano(v, eixo):
    resto = v - eixo * v.dot(eixo)
    return resto.normalized() if resto.length > 1e-9 else Vector()


def translada(rig, poses, nomes, delta):
    """Move os ossos ja posidos pelo `delta` (rigido; a ordem nao importa)."""
    for nome in nomes:
        aplica(rig, nome, Matrix.Translation(delta) @ herda(rig, nome, poses), poses)


def cria_action(rig, identidade):
    """Action nova e vazia no rig (as chaves vao sendo gravadas nela)."""
    if rig.animation_data is None:
        rig.animation_data_create()
    rig.animation_data.action = bpy.data.actions.new(identidade)


def grava(rig, ossos, quadro):
    """Keyframes de todos os ossos mexidos: rotacao e localizacao."""
    for nome in ossos:
        rig.pose.bones[nome].keyframe_insert("rotation_quaternion", frame=quadro)
        rig.pose.bones[nome].keyframe_insert("location", frame=quadro)