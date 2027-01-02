"""Merlin reference model. Blender 5.3, metres, front is -Y."""
import argparse
import math
import sys
from pathlib import Path

import bmesh
import bpy
from mathutils import Vector

parser = argparse.ArgumentParser()
parser.add_argument("--out", type=Path, required=True)
parser.add_argument("--round", type=int, choices=[1, 2], default=2)
parser.add_argument("--render", action="store_true")
parser.add_argument("--view", choices=["front","side","back","quarter"])

args = parser.parse_args(sys.argv[sys.argv.index("--") + 1:])
args.out.mkdir(parents=True, exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
scene.unit_settings.system = 'METRIC'


def material(name, rgb, metal=0):
    mat = bpy.data.materials.new(name)
    mat.diffuse_color = (*rgb, 1)
    mat.use_nodes = True
    shader = mat.node_tree.nodes.get("Principled BSDF")
    shader.inputs["Base Color"].default_value = mat.diffuse_color
    shader.inputs["Metallic"].default_value = metal
    shader.inputs["Roughness"].default_value = .44 if metal else .78
    return mat


def group(name, position=(0, 0, 0)):
    item = bpy.data.objects.new(name, None)
    scene.collection.objects.link(item)
    item.location = position
    return item


body = group("MERLIN · chasis")
staff = group("BÁCULO · mano izquierda", (.66, -.24, 1.48))


def mesh(name, verts, faces, mat, pivot, parent, bevel=.008):
    geometry = bpy.data.meshes.new(name)
    geometry.from_pydata(verts, [], faces)
    bm = bmesh.new()
    bm.from_mesh(geometry)
    bmesh.ops.recalc_face_normals(bm, faces=list(bm.faces))
    bm.to_mesh(geometry)
    bm.free()
    obj = bpy.data.objects.new(name, geometry)
    scene.collection.objects.link(obj)
    obj.parent = parent
    obj.location = pivot
    geometry.materials.append(mat)
    for face in geometry.polygons:
        face.use_smooth = True
    if bevel:
        mod = obj.modifiers.new("Bisel por ángulo", 'BEVEL')
        mod.width = bevel
        mod.segments = 3
        mod.limit_method = 'ANGLE'
        mod.harden_normals = True
    mod = obj.modifiers.new("Normales de placa", 'WEIGHTED_NORMAL')
    mod.keep_sharp = True
    return obj


def loft(name, rings, mat, pivot=(0,0,0), parent=body, sides=20, exponent=1.0):
    # sección local: altura, radio lateral, radio de profundidad, centro Y
    verts = []
    for z, rx, ry, yc in rings:
        for i in range(sides):
            t = math.tau*i/sides
            x, y = math.cos(t), math.sin(t)
            verts.append((rx*math.copysign(abs(x)**exponent,x),
                          yc+ry*math.copysign(abs(y)**exponent,y),z))
    faces = [tuple(reversed(range(sides)))]
    for row in range(len(rings)-1):
        for i in range(sides):
            j=(i+1)%sides
            faces.append((row*sides+i,row*sides+j,(row+1)*sides+j,(row+1)*sides+i))
    faces.append(tuple(range(len(verts)-sides,len(verts))))
    return mesh(name, verts, faces, mat, pivot, parent)


def segment(name, a, b, r1, r2, mat, parent=body, sides=14):
    a,b=Vector(a),Vector(b)
    axis=b-a
    length=axis.length
    obj=loft(name, [(0,r1,r1,0),(.14*length,r1,r1,0),
        (.83*length,r2,r2,0),(length,r2*.85,r2*.85,0)],mat,a,parent,sides)
    obj.rotation_euler=axis.to_track_quat('Z','Y').to_euler()
    return obj


def plate(name, outline, depth, mat, pivot, parent=body):
    n=len(outline)
    verts=[(x,y,z) for y in [-depth/2,depth/2] for x,z in outline]
    faces=[tuple(range(n)),tuple(range(n,n*2))]
    faces += [(i,(i+1)%n,(i+1)%n+n,i+n) for i in range(n)]
    return mesh(name,verts,faces,mat,pivot,parent)


def cord(name, points, radius, mat, parent=body):
    geo=bpy.data.curves.new(name,'CURVE')
    geo.dimensions='3D'
    geo.bevel_depth=radius
    geo.bevel_resolution=2
    geo.resolution_u=16
    path=geo.splines.new('BEZIER')
    path.bezier_points.add(len(points)-1)
    for p, xyz in zip(path.bezier_points,points):
        p.co=xyz
        p.handle_left_type=p.handle_right_type='AUTO'
    obj=bpy.data.objects.new(name,geo)
    scene.collection.objects.link(obj)
    obj.parent=parent
    geo.materials.append(mat)
    return obj


def cloth_panel(name, path, widths, mat, border=False):
    verts=[]
    for (x,y,z),w in zip(path,widths):
        verts.extend([(x-w,y,z),(x,y-.025,z),(x+w,y,z)])
    faces=[]
    for i in range(len(path)-1):
        for j in range(2):
            a=i*3+j
            faces.append((a,a+1,a+4,a+3))
    obj=mesh(name,verts,faces,mat,(0,0,0),body,0)
    obj.modifiers.clear()
    mod=obj.modifiers.new("Curvatura del tejido",'SUBSURF')
    mod.levels=2
    solid=obj.modifiers.new("Espesor del tejido",'SOLIDIFY')
    solid.thickness=.013
    if border:
        for sign in (-1,1):
            cord("Galón dorado",[(x+sign*w*.83,y-.009,z) for (x,y,z),w in zip(path,widths)],.006,gold)
    return obj


import random

blue = material("Acero azul templado", (.045,.126,.235), .49)
navy = material("Esmalte índigo", (.042,.034,.119), .41)
steel = material("Mecanismo ennegrecido", (.037,.047,.058), .67)
gold = material("Orla de bronce dorado", (.57,.365,.135), .59)
bronze = material("Latón envejecido", (.27,.153,.058), .66)
leather = material("Cuero del arnés", (.18,.08,.043))
cape = material("Terciopelo astral", (.04,.018,.12))
lining = material("Seda índigo", (.075,.059,.19))
violet = material("Núcleo violeta", (.38,.12,.86), .19)
cyan = material("Conductores celestes", (.045,.66,.96), .24)
amber = material("Visor de ámbar", (.93,.52,.08), .27)
for mat, tint, intensity in [(violet,(.45,.15,1),1.6),(cyan,(.03,.57,1),1.15),(amber,(1,.48,.045),1.8)]:
    bsdf=mat.node_tree.nodes.get("Principled BSDF")
    bsdf.inputs["Emission Color"].default_value=(*tint,1)
    bsdf.inputs["Emission Strength"].default_value=intensity

nodes=cape.node_tree.nodes
links=cape.node_tree.links
tex=nodes.new("ShaderNodeTexNoise")
tex.inputs["Scale"].default_value=3.8
tex.inputs["Detail"].default_value=3.0
ramp=nodes.new("ShaderNodeValToRGB")
for e,p,col in [(ramp.color_ramp.elements[0],.28,(.012,.014,.061,1)),
                (ramp.color_ramp.elements[1],.74,(.20,.045,.43,1))]:
    e.position=p
    e.color=col
links.new(tex.outputs["Fac"],ramp.inputs[0])
links.new(ramp.outputs[0],nodes.get("Principled BSDF").inputs["Base Color"])


def gem(name, at, rx, ry, rz, mat, parent=body):
    verts=[(rx,0,0),(0,0,rz),(-rx,0,0),(0,0,-rz),(0,-ry,0),(0,ry,0)]
    faces=[(i,(i+1)%4,j) for j in [4,5] for i in range(4)]
    return mesh(name,verts,faces,mat,at,parent,.003)


def diamond(name, at, w, h, tint=cyan, parent=body):
    x,y,z=at
    gem(name+" · montura",(x,y,z),w,h*.24,h,gold,parent)
    gem(name+" · cristal",(x,y-.035,z),w*.62,h*.19,h*.66,tint,parent)


def crescent(at, size):
    x,y,z=at
    pts=[]
    for n in range(47):
        a=math.pi*.19+math.pi*1.63*n/46
        pts.append((x+math.cos(a)*size,y,z+math.sin(a)*size))
    cord("Creciente de latón",pts,.005,gold)


def sigil(at, scale=1.0):
    x,y,z=at
    for radius in [.085,.114]:
        cord("Círculo de astrolabio",[(x+math.cos(i*math.tau/32)*radius*scale,y,z+math.sin(i*math.tau/32)*radius*scale)
             for i in range(33)],.0034,gold)
    for ang in range(4):
        angle=ang*math.tau/4
        cord("Radios del astrolabio",[(x+math.cos(angle)*r*scale,y,z+math.sin(angle)*r*scale)
             for r in [.006,.146]],.0032,gold)


def stars(name, at, extent, count):
    rng=random.Random(1889+count)
    vertices, faces = [], []
    for i in range(count):
        x=at[0]+rng.uniform(-1,1)*extent[0]
        z=at[2]+rng.uniform(-1,1)*extent[1]
        y=at[1]
        r=.0015+.004*(rng.random()**3)
        n=len(vertices)
        vertices.extend([(x-r,y,z),(x,y,z+r),(x+r,y,z),(x,y,z-r)])
        faces.append((n,n+1,n+2,n+3))
    mesh(name,vertices,faces,cyan,(0,0,0),body,0)


# Chasis estrecho, con hombros amplios y bastidor visible entre placas.
loft("Peto de sección variable",[(1.35,.215,.149,.008),(1.46,.25,.171,.004),
    (1.65,.315,.199,-.01),(1.86,.328,.207,.01),(2.01,.22,.148,.014)],
    blue,exponent=.78)
loft("Abdomen de placas",[(1.26,.188,.125,0),(1.38,.215,.158,0),(1.65,.22,.149,0)],steel)
for z in [1.41,1.51,1.61]:
    plate("Quilla abdominal", [(-.099,.058),(.099,.058),(.078,-.034),(0,-.069),(-.078,-.034)],.046,navy,(0,-.154,z))
crest=[(-.135,.065),(-.064,.12),(0,.091),(.064,.12),(.135,.065),(.089,-.019),(0,-.125),(-.089,-.019)]
plate("Medallón solar de pecho",crest,.048,gold,(0,-.203,1.792))
diamond("Núcleo pectoral",(0,-.215,1.831),.073,.076,cyan)
for side in [-1,1]:
    cord("Conducto pectoral",[(side*.238,-.141,1.83),(side*.208,-.205,1.728),
          (side*.135,-.206,1.681),(side*.083,-.199,1.701)],.008,cyan)
    segment("Actuador lumbar",(side*.21,-.116,1.42),(side*.172,-.157,1.67),.019,.022,steel)
    segment("Cilindro del actuador",(side*.201,-.126,1.467),(side*.181,-.153,1.61),.034,.033,bronze)

# Casco bajo una capucha puntiaguda. El rostro queda retrasado respecto de la orla.
loft("Capucha",[(1.99,.126,.127,.022),(2.055,.171,.155,.026),(2.26,.182,.164,.028),
      (2.42,.145,.145,.047),(2.51,.077,.098,.053),(2.548,.009,.028,.052)],navy,sides=28)
face=[(-.112,.126),(-.057,.166),(.057,.166),(.112,.126),(.125,.012),
      (.088,-.103),(0,-.155),(-.088,-.103),(-.125,.012)]
plate("Receso de la capucha",[(x*1.14,z*1.04) for x,z in face],.038,gold,(0,-.113,2.22))
plate("Máscara de acero",face,.042,steel,(0,-.136,2.22))
plate("Pieza facial central",[(-.061,.078),(0,.031),(.061,.078),(.054,-.037),
      (.021,-.102),(0,-.115),(-.021,-.102),(-.054,-.037)],.025,bronze,(0,-.164,2.21))
for side in [-1,1]:
    cord("Visor en V",[(0,-.182,2.252),(side*.044,-.183,2.293),(side*.083,-.170,2.302)],.015,amber)
    segment("Base de cuerno",(side*.074,-.087,2.324),(side*.174,-.043,2.42),.042,.031,gold)
    segment("Giro de cuerno",(side*.174,-.043,2.42),(side*.192,-.007,2.54),.032,.023,gold)
    segment("Punta de cuerno",(side*.192,-.007,2.54),(side*.169,.026,2.65),.024,.005,gold)
diamond("Gema de la frente",(0,-.142,2.411),.047,.078,violet)
for z, depth in [(1.987,.158),(2.029,.148),(2.067,.139)]:
    loft("Vuelta de bufanda",[(z-.028,.201,depth,.009),(z+.018,.216,depth+.019,.005),
         (z+.048,.187,depth,.012)],lining,pivot=(0,0,0),exponent=.86)

# Hombros apuntados con contorno de oro, pistones y una gema por lado.
for side in [-1,1]:
    x=side*(.402 if args.round==2 else .424)
    loft("Hombrera acampanada",[(1.719,.142,.149,.012),(1.77,.171,.176,.014),(1.866,.16,.165,0),
         (1.970,.109,.121,0),(2.010,.059,.076,0)],navy,(x,0,0),exponent=.72)
    shield_shape=[(-.13,-.022),(-.115,.172),(-.038,.121),(.11,.111),(.182,.191),
                  (.136,.051),(.073,-.018),(.010,-.061)]
    shape=[(side*u,v) for u,v in shield_shape]
    plate("Ala de hombrera con ribete",shape,.054,gold,(x,-.134,1.826))
    plate("Ala esmaltada",[(u*.87,v*.88+.006) for u,v in shape],.027,navy,(x,-.16,1.826))
    diamond("Insignia de hombro",(side*.343,-.183,1.814),.054,.060,violet)
    cord("Conductor de hombro",[(x-side*.042,-.177,1.85),(x+side*.045,-.175,1.92),
          (x+side*.061,-.16,1.978)],.005,cyan if side<0 else violet)
    segment("Eje superior",(x,-.121,1.752),(x,.148,1.752),.069,.066,steel)
    loft("Brazo de esmalte",[(1.505,.069,.072,0),(1.641,.096,.097,0),(1.770,.09,.099,0)],
         blue,(side*.426,0,0),exponent=.85)
    segment("Pivote de codo",(side*.355,0,1.50),(side*.548,0,1.50),.071,.070,steel)
    hand=Vector((-.52,-.065,1.18) if side<0 else (.64,-.214,1.48))
    elbow=Vector((side*.451,0,1.50))
    end=hand.lerp(elbow,.17)
    segment("Guardabrazo facetado",elbow,end,.082,.066,blue)
    midpoint=elbow.lerp(end,.55)
    diamond("Gema de guardabrazo",(midpoint.x,midpoint.y-.082,midpoint.z),.051,.086)
    segment("Muñeca flexible",end,hand,.050,.054,steel)
    for n in range(4):
        z=hand.z+(.036-n*.024) if side>0 else hand.z-n*.026
        segment("Falange de acero",(hand.x-.04,hand.y-.025,z),(hand.x+.045,hand.y-.045,z-.007),
                .014,.014,steel)
    loft("Muslera en cuña",[(.755,.097,.099,0),(.91,.131,.139,0),(1.137,.133,.135,0),
        (1.306,.101,.116,0)],steel,(side*.183,0,0),exponent=.69)
    segment("Eje de rodilla",(side*.086,0,.758),(side*.279,0,.758),.070,.071,steel)
    loft("Greba aerodinámica",[(.151,.085,.109,-.014),(.27,.119,.108,0),
          (.552,.128,.146,.018),(.68,.133,.135,.008),(.763,.093,.104,-.02)],
         blue,(side*.198,0,0),exponent=.72)
    plate("Escudete de rodilla",[(-.072,.048),(-.043,.087),(.056,.081),(.079,.030),
          (.048,-.086),(0,-.11),(-.050,-.087)],.032,gold,(side*.19,-.131,.772))
    cord("Incrustación de greba",[(side*.239,-.106,.63),(side*.263,-.113,.53),
         (side*.234,-.102,.35),(side*.214,-.104,.245)],.005,cyan)
    loft("Bota de punta biselada",[(.012,.121,.155,-.038),(.058,.124,.167,-.055),
         (.118,.108,.145,-.048),(.178,.095,.098,-.011)],steel,(side*.198,0,0),exponent=.65)
    loft("Puntera dorada",[(.071,.108,.149,-.062),(.115,.101,.143,-.062),
         (.153,.081,.107,-.04)],gold,(side*.198,0,0),exponent=.72)
    for i in range(5):
        segment("Taco de tracción",(side*.198+(i-2)*.044,-.185,.022),
                (side*.198+(i-2)*.044,-.107,.023),.013,.018,steel)

loft("Cinturón de cuero",[(1.257,.229,.167,0),(1.30,.249,.193,0),(1.37,.226,.179,0)],leather,exponent=.80)
diamond("Hebilla astral",(0,-.202,1.301),.098,.084,violet)
cloth_panel("Tabardo frontal",[(0,-.197,1.273),(0,-.219,1.052),(0,-.248,.795),(0,-.263,.637)],
            [.090,.12,.088,.005],lining,True)
for side in [-1,1]:
    plate("Placa de cadera",[(-.06,.08),(.049,.070),(.095,-.067),(.03,-.09),(-.078,-.03)],
        .046,bronze,(side*.227,-.107,1.30))
    cloth_panel("Faldón lateral con runas",[(side*.16,-.106,1.33),(side*.236,-.191,1.15),
                (side*.328,-.211,.921),(side*.407,-.195,.667),(side*.390,-.145,.507)],
                [.042,.060,.073,.068,.006],navy,True)
    for n in range(7):
        z=1.13-n*.06
        x=side*(.235+n*.025)
        cord("Signo arcano",[(x-.016,-.219,z-.018),(x+.016,-.219,z+.012),(x-.01,-.219,z+.024)],
             .0035,cyan)
# El exterior de la capa se ve por detrás; el centro es más largo que los bordes.
depth=.255 if args.round==2 else .225
back_path=[(0,.166,1.995),(0,.245,1.79),(0,depth+.02,1.54),(0,depth+.058,1.33),
           (0,depth+.099,1.06),(0,depth+.099,.80),(0,depth+.084,.591),(0,depth+.047,.522)]
cloth_panel("Capa astral central",back_path,[.20,.242,.295,.327,.374,.412,.352,.006],cape,True)

def cape_glyph(x,z):
    # Profundidad aproximada de la cara exterior tras el suavizado.
    return (x,depth+.110,z)

sigil(cape_glyph(0,1.02),1.1)
for z,s in [(.855,.036),(.754,.026),(.67,.021)]:
    crescent(cape_glyph(0,z),s)
stars("Constelación de espalda",cape_glyph(0,1.13),(.225,.18),77)
for side in [-1,1]:
    cloth_panel("Cola lateral de la capa",[(side*.158,.201,1.97),(side*.273,.258,1.72),
                (side*.375,.301,1.38),(side*.506,.332,1.13),(side*.623,.314,.89),
                (side*.655,.27,.691),(side*.564,.234,.615)],
                [.074,.102,.103,.13,.114,.068,.006],cape,True)
    cord("Trazo luminoso de la capa",[(side*.227,.269,1.715),(side*.36,.329,1.37),
         (side*.506,.337,1.10),(side*.595,.315,.867)],.004,cyan if side<0 else violet)
    # Mochila y pod de propulsión, delante del textil.
    rear_y = depth+.07
    loft("Propulsor dorsal",[(1.550,.067,.052,0),(1.61,.095,.07,0),(1.82,.089,.073,0),
        (1.881,.06,.052,0)],steel,(side*.158,rear_y,0),exponent=.65)
    for n in range(5):
        segment("Rejilla luminosa", (side*.158-.044,rear_y+.071,1.617+n*.043),
                (side*.158+.045,rear_y+.071,1.617+n*.043),.011,.011,violet)
    segment("Tobera de maniobra",(side*.147,rear_y,1.57),(side*.22,rear_y+.039,1.432),.042,.052,blue)
plate("Marco del reactor dorsal",[(-.071,.165),(.071,.165),(.091,.052),(.059,-.123),
      (-.061,-.123),(-.087,.061)],.056,bronze,(0,depth+.125,1.715))
gem("Prisma dorsal",(0,depth+.168,1.749),.045,.032,.103,violet)

# Báculo en tres tramos, con doble espiral y núcleo suspendido.
loft("Vástago facetado",[(-1.44,.023,.023,0),(-1.31,.025,.025,0),(.55,.028,.028,0),
     (.78,.025,.025,0)],steel,parent=staff,sides=20)
for z in [-1.36,-1.16,-.23,.145,.53]:
    loft("Aro del báculo",[(z-.022,.032,.032,0),(z-.01,.041,.041,0),
         (z+.01,.043,.043,0),(z+.024,.033,.033,0)],gold,parent=staff,sides=24)
segment("Regatón facetado",(0,0,-1.36),(0,0,-1.472),.039,.004,gold,staff,10)
loft("Agarre de cuero",[(-.205,.033,.033,0),(.151,.034,.034,0)],leather,parent=staff)
for i in range(9):
    z=-.187+.036*i
    cord("Costura del báculo",[(.035*math.cos(t*math.tau/16),.035*math.sin(t*math.tau/16),
                              z+.032*t/16) for t in range(17)],.0023,bronze,staff)
for side in [-1,1]:
    cord("Hélice de oro",[(side*(.028+.018*(i/54))*math.cos(i*.27),
        side*(.028+.022*(i/54))*math.sin(i*.27),.52+i*.0087) for i in range(55)],.013,gold,staff)
    # Halo abierto como la lámina. Los cristales no tocan el núcleo central.
    points=[]
    for i in range(18):
        t=i/17
        angle=-1.31+t*2.55
        points.append((side*.118*math.cos(angle),0,1.147+.168*math.sin(angle)))
    cord("Brazo del halo",points,.024,bronze,staff)
    cord("Canal del halo",[(x,-.023,z) for x,_,z in points],.008,cyan,staff)
    for index in (2,7,12):
        x,_,z=points[index]
        outline=[(0,-.024),(side*.084,.006),(0,.027),(-side*.025,0)]
        plate("Radial del báculo",outline,.023,gold,(x,0,z),staff)
        gem("Cristal radial",(x+side*.019,-.019,z),.026,.009,.013,cyan,staff)
    x,_,z=points[-1]
    segment("Punta del halo",(x,0,z),(side*.064,0,1.426),.023,.003,gold,staff,10)
gem("Cristal suspendido",(0,0,1.152),.064,.043,.113,violet,staff)
gem("Cristal superior",(0,0,1.335),.022,.015,.045,cyan,staff)
if args.round==2:
    for side in [-1,1]:
        cord("Orla ancha del hombro",[(side*.302,-.168,1.826),(side*.401,-.188,1.786),
             (side*.494,-.177,1.848),(side*.572,-.151,1.993)],.013,gold)
        plate("Aleta lateral de greba",[(-.035,.14),(.032,.11),(.048,.03),(.03,-.086),(-.018,-.127)],
             .041,navy,(side*.284,-.072,.54))
        cord("Bisel dorado de rodillera",[(side*.122,-.144,.604),(side*.185,-.153,.561),
             (side*.246,-.134,.617)],.009,gold)
        cord("Rastro etéreo de hombro",[(side*.445,-.17,1.90),(side*.48,-.20,1.977),
             (side*.522,-.16,2.056),(side*.49,-.109,2.096),(side*.453,-.13,2.067)],
             .005,cyan if side<0 else violet)
    cord("Órbita violeta del núcleo",[(.068*math.cos(t*math.tau/36),
        -.038*math.sin(t*math.tau/36),1.152+.058*math.sin(t*math.tau/36)) for t in range(37)],
        .0032,violet,staff)
    for sign in [-1,1]:
        cord("Ribete del casco",[(sign*.117,.103,2.104),(sign*.151,.13,2.21),
             (sign*.095,.137,2.398),(0,.109,2.508)],.006,gold)


def aim(obj, target):
    obj.rotation_euler=(Vector(target)-obj.location).to_track_quat('-Z','Y').to_euler()


def area(name, point, energy, size, rgb):
    data=bpy.data.lights.new(name,'AREA')
    data.energy=energy
    data.shape='DISK'
    data.size=size
    data.color=rgb
    obj=bpy.data.objects.new(name,data)
    scene.collection.objects.link(obj)
    obj.location=point
    aim(obj,(0,0,1.42))


area("Principal",(-3.4,-4.5,5.5),650,4,(1,.91,.80))
area("Relleno",(3.6,-2.0,3.45),400,3,(.78,.88,1))
area("Contorno",(2,2.9,4.6),750,3,(.88,.94,1))
scene.world=bpy.data.worlds.new("Estudio neutro")
scene.world.use_nodes=True
scene.world.node_tree.nodes["Background"].inputs[0].default_value=(.25,.25,.25,1)
scene.world.node_tree.nodes["Background"].inputs[1].default_value=.5
bpy.ops.mesh.primitive_plane_add(size=200,location=(0,0,-.002))
bpy.context.object.name="Suelo de estudio"
bpy.context.object.data.materials.append(material("Estudio gris",(.18,.18,.18)))
camera=bpy.data.objects.new("Cámara ortográfica",bpy.data.cameras.new("Cámara ortográfica"))
scene.collection.objects.link(camera)
scene.camera=camera
camera.data.type='ORTHO'
camera.data.ortho_scale=3.52
scene.render.engine='CYCLES'
scene.cycles.samples=9
scene.cycles.use_denoising=True
scene.render.resolution_x=640
scene.render.resolution_y=850
scene.render.resolution_percentage=100
scene.render.image_settings.file_format='PNG'
views={"front":(0,-7,1.42),"side":(7,0,1.42),"back":(0,7,1.42),"quarter":(-4,-6,2.1)}
camera.location=views["quarter"]
aim(camera,(0,0,1.42))
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(args.out/"merlin.blend"))
for name,point in views.items():
    if args.view is not None and name != args.view:
        continue
    camera.location=point
    aim(camera,(0,0,1.42))
    if args.render:
        scene.render.filepath=str(args.out / f"{name}.png")
        bpy.ops.render.render(write_still=True)
