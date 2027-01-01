"""Reproducible stage-five bake, rigid skinning and GLB packaging for David."""
import argparse
import json
import math
import sys
from collections import defaultdict
from pathlib import Path

import bpy
from mathutils import Matrix, Vector


ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT/"tools"))
from armature import action_curves

parser = argparse.ArgumentParser()
parser.add_argument("--work", type=Path, required=True)
parser.add_argument("--out", type=Path, required=True)
parser.add_argument("--stage", choices=("prepare","bake","export"), required=True)
parser.add_argument("--map", choices=("albedo","orm","normal","emission"))
parser.add_argument("--master", type=Path, default=ROOT/"production/blender/reviews/david_character/david_character.blend")
parser.add_argument("--motion", type=Path, default=ROOT/"production/blender/models/mecas/david.blend")
parser.add_argument("--resolution", type=int, default=2048)
args = parser.parse_args(sys.argv[sys.argv.index("--")+1:])
args.work = args.work.resolve()
args.out = args.out.resolve()
args.work.mkdir(parents=True, exist_ok=True)
args.out.mkdir(parents=True, exist_ok=True)
bpy.context.preferences.filepaths.save_version = 0

SKELETON = {
    "Hips": ((0,0,1.34),(0,0,1.48),None),
    "Spine": ((0,0,1.40),(0,0,2.07),"Hips"),
    "Head": ((0,0,2.09),(0,0,2.32),"Spine"),
}
for sign,side in ((1,".R"),(-1,".L")):
    hip=(sign*.24,0,1.34)
    knee=(sign*.32,.035,.75)
    ankle=(sign*.38,-.025,.23)
    shoulder=(sign*.435,0,1.94)
    elbow=(sign*.475,.005,1.64)
    wrist=(sign*.522,.035,1.30)
    palm=(sign*.55,.057,1.133)
    SKELETON.update({
        "Thigh"+side:(hip,knee,"Hips"), "Shin"+side:(knee,ankle,"Thigh"+side),
        "Foot"+side:(ankle,(sign*.426,.32,.12),"Shin"+side),
        "Arm"+side:(shoulder,elbow,"Spine"), "Forearm"+side:(elbow,wrist,"Arm"+side),
        "Hand"+side:(wrist,palm,"Forearm"+side),
        "Weapon"+side:(palm,(sign*.55,.060,1.023),"Hand"+side),
    })
PIVOTS = {"Sword":(-.329,.137,1.376), "Launcher":(.523,.024,1.361),
          "Boleadora":(.544,.102,1.133), "Cape":(-.27,.22,1.99)}


def select(objects, active):
    bpy.ops.object.select_all(action="DESELECT")
    for obj in objects:
        obj.select_set(True)
    bpy.context.view_layer.objects.active=active


def load_file(path):
    bpy.ops.wm.open_mainfile(filepath=str(path))


def classify(obj, center_x):
    name=obj.name
    section=obj.users_collection[0].name[:2]
    side=".R" if center_x>=0 else ".L"
    if section=="10":
        return "Spine" if "clasp" in name else "Cape"
    if section in {"01","02","03","04"}:
        return "Spine"
    if section=="06":
        return "Head"
    if section=="07":
        if name.startswith(("Hand","Hands")):
            return "Hand"+side
        if name.startswith(("Elbow","Forearm")):
            return "Forearm"+side
        return "Arm"+side
    if section=="08":
        return "Hips"
    if section=="09":
        if name.startswith(("Ankle","Foot")):
            return "Foot"+side
        if name.startswith(("Shin","Knee","Calf")):
            return "Shin"+side
        if name.startswith("Leg | fastening"):
            return "Shin"+side
        if name.startswith("Leg | bolt"):
            return "Shin"+side
        return "Thigh"+side
    return {"11":"Launcher","12":"Sword","13":"Boleadora"}[section]


