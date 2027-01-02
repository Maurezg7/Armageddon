"""Build the original industrial terminal and its Neo-Babylon ziggurat.

Run with /usr/bin/blender -b --factory-startup --python-exit-code 1 -P this_file.
"""
from pathlib import Path

import bpy

ROOT = Path(__file__).resolve().parents[2]
MODEL_DIR = ROOT / "art/models/archives89/linear_hangar"
SOURCE_DIR = ROOT / "production/blender/models/escenarios/linear_hangar"


def material(name, color, metallic=0.0):
    mat = bpy.data.materials.new(name)
    mat.diffuse_color = (*color, 1.0)
    mat.use_nodes = True
    shader = mat.node_tree.nodes.get("Principled BSDF")
    shader.inputs["Base Color"].default_value = mat.diffuse_color
    shader.inputs["Metallic"].default_value = metallic
    shader.inputs["Roughness"].default_value = 0.78 - metallic * 0.3
    return mat


def block(root, name, position, size, finish, bevel=0.12):
    bpy.ops.mesh.primitive_cube_add(size=1, location=position)
    obj = bpy.context.object
    obj.name = name
    obj.parent = root
    obj.dimensions = size
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    obj.data.materials.append(finish)
    edge = obj.modifiers.new("Bordes de construcción", "BEVEL")
    edge.width = bevel
    edge.segments = 2
    normal = obj.modifiers.new("Normales ponderadas", "WEIGHTED_NORMAL")
    normal.keep_sharp = True
    return obj


def assembly(name):
    root = bpy.data.objects.new(name, None)
    bpy.context.collection.objects.link(root)
    return root


def export(root, filename):
    bpy.ops.object.select_all(action="DESELECT")
    root.select_set(True)
    groups = {}
    for piece in list(root.children):
        bpy.context.view_layer.objects.active = piece
        for modifier in list(piece.modifiers):
            bpy.ops.object.modifier_apply(modifier=modifier.name)
        groups.setdefault(piece.data.materials[0].name, []).append(piece)
    for name, pieces in groups.items():
        bpy.ops.object.select_all(action="DESELECT")
        for piece in pieces:
            piece.select_set(True)
        bpy.context.view_layer.objects.active = pieces[0]
        if len(pieces) > 1:
            bpy.ops.object.join()
        pieces[0].name = name
    bpy.ops.object.select_all(action="DESELECT")
    root.select_set(True)
    for piece in root.children:
        piece.select_set(True)
    bpy.ops.export_scene.gltf(
        filepath=str(MODEL_DIR / filename),
        export_format="GLB",
        use_selection=True,
        export_apply=True,
    )


def main():
    MODEL_DIR.mkdir(parents=True, exist_ok=True)
    SOURCE_DIR.mkdir(parents=True, exist_ok=True)
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete()
    brick = material("Ladrillo terracota", (0.31, 0.14, 0.079))
    concrete = material("Concreto reparado", (0.49, 0.39, 0.28))
    iron = material("Hierro ennegrecido", (0.09, 0.081, 0.069), 0.68)
    brass = material("Latón envejecido", (0.42, 0.24, 0.09), 0.56)
    landmark = assembly("Ziggurat_East")
    for level in range(8):
        z = 2.0 + 4.0 * level
        width = 45.0 - level * 4.8
        depth = width * 0.81
        block(landmark, "Terraza", (0, 0, z), (width, depth, 3.96), brick, 0.32)
        block(landmark, "Cornisa", (0, 0, z + 1.85), (width + 0.62, depth + 0.62, 0.32), concrete)
        for axis in (-1, 1):
            block(landmark, "Contrafuerte", (axis * width * 0.38, -depth * 0.5, z),
                  (0.82, 0.84, 3.82), concrete)
        for course in range(3):
            block(landmark, "Junta exterior", (0, -depth * 0.5, z - 1.2 + course * 0.85),
                  (width - 1.0, 0.06, 0.10), iron, 0.025)
    for step in range(30):
        rise = (step + 1) * 0.9
        block(landmark, "Escalinata axial", (0, -22.7 + step * 0.51, rise * 0.5),
              (4.2, 0.58, rise), concrete, 0.09)
    block(landmark, "Santuario", (0, 0, 33.9), (7.2, 5.6, 3.8), brick)
    block(landmark, "Remate", (0, 0, 36.0), (8.3, 6.7, 0.52), brass)
    block(landmark, "Hueco de santuario", (0, -2.82, 33.5), (1.95, 0.09, 2.85), iron)
    export(landmark, "ziggurat_east.glb")

    terminal = assembly("Freight_Terminal")
    for side in (-1, 1):
        x = side * 7.3
        block(terminal, "Torre del portal", (x, 0, 4), (2.6, 4.1, 8), brick, 0.18)
        block(terminal, "Zócalo", (x, 0, 0.6), (3.1, 4.5, 1.2), concrete)
        block(terminal, "Capitel", (x, 0, 8.1), (3.1, 4.5, 0.58), concrete)
        for index in range(4):
            block(terminal, "Aleta de latón", (x, -2.13, 2.2 + index * 1.15),
                  (1.4, 0.17, 0.15), brass, 0.04)
    block(terminal, "Dintel", (0, 0, 8.1), (16.4, 3.8, 0.95), iron)
    block(terminal, "Cornisa", (0, 0, 8.8), (17.8, 4.6, 0.46), concrete)
    block(terminal, "Placa central", (0, -2.02, 8.1), (3.3, 0.23, 0.62), brass, 0.07)
    export(terminal, "freight_terminal.glb")
    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.wm.save_as_mainfile(filepath=str(SOURCE_DIR / "neo_babylon_landmarks.blend"))


if __name__ == "__main__":
    main()
