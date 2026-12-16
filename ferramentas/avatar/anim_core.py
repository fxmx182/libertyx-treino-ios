# Conversao dos pontos do Core para o Blender (e leitura dos JSON de exercicio).
# So roda dentro do Blender (ferramentas/blender.sh): usa mathutils.
import json
import os

from mathutils import Matrix, Vector

from util_humanos import CACHE, RAIZ

# O Core usa Y para cima, Z para a frente e X para a esquerda do avatar.
# O Blender usa Z para cima e o humano olha para -Y: blender = (x, -z, y).
def para_blender(ponto):
    return Vector((ponto[0], -ponto[2], ponto[1]))


def exercicio(identidade):
    caminho = os.path.join(RAIZ, "Dados", "exercicios", f"{identidade}.json")
    with open(caminho) as arquivo:
        return json.load(arquivo)


def quadros(identidade, sexo=None):
    """[{"t", "pontos": {nome: Vector}, "objetos": [...]}], sem o t=1.

    Com `sexo` le os quadros DO CORPO (`<id>-<sexo>.json`, tarefa 007f); sem ele,
    os quadros genericos do avatar do Core (`<id>.json`).
    """
    nome = identidade if not sexo else f"{identidade}-{sexo}"
    caminho = os.path.join(CACHE, "quadros", f"{nome}.json")
    with open(caminho) as arquivo:
        dados = json.load(arquivo)
    return [{"t": q["t"],
             "pontos": {nome: para_blender(v) for nome, v in q["pontos"].items()},
             "objetos": q.get("objetos", [])} for q in dados["quadros"]]


def media(pontos):
    return sum(pontos, Vector()) / len(pontos)


def base(giro, cima):
    """Matriz de rotacao com X = `giro` e o eixo de cima = `cima` (Gram-Schmidt)."""
    x = giro.normalized()
    resto = cima - x * cima.dot(x)
    if resto.length < 1e-6:
        resto = Vector((0.0, 0.0, 1.0)) - x * x.z
    z = resto.normalized()
    y = z.cross(x)
    return Matrix(((x.x, y.x, z.x, 0.0),
                   (x.y, y.y, z.y, 0.0),
                   (x.z, y.z, z.z, 0.0),
                   (0.0, 0.0, 0.0, 1.0)))


def perpendicular(a):
    """Eixo unitario perpendicular a `a` (referencia escolhida pela componente)."""
    referencia = Vector((1.0, 0.0, 0.0)) if abs(a.x) < 0.9 else Vector((0.0, 1.0, 0.0))
    resto = referencia.cross(a)
    return resto.normalized() if resto.length > 1e-6 else Vector((0.0, 0.0, 1.0))