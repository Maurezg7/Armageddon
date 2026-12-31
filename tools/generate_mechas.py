"""Modular armored characters with animated rigid joints. Run with Blender:
blender -b -t 2 -P tools/generate_mechas.py -- --out art/models/mecas
Blender Z-up, +Y front. GLB export maps to Godot Y-up, -Z front.
"""
import bpy, math, os, sys, argparse
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import armature
from mathutils import Vector
arg=argparse.ArgumentParser()
arg.add_argument('--out',default='art/models/mecas')
arg.add_argument('--source')
arg.add_argument('--only')
arg.add_argument('--enemies', action='store_true')
args=arg.parse_args(sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else [])
out=os.path.abspath(args.out);os.makedirs(out,exist_ok=True)
profiles=[
('adan_david','E2D4B9','B68E4D','763E2B','FFC65C',1.00, 'sword'),
('aguas','3F7978','B59257','1D4242','84DDDA',1.10,'chain'),
('celo','BFA383','816045','8A4934','FFCF7D',0.94,'dual'),
('pectoral','D8C7A3','C6A25D','2D476C','82AEF3',0.97,'staff'),
('sierpe','9C5F42','AC7C51','333034','F1A96F',0.90,'whip'),
('gacela','B7C7C3','758D85','4E6640','C2F779',0.85,'scout'),
('legion','813A38','C19E74','2A3638','FFD08C',1.10,'halberd'),
('olivo','5E7250','BCA66D','303C2C','B9DB83',1.20,'shield'),
('yugo','505156','AD823B','39312D','FFBE54',1.24,'hammer'),
('nave','406D86','B89A70','203747','7CD9FF',1.02,'harpoon'),
('arquero','56766A','B5A477','293D3D','9BF4B5',0.90,'bow'),
('lobo','413D45','AD6F48','7C4433','FBA16A',0.88,'claws'),
]
joint_override = None

def joint_for(part, x):
    suffix = armature.side_name(x)
    if part in ('Helmet','Visor housing','Visor','Crest','Cheek','Neck','Crown'):
        return 'Head'
    if part in ('Pelvis','Belt','Tabard'):
        return 'Hips'
    groups = {
        'Thigh': ('Thigh actuator','Thigh plate','Hip bearing','Skirt'),
        'Shin': ('Knee joint','Kneecap','Shin actuator','Greave','Greave inset','Knee blade'),
        'Foot': ('Toe','Sole','Instep'),
        'Arm': ('Shoulder bearing','Pauldrons','Shoulder inlay','Bicep','Upper armor','Mantle'),
        'Forearm': ('Elbow','Forearm','Wrist trim','Bracer'),
        'Hand': ('Gauntlet','Finger'),
        'Weapon': ('Grip','Guard','Blade','Blade core','Haft','Twelve gem head','Gem',
                   'Hammer head','Hammer face','Spear','Axe head','Harpoon','Reel',
                   'Chain link','Hook','Broad shield','Shield inset','Olive branch','Leaf',
                   'Bow limb','Bow outer','String','Claw'),
    }
    for group, names in groups.items():
        if part in names:
            return group + suffix
    return 'Spine'


def rgb(h):
    return tuple((int(h[i:i+2],16)/255)**2.2 for i in (0,2,4))+(1,)
def mat(name,h,metal=0.5,rough=.47,glow=False):
    m=bpy.data.materials.new(name);m.diffuse_color=rgb(h);m.use_nodes=True
    p=m.node_tree.nodes.get('Principled BSDF')
    p.inputs['Base Color'].default_value=rgb(h);p.inputs['Metallic'].default_value=metal
    p.inputs['Roughness'].default_value=rough
    if glow:p.inputs['Emission Color'].default_value=rgb(h);p.inputs['Emission Strength'].default_value=.8
    return m
def finish(o,name,m,bevel=.015):
    o.name=name;o.data.materials.append(m)
    o['joint'] = joint_override or joint_for(name, o.location.x)
    if bevel:
        mod=o.modifiers.new('Machined edges','BEVEL');mod.width=bevel;mod.segments=1
        mod.affect='EDGES'
        bpy.context.view_layer.objects.active=o
        bpy.ops.object.modifier_apply(modifier=mod.name)
    return o
def box(n,p,d,m,b=.015,rot=(0,0,0)):
    bpy.ops.mesh.primitive_cube_add(size=1,location=p)
    o=bpy.context.object;o.dimensions=d; o.rotation_euler=rot
    bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    return finish(o,n,m,b)