def prepared_mesh(source, evaluated, deps, collection, decimation):
    mesh=bpy.data.meshes.new_from_object(evaluated,preserve_all_data_layers=True,
                                         depsgraph=deps)
    mesh.transform(evaluated.matrix_world)
    obj=bpy.data.objects.new(source.name+" | game",mesh)
    collection.objects.link(obj)
    mesh.calc_loop_triangles()
    triangles=len(mesh.loop_triangles)
    # Keep small fasteners and trim recognizable. Decimate the oversampled shells.
    if triangles>32:
        dec=obj.modifiers.new("Game mesh reduction","DECIMATE")
        dec.ratio=min(1,max(18,triangles*decimation)/triangles)
        dec.use_collapse_triangulate=True

    mesh=obj.data
    mesh.calc_loop_triangles()
    per_vertex=mesh.attributes.new("RigidPart","INT","POINT")
    part_names=list(SKELETON)+list(PIVOTS)
    mirrored=any(m.type=="MIRROR" for m in source.modifiers)
    center=sum((v.co.x for v in mesh.vertices))/max(1,len(mesh.vertices))
    for vertex in mesh.vertices:
        key=classify(source,vertex.co.x if mirrored else center)
        per_vertex.data[vertex.index].value=part_names.index(key)
    return obj


def prepare():
    load_file(args.master)
    scene=bpy.context.scene
    sources=[o for o in scene.objects if o.type=="MESH" and not o.name.startswith("Studio")]
    # Decimation across components is deliberately conservative on filigree.
    batches=bpy.data.collections.new("Atlas preparation")
    scene.collection.children.link(batches)
    low=[]
    deps=bpy.context.evaluated_depsgraph_get()
    for source in sources:
        section=source.users_collection[0].name[:2]
        ratio={"06":.124,"07":.104,"09":.109,"10":.106,"12":.110}.get(section,.089)
        low.append(prepared_mesh(source,source.evaluated_get(deps),deps,batches,ratio))
    for source in sources:
        bpy.data.objects.remove(source,do_unlink=True)
    select(low,low[0])
    bpy.ops.object.convert(target="MESH")
    bpy.ops.object.join()
    atlas=bpy.context.object
    atlas.name="David | bake mesh"
    mesh=atlas.data
    mesh.calc_loop_triangles()
    triangles=len(mesh.loop_triangles)
    print("PREPARED",triangles,flush=True)
    assert 30000<=triangles<=60000,triangles
    for obj in list(scene.objects):
        if obj!=atlas:
            bpy.data.objects.remove(obj,do_unlink=True)
    select([atlas],atlas)
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(angle_limit=math.radians(68),island_margin=.0018,
                             margin_method="FRACTION",area_weight=.38)
    bpy.ops.object.mode_set(mode="OBJECT")
    atlas.data.uv_layers.active.name="DavidAtlas"
    scene.render.engine="CYCLES"
    scene.cycles.device="CPU"
    scene.cycles.samples=1
    bpy.ops.wm.save_as_mainfile(filepath=str(args.work/"atlas.blend"),compress=True)


def socket_link(tree, source, dest):
    if source.is_linked:
        tree.links.new(source.links[0].from_socket,dest)
    else:
        dest.default_value=source.default_value


def bake_channel():
    if args.map is None:
        parser.error("--stage bake requires --map")
    load_file(args.work/"atlas.blend")
    obj=bpy.data.objects["David | bake mesh"]
    select([obj],obj)
    scene=bpy.context.scene
    scene.render.bake.use_selected_to_active=False
    scene.render.bake.margin=6
    image=bpy.data.images.new(f"David {args.map}",width=args.resolution,height=args.resolution,alpha=False)
    image.colorspace_settings.name="sRGB" if args.map in {"albedo","emission"} else "Non-Color"
    materials=list({slot.material for slot in obj.material_slots})
    for material in materials:
        tree=material.node_tree
        nodes=tree.nodes
        shader=next(n for n in nodes if n.type=="BSDF_PRINCIPLED")
        if args.map!="normal":
            output=next(n for n in nodes if n.type=="OUTPUT_MATERIAL")
            emission=nodes.new("ShaderNodeEmission")
            if args.map=="albedo":
                socket_link(tree,shader.inputs["Base Color"],emission.inputs["Color"])
            elif args.map=="orm":
                pack=nodes.new("ShaderNodeCombineColor")
                pack.inputs[0].default_value=1.0
                socket_link(tree,shader.inputs["Roughness"],pack.inputs[1])
                socket_link(tree,shader.inputs["Metallic"],pack.inputs[2])
                tree.links.new(pack.outputs[0],emission.inputs["Color"])
            else:
                socket_link(tree,shader.inputs["Emission Color"],emission.inputs["Color"])
                socket_link(tree,shader.inputs["Emission Strength"],emission.inputs["Strength"])
            tree.links.new(emission.outputs[0],output.inputs["Surface"])
        target=nodes.new("ShaderNodeTexImage")
        target.image=image
        nodes.active=target
    bpy.ops.object.bake(type="NORMAL" if args.map=="normal" else "EMIT")
    image.filepath_raw=str(args.out/f"david_{args.map}.png")
    image.file_format="PNG"
    image.save()
    print("BAKED",args.map,image.size[:],flush=True)


