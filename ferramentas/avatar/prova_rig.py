#!/usr/bin/env python3
"""Prova: o exporter guarda osso posido (fora do descanso) mas constante?"""
import bpy

bpy.ops.wm.read_homefile(use_empty=True)
arm = bpy.data.armatures.new("mini")
rig = bpy.data.objects.new("mini", arm)
bpy.context.scene.collection.objects.link(rig)
bpy.context.view_layer.objects.active = rig
bpy.context.scene.frame_start = 1
bpy.context.scene.frame_end = 10
bpy.ops.object.mode_set(mode="EDIT")
for i, nome in enumerate(("quieto", "posido", "mexe")):
    osso = arm.edit_bones.new(nome)
    osso.head = (0.0, 0.0, i * 0.3)
    osso.tail = (0.0, 0.0, i * 0.3 + 0.3)
bpy.ops.object.mode_set(mode="OBJECT")
rig.animation_data_create()
rig.animation_data.action = bpy.data.actions.new("mini")
# `posido` fica deslocado o todo (constante); `mexe` gira; `quieto` no descanso.
for quadro in (1, 5, 10):
    rig.pose.bones["posido"].location = (0.5, 0.0, 0.0)
    rig.pose.bones["posido"].keyframe_insert("location", frame=quadro)
    mexe = rig.pose.bones["mexe"]
    mexe.rotation_mode = "QUATERNION"
    mexe.rotation_quaternion = (0.0, quadro * 0.2, 0.0, 1.0)
    mexe.keyframe_insert("rotation_quaternion", frame=quadro)
bpy.ops.object.select_all(action="DESELECT")
rig.select_set(True)
bpy.ops.wm.collada_export(filepath="/tmp/mini.dae", selected=True,
                          include_animations=True, deform_bones_only=True)
with open("/tmp/mini.dae") as arquivo:
    conteudo = arquivo.read()
print(f"MINI animations={conteudo.count('<animation ')} channels={conteudo.count('<channel ')}")
for nome in ("quieto", "posido", "mexe"):
    print(f"  {nome} no dae={'_pose_matrix' in conteudo and f'mini_mini_{nome}_pose_matrix' in conteudo}")