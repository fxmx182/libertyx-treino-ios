#!/usr/bin/env python3
"""Sonda: itens dos enums do collada_export."""
import bpy

props = bpy.ops.wm.collada_export.get_rna_type().properties
for nome in ("export_animation_type_selection", "export_object_transformation_type_selection",
             "export_animation_transformation_type_selection", "sort_method"):
    itens = [item.identifier for item in props[nome].enum_items]
    print(f"ENUM {nome} itens={itens}")