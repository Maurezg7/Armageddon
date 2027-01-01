"""Build the original Archives '89 field armour, its action library and neutral turntable.
blender -b --factory-startup --python-exit-code 1 -P tools/blender/david.py -- --review /tmp/david
Blender: metres, front +Y, up +Z. glTF: front -Z, up +Y.
"""
import argparse, sys, json, math, os
from pathlib import Path
from math import pi, sin, cos, tau, radians, ceil, sqrt
from collections import defaultdict
import bpy, bmesh
from mathutils import Vector, Euler
root=Path(__file__).resolve().parents[2]
sys.path.insert(0,str(root/'tools'))
import armature as motion
sys.path.insert(0,str(Path(__file__).resolve().parent))
import battalion
import weapon_forms
from surface_finish import finish
catalog=json.loads((root/'docs/archives89/data/armageddon_archives89.json').read_text())
heights={m['id']:m['height_m'] for m in catalog['mecas']}

cfg=argparse.ArgumentParser()
cfg.add_argument('--asset',default='david',choices=tuple(heights))
cfg.add_argument('--review',required=True,type=Path)
cfg.add_argument('--out',type=Path,default=root/'art/models/archives89')
cfg.add_argument('--source',type=Path,default=root/'production/blender/models/mecas')
cfg.add_argument('--resolution',type=int,default=900)
cfg.add_argument('--reference-edition',action='store_true')
cfg.add_argument('--rounded-edition',action='store_true')
cfg.add_argument('--skip-render',action='store_true')
opts=cfg.parse_args(sys.argv[sys.argv.index('--')+1:])
unit=opts.asset
opts.reference_edition |= opts.rounded_edition
if opts.reference_edition and unit != 'david':
    cfg.error('--reference-edition requires David')
if opts.reference_edition:
    edition = 'rounded_edition' if opts.rounded_edition else 'reference_edition'
    opts.source = opts.source / edition
    opts.out = opts.out / edition
