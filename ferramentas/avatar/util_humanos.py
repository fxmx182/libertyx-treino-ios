# Utilidades dos scripts de ferramentas/avatar: medir malhas e transformar tudo.
# So roda dentro do Blender (ferramentas/blender.sh).
import os

import bpy

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.abspath(os.path.join(AQUI, "..", ".."))
DADOS = os.path.join(
    RAIZ, "externos/home/.config/blender/4.2/extensions/.user/user_default/mpfb/data")
CACHE = os.path.join(RAIZ, ".cache-avatar")
PREVIAS = os.path.join(RAIZ, "previas/avatar")
ALTURA_ALVO = 1.75  # topo da cabeca em metros (altura do esqueleto do Core)


def asset(tipo, nome):
    """Caminho de um item da biblioteca MPFB (D/<tipo>/<nome>/<nome>.mhclo)."""
    ext = "mhmat" if tipo == "skins" else "mhclo"
    return os.path.join(DADOS, tipo, nome, f"{nome}.{ext}")


def objetos_de_malha():
    return [obj for obj in bpy.data.objects if obj.type == "MESH"]


def nomes(objetos=None):
    """Nomes de todos os objetos da cena (ou de uma lista)."""
    return {obj.name for obj in (objetos if objetos is not None else bpy.data.objects)}


def depois_de(funcao, *args, **kwargs):
    """Roda funcao e devolve (retorno, objetos criados por ela)."""
    antes = nomes()
    retorno = funcao(*args, **kwargs)
    novos = [bpy.data.objects[nome] for nome in sorted(nomes() - antes)]
    return retorno, novos


def limites(obj):
    """(z_min, z_max) no mundo da malha de obj; None se vazia.

    Usa os dados BASE da malha: na pose de descanso o armature nao deforma
    nada, e a malha avaliada as vezes vem pela metade (depsgraph incompleto).
    """
    vertices = obj.data.vertices
    if not vertices:
        return None
    z = [(obj.matrix_world @ vertice.co).z for vertice in vertices]
    return min(z), max(z)


def limites_de_tudo():
    """{nome: (z_min, z_max)} de cada malha nao vazia da cena."""
    resultado = {}
    for obj in objetos_de_malha():
        l = limites(obj)
        if l is not None:
            resultado[obj.name] = l
    return resultado


def z_maximo(limites):
    return max(l[1] for l in limites.values())


def z_minimo(limites):
    return min(l[0] for l in limites.values())


def centro_z(obj):
    """Z medio dos vertices (em coordenadas do mundo) da malha base de obj."""
    vertices = obj.data.vertices
    if not vertices:
        return 0.0
    matriz = obj.matrix_world
    return sum((matriz @ vertice.co).z for vertice in vertices) / len(vertices)


def ajustar_rig(rig, corpo):
    """Escala o rig (corpo e roupas vem junto) e poe o pe do corpo no chao.

    A altura do CORPO (do pe mais baixo ao topo da cabeca) vira exatamente
    ALTURA_ALVO, do z = 0 ate o topo. Os objetos do corpo sao filhos do rig,
    entao mexer so no rig escala e move tudo uma vez so.
    """
    minimo, maximo = limites(corpo)
    escala = ALTURA_ALVO / (maximo - minimo)
    rig.scale = (escala, escala, escala)
    rig.location.z = -escala * minimo
    bpy.context.view_layer.update()
    print(f"  ajustar: corpo z=[{minimo:.4f}, {maximo:.4f}] escala={escala:.4f} "
          f"rig.z={rig.location.z:.4f}")
    return escala


def separa_em_partes(obj):
    """Divide a malha de obj em partes soltas (LOOSE) e devolve as partes.

    O objeto original pode ser apagado pelo Blender se ficar vazio, entao as
    partes sao lidas de novo da cena (e o original entra so se ainda existir).
    """
    antes = nomes()
    bpy.ops.object.select_all(action="DESELECT")
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.separate(type="LOOSE")
    bpy.ops.object.mode_set(mode="OBJECT")
    depois = nomes()
    partes = [bpy.data.objects[nome] for nome in sorted(depois - antes)]
    if obj.name in depois:
        partes.insert(0, obj)
    return partes


def apaga_objeto(obj):
    dados = obj.data
    bpy.data.objects.remove(obj)
    if isinstance(dados, bpy.types.Mesh) and dados.users == 0:
        bpy.data.meshes.remove(dados)


def fica_com_parte(partes, mais_alto):
    """Devolve a parte mais alta (mais_alto=True) ou a mais baixa; apaga as outras."""
    ordenadas = sorted(partes, key=centro_z, reverse=mais_alto)
    guarda = ordenadas[0]
    for parte in ordenadas[1:]:
        apaga_objeto(parte)
    return guarda