def runtime_material():
    material=bpy.data.materials.new("David | Baked PBR")
    material.use_nodes=True
    tree=material.node_tree
    shader=tree.nodes.get("Principled BSDF")
    for i,key in enumerate(("albedo","orm","normal","emission")):
        image=bpy.data.images.load(str(args.out/f"david_{key}.png"),check_existing=True)
        image.colorspace_settings.name="sRGB" if key in {"albedo","emission"} else "Non-Color"
        image.pack()
        tex=tree.nodes.new("ShaderNodeTexImage")
        tex.image=image
        tex.location=(-700,360-i*270)
        if key=="albedo":
            tree.links.new(tex.outputs["Color"],shader.inputs["Base Color"])
        elif key=="orm":
            channels=tree.nodes.new("ShaderNodeSeparateColor")
            tree.links.new(tex.outputs["Color"],channels.inputs["Color"])
            tree.links.new(channels.outputs[1],shader.inputs["Roughness"])
            tree.links.new(channels.outputs[2],shader.inputs["Metallic"])
        elif key=="normal":
            normal=tree.nodes.new("ShaderNodeNormalMap")
            tree.links.new(tex.outputs["Color"],normal.inputs["Color"])
            tree.links.new(normal.outputs["Normal"],shader.inputs["Normal"])
        else:
            tree.links.new(tex.outputs["Color"],shader.inputs["Emission Color"])
            shader.inputs["Emission Strength"].default_value=1
    return material


def make_rig():
    data=bpy.data.armatures.new("David | mechanical rig")
    rig=bpy.data.objects.new("Rig",data)
    bpy.context.collection.objects.link(rig)
    select([rig],rig)
    bpy.ops.object.mode_set(mode="EDIT")
    for name,(a,b,parent) in SKELETON.items():
        bone=data.edit_bones.new(name)
        bone.head,bone.tail=a,b
        if parent:
            bone.parent=data.edit_bones[parent]
    bpy.ops.object.mode_set(mode="OBJECT")
    data.display_type="STICK"
    return rig


