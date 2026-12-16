# Limpeza da cena do MPFB antes do export (007h2): geometria auxiliar e modifiers.
# Roda em memoria (o .blend de origem nao e salvo). So dentro do Blender.
import bmesh
import bpy

GRUPO_CORPO = "body"  # os vertices que de fato formam o corpo (o resto e auxiliar)


def limpa_vertices(corpo):
    """Apaga do `Human` os vertices de fora do `body` e os dos grupos `Delete.*`.

    A geometria auxiliar do MPFB (HelperGeometry, JointCubes, helper-skirt,
    helper-tights, helper-hair e os joint-*) mora na MESMA malha do corpo,
    escondida no Blender pelos modificadores MASK com `invert`; sem eles o .dae
    leva tudo (a "saia" marrom, a "peruca" e os cubos). Os vertices dos grupos
    `Delete.<roupa>` sao a pele que fica embaixo da roupa e do sapato.
    """
    malha = corpo.data
    antes = len(malha.vertices)
    indices = {grupo.index: grupo.name for grupo in corpo.vertex_groups}
    apaga, sem_peso, fora = set(), 0, 0
    for vertice in malha.vertices:
        nomes = {indices[peso.group] for peso in vertice.groups if peso.weight > 0.0}
        if not nomes:
            sem_peso += 1
        elif GRUPO_CORPO not in nomes:
            fora += 1
        if GRUPO_CORPO not in nomes or any(n.startswith("Delete.") for n in nomes):
            apaga.add(vertice.index)
    bpy.context.view_layer.objects.active = corpo
    corpo.select_set(True)
    bpy.ops.object.mode_set(mode="EDIT")
    malha_bmesh = bmesh.from_edit_mesh(malha)
    malha_bmesh.verts.ensure_lookup_table()
    bmesh.ops.delete(malha_bmesh, geom=[malha_bmesh.verts[i] for i in apaga],
                     context="VERTS")
    bmesh.update_edit_mesh(malha)
    bpy.ops.object.mode_set(mode="OBJECT")
    print(f"VERTICES {corpo.name}: {antes} -> {len(malha.vertices)} "
          f"(fora do body={fora}, sem peso={sem_peso}, Delete.*={len(apaga) - fora - sem_peso})")


def apaga_helpers():
    """A geometria auxiliar do MPFB (que os MASK escondem no Blender)."""
    try:
        bpy.ops.mpfb.delete_helpers()
        print("HELPERS bpy.ops.mpfb.delete_helpers executado")
    except Exception as erro:  # noqa: BLE001 - fallback abaixo
        print(f"HELPERS op falhou ({erro}); procurando objetos sueltos")
    for obj in list(bpy.data.objects):
        if obj.type != "MESH" or any(m.type == "ARMATURE" for m in obj.modifiers):
            continue
        if not obj.parent or obj.parent.type != "ARMATURE":
            bpy.data.objects.remove(obj)
            print(f"HELPERS apagado {obj.name}")


def limpa_modificadores():
    """So o Armature fica: MASK e SUBSURF vao fora (o dae nao leva modifier)."""
    for obj in bpy.data.objects:
        for modificador in list(obj.modifiers):
            if modificador.type != "ARMATURE":
                obj.modifiers.remove(modificador)