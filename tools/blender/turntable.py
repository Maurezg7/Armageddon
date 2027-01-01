"""Four neutral inspection views from one rig, in a temporary Blender session.
blender -b production/blender/models/mecas/david.blend -P tools/blender/turntable.py -- --review /tmp/review
"""
import argparse
import sys
import math
from pathlib import Path
import bpy
from mathutils import Vector, Euler
if 'opts' not in globals():
    parser=argparse.ArgumentParser()
    parser.add_argument('--view', choices=('front','side','back','quarter'))
    parser.add_argument('--samples',type=int)
    parser.add_argument('--draft',action='store_true')
    parser.add_argument('--review',required=True,type=Path)
    parser.add_argument('--resolution',default=900,type=int)
    opts=parser.parse_args(sys.argv[sys.argv.index('--')+1:])
opts.review.mkdir(parents=True,exist_ok=True)
scene=bpy.context.scene
rig=bpy.data.objects['Rig']
rig.animation_data.action=None
for bone in rig.pose.bones:
    bone.matrix_basis.identity()
    # Keep the palms separate from the thighs and the blade tip off the floor.
    side=1 if bone.name.endswith('.R') else -1
    a=(0,0,0)
    if bone.name.startswith('Arm.'):a=(-3,-side*12,0)
    if bone.name.startswith('Forearm.'):a=(19,0,0)
    if scene.get('reference_edition'):
        if bone.name.startswith('Forearm.'):a=(9,0,0)
        if bone.name=='Weapon.L':a=(38,9,0)
    elif bone.name=='Weapon.R':
        a=(48 if Path(bpy.data.filepath).stem in ('merlin','sun_wukong','sundiata','leonidas','nzinga','cuchulainn','arjuna') else 32,-6,0)
    basis=bone.bone.matrix_local.to_quaternion()
    bone.rotation_quaternion=basis.inverted() @ Euler(tuple(map(math.radians,a))).to_quaternion() @ basis
bpy.context.view_layer.update()
deps=bpy.context.evaluated_depsgraph_get()
coords=[]
for group in ('BODY','EQUIPMENT'):
    for obj in bpy.data.collections[group].objects:
        mesh=obj.evaluated_get(deps)
        coords.extend(mesh.matrix_world @ v.co for v in mesh.data.vertices)
assert min(p.z for p in coords)>-.018
# A shadow-catching floor and a seamless, light-neutral world.
scene.render.engine='CYCLES'
scene.cycles.device='CPU'
scene.cycles.samples=getattr(opts, 'samples', None) or (10 if scene.get('reference_edition') else 6)
scene.cycles.use_denoising=True
scene.cycles.max_bounces=3
scene.cycles.diffuse_bounces=1
scene.cycles.glossy_bounces=1
scene.render.resolution_x=opts.resolution
scene.render.resolution_y=opts.resolution
scene.render.resolution_percentage=100
scene.render.image_settings.file_format='PNG'
scene.render.image_settings.color_mode='RGB'
scene.world=bpy.data.worlds.new('Neutral')
scene.world.use_nodes=True
bg=scene.world.node_tree.nodes.get('Background')
bg.inputs[0].default_value=(.52,.55,.59,1)
bg.inputs[1].default_value=.65
bpy.ops.mesh.primitive_plane_add(size=300,location=(0,0,-.002))
floor=bpy.context.object
mat=bpy.data.materials.new('Sweep')
mat.use_nodes=True
surface=mat.node_tree.nodes.get('Principled BSDF')
surface.inputs['Base Color'].default_value=(.39,.37,.34,1)
surface.inputs['Roughness'].default_value=.93
floor.data.materials.append(mat)
def aim(obj,pos,target):
    obj.location=pos
    obj.rotation_euler=(Vector(target)-Vector(pos)).to_track_quat('-Z','Y').to_euler()
def area(name,location,power,size,color):
    light=bpy.data.lights.new(name,'AREA');light.energy=power;light.shape='DISK';light.size=size;light.color=color
    obj=bpy.data.objects.new(name,light);scene.collection.objects.link(obj)
    aim(obj,location,(0,0,1.1))
area('Studio softbox',(3.4,4.8,5.9),710,4.5,(1,.92,.78))
area('Cool fill',(-3.8,2.8,3.1),390,3.6,(.77,.88,1))
area('Edge light',(-.9,-3.7,4.4),580,3.2,(.95,.93,1))
camera=bpy.data.cameras.new('Inspection lens')
cam=bpy.data.objects.new('Inspection camera',camera)
scene.collection.objects.link(cam)
scene.camera=cam
camera.type='ORTHO'
if getattr(opts,'draft',False):
    scene.render.engine='BLENDER_WORKBENCH'
    scene.view_settings.exposure=1.1
    scene.display.shading.light='STUDIO'
    scene.display.shading.color_type='VERTEX'
    scene.display.shading.show_cavity=True
    scene.display.shading.cavity_type='WORLD'
    scene.display.shading.show_shadows=True
    scene.display.shading.show_object_outline=False
    scene.display.shading.background_type='WORLD'
    scene.world.color=(.13,.15,.17)
    scene.display.render_aa='8'
    floor.hide_render=True
zmax=max(p.z for p in coords)
camera.ortho_scale=max(3.04,zmax*1.25,max(math.hypot(p.x,p.y) for p in coords)*2.15)
# One consistent centre, elevation and scale for all orthographic views.
for name,angle in [('front',0),('side',90),('back',180),('quarter',36)]:
    if getattr(opts, 'view', None) not in (None, name):
        continue
    az=math.radians(angle)
    aim(cam,(math.sin(az)*12,math.cos(az)*12,zmax*.5+.56),(0,0,zmax*.5))
    scene.render.filepath=str((opts.review/(name+'.png')).resolve())
    bpy.ops.render.render(write_still=True)
