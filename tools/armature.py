"""Blender 4.5. Rigid mechanical joints and in-place actions, in metres (+Y forward)."""
from math import acos, atan2, cos, degrees, radians, sin, tau
from pathlib import Path

import bpy
from disciplines import form_clips, FORMS
from movement import movement
from enemy_motion import enemy_clips
from mathutils import Euler, Vector, Quaternion

FPS = 30
SIDES = (-1, 1)


def action_curves(rig, action):
    """Resolve the F-curves for the rig's active slot on Blender 4.5 and 5."""
    if hasattr(action, 'fcurves'):
        return action.fcurves
    from bpy_extras.anim_utils import action_get_channelbag_for_slot
    channelbag = action_get_channelbag_for_slot(action, rig.animation_data.action_slot)
    return channelbag.fcurves


def side_name(s):
    return ".R" if s > 0 else ".L"


def make_rig(width):
    skeleton = bpy.data.armatures.new("Armageddon")
    rig = bpy.data.objects.new("Rig", skeleton)
    bpy.context.collection.objects.link(rig)
    bpy.context.view_layer.objects.active = rig
    bpy.ops.object.mode_set(mode="EDIT")

    def bone(name, head, tail, parent=None):
        b = skeleton.edit_bones.new(name)
        b.head, b.tail = head, tail
        if parent:
            b.parent = skeleton.edit_bones[parent]

    bone("Hips", (0, 0, 1.02), (0, 0, 1.2))
    bone("Spine", (0, 0, 1.2), (0, 0, 1.91), "Hips")
    bone("Head", (0, 0, 1.91), (0, 0, 2.25), "Spine")
    for s in SIDES:
        suffix = side_name(s)
        x = s * .23 * width
        a = s * .54 * width
        e = a + s * .07
        bone("Thigh"+suffix, (x, 0, 1.02), (x, 0, .59), "Hips")
        bone("Shin"+suffix, (x, 0, .59), (x, 0, .12), "Thigh"+suffix)
        bone("Foot"+suffix, (x, 0, .12), (x, .24, .12), "Shin"+suffix)
        bone("Arm"+suffix, (a, 0, 1.76), (e, 0, 1.33), "Spine")
        bone("Forearm"+suffix, (e, 0, 1.33), (e, 0, 1.0), "Arm"+suffix)
        bone("Hand"+suffix, (e, 0, 1.0), (e, .04, .87), "Forearm"+suffix)
        bone("Weapon"+suffix, (e, .04, .94), (e, .04, .70), "Hand"+suffix)
    bpy.ops.object.mode_set(mode="OBJECT")
    skeleton.display_type = 'OCTAHEDRAL'
    return rig


def group_meshes(rig, objects, merge_colors):
    batches = {}
    for obj in objects:
        joint = obj["joint"]
        obj.vertex_groups.new(name=joint).add(range(len(obj.data.vertices)), 1, 'REPLACE')
        material = obj.data.materials[0]
        if merge_colors:
            attr = obj.data.color_attributes.new(name="Armor", type='FLOAT_COLOR', domain='POINT')
            for color in attr.data:
                color.color = material.diffuse_color
        batches.setdefault("Armor" if merge_colors else material.name, []).append(obj)
    for name, group in batches.items():
        bpy.ops.object.select_all(action='DESELECT')
        for obj in group:
            obj.select_set(True)
        obj = group[0]
        bpy.context.view_layer.objects.active = obj
        bpy.ops.object.join()
        bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
        obj.name = name
        if merge_colors:
            material = bpy.data.materials.new("Mineral")
            material.use_nodes = True
            tree = material.node_tree
            attr = tree.nodes.new('ShaderNodeVertexColor')
            attr.layer_name = 'Armor'
            tree.links.new(attr.outputs['Color'], tree.nodes['Principled BSDF'].inputs['Base Color'])
            obj.data.materials.clear()
            obj.data.materials.append(material)
            for face in obj.data.polygons:
                face.material_index = 0
        obj.parent = rig
        obj.modifiers.new("Skeleton", 'ARMATURE').object = rig
        del obj['joint']


