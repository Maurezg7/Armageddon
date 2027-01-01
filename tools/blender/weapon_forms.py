"""Poses de arma en el rig de Archives. Los pies usan la misma IK que la marcha."""
from math import radians, sin, cos, tau
from mathutils import Euler, Vector
import bpy
import armature as arm

# Guardia, separación de pies, amplitud de giro, carga y contacto.
FORMS = {
    'david': ('blade', .14, 31, 57, 62),
    'ragnar': ('axe', .22, 42, 115, 48),
    'merlin': ('wand', .09, 22, 95, 64),
    'leonidas': ('shield', .23, 27, 30, 86),
    'ramses': ('pole', .14, 40, 68, 63),
    'musashi': ('dual', .17, 37, 92, 56),
    'arjuna': ('bow', .19, 44, 72, 83),
    'gilgamesh': ('fist', .17, 36, 31, 82),
    'rostam': ('mace', .22, 36, 119, 40),
    'sun_wukong': ('pole', .23, 61, 89, 60),
    'cuauhtemoc': ('blade', .22, 49, 107, 42),
    'san_martin': ('sabre', .23, 29, 80, 75),
    'cuchulainn': ('spear', .24, 41, 44, 80),
    'juana_de_arco': ('blade', .17, 34, 96, 64),
    'el_cid': ('buckler', .19, 43, 73, 59),
    'escipion': ('shield', .15, 20, 49, 72),
    'ilya_muromets': ('mace', .16, 54, 94, 47),
    'yi_sun_sin': ('gun', .14, 18, 38, 71),
    'lapu_lapu': ('dual', .24, 50, 62, 69),
    'pachacutec': ('axe', .18, 35, 128, 31),
    'sundiata': ('spear', .19, 32, 51, 77),
    'nzinga': ('spear', .20, 48, 71, 74),
    'taytu': ('gun', .19, 26, 56, 80),
    'zumbi': ('low', .26, 59, 41, 65),
}


def pose(unit, move, phase):
    kind, step, twist, load, reach = FORMS[unit]
    hand = -1 if move in (1, 5) else 1
    heavy = move in (3, 7)
    thrust = kind in ('spear', 'shield', 'sabre', 'gun', 'bow')
    two = kind in ('axe', 'pole', 'mace')
    turn = twist * hand * (1.18 if heavy else 1)
    crouch = .125 if kind == 'low' else .062 if two else .047
    drop = crouch + [.0, .065, .037, .022, .0][phase] * (1.35 if heavy else 1)
    lean = [4, -6 if two else 2, 13 if thrust else 18, 11, 4][phase]
    yaw = [turn*.21, -turn, turn*.67, turn, turn*.21][phase]
    a = [23, load, reach, reach-19, 23][phase]
    elbow = [32, 46, 8, 20, 32][phase]
    p = arm.stance(drop, lean, yaw, a, 25, elbow, 10, 18, step=step)
    p['Head'] = (lean*.62,0,-yaw*.78)
    p['Arm.R'] = (a, [-11,-33,-9,7,-11][phase] if not thrust else -6, 0)
    p['Weapon.R'] = ((-20 if thrust else 12) + [0,25,0,-12,0][phase],0,hand*9)
    if two:
        p['Arm.L'] = (a-8, -17, 7)
        p['Arm.R'] = (a, 18, -6)
        p['Forearm.L'] = (elbow+12, -13, -8)
        p['Forearm.R'] = (elbow, 12, 10)
    elif kind in ('dual','low','fist'):
        p['Arm.L'] = ([34,74,17,35,34][phase],17,7)
        p['Forearm.L'] = (48,0,-14)
        if hand < 0:
            for part in ['Arm','Forearm','Weapon']:
                r,l = p[part+'.R'],p[part+'.L']
                p[part+'.R'],p[part+'.L'] = (l[0],-l[1],-l[2]),(r[0],-r[1],-r[2])
    elif kind in ('shield','buckler'):
        p['Arm.L'] = ([45,69,39,42,45][phase],10,0)
        p['Forearm.L'] = (39,0,-12)
    elif kind in ('bow','gun'):
        p['Arm.L'] = ([49,77,80,68,49][phase],-12,0)
        p['Forearm.L'] = (13,0,2)
        p['Forearm.R'] = ([37,82,12,36,37][phase],0,14)
    if move == 5:  # Reverso cruzado, con el hombro opuesto como pivote.
        p['Spine']=(-lean, [0,-9,7,4,0][phase], yaw)
    elif move == 6:  # Entrada larga con transferencia del peso hacia el pie adelantado.
        p['Spine']=(-lean-[0,3,11,6,0][phase],0,yaw*.56)
        arm.bend_leg(p,'.R',drop,step+[0,.015,.062,.04,0][phase],0,0)
        x,y,z=p['Arm.R']
        p['Arm.R']=(x+[0,20,13,7,0][phase],y*.6,z)
    elif move == 7:
        for side in ['.R','.L']:
            x,y,z=p['Arm'+side]
            p['Arm'+side]=(x+[0,37,5,0,0][phase],y,z)
    if kind == 'wand':
        p['Arm.L'] = ([28,46,75,40,28][phase], 22+move*3, -9)
        p['Arm.R'] = (a,-8-move*4,6)
        p['Weapon.R'] = (7*move-36, 0, 12)
        float_legs(p,phase*.25,False)
    return p