def mesh_parts(atlas,material,rig):
    source=atlas.data
    keys=list(SKELETON)+list(PIVOTS)
    faces=defaultdict(list)
    for face in source.polygons:
        labels=[source.attributes["RigidPart"].data[i].value for i in face.vertices]
        key=keys[max(set(labels),key=labels.count)]
        faces[key].append(face)
    parts={}
    for key,polygons in sorted(faces.items()):
        pivot=Vector(PIVOTS[key] if key in PIVOTS else SKELETON[key][0])
        bones={"Sword":"Hips","Launcher":"Forearm.R","Cape":"Spine"}
        bind=bones.get(key,key)
        active={}
        verts,loops,corner_uv,corner_normals=[],[],[],[]
        for poly in polygons:
            indices=[]
            for loop_idx in poly.loop_indices:
                idx=source.loops[loop_idx].vertex_index
                if idx not in active:
                    active[idx]=len(verts)
                    verts.append(source.vertices[idx].co-pivot)
                indices.append(active[idx])
                corner_uv.append(source.uv_layers.active.data[loop_idx].uv.copy())
                corner_normals.append(source.corner_normals[loop_idx].vector.copy())
            loops.append(indices)
        data=bpy.data.meshes.new(key)
        data.from_pydata(verts,[],loops)
        data.materials.append(material)
        uv=data.uv_layers.new(name="DavidAtlas")
        for i,point in enumerate(corner_uv):
            uv.data[i].uv=point
        for p in data.polygons:
            p.use_smooth=True
        data.normals_split_custom_set(corner_normals)
        data.update()
        node_name="Armor_"+key.replace(".","_") if key in SKELETON else key
        obj=bpy.data.objects.new(node_name,data)
        bpy.context.collection.objects.link(obj)
        obj.location=pivot
        if key!="Boleadora":
            obj.parent=rig
            group=obj.vertex_groups.new(name=bind)
            if key=="Cape":
                lower=obj.vertex_groups.new(name="Hips")
                for i,v in enumerate(verts):
                    u=max(0,min(1,(v.z+pivot.z-.70)/.89))
                    spine=.28+.72*u*u*(3-2*u)
                    group.add([i],spine,"REPLACE")
                    if spine<1:
                        lower.add([i],1-spine,"REPLACE")
            else:
                group.add(list(range(len(verts))),1,"REPLACE")
            mod=obj.modifiers.new("Rigid armor skin","ARMATURE")
            mod.object=rig
        parts[key]=obj
    return parts


def retarget(rig,parts):
    scene=bpy.context.scene
    with bpy.data.libraries.load(str(args.motion),link=False) as (source,dest):
        assert "Rig" in source.objects
        dest.objects=["Rig"]
        dest.actions=source.actions
    previous=dest.objects[0]
    scene.collection.objects.link(previous)
    actions=sorted((a for a in dest.actions if a),key=lambda a:a.name)
    assert len(actions)==30,len(actions)
    previous.animation_data_create()
    rig.animation_data_create()
    conversions={}
    for name in SKELETON:
        old=previous.data.bones[name].matrix_local.to_quaternion()
        new=rig.data.bones[name].matrix_local.to_quaternion()
        conversions[name]=new.inverted()@old
    feet={}
    for name in ("Foot.L","Foot.R"):
        obj=parts[name]
        feet[name]=[v.co+obj.location for v in obj.data.vertices]
    for source_action in actions:
        name=source_action.name
        source_action.name="_source_"+name
        previous.animation_data.action=source_action
        action=bpy.data.actions.new(name)
        action.use_fake_user=True
        rig.animation_data.action=action
        end=int(source_action.frame_range[1])
        rotations={}
        for frame in range(end+1):
            scene.frame_set(frame)
            for name,pose in rig.pose.bones.items():
                original=previous.pose.bones[name]
                change=conversions[name]
                pose.rotation_mode="QUATERNION"
                rotation=change@original.rotation_quaternion@change.inverted()
                if name in rotations and rotation.dot(rotations[name])<0:
                    rotation.negate()
                rotations[name]=rotation.copy()
                pose.rotation_quaternion=rotation
                if name=="Hips":
                    pose.location=change@original.location
            bpy.context.view_layer.update()
            low=math.inf
            for name,vertices in feet.items():
                b=rig.pose.bones[name]
                transform=b.matrix@b.bone.matrix_local.inverted()
                row=transform.to_3x3()[2]
                low=min(low, min(row.dot(v) for v in vertices)+transform.translation.z)
            if source_action.name=="_source_idle" or (
                low<0 and source_action.name not in {"_source_aerial","_source_double_jump","_source_wall_jump"}
            ):
                hips=rig.pose.bones["Hips"]
                hips.location+=hips.bone.matrix_local.to_quaternion().inverted()@Vector((0,0,-low))
            for pose in rig.pose.bones:
                pose.keyframe_insert("rotation_quaternion",frame=frame,group=pose.name)
                if pose.name=="Hips":
                    pose.keyframe_insert("location",frame=frame,group=pose.name)
        for curve in action_curves(rig,action):
            for key in curve.keyframe_points:
                key.interpolation="LINEAR"
    bpy.data.objects.remove(previous,do_unlink=True)
    for action in actions:
        bpy.data.actions.remove(action)
    scene.render.fps=30
    rig.animation_data.action=bpy.data.actions["idle"]
    scene.frame_set(0)