def bend_leg(pose, suffix, drop, ahead, lift, toe):
    # Two-link inverse kinematics. The ankle stays level through the weight-bearing phase.
    a, b = .43, .47
    height = .9 - drop - lift
    angle = acos(max(-1, min(1, (height**2 + ahead**2 - a*a - b*b) / (2*a*b))))
    thigh = atan2(ahead, height) + atan2(b*sin(angle), a + b*cos(angle))
    pose["Thigh"+suffix] = (degrees(thigh), 0, 0)
    pose["Shin"+suffix] = (-degrees(angle), 0, 0)
    pose["Foot"+suffix] = (degrees(angle-thigh)+toe, 0, 0)


def stance(drop=.035, lean=5, twist=0, right=0, left=0, elbow=24, spread=9,
           blade=27, head=0, step=0, lift=0):
    pose = {"height": -drop, "Spine": (-lean, 0, twist), "Head": (lean*.6+head, 0, -twist*.62)}
    for s in SIDES:
        suffix = side_name(s)
        bend_leg(pose, suffix, drop, step*s, lift if s > 0 else 0, 0)
        pose["Arm"+suffix] = (right if s > 0 else left, -s*spread, 0)
        pose["Forearm"+suffix] = (elbow, 0, s*6)
        pose["Hand"+suffix] = (0, 0, 0)
        pose["Weapon"+suffix] = (blade if s > 0 else 14, 0, 0)
    return pose


def gait(i):
    phase = i/16
    drop = .085 + .055*cos(phase*2*tau)
    pose = stance(drop, 15, 11*sin(phase*tau), elbow=42, blade=46)
    for s in SIDES:
        t = (phase + (.5 if s < 0 else 0)) % 1
        # Follow the floor at 7.5 m/s for the first four frames of each stride.
        if t <= .25:
            ahead, lift, toe = .5 - 4*t, 0, 0
        else:
            u = (t-.25)/.75
            ahead = -.50*cos(u*tau/2) - .14*sin(u*tau)
            lift = .39*sin(u*tau/2)**1.2
            toe = -34*sin(u*tau/2) + 14*sin((u-.5)*tau)
        suffix = side_name(s)
        bend_leg(pose, suffix, drop, ahead, lift, toe)
        pose["Arm"+suffix] = (-16-38*cos((t-.125)*tau), -s*12, 0)
    return pose


def clips(enemy):
    idle = stance()
    yield 'idle', [(0, idle), (19, stance(.017, 3, 3, 3, -3, 29, 11, 25, 3)),
                   (38, stance(.041, 6, -2, 1, 1, 22, 10, 26, -3)), (60, idle)]
    yield 'run', [(i, gait(i)) for i in range(17)]
    yield 'hurt', [(0, idle), (3, stance(.13, -19, -18, -31, 24, 12, 22, 38, 12)),
                   (7, stance(.12, 21, 11, -12, 11, 35)), (12, idle)]
    yield 'dead', [(0, idle), (5, stance(.11, -12, 11, -23, -19)),
                   (13, stance(.37, 19, 7, 5, 18, 13, 17, 43, -18)),
                   (21, stance(.59, 48, 0, 29, 27, 26, 17, 65, -26)),
                   (30, stance(.55, 43, -6, 26, 34, 24, 15, 69, -21))]
    sweep = stance(.10, 8, -46, 18, 42, 26, 49, 76, 3)
    across = stance(.16, 21, 51, 88, -33, 12, 12, 20, -8)
    across['Arm.R'] = (85, 21, 12)
    raise_blade = stance(.09, -14, -19, 116, 71, 33, 21, 17, 5)
    down = stance(.23, 35, 19, 91, -31, 4, 13, 16, -9)
    thrust = stance(.105, 18, 24, 100, -24, 9, 8, 0, -5)
    if enemy:
        for name, high, low in [('cleave', sweep, across), ('slam', raise_blade, down),
                                ('charge', stance(.23, 27, -22, -32, 48), thrust),
                                ('stomp', stance(.10, -8, -8, 20, 33, lift=.45), stance(.24, 30, 6, 44, 35))]:
            yield name, [(0, idle), (10, high), (12, high), (15, low), (18, low), (30, idle)]
        return
    yield 'light_1', [(0, idle), (2, sweep), (4, thrust), (6, across), (11, idle)]
    yield 'light_2', [(0, across), (2, across), (4, thrust), (6, sweep), (11, idle)]
    yield 'light_3', [(0, sweep), (3, raise_blade), (6, down), (10, down), (17, idle)]
    yield 'heavy_1', [(0, idle), (6, raise_blade), (8, raise_blade), (11, down), (15, down), (25, idle)]
    yield 'execute', [(0, idle), (5, sweep), (8, thrust), (10, thrust), (14, idle)]
    yield 'lance', [(0, idle), (5, stance(.09, -13, -34, 105, 55, 62, 21, 14)),
                    (7, thrust), (9, thrust), (13, idle)]
    yield 'dash', [(0, idle), (2, stance(.18, 46, 14, -26, 64, 30, 16, 100, 13, .25)),
                   (6, stance(.13, 35, 11, -37, 57, 32, 12, 95, 9, .21)), (9, idle)]
    jump = stance(.04, 11, -8, -20, 46, 30, 23, 65, 8, .12, .35)
    falling = stance(.06, 8, 11, 19, -11, 17, 54, 29, -11, -.15, .16)
    yield 'jump', [(0, idle), (5, jump), (12, jump)]
    yield 'fall', [(0, falling), (10, stance(.07, 12, 5, 29, -21, 22, 42, 35, -10, -.2, .13))]
    yield 'plunge', [(0, raise_blade), (5, down), (11, down)]
    yield 'land', [(0, down), (3, stance(.31, 40, 21, 110, -5, 6, 18, 26)), (13, idle)]