standard=(unit=='david')
commander=(unit=='escipion')
signal=(unit=='juana_de_arco')
variant=battalion.profile(unit) if unit in battalion.PROFILES else None
for path in [opts.review,opts.out,opts.source]:path.mkdir(parents=True, exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
scene=bpy.context.scene
scene.render.fps=30
scene.unit_settings.system='METRIC'
scene.frame_start=0;scene.frame_end=59
scene.render.resolution_percentage=100
scene.view_settings.view_transform='AgX'
scene.view_settings.look='AgX - Medium High Contrast'
bpy.context.preferences.filepaths.save_version=0
V=Vector
iv='DFD7BE'; light='F5ECCE'; shade='A89B81'; chalk='BAB397'
olive='62684C'; moss='454C38'; sage='929174'; bronze='AE8145'; gold='D4A459'; amber='FF6826'
brass='F0C97A'; umber='63462D'; rubber='171C22'; black='0B1115'; graphite='30363C'
steel='535C61'; silver='9DA7A7'; white='D2DDDA'; oil='344039'; glass='13302A'; green='ABFF79'
if signal:
    iv,light,shade,chalk='E4DBCD','F7F1DD','8D8281','D9C9B9'
    olive,moss,sage='B9392A','751F27','F68655'
    bronze,gold,brass,umber='899696','C7CED0','E3DEBD','525764'
    green,amber='FF8C42','FFD67A'
if commander:
    iv,light,shade,chalk='C4A579','E0BF8A','856540','ABB1A6'
    olive,moss,sage='494C52','32343C','82806F'
    bronze,gold,brass,umber='BA7B31','E7AD43','F1CA83','664629'
    green,amber='FBD756','E8792C'
if variant:
    iv,olive,bronze,green=variant.main,variant.secondary,variant.trim,variant.light
    light=battalion.tint(iv,1.27);shade=battalion.tint(iv,.69)
    moss=battalion.tint(olive,.77);sage=battalion.tint(olive,1.25)
    gold=battalion.tint(bronze,1.19);brass=battalion.tint(bronze,1.41);umber=battalion.tint(bronze,.69)
def rgb(h):
    return tuple(((int(h[i:i+2],16)/255+.055)/1.055)**2.4 for i in (0,2,4))+(1.,)
def collection(n):
    c=bpy.data.collections.new(n);scene.collection.children.link(c);return c
cols={k:collection(k) for k in ['BODY','RIG','EQUIPMENT','LOD','COLLISION','REFERENCES']}
def material(name,metal,rough,glow=False):
    m=bpy.data.materials.new(name);m.use_nodes=True
    tree=m.node_tree;p=tree.nodes.get('Principled BSDF');p.inputs['Metallic'].default_value=metal;p.inputs['Roughness'].default_value=rough
    a=tree.nodes.new('ShaderNodeVertexColor');a.layer_name='Enamel';a.location=(-360,300)
    tree.links.new(a.outputs['Color'],p.inputs['Base Color'])
    if glow:
        tree.links.new(a.outputs['Color'],p.inputs['Emission Color']);p.inputs['Emission Strength'].default_value=1.85
    return m
mats=[material('Ceramic enamel',.18,.57),material('Parkerized alloy',.61,.39),material('Phosphor',.04,.24,True)]
class Batch:
    def __init__(self):
        self.p=[];self.faces=[];self.groups=defaultdict(list);self.colors=[]
    def part(self,v,f,c):
        i=len(self.p)
        self.groups[joint].extend(range(i,i+len(v)))
        self.p.extend(v);self.faces.extend([tuple(i+a for a in face) for face in f])
        self.colors.extend([c]*len(f) if type(c)==str else c)
    def obj(self,name,material,rig):
        m=bpy.data.meshes.new(name);m.from_pydata(self.p,[],self.faces);m.update()
        assert not m.validate(verbose=False), name
        bm=bmesh.new();bm.from_mesh(m)
        bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces));bm.to_mesh(m);bm.free()
        m.materials.append(material)
        ca=m.color_attributes.new(name='Enamel',type='BYTE_COLOR',domain='CORNER')
        uv=m.uv_layers.new(name='Service atlas')
        # Nonoverlapping local planar charts per machined facet, 6% padding.
        count=ceil(sqrt(len(m.polygons)))
        for f,col in zip(m.polygons,self.colors):
            color=rgb(col);n=f.normal
            u=n.orthogonal().normalized();v=n.cross(u).normalized()
            coords=[(m.vertices[j].co.dot(u),m.vertices[j].co.dot(v)) for j in f.vertices]
            x,y=zip(*coords);side=max(max(x)-min(x),max(y)-min(y),1e-6)
            for i,(a,b) in zip(f.loop_indices,coords):
                uv.data[i].uv=((f.index%count+.06+.88*(a-min(x))/side)/count,(f.index//count+.06+.88*(b-min(y))/side)/count)
                ca.data[i].color=color
        o=bpy.data.objects.new(name,m);cols['EQUIPMENT' if name in ('Sling','Plate sword') else 'BODY'].objects.link(o)
        for g,idx in self.groups.items():o.vertex_groups.new(name=g).add(idx,1.,'REPLACE')
        o.parent=rig;o.modifiers.new('Rigid mount','ARMATURE').object=rig
        return o
batches={n:Batch() for n in ('Hull','Joints','Optics','Plate sword','Sling')}
joint='Hips'
def add(v,f,c):
    col=c if isinstance(c,str) else c[0]
    name=('Plate sword' if joint=='Weapon.R' else 'Sling' if joint=='Weapon.L' else
          'Optics' if col in [green,amber] else 'Joints' if col in [silver,steel,white,graphite,black,rubber,oil] else 'Hull')
    batches[name].part(v,f,c)
def bridge(rings,c,cap=True):
    n=len(rings[0]);v=sum(rings,[]);f=[];colors=[]
    for k in range(len(rings)-1):
        for i in range(n):
            j=(i+1)%n;a=k*n
            f.append((i+a,j+a,j+a+n,i+a+n))
            colors.append(c if isinstance(c,str) else c[k])
    if cap:
        f.extend([tuple(reversed(range(n))),tuple(range(len(v)-n,len(v)))])
        colors.extend([c,c] if isinstance(c,str) else [c[0],c[-1]])
    add(v,f,colors)
def shell(c,*sections,cut=.21):
    """Custom folded octagonal profiles, section=(height, centre x/y, span x/y)."""
    if opts.rounded_edition:
        rounded_shell(c, sections, cut)
        return
    rings=[]
    for z,x,y,w,d in sections:
        a=w*.5;b=d*.5;q=min(a,b)*cut*2
        rings.append([(x+i,y+j,z) for i,j in [(-a+q,-b),(a-q,-b),(a,-b+q),(a,b-q),(a-q,b),(-a+q,b),(-a,b-q),(-a,-b+q)]])
    bridge(rings,c)
def rounded_shell(color, sections, cut):
    """Rolled corners and eased transitions between stamped armor sections."""
    profiles, colors = [], []
    for i, (lower, upper) in enumerate(zip(sections, sections[1:])):
        color_at_height = color if isinstance(color, str) else color[min(i, len(color)-1)]
        for t in (0, .12, .33, .67, .88):
            eased = t*t*(3-2*t)
            z = lower[0] + t*(upper[0]-lower[0])
            center = [a + t*(b-a) for a,b in zip(lower[1:3], upper[1:3])]
            spans = [a + eased*(b-a) for a,b in zip(lower[3:], upper[3:])]
            profiles.append((z,*center,*spans))
            colors.append(color_at_height)
    profiles.append(sections[-1])
    # Taper the end profiles into the caps instead of leaving a squared lip.
    for i in (0, len(profiles)-1):
        z,x,y,w,d = profiles[i]
        bevel = min(.012, .09*min(w,d))
        profiles[i] = z,x,y,w-2*bevel,d-2*bevel
    rings = []
    for z,x,y,w,d in profiles:
        a,b = w/2,d/2
        radius = min(a,b)*min(.96,max(.32,cut*2.6))
        ring = []
        for k,(sx,sy) in enumerate(((1,1),(-1,1),(-1,-1),(1,-1))):
            for step in range(9):
                angle = pi/2*(k+step/8)
                ring.append((x+sx*(a-radius)+radius*cos(angle),
                             y+sy*(b-radius)+radius*sin(angle), z))
        rings.append(ring)
    bridge(rings, colors)


def box(p,d,c,r=0):
    x,y,z=p;a,b,h=d
    if r:
        shell(c,(z-h/2,x,y,a,b),(z+h/2,x,y,a,b),cut=r)
    else:
        bridge([[(x+i*a/2,y+j*b/2,z+k*h/2) for i,j in [(-1,-1),(1,-1),(1,1),(-1,1)]] for k in [-1,1]],c)
def panel(path,y,depth,c,axis='Y'):
    rings=[]
    if opts.rounded_edition and depth >= .023:
        center = V((sum(x for x,z in path)/len(path),sum(z for x,z in path)/len(path)))
        levels = [(-.5,.009),(-.41,.002),(-.30,0),(.26,0),(.41,.002),(.5,.009)]
    else:
        center = V((0,0))
        levels = [(-.5,0),(.5,0)]
    for level, inset in levels:
        a = y+depth*level
        ring = []
        for x,z in path:
            point = V((x,z))
            if inset:
                point += (center-point).normalized()*min(inset,depth*.21)
            ring.append((point.x,a,point.y) if axis=='Y' else (a,point.x,point.y))
        rings.append(ring)
    bridge(rings,c)
def pin(a,b,r,c,n=10,r2=None):
    if opts.rounded_edition and n != 6:
        n=max(32,n)
    a,b=V(a),V(b);q=(b-a).normalized();x=q.orthogonal().normalized();y=q.cross(x)
    bridge([[u+(x*cos(tau*i/n)+y*sin(tau*i/n))*radius for i in range(n)] for u,radius in [(a,r),(b,r if r2==None else r2)]],c)
def hose(path,r,c,n=6):
    if opts.rounded_edition:
        n=max(16,n)
    path=list(map(V,path));rings=[];x=None
    for i,p in enumerate(path):
        q=(path[min(i+1,len(path)-1)]-path[max(0,i-1)]).normalized()
        x=q.orthogonal().normalized() if x is None else (x-q*x.dot(q)).normalized()
        y=q.cross(x);rings.append([p+(x*cos(tau*j/n)+y*sin(tau*j/n))*r for j in range(n)])
    bridge(rings,c)
def bolt(x,y,z,r=.011,side=1):
    pin((x,y,z),(x,y+side*.007,z),r,graphite,6)
    pin((x,y+side*.007,z),(x,y+side*.009,z),r*.47,silver,6)
def bearing(x,y,z,s,r,span):
    for a,b,rad,c in [(-span,span,r,rubber),(span,span+.018,r*.84,steel),(span+.018,span+.03,r*.64,bronze),(span+.03,span+.034,r*.32,graphite)]:
        pin((x+s*a,y,z),(x+s*b,y,z),rad,c,12)
def piston(a,b,r):
    a,b=V(a),V(b);d=b-a
    pin(a,b,r*.59,silver,8)
    pin(a,a+d*.60,r,graphite,8)
    for k in [0,.5,.9]:pin(a+d*k,a+d*(k+.085),r*1.08,bronze if k==.5 else steel,8)

# Spine and pilot hatch. The pressure cell fits under two overlapping brow plates.
joint='Spine'
shell(graphite,(1.15,0,0,.39,.31),(1.49,0,0,.56,.44),(1.77,0,0,.74,.45),(1.86,0,-.02,.55,.35))
for i in range(3):
    z=1.195+.065*i
    shell([steel,rubber],(z,0,.012,.44+.025*i,.37),(z+.043,0,.026,.47+.03*i,.40),(z+.052,0,.025,.46+.03*i,.39))
shell([moss,olive,sage],(1.34,0,.01,.49,.43),(1.44,0,.018,.64,.53),(1.75,0,.006,.84,.54),(1.885,0,-.025,.60,.46),cut=.28)
shell([graphite,olive],(1.305,0,.244,.32,.095),(1.58,0,.26,.57,.135),(1.797,0,.24,.56,.135))
for s in [-1,1]:
    shell([umber,iv,light],(1.49,s*.327,.057,.11,.37),(1.54,s*.332,.075,.129,.414),(1.794,s*.336,.035,.159,.46),(1.876,s*.284,-.01,.124,.40))
    box((s*.333,.272,1.699),(.073,.025,.14),black)
    for j in range(4):box((s*.333,.29,1.647+j*.034),(.068,.017,.012),steel)
    for z in [1.592,1.784]:bolt(s*.335,.264,z)
    piston((s*.205,.109,1.21),(s*.265,.147,1.46),.027)
    hose([(s*.20,-.11,1.24),(s*.32,-.16,1.31),(s*.349,-.171,1.48),(s*.34,-.166,1.67)],.022,rubber)
    # Split cooling backpack with vent baffles and armored conduits.
    shell([moss,olive,sage],(1.315,s*.166,-.282,.20,.22),(1.43,s*.176,-.317,.255,.242),(1.81,s*.163,-.313,.246,.244),(1.905,s*.144,-.282,.20,.191))
    box((s*.17,-.438,1.653),(.18,.026,.243),rubber,.08)
    for j in range(6):box((s*.17,-.461,1.57+j*.033),(.166,.024,.013),steel)
    box((s*.17,-.452,1.83),(.129,.013,.028),amber)
    for z in [1.439,1.795]:bolt(s*.23,-.439,z,.013,-1)
    pin((s*.172,-.31,1.41),(s*.172,-.32,1.302),.086,steel,12,.07)
    pin((s*.172,-.32,1.31),(s*.172,-.32,1.295),.056,black,12)
    hose([(s*.276,-.33,1.54),(s*.359,-.364,1.47),(s*.37,-.314,1.322),(s*.307,-.21,1.25),(s*.20,-.181,1.24)],.022,black)
box((0,-.40,1.586),(.073,.075,.345),graphite,.16)
for z in [1.497,1.69]:box((0,-.443,z),(.055,.027,.05),bronze)
if not opts.reference_edition:
    pin((-.284,-.291,1.765),(-.301,-.309,1.962),.034,steel,8)
    pin((-.301,-.309,1.962),(-.351,-.35,2.39),.01,graphite,7,.005)
pin((0,0,1.83),(0,0,1.942),.181,steel,16)
pin((0,0,1.87),(0,0,1.894),.20,bronze,16)
if standard and not opts.reference_edition:
    # Layered heraldic relief; mirrored engraved channels between individual locks.
    panel([(-.214,1.77),(-.225,1.614),(-.128,1.406),(0,1.335),(.128,1.406),(.225,1.614),(.214,1.77),(0,1.815)],.326,.032,umber)
    for s in (-1,1):
        def face(coords,y,d,col):panel([(s*x,z) for x,z in coords],y,d,col)
        for k,(x,z,xt,zt) in enumerate([(.034,1.782,.200,1.763),(.093,1.751,.252,1.664),(.119,1.694,.235,1.555),(.116,1.624,.188,1.447),(.093,1.563,.126,1.385),(.062,1.526,.029,1.361)]):
            p=[(x,z),(xt,zt),(x+.032,z-.096),(x-.020,z-.067)]
            rear=[(s*a,.346,b) for a,b in p];mid=(s*(x+xt)/2,.398,z-.035)
            add(rear+[mid],[(0,1,4),(1,2,4),(2,3,4),(3,0,4),(0,3,2,1)],[brass,bronze,umber,gold,bronze])
        face([(.042,1.718),(.137,1.781),(.135,1.707),(.1,1.683)],.386,.032,gold)
        face([(0,1.755),(.113,1.725),(.134,1.66),(.112,1.565),(.063,1.492),(0,1.479)],.381,.047,bronze)
        face([(.008,1.68),(.118,1.71),(.094,1.646),(.036,1.632)],.412,.025,umber)
        face([(.031,1.667),(.09,1.682),(.068,1.661),(.034,1.65)],.428,.008,brass)
        face([(.009,1.674),(.092,1.719),(.134,1.711),(.036,1.677)],.431,.009,brass)
        face([(.035,1.628),(.101,1.648),(.115,1.601),(.072,1.56)],.413,.02,gold)
        face([(.075,1.575),(.053,1.505),(.041,1.571)],.434,.022,brass)
        face([(0,1.595),(.052,1.622),(.079,1.585),(.051,1.552),(0,1.564)],.431,.025,brass)
    panel([(-.031,1.687),(0,1.72),(.031,1.687),(.047,1.609),(-.047,1.609)],.423,.038,gold)
    panel([(-.049,1.613),(.049,1.613),(0,1.575)],.45,.015,umber)
    panel([(-.054,1.523),(.054,1.523),(.028,1.483),(-.028,1.483)],.426,.02,gold)

elif commander:
    # Thick chest glacis, command field radio and portable observation terminal.
    shell([moss,iv,light],(1.356,0,.273,.32,.097),(1.461,0,.297,.5,.142),(1.731,0,.302,.541,.145),(1.814,0,.267,.474,.113))
    box((0,.382,1.568),(.319,.036,.151),graphite,.12)
    for s in [-1,1]:
        for j in range(3):
            box((s*.076,.406,1.539+j*.031),(.125,.021,.012),steel)
        bolt(s*.21,.376,1.704,.017)
        box((s*.20,.375,1.631),(.04,.022,.086),bronze,.09)
    for j in range(3):
        box((-.051+j*.051,.379,1.721),(.03,.012,.08),gold)
    box((0,-.436,1.66),(.445,.26,.584),olive,.12)
    box((0,-.585,1.69),(.35,.041,.427),iv,.12)
    for z in [1.562,1.651,1.74]:
        box((0,-.614,z),(.297,.012,.053),graphite,.06)
        for j in range(5): box((-.128+j*.064,-.623,z),(.024,.009,.018),amber if j<2 else silver)
    for x in [-.193,.193]:
        pin((x,-.561,1.39),(x,-.561,1.967),.019,bronze)
    pin((.238,-.362,1.83),(.238,-.362,2.103),.026,rubber)
    pin((.238,-.362,2.103),(.238,-.362,2.346),.01,silver)
elif signal:
    # Reinforced aprons and a red/ivory recovery insignia in relief.
    panel([(-.257,1.765),(-.217,1.502),(0,1.328),(.217,1.502),(.257,1.765),(0,1.811)],.342,.045,shade)
    panel([(-.219,1.754),(-.186,1.518),(0,1.367),(.186,1.518),(.219,1.754),(0,1.786)],.375,.036,iv)
    for s in [-1,1]:
        panel([(s*x,z) for x,z in [(0,1.45),(.139,1.545),(.184,1.702),(.086,1.647),(.039,1.57),(0,1.664)]],.402,.018,olive)
        bolt(s*.182,.39,1.734,.012)
    box((0,.427,1.646),(.061,.044,.18),graphite,.07)
    for i in range(4):box((0,.454,1.596+i*.038),(.039,.008,.015),green)
    for off in [-1,1]:
        x=off*.222
        pin((x,-.324,1.818),(x,-.324,2.024),.018,steel)
        pin((x,-.324,2.024),(x,-.324,2.26),.009,graphite,7,.004)
    # Folded, articulated radio pylon. The standard is carried by a rigid upper rail.
    pin((.28,-.354,1.468),(.352,-.375,2.772),.027,steel,10,.014)
    for j in range(3):
        z=1.918+.347*j;x=.28+(z-1.468)*.055
        pin((x,-.375,z),(x,-.375,z+.056),.036,bronze,10,.028)
    pin((.352,-.375,2.771),(.352,-.375,2.867),.041,light,10,.01)
    pin((.332,-.375,2.67),(.827,-.375,2.67),.016,bronze,8)
    for j in range(7):
        x=.366+j*.064
        a=.49-j*.015-.07*abs(j-3)/3
        y=-.376+sin(j*1.82)*.017
        # The impeller-striped cloth is modeled on both faces of the banner.
        for z0,z1,color in [(2.645-a,2.377-j*.016,iv),(2.377-j*.016,2.501-j*.016,olive),(2.501-j*.016,2.641,iv)]:
            def panel_ring(z):return [(x,y-.007,z),(x+.067,y-.007,z-.015),(x+.067,y+.007,z-.015),(x,y+.007,z)]
            bridge([panel_ring(z0),panel_ring(z1)],color)
        if j%2==0:pin((x+.026,y,2.629),(x+.026,y,2.684),.013,graphite,7)
    pin((.355,-.381,2.52),(.198,-.471,2.62),.012,steel)
    pin((.2,-.476,2.611),(.228,-.405,2.649),.112,iv,14,.027)
if standard:
    # A single recessed optical bar, antenna gets a rubberized socket on the backpack.
    joint='Head'
    shell([rubber,graphite,steel],(1.913,0,.019,.24,.245),(1.966,0,.014,.337,.338),(2.134,0,.008,.366,.383),(2.238,0,-.026,.313,.307))
    shell([shade,iv,light],(2.097,0,-.025,.374,.37),(2.157,0,-.013,.403,.422),(2.25,0,-.021,.354,.373),(2.308,0,-.035,.214,.246),cut=.32)
    shell([graphite,black],(2.036,0,.159,.278,.104),(2.07,0,.153,.347,.139),(2.136,0,.148,.353,.146))
    shell(green,(2.075,0,.218,.262,.017),(2.106,0,.217,.305,.027),cut=.2)
    shell([bronze,iv],(2.123,0,.175,.353,.162),(2.146,0,.177,.379,.168),(2.214,0,.146,.314,.158))
    shell([shade,iv],(1.94,0,.157,.166,.129),(1.981,0,.159,.205,.129),(2.049,0,.162,.24,.132))
    for s in [-1,1]:
        bearing(s*.143,-.025,2.049,s,.097,.05)
        for i in range(2):box((s*(.043+.026*i),.228,1.999),(.011,.01,.053),rubber)
        panel([(.013,2.186),(.192,2.188),(.26,2.323),(.194,2.315),(.116,2.266),(-.119,2.261)],s*.047,.048,iv,'X')
        bolt(s*.123,.237,2.169,.01)
    box((0,.233,2.185),(.04,.019,.047),olive)
    box((0,.245,2.187),(.021,.011,.021),amber)

elif commander:
    joint='Head'
    shell([rubber,steel,olive],(1.921,0,.034,.27,.272),(2.047,0,.03,.359,.323),(2.204,0,.018,.401,.382),(2.266,0,-.018,.289,.328))
    box((0,.183,2.092),(.36,.097,.128),black,.2)
    box((0,.237,2.091),(.241,.013,.044),green,.2)
    shell([shade,iv,light],(2.134,0,.042,.43,.41),(2.192,0,.029,.448,.468),(2.259,0,-.019,.388,.398),(2.291,0,-.041,.302,.276))
    box((0,.023,2.298),(.081,.279,.061),bronze,.27)
    box((0,.227,2.175),(.085,.072,.079),graphite,.18)
    bolt(0,.264,2.175,.019)
    for s in [-1,1]:
        shell([shade,iv],(1.922,s*.147,.133,.058,.156),(1.982,s*.155,.134,.076,.169),(2.139,s*.167,.115,.068,.178))
        bearing(s*.178,-.036,2.067,s,.1,.048)
        for i in range(3):box((s*.14,.219,1.968+.034*i),(.04,.019,.014),graphite)
elif signal:
    joint='Head'
    shell([rubber,graphite,steel],(1.928,0,.019,.19,.202),(2.032,0,.051,.292,.32),(2.163,0,.013,.34,.362),(2.285,0,-.039,.224,.248))
    shell([shade,iv,light],(2.119,0,.044,.386,.388),(2.197,0,.021,.364,.418),(2.263,0,-.006,.243,.313),(2.29,0,-.013,.161,.241))
    panel([(-.114,2.219),(-.081,2.322),(.034,2.346),(.226,2.193),(.213,2.147)],0,.046,light,'X')
    box((0,.22,2.094),(.302,.056,.085),black,.12)
    for s in [-1,1]:
        panel([(s*x,z) for x,z in [(.022,2.079),(.14,2.117),(.112,2.069),(.044,2.055)]],.256,.009,green)
        panel([(s*x,z) for x,z in [(.089,1.939),(.173,2.011),(.187,2.114),(.099,2.042)]],.183,.088,iv)
        bearing(s*.153,-.045,2.094,s,.089,.035)
        pin((s*.159,.031,2.126),(s*.268,-.087,2.237),.036,iv,6,.007)
    shell([shade,iv],(1.94,0,.184,.071,.071),(2.01,0,.207,.124,.096),(2.061,0,.21,.182,.109))
    box((0,.259,2.125),(.028,.019,.142),bronze,.14)

joint='Hips'
shell([graphite,moss,olive],(.898,0,0,.365,.272),(1.01,0,0,.609,.335),(1.113,0,0,.659,.387),(1.187,0,0,.525,.368))
shell(steel,(1.114,0,0,.668,.396),(1.151,0,0,.657,.402))
shell([moss,olive],(.881,0,.183,.122,.106),(.961,0,.189,.168,.104),(1.149,0,.19,.157,.105))
box((0,.25,1.119),(.112,.025,.05),bronze,.11)
for s in [-1,1]:bolt(s*.049,.24,.988)
for s in [-1,1]:
    suf=motion.side_name(s); x=s*.23; a=s*.54; e=s*.61
    joint='Thigh'+suf
    if signal:
        shell([shade,iv,light],(.57,x+s*.154,.033,.187,.316),(.637,x+s*.145,.037,.199,.33),(.981,x+s*.086,.022,.168,.377),(1.044,x+s*.068,.021,.14,.332))
        shell(olive,(.711,x+s*.14,.032,.198,.367),(.776,x+s*.119,.028,.19,.379))
        box((x+s*.125,.223,.924),(.074,.016,.053),graphite,.1)
    if commander:
        box((x+s*.162,0,.842),(.118,.351,.323),olive,.13)
        box((x+s*.157,.177,.837),(.13,.036,.241),iv,.1)
        box((x+s*.164,.209,.822),(.093,.029,.069),steel,.09)

    bearing(x,0,1.02,s,.127,.133)
    piston((x,-.079,.628),(x,-.087,1.019),.056)
    shell([shade,iv,light],(.66,x,.014,.18,.221),(.699,x,.019,.242,.258),(.918,x,.016,.266,.295),(.953,x,.009,.214,.263))
    shell([olive,moss],(.87,x+s*.074,.071,.209,.288),(1.05,x+s*.084,.059,.167,.318),(1.092,x+s*.075,.046,.123,.289))
    box((x+s*.087,.223,.978),(.11,.027,.147),olive,.11)
    bolt(x+s*.088,.237,1.019)
    for dz in [.731,.842]:bolt(x+s*.078,.151,dz,.01)
    joint='Shin'+suf
    bearing(x,0,.59,s,.119,.14)
    shell([graphite,steel],(.122,x,-.011,.148,.172),(.268,x,-.015,.165,.188),(.569,x,-.015,.202,.193))
    # Heel-return pistons and rear cast calf skirts.
    for side in [-1,1]:
        piston((x+.073*side,-.092,.471),(x+.073*side,-.11,.133),.03)
    shell([shade,iv,light],(.225,x,-.043,.19,.193),(.393,x,-.059,.273,.302),(.511,x,-.053,.288,.308),(.558,x,-.044,.22,.224))
    shell([moss,iv,light],(.163,x,.06,.205,.226),(.22,x,.066,.241,.268),(.446,x,.081,.19,.201),(.531,x,.103,.212,.184))
    box((x,.185,.398),(.108,.028,.155),graphite,.12)
    for i in range(4):box((x,.2,.35+i*.03),(.09,.017,.011),steel)
    shell([shade,iv,light],(.442,x,.152,.156,.145),(.518,x,.168,.201,.151),(.664,x,.132,.218,.137),(.714,x,.098,.174,.125))
    for side in [-1,1]:bolt(x+.067*side,.215,.622,.009)
    box((x,-.21,.416),(.121,.018,.128),graphite,.13)
    for i in range(4):box((x,-.223,.369+.028*i),(.099,.014,.009),sage)
    joint='Foot'+suf
    shell([rubber,moss],(.0,x,.071,.305,.526),(.046,x,.071,.311,.532),(.094,x,.058,.287,.495),cut=.19)
    shell([olive,iv,light],(.061,x,.152,.298,.353),(.098,x,.141,.294,.35),(.151,x,.104,.236,.285),(.165,x,.074,.219,.238))
    shell([shade,iv],(.13,x,.039,.304,.309),(.213,x,.029,.269,.274),(.224,x,.017,.223,.25))
    bearing(x,-.013,.125,s,.079,.143)
    for k in range(4):box((x,.316-k*.008,.061+k*.01),(.021,.017,.008),steel)
    for j in range(3):
        box((x+s*.15,.156-.106*j,.039),(.013,.037,.043),rubber)
    joint='Arm'+suf
    bearing(a,0,1.76,s,.165,.129)
    pin((a,0,1.73),(e,0,1.33),.088,steel,10)
    shell([shade,iv,light],(1.401,e-s*.014,.006,.16,.163),(1.434,e-s*.019,.004,.18,.195),(1.584,a+s*.025,0,.194,.211),(1.64,a+s*.018,-.003,.159,.178))
    piston((e+s*.079,-.045,1.36),(a+s*.087,-.047,1.655),.028)
    hose([(a+s*.056,-.02,1.699),(a+s*.088,-.125,1.6),(e+s*.09,-.12,1.451),(e+s*.07,-.066,1.354)],.017,rubber)
    # Three-piece pauldron, floating lower flare and service clasp.
    shell([graphite,olive,sage],(1.598,a+s*.12,-.015,.29,.381),(1.65,a+s*.105,.002,.285,.424),(1.812,a+s*.055,0,.29,.414),(1.882,a+s*.032,0,.237,.39))
    shell([shade,iv,light],(1.677,a+s*.04,.019,.367,.438),(1.718,a+s*.036,.021,.398,.466),(1.907,a+s*.013,.014,.313,.401),(1.944,a+s*.007,.003,.233,.337),cut=.26)
    shell([umber,olive],(1.783,a+s*.184,0,.074,.344),(1.895,a+s*.124,.008,.099,.327),(1.938,a+s*.089,-.004,.087,.292))
    shell([graphite,bronze],(1.884,a-s*.029,.132,.097,.139),(1.953,a-s*.029,.103,.097,.159),(1.966,a-s*.029,.091,.075,.121))
    pin((a-s*.029,.169,1.928),(a-s*.029,.197,1.928),.022,rubber,10)
    for xx in [-.079,.097]:
        bolt(a+s*xx,.246,1.745,.011)
        bolt(a+s*xx,-.21,1.746,.011,-1)
    for k in range(3):
        box((a+s*.031,-.20,1.783+.026*k),(.111,.018,.009),steel)
    if commander:
        box((a+s*.067,.002,1.825),(.442,.491,.308),iv,.10)
        box((a+s*.127,.246,1.812),(.199,.029,.164),olive,.09)
        for j in range(3):
            box((a+s*(.059+j*.059),.265,1.809),(.036,.015,.118),gold)
        if s<0:
            pin((a,0,1.94),(a,-.01,2.121),.046,graphite)
            box((a,0,2.15),(.34,.109,.189),olive,.12)
            box((a,.059,2.15),(.287,.017,.149),glass)
            for j in range(5):
                for k in range(3):
                    box((a-.112+.056*j,.071,2.108+k*.041),(.046,.007,.031),sage)
    if signal:
        shell([shade,iv,light],(1.67,a+s*.108,0,.311,.489),(1.726,a+s*.116,0,.344,.512),(1.907,a+s*.051,0,.303,.43),(1.991,a+s*.043,0,.189,.327),cut=.29)
        box((a+s*.118,.258,1.756),(.149,.022,.05),olive,.19)
    joint='Forearm'+suf
    bearing(e,0,1.33,s,.085,.092)
    pin((e,0,1.319),(e,0,1.004),.092,graphite)
    shell([shade,iv,light],(1.018,e,.018,.187,.198),(1.047,e,.01,.229,.224),(1.243,e,-.006,.249,.254),(1.286,e,-.003,.186,.196))
    shell([moss,olive],(1.069,e+s*.096,-.016,.088,.198),(1.239,e+s*.12,-.015,.098,.204),(1.291,e+s*.105,-.013,.051,.163))
    pin((e,0,1.004),(e,0,1.038),.111,steel,12)
    for side in (-1,1):
        bolt(e+side*.063,.12,1.089,.009)
    box((e,.118,1.181),(.099,.023,.068),moss,.10)
    box((e,.135,1.19),(.065,.01,.016),amber if s==1 else green)
    joint='Hand'+suf
    shell([steel,graphite],(.862,e,.022,.133,.119),(.939,e,.026,.168,.146),(1.014,e,.01,.121,.127))
    for i in range(4):
        px=e+(i-1.5)*.039
        box((px,.094,.939),(.035,.053,.068),steel,.12)
        box((px,.088,.893),(.034,.046,.031),rubber,.12)
    pin((e-s*.08,.024,.979),(e-s*.065,.104,.936),.032,graphite,7)

if opts.reference_edition:
    exec(Path(__file__).with_name('david_reference.py').read_text())
elif standard:
    # Hand-independent weapon meshes retained for future attachment changes.
    joint='Weapon.R';e=.61
    pin((e,.045,.756),(e,.045,1.11),.035,graphite,10)
    for k in range(4):
        pin((e,.045,.782+k*.021),(e,.045,.791+k*.021),.038,bronze,10)
    pin((e,.045,1.066),(e,.045,1.116),.047,bronze,10,.034)
    shell([umber,bronze,brass],(.718,e,.045,.296,.089),(.749,e,.045,.33,.133),(.795,e,.045,.234,.109),(.808,e,.045,.145,.094))
    for s in [-1,1]:bolt(e+s*.102,.102,.766,.013)
    # Faceted iron cleaver with a reinforced spine, ground edge and a clipped tip.
    blade=[(-.098,.729),(.093,.729),(.103,.63),(.093,-.178),(-.079,-.346),(-.095,-.172)]
    for s in [-1,1]:
        def sheet(shape,h,c):panel([(e+x,z) for x,z in shape],.045+s*h,.006,c)
        sheet([(-.072,.689),(.056,.689),(.059,-.165),(-.06,-.262)],.024,steel)
        sheet([(-.064,.635),(-.05,.635),(-.044,-.093),(-.056,-.162)],.029,graphite)
        sheet([(-.039,.654),(.042,.654),(.042,.59),(-.039,.59)],.029,bronze)
        sheet([(-.035,.541),(-.025,.541),(-.026,.382),(-.035,.382)],.029,silver)
    bridge([[(e+x,y,z) for x,z in blade] for y in (.024,.066)],white)
    joint='Weapon.L';e=-.61
    # Electromagnetic sling, open rails, drum with isolated windings and twin guide arms.
    pin((e,.032,.91),(e-.179,.032,.91),.038,graphite,10)
    for offset,r,c in [(.126,.149,steel),(.154,.13,bronze),(.181,.111,graphite),(.206,.079,olive),(.232,.042,gold)]:
        pin((e-offset+.026,.036,.93),(e-offset,.036,.93),r,c,16)
    for i in range(10):
        ang=tau*i/10;y=.036+.099*cos(ang);z=.93+.099*sin(ang)
        pin((e-.185,y,z),(e-.202,y,z),.012,gold,6)
    for s in [-1,1]:
        p=[(e-.17,.126,.93+s*.067),(e-.172,.228,.93+s*.126),(e-.174,.35,.93+s*.144)]
        hose(p,.036,olive,8)
        pin(p[-1],(e-.174,.41,.93+s*.144),.039,bronze,8,.03)
        pin((e-.174,.403,.93+s*.144),(e-.174,.414,.93+s*.144),.02,brass,8)
        hose([(e-.174,.38,.93+s*.14),(e-.174,.225,.93+s*.026)],.008,silver)
    pin((e-.17,.185,.93),(e-.17,.249,.93),.042,steel,10,.019)
elif signal or commander:
    joint='Weapon.R'
    e=.61
    pin((e,.047,.741),(e,.047,1.147),.039,graphite,9)
    pin((e,.047,1.084),(e,.047,1.153),.056,bronze,10,.029)
    for k in range(5):
        pin((e,.047,.805+.049*k),(e,.047,.824+.049*k),.042,steel)
    shell([olive,iv],(.69,e,.047,.176,.115),(.746,e,.047,.305,.123),(.791,e,.047,.217,.104))
    for s in [-1,1]:
        bolt(e+s*.101,.114,.748,.013)
    tip=-.319 if signal else .017
    w=.069 if signal else .099
    def blade_section(z,k):
        return [(e+w*k,.047,z),(e,.047+.039*k,z),(e-w*k,.047,z),(e,.047-.039*k,z)]
    bridge([blade_section(tip,.02),blade_section(tip+.17,1),blade_section(.519,.81),blade_section(.664,1),blade_section(.738,1)],[silver,white,steel,silver])
    pin((e,.09,.629),(e,.09,.242),.008,bronze,6,.003)
    joint='Weapon.L';e=-.61
    if commander:
        # A curved oblong ballistic scutum and a reinforced central boss.
        pin((e,.031,.942),(e,.238,.942),.049,graphite,10)
        for k in range(-2,3):
            x=e+k*.118
            y=.231-abs(k)*.035
            h=1.109-.034*abs(k)
            box((x,y,.948),(.125,.079,h),olive,.18)
            box((x,y+.047,.948),(.108,.024,h-.093),iv,.16)
            box((x,y+.067,.89+k*.045),(.115,.014,.136),bronze,.08)
            for z in [.529,1.356]:
                bolt(x,y+.062,z,.016)
        for r,y,c in [(.135,.307,graphite),(.107,.338,bronze),(.066,.363,steel)]:
            pin((e,y-.046,.947),(e,y,.947),r,c,12,r*.89)
    else:
        # Remote antenna controller and deployable repeater strapped to the left grip.
        pin((e,.031,.941),(e-.141,.031,.941),.037,steel)
        box((e-.158,.034,.983),(.097,.319,.323),iv,.15)
        box((e-.158,.189,1.01),(.064,.03,.122),black,.08)
        for i in range(3):box((e-.158,.21,.969+i*.039),(.051,.019,.022),amber)
        for x in [-.18,-.14]:
            pin((e+x,.16,.889),(e+x,.329,.886),.017,graphite,6,.012)
else:
    def set_joint(value):
        global joint
        joint=value
    battalion.fit(variant,(box,shell,pin,panel,bolt,hose,piston),set_joint)
# Core animation library plus three locomotion/relay clips, baked at 30 fps.
def relay_clips(style,guard,stance,bend):
    yield from base_movement(style,guard,stance,bend)
    rest=stance(*guard)
    tuck=stance(.19,21,-9,3,33,45,22,65,5,.12)
    brace=stance(.24,27,-2,20,49,57,14,48,6,.079)
    yield 'swap_out',[(0,rest),(5,tuck),(10,brace)]
    yield 'swap_in',[(0,brace),(5,tuck),(11,rest)]
    keys=[]
    for frame in range(31):
        t=frame/30;drop=.059+.015*cos(2*tau*t)
        p=stance(drop,6,7*cos(t*tau),6-19*cos(t*tau),7+19*cos(t*tau),20,13,56)
        for s in [-1,1]:
            u=(t+(.5 if s<0 else 0))%1
            if u < .5:dx,lift=.241-.964*u,0
            else:dx,lift=-.241*cos(tau*(u-.5)),.115*sin(tau*(u-.5))**1.8
            bend(p,motion.side_name(s),drop,dx,lift,-lift*56)
        keys.append((frame,p))
    yield 'walk',keys

rig=motion.make_rig(1.0)
for c in list(rig.users_collection):c.objects.unlink(rig)
cols['RIG'].objects.link(rig)
if opts.reference_edition:
    scene['reference_edition'] = True
    mats.append(material('Dyed canvas',0,.88))
objects=[]
for name,batch in batches.items():
    o=batch.obj(name,mats[{'Hull':0,'Joints':1,'Optics':2,'Plate sword':1,'Sling':1,'Cape':3}[name]],rig)
    objects.append(o)
    print('BATCH',name,len(o.data.vertices),sum(len(p.vertices)-2 for p in o.data.polygons),flush=True)
base_movement=motion.movement
motion.movement=relay_clips
style=variant.guard if variant else 'sword' if standard else 'staff' if commander else 'shield'
motion.animate(rig,style,False)
weapon_forms.author(rig,unit)
if variant:
    helmet=max(v.co.z for o in objects for v in o.data.vertices if o.vertex_groups[v.groups[0].group].name=='Head')
    scale=heights[unit]/helmet
    rig.scale=(variant.width*scale,scale,scale)
elif not standard:
    scale=2.6/2.329 if commander else 2.5/2.346
    rig.scale=((1.056 if commander else .91)*scale,scale,scale)

scene.frame_set(0)
finish(objects, rounded=opts.rounded_edition)
if opts.reference_edition:
    cloth = bpy.data.objects['Cape']
    for face in cloth.data.polygons:
        face.use_smooth = True
    thickness = cloth.modifiers.new('Canvas thickness', 'SOLIDIFY')
    thickness.thickness = .003
    bpy.context.view_layer.objects.active = cloth
    bpy.ops.object.modifier_apply(modifier=thickness.name)

def tri(obj):return sum(len(p.vertices)-2 for p in obj.data.polygons)
stats={'height_rest':max(p.co.z for o in objects for p in o.data.vertices),'foot_z':min(v.co.z for o in objects for v in o.data.vertices if o.vertex_groups[v.groups[0].group].name.startswith('Foot')),'triangles':[sum(map(tri,objects))],'actions':sorted(a.name for a in bpy.data.actions),'bones':len(rig.data.bones),'batches':len(objects),'vertices':sum(len(o.data.vertices) for o in objects),'forward':'+Y -> -Z','source_units':'m','fps':30}
stats['height_rest']*=rig.scale.z
stats['helmet_height']=rig.scale.z*max(v.co.z for o in objects for v in o.data.vertices if o.vertex_groups[v.groups[0].group].name=='Head')
stats['asset']=unit
stats['style']=style
assert len(stats['actions'])==(32 if unit=='merlin' else 30) and stats['bones']==17
# Distinct hand/boot attachment weights. Check motion in evaluated local joint space.
pts=motion.clearance_points()
stats['contacts']={}
for name in ['idle','walk','run','light_1','heavy_1','swap_in','swap_out','land','dead','special_1','special_2','special_3','ultimate'] + (['hover','glide'] if unit=='merlin' else []):
    act=bpy.data.actions[name];rig.animation_data.action=act
    low=[];high=[];blades=[]
    for frame in range(int(act.frame_range[1])+1):
        scene.frame_set(frame)
        def minimum(bone):
            b=rig.pose.bones[bone];mat=b.matrix@b.bone.matrix_local.inverted()
            return min((mat@p).z for p in pts[bone])
        low.append(min(minimum('Foot.R'),minimum('Foot.L')))
        blades.append(minimum('Weapon.R'))
        head=rig.pose.bones['Head'];mat=head.matrix@head.bone.matrix_local.inverted()
        high.append(max((mat@p).z for p in pts['Head']))
    stats['contacts'][name]=[round(x*rig.scale.z,4) for x in (min(low),max(low),min(blades),max(high))]
    print('MOTION',name,stats['contacts'][name],flush=True)
    assert min(low)>-.015 and min(blades)>-.015,(name,min(low),min(blades))
rig.animation_data.action=bpy.data.actions['idle'];scene.frame_set(0)
bpy.ops.object.select_all(action='DESELECT')
for obj in [rig]+objects:obj.select_set(True)
bpy.context.view_layer.objects.active=rig
def export():
    bpy.ops.export_scene.gltf(filepath=str((opts.out/(unit+'.glb')).resolve()),export_format='GLB',use_selection=True,
        export_animation_mode='ACTIONS',export_frame_range=False,export_force_sampling=True,export_anim_single_armature=True,
        export_optimize_animation_size=True,export_skins=True,export_vertex_color='MATERIAL',export_all_vertex_colors=True)
export()
if opts.reference_edition:
    for mat, frequency, amplitude in [(mats[0],165,.0007), (mats[1],230,.0005),
                                     (mats[3],290,.0012)]:
        tree = mat.node_tree
        coordinates = tree.nodes.new('ShaderNodeTexCoord')
        noise = tree.nodes.new('ShaderNodeTexNoise')
        noise.inputs['Scale'].default_value = frequency
        noise.inputs['Detail'].default_value = 2
        bump = tree.nodes.new('ShaderNodeBump')
        bump.inputs['Distance'].default_value = amplitude
        bump.inputs['Strength'].default_value = .25
        tree.links.new(coordinates.outputs['Object'], noise.inputs['Vector'])
        tree.links.new(noise.outputs['Fac'], bump.inputs['Height'])
        tree.links.new(bump.outputs['Normal'], tree.nodes.get('Principled BSDF').inputs['Normal'])

        if mat != mats[3]:
            wear = tree.nodes.new('ShaderNodeTexNoise')
            wear.inputs['Scale'].default_value = 14
            wear.inputs['Detail'].default_value = 5
            tree.links.new(coordinates.outputs['Object'], wear.inputs['Vector'])
            ramp = tree.nodes.new('ShaderNodeValToRGB')
            ramp.color_ramp.elements[0].position = .29
            ramp.color_ramp.elements[0].color = (.34,.30,.25,1)
            ramp.color_ramp.elements[1].position = .61
            ramp.color_ramp.elements[1].color = (1,.96,.87,1)
            tree.links.new(wear.outputs['Fac'], ramp.inputs[0])
            multiply = tree.nodes.new('ShaderNodeMixRGB')
            multiply.blend_type = 'MULTIPLY'
            multiply.inputs[0].default_value = .62
            tree.links.new(next(node for node in tree.nodes if node.type == 'VERTEX_COLOR').outputs['Color'], multiply.inputs[1])
            tree.links.new(ramp.outputs['Color'], multiply.inputs[2])
            tree.links.new(multiply.outputs[0], tree.nodes.get('Principled BSDF').inputs['Base Color'])
    mats[2].node_tree.nodes.get('Principled BSDF').inputs['Emission Strength'].default_value = .35
print('EXPORTED',opts.out/(unit+'.glb'),flush=True)
for tier,ratio in [(1,.50),(2,.20)]:
    count=0
    for obj in objects:
        copy=obj.copy();copy.data=obj.data.copy();copy.name=f'LOD{tier} '+obj.name;cols['LOD'].objects.link(copy)
        mod=copy.modifiers.new('Preview decimation','DECIMATE');mod.ratio=ratio;mod.use_collapse_triangulate=True
        copy.modifiers.move(len(copy.modifiers)-1,0)
        count+=tri(copy.evaluated_get(bpy.context.evaluated_depsgraph_get()))
        copy.hide_render=True;copy.hide_set(True)
    stats['triangles'].append(count)
cols['LOD'].hide_viewport=True;cols['LOD'].hide_render=True
# Editable fit envelope is never exported, the CharacterBody remains authoritative.
bpy.ops.mesh.primitive_cylinder_add(vertices=12,radius=.45,depth=2.24,location=(0,0,1.12))
proxy=bpy.context.object;proxy.name='Fit envelope | display only';proxy.display_type='WIRE'
for c in list(proxy.users_collection):c.objects.unlink(proxy)
cols['COLLISION'].objects.link(proxy);proxy.hide_render=True;proxy.hide_set(True)
cols['COLLISION'].hide_viewport=True;cols['COLLISION'].hide_render=True
for area in bpy.context.screen.areas:
    if area.type=='VIEW_3D':
        space=area.spaces.active;space.overlay.show_overlays=False
        space.shading.color_type='VERTEX';space.shading.show_cavity=True
        space.region_3d.view_location=(0,0,1.22);space.region_3d.view_distance=4.55
        space.region_3d.view_rotation=V((1,-5,-.6) if opts.reference_edition else (2,-5,-1)).to_track_quat('-Z','Y')
bpy.ops.object.select_all(action='DESELECT');rig.select_set(True);bpy.context.view_layer.objects.active=rig
print('STATS',json.dumps(stats),flush=True)
(opts.review/(unit+'.json')).write_text(json.dumps(stats,indent=2))
bpy.ops.wm.save_as_mainfile(filepath=str((opts.source/(unit+'.blend')).resolve()),compress=True)
if opts.skip_render:sys.exit(0)
exec((Path(__file__).with_name('turntable.py')).read_text())
