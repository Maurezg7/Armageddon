"""Render a game GLB round-trip and inspect the independent release prop."""
import argparse
import math
import sys
from pathlib import Path

import bpy
from mathutils import Matrix, Vector

parser=argparse.ArgumentParser()
parser.add_argument("--asset-dir",type=Path,required=True)
parser.add_argument("--out",type=Path,required=True)
parser.add_argument("--view",choices=("front","profile","back","quarter"),required=True)
parser.add_argument("--samples",type=int,default=5)
parser.add_argument("--resolution",type=int,default=780)
args=parser.parse_args(sys.argv[sys.argv.index("--")+1:])
args.out.mkdir(parents=True,exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=str(args.asset_dir/"david.glb"))
bpy.ops.object.select_all(action="DESELECT")
scene=bpy.context.scene
for o in scene.objects:
    if o.type=="ARMATURE":
        o.data.pose_position="REST"
        o.animation_data_clear()
bpy.context.view_layer.update()
socket=bpy.data.objects.get("BoleadoraSocket")
assert socket is not None
release=socket.matrix_world.translation.copy()
before=set(scene.objects)
bpy.ops.import_scene.gltf(filepath=str(args.asset_dir/"david_boleadora.glb"))
for o in set(scene.objects)-before:
    if o.parent is None:
        o.matrix_world=Matrix.Translation(release)@o.matrix_world
bpy.context.view_layer.update()
scene.view_settings.view_transform="AgX"
scene.view_settings.exposure=-.29
world=bpy.data.worlds.new("Studio")
world.use_nodes=True
world.node_tree.nodes.get("Background").inputs[0].default_value=(.19,.21,.24,1)
world.node_tree.nodes.get("Background").inputs[1].default_value=.55
scene.world=world

def aim(o,target):
    o.rotation_euler=(Vector(target)-o.location).to_track_quat("-Z","Y").to_euler()

for name,location,watts,size in (("Key",(2.4,4.2,5.7),510,3.2),
                                ("Fill",(-3.2,1.8,4.3),430,3),
                                ("Back",(-1.1,-4,4.9),580,2.8),
                                ("Low",(-.5,-1.7,1.45),95,2.9)):
    light=bpy.data.lights.new(name,"AREA")
    light.energy=watts
    light.size=size
    o=bpy.data.objects.new(name,light)
    scene.collection.objects.link(o)
    o.location=location
    aim(o,(0,0,1.29))
angle=math.radians({"front":0,"profile":90,"back":180,"quarter":33}[args.view])
back=Vector((-math.sin(angle),-math.cos(angle),0))
across=Vector((math.cos(angle),-math.sin(angle),0))
sweep=bpy.data.meshes.new("Sweep")
sweep.from_pydata([back*d+across*w+Vector((0,0,z))
                   for d,z in ((-14,-.006),(2,-.006),(2.8,-.006),(3.35,.11),
                               (3.79,.37),(4.07,.9),(4.2,1.5),(4.26,7))
                   for w in (-15,15)],[],[(i,i+1,i+3,i+2) for i in range(0,14,2)])
material=bpy.data.materials.new("Studio slate")
material.diffuse_color=(.158,.168,.175,1)
sweep.materials.append(material)
obj=bpy.data.objects.new("Sweep",sweep)
scene.collection.objects.link(obj)
for p in sweep.polygons:
    p.use_smooth=True
cam=bpy.data.cameras.new("Turntable")
cam.type="ORTHO"
cam.ortho_scale=3.12
obj=bpy.data.objects.new("Turntable",cam)
scene.collection.objects.link(obj)
obj.location=(math.sin(angle)*9,math.cos(angle)*9,1.63)
aim(obj,(0,0,1.26))
scene.camera=obj
scene.render.engine="CYCLES"
scene.cycles.samples=args.samples
scene.cycles.use_denoising=True
scene.render.resolution_x=scene.render.resolution_y=args.resolution
scene.render.resolution_percentage=100
scene.render.image_settings.file_format="PNG"
scene.render.filepath=str((args.out/(args.view+".png")).resolve())
bpy.ops.render.render(write_still=True)