def float_legs(p,t,glide):
    p['height'] = .35 + .052*sin(t*tau)
    p['Thigh.R'] = (15+5*cos(t*tau),-5,0)
    p['Thigh.L'] = (-21 if glide else -6, 6,0)
    p['Shin.R'] = (-33,0,0)
    p['Shin.L'] = (-37 if glide else -22,0,0)
    p['Foot.R'] = (2,0,0)
    p['Foot.L'] = (12,0,0)


def sequence(unit):
    for i, name in enumerate(['light_1','light_2','light_3','heavy_1','special_1','special_2','special_3','ultimate']):
        end = [12,14,17,22,15,17,19,33][i]
        contact = [3,4,6,9,7,8,9,17][i]
        frames = [0,max(1,contact-3),contact,contact+3,end]
        yield name, [(f,pose(unit,i,j)) for j,f in enumerate(frames)]
    if unit == 'merlin':
        for glide in [False,True]:
            keys=[]
            for i in range(13):
                t=i/12
                p=arm.stance(.02, 18 if glide else 1, 7*cos(t*tau), 29+6*sin(t*tau), -12 if glide else 19,28,30,10)
                float_legs(p,t,glide)
                keys.append((5*i,p))
            yield 'glide' if glide else 'hover',keys


def author(rig,unit):
    points=arm.clearance_points()
    for name,keys in sequence(unit):
        old=bpy.data.actions.get(name)
        if old:
            bpy.data.actions.remove(old,do_unlink=True)
        action=bpy.data.actions.new(name)
        action.use_fake_user=True
        rig.animation_data.action=action
        for frame, p in keys:
            for b in rig.pose.bones:
                basis=b.bone.matrix_local.to_quaternion()
                delta=Euler(tuple(map(radians,p.get(b.name,(0,0,0))))).to_quaternion()
                b.rotation_quaternion=basis.inverted() @ delta @ basis
                b.keyframe_insert('rotation_quaternion',frame=frame,group=b.name)
                if b.name=='Hips':
                    b.location=basis.inverted() @ Vector((0,0,p['height']))
                    b.keyframe_insert('location',frame=frame,group=b.name)
        for curve in arm.action_curves(rig, action):
            for key in curve.keyframe_points:key.interpolation='LINEAR'
        arm.keep_above_ground(rig,points,action)
    rig.animation_data.action=bpy.data.actions['idle']
    bpy.context.scene.frame_set(0)