def taper(n,p,d,top,bottom,m,b=.012):
    x,y,z=d
    v=[(sx*x*.5*f,sy*y*.5*f,sz*z*.5) for sz,f in [(-1,bottom),(1,top)] for sx,sy in [(-1,-1),(1,-1),(1,1),(-1,1)]]
    f=[(0,3,2,1),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)]
    mesh=bpy.data.meshes.new(n);mesh.from_pydata(v,[],f);mesh.update()
    o=bpy.data.objects.new(n,mesh);bpy.context.collection.objects.link(o);o.location=p
    bpy.ops.object.select_all(action='DESELECT');o.select_set(True)
    return finish(o,n,m,b)
def ico(n,p,d,m,sub=1):
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=sub,radius=1,location=p);o=bpy.context.object;o.scale=d
    bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    return finish(o,n,m,0)
def rod(n,a,b,r,m,r2=None,verts=8):
    a,b=Vector(a),Vector(b);v=b-a
    bpy.ops.mesh.primitive_cone_add(vertices=verts,radius1=r,radius2=r if r2 is None else r2,depth=v.length,location=(a+b)/2)
    o=bpy.context.object;o.rotation_euler=v.to_track_quat('Z','Y').to_euler()
    return finish(o,n,m,0)
def ring(n,p,r,t,m,rotation=(0,0,0)):
    bpy.ops.mesh.primitive_torus_add(major_segments=12,minor_segments=4,location=p,rotation=rotation,major_radius=r,minor_radius=t)
    return finish(bpy.context.object,n,m,0)