def export_package():
    load_file(args.work/"atlas.blend")
    atlas=bpy.data.objects["David | bake mesh"]
    material=runtime_material()
    rig=make_rig()
    parts=mesh_parts(atlas,material,rig)
    bpy.data.objects.remove(atlas,do_unlink=True)
    retarget(rig,parts)
    # A bone-parented release marker imports as a marker/attachment in Godot.
    socket=bpy.data.objects.new("BoleadoraSocket",None)
    bpy.context.collection.objects.link(socket)
    socket.parent=rig
    socket.parent_type="BONE"
    socket.parent_bone="Hand.R"
    rig.data.pose_position="REST"
    bpy.context.view_layer.update()
    socket.matrix_world=Matrix.Translation(Vector(PIVOTS["Boleadora"]))
    rig.data.pose_position="POSE"
    bolo=parts["Boleadora"]
    pivot=bolo.location.copy()
    projectile_material=material.copy()
    projectile_material.name="Boleadora | compact baked PBR"
    for node in projectile_material.node_tree.nodes:
        if node.type=="TEX_IMAGE":
            small=node.image.copy()
            small.name=node.image.name.replace("David","Boleadora").replace("david","boleadora")
            small.scale(1024,1024)
            small.filepath_raw=str(args.work/small.name)
            small.file_format="PNG"
            small.save()
            baked=bpy.data.images.load(small.filepath_raw,check_existing=False)
            baked.colorspace_settings.name=node.image.colorspace_settings.name
            baked.pack()
            node.image=baked
            bpy.data.images.remove(small)
    bolo.data.materials[0]=projectile_material
    bolo.location=(0,0,0)
    select([bolo],bolo)
    bpy.ops.export_scene.gltf(filepath=str(args.out/"david_boleadora.glb"),
                              export_format="GLB",use_selection=True,export_animations=False,
                              export_tangents=True)
    bolo.location=pivot
    bolo.hide_render=True
    bolo.hide_set(True)
    body=[obj for name,obj in parts.items() if name!="Boleadora"]
    select([rig,socket]+body,rig)
    bpy.ops.export_scene.gltf(filepath=str(args.out/"david.glb"),export_format="GLB",
                              use_selection=True,export_animation_mode="ACTIONS",
                              export_force_sampling=True,export_anim_single_armature=True,
                              export_frame_range=False,export_skins=True,export_tangents=True)
    # Keep the baked game blend in an inspection rest pose, with all actions available.
    rig.animation_data.action=None
    for b in rig.pose.bones:
        b.matrix_basis.identity()
    bolo.hide_render=False
    bolo.hide_set(False)
    for screen in bpy.data.screens:
        for area in screen.areas:
            if area.type=="VIEW_3D":
                space=area.spaces.active
                space.overlay.show_overlays=False
                space.shading.type="MATERIAL"
                space.region_3d.view_location=(0,0,1.23)
                space.region_3d.view_distance=4.57
                space.region_3d.view_rotation=Vector((-2,-9,-.3)).to_track_quat("-Z","Y")
    select([rig],rig)
    bpy.ops.wm.save_as_mainfile(filepath=str(args.out/"david_game.blend"),compress=True)
    counts={}
    for name,obj in parts.items():
        obj.data.calc_loop_triangles()
        counts[name]=len(obj.data.loop_triangles)
    stats={"triangles":counts,"total":sum(counts.values()),"bones":len(rig.data.bones),
           "clips":sorted(a.name for a in bpy.data.actions),"texture_resolution":args.resolution,
           "projectile_texture_resolution":1024,
           "front":"Blender +Y (Godot -Z)","socket":"BoleadoraSocket on Hand.R"}
    (args.out/"manifest.json").write_text(json.dumps(stats,indent=2)+"\n")
    print("EXPORTED",stats,flush=True)


{"prepare":prepare,"bake":bake_channel,"export":export_package}[args.stage]()