def clearance_points():
    # Rigid parts have exactly one weight. Sample extremal points of each grip and sole.
    vertices = {}
    for obj in bpy.context.scene.objects:
        if obj.type != "MESH":
            continue
        for v in obj.data.vertices:
            group = obj.vertex_groups[v.groups[0].group].name
            if group:
                vertices.setdefault(group, []).append(v.co.copy())
    return vertices


def keep_above_ground(rig, points, action):
    scene = bpy.context.scene
    hips = rig.pose.bones["Hips"]
    # Sample before inserting corrections so interpolation of later keys stays intact.
    samples = []
    for frame in range(int(action.frame_range[1]) + 1):
        scene.frame_set(frame)
        samples.append({b.name: b.matrix.copy() for b in rig.pose.bones})
    for frame, matrices in enumerate(samples):
        if action.name in ("technique", "aerial", "jump", "double_jump", "wall_jump", "vault"):
            # Vertical displacement is integrated by CharacterBody3D at runtime.
            # Allow room for the helmet and long weapons during full inversions.
            t = frame / action.frame_range[1]
            arc = 4 * t * (1-t) * 1.30
            low = 0.0
            for key,verts in points.items():
                mat = matrices[key] @ rig.pose.bones[key].bone.matrix_local.inverted()
                row = mat.to_3x3()[2]
                low = min(low, min(row.dot(v) for v in verts) + mat.translation.z + arc)
            hips.location.y = matrices["Hips"].translation.z - hips.bone.head_local.z - low
            hips.keyframe_insert("location", frame=frame, group="Hips")
            continue
        # Sample both feet; retain the airborne part of the running gait.
        floor = 0.0
        for side in SIDES:
            foot = rig.pose.bones["Foot" + side_name(side)]
            matrix = matrices[foot.name] @ foot.bone.matrix_local.inverted()
            floor = min(floor, min((matrix @ v).z for v in points[foot.name]))
        hips.location.y = matrices["Hips"].translation.z - hips.bone.head_local.z - floor
        hips.keyframe_insert("location", frame=frame, group="Hips")
        for side in SIDES:
            bone = rig.pose.bones["Weapon" + side_name(side)]
            if bone.name not in points:
                continue
            rest = bone.bone.matrix_local
            # Test pitch changes in the wrist's frame without evaluating the whole armature.
            parent = matrices[bone.parent.name] @ bone.parent.bone.matrix_local.inverted()
            original = (parent.inverted() @ matrices[bone.name] @ rest.inverted()).to_quaternion()
            pivot = rest.translation
            vertices = points[bone.name]
            rotation = original
            for step in range(0, 361, 3):
                angle = radians((step+3)//6 * 3 * (1 if step%6 else -1))
                rotation = Quaternion((1,0,0), angle) @ original
                matrix = parent.to_3x3() @ rotation.to_matrix()
                row = matrix[2]
                height = (parent @ pivot).z - floor - row.dot(pivot)
                if all(row.dot(v)+height >= .025 for v in vertices):
                    break
            bone.rotation_quaternion = rest.to_quaternion().inverted() @ rotation @ rest.to_quaternion()
            bone.keyframe_insert("rotation_quaternion", frame=frame, group=bone.name)


def animate(rig, style, enemy):
    points = clearance_points()
    rig.animation_data_create()
    sequence = enemy_clips(clips(True), style, stance, bend_leg) if enemy else form_clips(clips(False), style, stance)
    if not enemy:
        sequence = [(n,k) for n,k in sequence if n not in ('run','jump','fall','land')]
        sequence.extend(movement(style, FORMS[style][0], stance, bend_leg))
    for name, keys in sequence:
        bpy.context.scene.frame_set(0)
        action = bpy.data.actions.new(name)
        action.use_fake_user = True
        rig.animation_data.action = action
        for frame, pose in keys:
            if name == 'dead' and frame >= 13:
                for side in SIDES:
                    pose["Arm"+side_name(side)] = (83, -17*side, 0)
                    pose["Forearm"+side_name(side)] = (40, 0, 0)
            for bone in rig.pose.bones:
                basis = bone.bone.matrix_local.to_quaternion()
                angles = pose.get(bone.name, (0, 0, 0))
                if bone.name.startswith("Weapon"):
                    if style in ('sword','dual'):
                        arm_angle = pose['Arm'+bone.name[-2:]][0]
                        angles = (max(angles[0], 49 - arm_angle), 0, 0)
                    if style in ('staff', 'harpoon', 'halberd', 'bow', 'scout', 'hammer'):
                        angles = (-42 if name in ('light_1', 'light_2', 'heavy_1', 'lance') else -15, 0, 0)
                        if name == 'dead' and frame >= 13:
                            angles = (10, 0, 0)
                    if style in ('shield', 'claws'):
                        angles = (0, 0, 0)
                delta = Euler(tuple(map(radians, angles))).to_quaternion()
                bone.rotation_quaternion = basis.inverted() @ delta @ basis
                bone.keyframe_insert('rotation_quaternion', frame=frame, group=bone.name)
                if bone.name == 'Hips':
                    bone.location = basis.inverted() @ Vector((0, 0, pose["height"]))
                    bone.keyframe_insert('location', frame=frame, group=bone.name)
        for curve in action_curves(rig, action):
            for key in curve.keyframe_points:
                key.interpolation = 'LINEAR'
        keep_above_ground(rig, points, action)
        for curve in action_curves(rig, action):
            for key in curve.keyframe_points:
                key.interpolation = 'LINEAR'
    rig.animation_data.action = bpy.data.actions['idle']


def export(name, width, style, out, source, enemy=False):
    meshes = [o for o in bpy.context.scene.objects if o.type == 'MESH']
    rig = make_rig(width)
    group_meshes(rig, meshes, enemy)
    scene = bpy.context.scene
    scene.render.fps = FPS
    scene.frame_start, scene.frame_end = 0, 59
    animate(rig, style, enemy)
    scene.frame_set(0)
    bpy.ops.object.select_all(action='DESELECT')
    rig.select_set(True)
    bpy.context.view_layer.objects.active = rig
    for area in bpy.context.screen.areas:
        if area.type == 'VIEW_3D':
            view = area.spaces.active
            view.overlay.show_overlays = False
            view.shading.color_type = 'MATERIAL'
            view.shading.show_cavity = True
            view.region_3d.view_location = (0, 0, 1.2)
            view.region_3d.view_distance = 4.5
            view.region_3d.view_rotation = Vector((2, -5, -1)).to_track_quat('-Z', 'Y')
    if source:
        Path(source).mkdir(parents=True, exist_ok=True)
        bpy.ops.wm.save_as_mainfile(filepath=str(Path(source, name+'.blend').resolve()), compress=True)
    folder = Path(out)
    folder.mkdir(parents=True, exist_ok=True)
    bpy.ops.export_scene.gltf(filepath=str((folder/(name+'.glb')).resolve()), export_format='GLB',
                              export_animation_mode='ACTIONS', export_frame_range=False,
                              export_force_sampling=True, export_anim_single_armature=True,
                              export_optimize_animation_size=True, export_skins=True)
    tri = sum(len(p.vertices)-2 for o in scene.objects if o.type == 'MESH' for p in o.data.polygons)
    print(f'ASSET {name}: {tri} triangles, {len(bpy.data.actions)} clips', flush=True)