def make(profile):
    name,a,b,c,g,w,style=profile
    bpy.ops.wm.read_factory_settings(use_empty=True)
    for ma in list(bpy.data.materials):
        if ma.users==0:bpy.data.materials.remove(ma)
    armor=mat('Ceramic_'+name,a,.35,.58);trim=mat('Bronze_'+name,b,.75,.38)
    alt=mat('Accent_'+name,c,.48,.5);joint=mat('Iron_'+name,'24272C',.55,.52);light=mat('Signal_'+name,g,.15,.42,True)
    # Frame, layered torso, central core and inset ribs.
    taper('Torso frame',(0,0,1.51),(.70*w,.44,.65),1.18,.72,joint)
    taper('Chest armor',(0,.035,1.62),(.82*w,.49,.53),1.0,.58,armor)
    taper('Pelvis',(0,0,1.07),(.48*w,.38,.23),.80,1.0,alt)
    box('Belt',(0,0,1.18),(.54*w,.42,.10),trim)
    box('Backpack',(0,-.27,1.62),(.44*w,.24,.40),joint)
    for side in (-1,1):
        for j in range(2):
            box('Cooling rib',(side*(.16+j*.1),-.415,1.62),(.065,.06,.31),trim,.008)
        box('Collar',(side*.20*w,.17,1.87),(.32*w,.15,.13),trim,.02,rot=(0,side*.20,0))
        box('Breastplate',(side*.22*w,.26,1.65),(.34*w,.08,.32),armor,.025,rot=(0,side*.30,0))
        box('Chest seam',(side*.25*w,.31,1.61),(.035,.025,.19),trim,.006,rot=(0,side*.3,0))
    ico('Core housing',(0,.29,1.60),(.145,.075,.15),trim)
    ico('Core',(0,.35,1.60),(.085,.035,.09),light,2)
    if style=='sword':
        # abstract faceted lion insignia: jaws and mane, not a copied crest.
        ico('Lion brow',(0,.34,1.66),(.155,.07,.13),trim,1)
        box('Lion jaw',(0,.405,1.59),(.13,.045,.075),trim,.01)
        for s in (-1,1):
            box('Lion mane',(s*.14,.37,1.63),(.085,.045,.19),trim,.013,rot=(0,s*.35,0))
    # Helmet, slit, angular crest and rear ventilation.
    rod('Neck',(0,0,1.87),(0,0,2.02),.10,joint)
    taper('Helmet',(0,0,2.10),(.31,.33,.32),.76,1,armor,.02)
    box('Visor housing',(0,.15,2.105),(.28,.09,.10),joint,.01)
    box('Visor',(0,.204,2.11),(.205,.02,.034),light,.005)
    taper('Crest',(0,0,2.308),(.10,.27,.14),.36,.85,trim,.008)
    for s in (-1,1):
        box('Cheek',(s*.14,.11,2.065),(.09,.13,.18),alt,.012,rot=(0,s*.25,0))
        # Leg, articulated joints, hard-surface layered shin.
        x=s*.23*w
        ico('Hip bearing',(x,0,1.02),(.13,.14,.13),joint)
        rod('Thigh actuator',(x,0,.98),(x,0,.65),.12,joint)
        taper('Thigh plate',(x,.01,.84),(.26*w,.31,.36),1.02,.78,armor)
        ico('Knee joint',(x,0,.59),(.13,.13,.13),joint)
        box('Kneecap',(x,.12,.61),(.25*w,.16,.20),trim,.025)
        rod('Shin actuator',(x,0,.53),(x,0,.16),.11,joint)
        taper('Greave',(x,.03,.34),(.26*w,.32,.44),.93,1.2,armor,.02)
        box('Greave inset',(x,.205,.36),(.10,.035,.26),alt,.008)
        box('Toe',(x,.08,.075),(.30*w,.44,.15),trim,.018)
        box('Sole',(x,.08,.025),(.31*w,.47,.05),joint,.006)
        # Arm/shoulder.
        ax=s*.54*w
        ico('Shoulder bearing',(ax,0,1.76),(.15,.17,.16),joint)
        o=taper('Pauldrons',(ax,0,1.82),(.42*w,.45,.34),.82,1.10,armor,.026);o.rotation_euler.y=s*.15
        box('Shoulder inlay',(ax,.24,1.82),(.28*w,.055,.12),trim,.01)
        rod('Bicep',(ax,0,1.67),(ax+s*.06,0,1.37),.115,joint)
        taper('Upper armor',(ax+s*.045,0,1.53),(.26*w,.27,.25),.95,.76,alt)
        ex=ax+s*.07
        ico('Elbow',(ex,0,1.33),(.115,.115,.115),joint)
        taper('Forearm',(ex,.015,1.17),(.28*w,.31,.32),.85,1.0,armor,.02)
        box('Gauntlet',(ex,.02,.94),(.17,.20,.19),joint,.014)
        box('Wrist trim',(ex,.145,1.13),(.17,.045,.19),trim,.012)
    sx=.54*w+.07
    # Equipment follows the wrist.
    if style in ('sword','dual'):
        for s in (1,-1) if style!='sword' else (1,):
            x=s*sx
            rod('Grip',(x,.04,.84),(x,.04,1.06),.055,joint)
            box('Guard',(x,.04,.80),(.31,.10,.065),trim)
            o=taper('Blade',(x,.04,.22),(.19,.06,1.15),.86,.05,trim,.006)
            box('Blade core',(x,.01,.27),(.036,.025,.85),light,.004)
    elif style in ('staff','halberd','hammer','harpoon'):
        rod('Haft',(sx,.08,.08),(sx,.08,2.20),.045,joint)
        if style=='staff':
            ring('Twelve gem head',(sx,.08,2.36),.18,.04,trim,(math.pi/2,0,0))
            for j in range(12):
                t=j*math.tau/12
                ico('Gem',(sx+.18*math.cos(t),.11,2.36+.18*math.sin(t)),(.035,.035,.035),light)
        elif style=='hammer':
            box('Hammer head',(sx,.08,.21),(.48,.30,.31),armor,.04);box('Hammer face',(sx,.25,.21),(.42,.07,.25),trim,.025)
        elif style=='halberd':
            taper('Spear',(sx,.08,2.21),(.18,.09,.47),.05,1,trim)
            box('Axe head',(sx-.16,.08,2.10),(.36,.10,.38),armor,.04)
        else:
            taper('Harpoon',(sx,.08,2.23),(.24,.12,.51),.08,1,trim)
            ring('Reel',(sx,.23,1.25),.15,.045,trim,(math.pi/2,0,0))
    elif style in ('chain','whip'):
        for k in range(9):
            t=k/8
            p=(sx+math.sin(t*3)*.20,.07+t*.22,.94-t*.83)
            ring('Chain link',p,.068,.014,trim,(math.pi/2 if k%2 else 0,0,0))
        if style=='whip':rod('Hook',(sx+.17,.24,.18),(sx+.34,.24,.05),.065,trim,.015)
    elif style=='shield':
        for s in (-1,1):
            x=s*(sx+.12)
            taper('Broad shield',(x,.22,1.07),(.42,.15,.80),1.03,.55,trim,.022)
            taper('Shield inset',(x,.32,1.09),(.33,.06,.66),.95,.50,alt,.013)
            rod('Olive branch',(x,.36,.87),(x,.36,1.30),.018,trim)
            for k in range(3):
                for a in (-1,1):rod('Leaf',(x,.37,1.0+k*.10),(x+a*.12,.37,1.06+k*.09),.023,trim,.01)
    elif style in ('bow','scout'):
        for s in (-1,1):
            rod('Bow limb',(sx,.13,1.10),(sx+.18,.13,1.10+s*.43),.043,trim)
            rod('Bow outer',(sx+.18,.13,1.10+s*.43),(sx+.09,.13,1.10+s*.62),.030,trim,.015)
        rod('String',(sx+.09,.13,.48),(sx+.09,.13,1.72),.008,light)
        if style=='scout':
            for s in (-1,1):
                rod('Scout wing',(s*.17,-.30,1.67),(s*.49,-.36,2.01),.09,armor,.025)
    # Two back plates and identity-specific silhouette.
    for s in (-1,1):
        if style in ('sword','celo','claws','dual','scout'):
            o=box('Back armor fin',(s*.24,-.36,1.43),(.13,.11,.62),armor,.016,rot=(0,s*.37,0))
        elif style in ('chain','hammer','shield','harpoon'):
            rod('Power cylinder',(s*.22,-.35,1.35),(s*.22,-.35,1.88),.085,trim)
    # Articulated tassets, nested vambraces and shoulder ridges.
    for s in (-1, 1):
        ax = s*.54*w
        x = s*.23*w
        for layer in range(3):
            h = 1.92 - layer*.076
            edge = (ax+s*(.055+layer*.05), 0, h)
            o = taper('Mantle', edge, ((.47-layer*.04)*w,.52-layer*.03,.155), .67, 1.01,
                      trim if layer == 1 else armor, .014)
            o.rotation_euler.y = s*.29
            rod('Finger',(s*sx+(layer-1)*.054,.106,.98),(s*sx+(layer-1)*.054,.091,.88),.032,trim)
            box('Bracer',(s*sx,.176,1.25-.077*layer),(.205-.022*layer,.035,.048),
                trim if layer==0 else joint,.006,rot=(0,.20*s,0))
        rod('Knee blade',(x,.22,.69),(x,.22,.43),.11,armor,.012,5)
        box('Instep',(x,.20,.144),(.265*w,.21,.095),armor,.015,rot=(-.18,0,0))
        for i in range(2):
            o=taper('Skirt',(s*(.29*w+.05*i),.07,.999-i*.125),(.17,.385,.27),.78,1.05,
                    trim if i==0 else armor)
            o.rotation_euler.y=-s*.40
        rod('Crown',(s*.105,-.02,2.16),(s*.25,-.16,2.4 if style!='hammer' else 2.26),
            .072,trim,.004,5)
        if style=='claws':
            for k in range(3):
                start=(s*sx+s*(k-1)*.065,.08,.94)
                rod('Claw',start,(start[0]+s*.046,.48,.56+k*.04),.045,trim,.003,5)
        if style in ('sword','scout','dual','claws'):
            for k in range(3):
                root=(s*.20,-.35,1.79-.11*k)
                tip=(s*(.79-.115*k),-.56,.99-.106*k)
                rod('Pinion',root,tip,.116,armor if k!=1 else trim,.009,5)
                rod('Pinion seam', (root[0],-.441,root[2]),tip,.026,trim,.004,5)
        if style in ('chain','whip','harpoon'):
            ring('Turbine',(ax+s*.218,0,1.79),.14,.032,trim,(0,math.pi/2,0))
            ico('Valve',(ax+s*.222,0,1.79),(.047,.08,.08),light)
        if style in ('staff','halberd','hammer'):
            box('Tabard',(s*.076,.244,.84),(.135,.04,.62),alt,.01,rot=(0,-s*.07,0))
            box('Tabard',(s*.136,.269,.84),(.018,.012,.61),trim,.004,rot=(0,-s*.07,0))
        if style == 'sword':
            for k in range(4):
                rod('Lion mane',(s*(.14+.018*k),.375,1.77-.056*k),
                    (s*(.29-.055*k),.397,1.64-.075*k),.063,trim,.003,5)
            ico('Lion eye',(s*.061,.423,1.672),(.044,.018,.019),light)
            rod('Lion fang',(s*.045,.418,1.59),(s*.042,.418,1.50),.026,armor,.002,5)
            rod('Flange',(s*.22,-.426,1.80),(s*.115,-.43,1.355),.093,trim,.025,5)
    ring('Reactor',(0,-.432,1.592),.14,.028,trim,(math.pi/2,0,0))
    ico('Engine',(0,-.435,1.592),(.10,.065,.10),light,2)
    armature.export(name,w,style,out,args.source)


if __name__ == '__main__':
    if args.enemies:
        from guardians import generate
        generate(sys.modules[__name__], args)
    else:
        for profile in profiles:
            if not args.only or args.only == profile[0]:
                make(profile)
