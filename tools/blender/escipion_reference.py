"""Escipión reference model. Blender 5.3, metres, front is -Y."""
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


body = group("ESCIPIÓN · chasis")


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


bronze = material("Bronce de armadura", (.44,.258,.103), .53)
gold = material("Latón pulido", (.66,.414,.154), .58)
navy = material("Bronce romano", (.43,.233,.109), .38)
iron = material("Bastidor negro", (.039,.042,.047), .67)
steel = material("Acero de ejes", (.19,.203,.208), .73)
dark = material("Lacados oscuros", (.021,.028,.040), .43)
amber = material("Emisión ámbar", (.90,.31,.016), .17)
cyan = material("Visor azul", (.027,.46,.78), .20)
for mat,tint in [(amber,(1,.27,.022)),(cyan,(.02,.62,1))]:
    node=mat.node_tree.nodes.get("Principled BSDF")
    node.inputs["Emission Color"].default_value=(*tint,1)
    node.inputs["Emission Strength"].default_value=1.4







ivory=material("Acero con pátina arena",(.61,.475,.320),.58)
red=material("Rojo romano",(.39,.027,.025),.32)
cloth=material("Tejido rojo de capa",(.255,.018,.023))
leather=material("Cuero de las pteruges",(.18,.082,.041),.19)
edge=material("Acero pulido del gladius",(.49,.55,.61),.86)

def laurel(x,y,z,scale,parent=body):
    for sign in [-1,1]:
        points=[(x+sign*a*scale,y,z+b*scale) for a,b in
                [(0,-.085),(.071,-.052),(.103,.012),(.090,.081)]]
        cord("Rama de laurel",points,.004*scale,gold,parent)
        for i in range(7):
            t=i/6
            xx=x+sign*(.022+.077*math.sin(t*2.13))*scale
            zz=z+(-.074+.150*t)*scale
            for tilt in [-1,1]:
                segment("Hoja de laurel",(xx,y,zz),
                        (xx+sign*tilt*.022*scale,y,zz+.031*scale),.007*scale,
                        .002*scale,gold,parent,sides=8)

def eagle(x,y,z,scale,parent=body):
    torso=[(-.028,-.055),(-.035,0),(-.012,.044),(-.013,.070),(.013,.079),
           (.042,.071),(.024,.060),(.016,.038),(.033,.013),(.031,-.048),(0,-.074)]
    plate("Cuerpo del águila",[(u*scale,v*scale) for u,v in torso],
          .018*scale,gold,(x,y,z),parent)
    for side in [-1,1]:
        wing=[(-.003,.016),(.069,.052),(.169,.073),(.149,.037),(.109,-.003),
              (.057,-.025),(.018,-.024)]
        plate("Ala abierta del águila",[(side*u*scale,v*scale) for u,v in wing],
              .014*scale,bronze,(x,y,z+.015*scale),parent)
        for i in range(9):
            u=.030+i*.013
            segment("Pluma cincelada",(x+side*u*scale,y,z+(u*.40+.036)*scale),
                    (x+side*(u+.015)*scale,y-.007*scale,z+(u*.38-.005)*scale),
                    .0055*scale,.003*scale,gold,parent,sides=8)

def inscription(label,at,size,parent=body):
    geo=bpy.data.curves.new(label,'FONT')
    geo.body=label
    geo.align_x='CENTER'
    geo.size=size
    geo.extrude=.0007
    obj=bpy.data.objects.new(label,geo)
    scene.collection.objects.link(obj)
    obj.parent=parent
    obj.location=at
    obj.rotation_euler.x=math.pi/2
    geo.materials.append(iron)
def bordered(name,outline,at,surface=ivory,rim=red,parent=body):
    x,y,z=at
    face=1 if y>0 else -1
    plate(name+" · marco",outline,.045,rim,at,parent)
    plate(name+" · placa",[(u*.88,v*.86) for u,v in outline],.031,surface,
          (x,y+face*.021,z),parent)



loft("Bastidor del pretor",[(1.383,.184,.145,0),(1.593,.207,.176,0),
      (1.860,.299,.216,0),(2.107,.308,.194,0),(2.202,.237,.153,0)],iron,exponent=.74)
loft("Collar de capa",[(2.092,.142,.127,0),(2.147,.172,.147,0),
      (2.208,.139,.137,0)],cloth,exponent=.80)
loft("Casco romano",[(2.214,.095,.102,0),(2.311,.137,.138,0),
      (2.477,.156,.146,.013),(2.589,.132,.126,.023),(2.654,.060,.064,.033)],ivory,sides=28)
loft("Diadema de latón",[(2.456,.150,.145,0),(2.493,.163,.155,0),(2.534,.148,.142,.011)],
     gold,sides=28)
plate("Sombra del visor",[(-.129,.045),(.126,.040),(.096,-.020),
      (0,-.046),(-.095,-.020)],.050,iron,(0,-.142,2.434))
cord("Visor ámbar del comandante",[(-.101,-.173,2.455),(0,-.184,2.425),
     (.101,-.173,2.455)],.012,amber)
for side in [-1,1]:
    outline=[(side*u,v) for u,v in [(-.009,.036),(.108,.106),(.109,-.008),
             (.068,-.104),(.028,-.087),(.015,-.024)]]
    bordered("Carrillera del casco",outline,(0,-.151,2.359),ivory,bronze)
    for j in range(5):
        x=side*(.099+j*.017)
        z=2.575+j*.025
        segment("Ala de la diadema",(x,-.135,z),(x+side*.051,-.133,z+.041),
                .012,.004,gold,sides=10)
for j in range(35):
    a=math.radians(14+j*152/34)
    inner=(.251*math.cos(a),.015,2.552+.187*math.sin(a))
    outer=(.365*math.cos(a),.043,2.552+.324*math.sin(a))
    segment("Cerda radial de la cresta",inner,outer,.023,.018,red,sides=10)
cord("Nervio de la cresta",[(.255*math.cos(i*math.pi/28),-.001,
     2.550+.195*math.sin(i*math.pi/28)) for i in range(29)],.022,gold)

for side in [-1,1]:
    x=side*.445
    for j in range(3):
        z=2.00+j*.095
        loft("Canto de hombrera laminada",[(z-.049,.145,.153,0),(z,.169,.172,0),
             (z+.107,.096,.120,0)],bronze,(x,0,0),exponent=.75)
        loft("Hombrera superpuesta",[(z-.021,.145,.153,0),(z+.028,.168,.171,0),
             (z+.107,.096,.120,0)],ivory,(x,0,0),exponent=.75)
    segment("Fíbula de hombro",(side*.324,-.155,2.06),(side*.324,-.186,2.06),
            .052,.048,gold,sides=24)
    segment("Centro de fíbula",(side*.324,-.180,2.06),(side*.324,-.199,2.06),
            .034,.031,bronze,sides=18)
    loft("Placa de bíceps",[(1.72,.075,.09,0),(1.82,.11,.117,0),
          (1.985,.114,.119,0),(2.038,.082,.079,0)],ivory,(side*.492,0,0))
    segment("Eje de codo",(side*.445,0,1.665),(side*.629,0,1.665),.084,.084,steel)
    wrist=group("Muñeca derecha" if side<0 else "Muñeca izquierda",
                (side*.620,-.06,1.244))
    wrist.parent=body
    loft("Brazal en cuña",[(.051,.075,.071,0),(.123,.101,.105,0),(.281,.107,.122,0),
          (.352,.081,.084,0)],ivory,parent=wrist,exponent=.66)
    for z,width in [(.065,.078),(.285,.109)]:
        loft("Canto de cobre del brazal",[(z-.016,width,width,0),(z,width+.004,width+.008,0),
              (z+.032,width-.008,width-.012,0)],red if z<.1 else gold,parent=wrist,exponent=.79)
    loft("Palma blindada",[(-.076,.068,.049,0),(-.02,.082,.062,0),(.047,.067,.056,0)],iron,parent=wrist)
    for k in range(4):
        segment("Falange",(k*.032-.048,-.026,-.04),(k*.032-.048,-.041,-.143),
                .018,.015,steel,wrist,sides=8)
    loft("Muslera de carga",[(.883,.099,.118,0),(1.017,.149,.151,0),(1.275,.151,.155,.015),
          (1.447,.117,.121,.018)],ivory,(side*.209,0,0),exponent=.65)
    segment("Bisagra de rodilla",(side*.101,0,.866),(side*.314,0,.866),.094,.088,iron)
    loft("Greba reforzada",[(.171,.091,.119,-.024),(.307,.112,.126,0),(.597,.158,.153,.028),
         (.764,.161,.145,.016),(.839,.107,.109,0)],ivory,(side*.221,0,0),exponent=.68)
    loft("Bota pesada",[(.012,.127,.169,-.056),(.058,.151,.196,-.062),
          (.132,.126,.166,-.039),(.216,.104,.115,-.011)],iron,(side*.226,0,0),exponent=.58)
    loft("Puntera de bronce",[(.046,.139,.178,-.067),(.102,.138,.176,-.066),
          (.16,.097,.125,-.029)],steel,(side*.226,0,0),exponent=.64)
    for i in range(6):
        x=side*.226+(i-2.5)*.042
        segment("Taco de la suela",(x,-.221,.024),(x,-.118,.024),.014,.017,steel,sides=8)

    rear=.235 if args.round==2 else .211
    loft("Propulsor rectangular",[(1.66,.073,.061,0),(1.719,.103,.078,0),
         (1.964,.105,.084,0),(2.03,.068,.058,0)],iron,(side*.162,rear,0),exponent=.61)
    plate("Aro de propulsor",[(-.062,.113),(.061,.113),(.065,-.103),(-.064,-.106)],
          .032,bronze,(side*.162,rear+.072,1.843))
    plate("Canal del propulsor",[(-.047,.094),(.046,.093),(.050,-.092),(-.047,-.091)],
          .025,dark,(side*.162,rear+.098,1.843))
    for i in range(6):
        z=1.767+i*.031
        segment("Lama ámbar",(side*.162-.037,rear+.117,z),(side*.162+.038,rear+.117,z),
                .011,.011,amber)
    segment("Conducción de espalda",(side*.157,rear,1.666),(side*.212,.183,1.506),
            .035,.044,steel)


bordered("Coraza repujada",[(-.236,.133),(-.153,.171),(.153,.171),(.235,.133),
         (.213,-.074),(.105,-.138),(0,-.102),(-.101,-.138),(-.208,-.075)],
         (0,-.205,1.961),ivory,bronze)
eagle(0,-.251,2.006,.90)
laurel(0,-.248,1.905,1.05)
bordered("Placa senatorial",[(-.119,.045),(.120,.045),(.101,-.05),(-.101,-.05)],
         (0,-.201,1.783),ivory,bronze)
inscription("S·P·Q·R",(0,-.246,1.771),.043)
bordered("Panel dorsal", [(-.109,.092),(.109,.092),(.095,-.079),
         (0,-.101),(-.088,-.082)],(0,.259,1.981),iron,bronze)
laurel(0,.306,1.976,.71)
loft("Cinturón portaequipo",[(1.388,.218,.160,0),(1.411,.244,.195,0),
      (1.473,.223,.176,0)],leather,exponent=.75)
for side in [-1,0,1]:
    for j in range(2):
        x=(side*2+j-.5)*.047
        size=.038 if side else .043
        if side==0 and j==1:
            continue
        bordered("Pteruge", [(-size,.193),(size,.193),(size*.89,-.222),
                 (0,-.255),(-size*.88,-.224)],(x,-.188,1.211),leather,bronze)
        segment("Remache de pteruge",(x,-.226,1.036),(x,-.239,1.036),
                .009,.007,gold,sides=10)
for side in [-1,1]:
    inscription("SCIPIO",(side*.494,-.131,1.913),.023)
    inscription("AFRICANVS",(side*.494,-.131,1.886),.019)
    sheath=group("PUGIO · anclaje "+("derecho" if side<0 else "izquierdo"),
                 (side*.214,-.105,1.414))
    sheath.parent=body
    sheath.rotation_euler.y=-side*.28
    plate("Funda de pugio",[(-.039,.048),(.038,.048),(.027,-.412),
          (0,-.479),(-.028,-.419)],.055,leather,(0,0,0),sheath)
    segment("Puño de pugio",(0,0,.031),(0,0,.219),.023,.021,bronze,sheath)
    for z in [.009,-.081,-.393]:
        segment("Virola de funda",(0,0,z-.022),(0,0,z+.022),.037,.035,gold,sheath)

sword=group("GLADIUS · pivote derecho",(0,-.046,-.085))
sword.parent=bpy.data.objects["Muñeca derecha"]
sword.rotation_euler.y=.207
segment("Empuñadura del gladius",(0,0,-.069),(0,0,.147),.027,.027,leather,sword)
for i in range(8):
    z=.139-i*.023
    segment("Anillo del puño",(0,0,z),(0,0,z+.008),.028,.027,bronze,sword,sides=10)
plate("Guarda romana",[(-.101,.018),(.103,.018),(.090,-.027),(-.085,-.027)],
      .063,gold,(0,0,-.074),sword)
blade=[(-.062,-.100),(.060,-.100),(.052,-.734),(.034,-.913),(0,-1.053),
       (-.034,-.913),(-.052,-.734)]
plate("Canto luminoso del gladius",blade,.036,cyan,(0,0,0),sword)
plate("Canal central del gladius",[(x*.81,(z+.53)*.962-.53) for x,z in blade],
      .049,edge,(0,0,0),sword)
for face in [-1,1]:
    cord("Grabado trenzado del gladius",[(.021*math.sin(i*.91),face*.028,-.135-i*.026)
         for i in range(32)],.005,gold,sword)

shield=group("SCUTUM · pivote izquierdo",(.178,-.121,.144))
shield.parent=bpy.data.objects["Muñeca izquierda"]
shield.rotation_euler.z=-.34 if args.round==2 else -.72
outline=[(-.172,.497),(.155,.508),(.215,.431),(.206,-.415),(.150,-.507),
         (-.160,-.512),(-.217,-.428),(-.216,.425)]
def shell(name,profile,bow,y,mat):
    n=len(profile)
    vertices=[(x,y+d+bow*(x/.22)**2,z) for d in [0,.031] for x,z in profile]
    vertices.extend([(0,y,0),(0,y+.031,0)])
    faces=[(n*2,i,(i+1)%n) for i in range(n)]
    faces.extend([(n*2+1,n+(i+1)%n,n+i) for i in range(n)])
    faces.extend([(i,n+i,n+(i+1)%n,(i+1)%n) for i in range(n)])
    return mesh(name,vertices,faces,mat,(0,0,0),shield,.007)
shell("Borde de scutum",outline,.090,-.057,gold)
shell("Paño cóncavo rojo",[(u*.907,v*.957) for u,v in outline],.092,-.079,red)
plate("Base del umbo",[(-.072,.101),(.073,.101),(.071,-.103),(-.069,-.104)],
      .031,bronze,(0,-.095,0),shield)
segment("Umbo repujado",(0,-.111,0),(0,-.167,0),.061,.039,gold,shield,sides=24)
for z in [-.244,.244]:
    eagle(0,-.076,z,.69,shield)
for side in [-1,1]:
    cord("Rayo de escudo",[(side*.136,-.054,-.387),(side*.110,-.067,-.055),
         (side*.139,-.052,.023),(side*.103,-.064,.377)],.006,gold,shield)
if args.round==2:
    for x,z in outline:
        segment("Broche de scutum",(x*.93,-.052+.090*(x/.22)**2,z*.947),
                (x*.93,-.068+.090*(x/.22)**2,z*.947),.010,.008,bronze,shield,sides=10)

rack=group("PILA · arnés dorsal",(0,.268,1.880))
rack.parent=body
for side in [-1,1]:
    for i in range(3):
        x=side*(.225+i*.102)
        javelin=group("Pilum "+str(i+1)+(" D" if side<0 else " I"),(x,.016+i*.022,0))
        javelin.parent=rack
        javelin.rotation_euler.y=side*(.246+i*.073)
        z=.955-i*.074
        segment("Asta de pilum",(0,0,-.174),(0,0,z),.019,.015,leather,javelin)
        segment("Cuello de hierro",(0,0,z-.297),(0,0,z+.039),.012,.010,steel,javelin)
        for h in [.268,.391,.510]:
            segment("Virola de pilum",(0,0,h),(0,0,h+.039),.024,.024,bronze,javelin)
        plate("Punta de pilum",[(0,.182),(.028,.036),(0,-.026),(-.028,.036)],
              .026,edge,(0,0,z+.033),javelin)

def cape_point(u,v):
    x=(u-.5)*(.62+v*.71)
    y=.215+.169*v+math.sin(u*math.tau*4.5+v*.66)*(.022+.044*v)
    z=2.181-v*1.875+.067*math.cos(u*math.tau)*v**6
    return x,y,z
cols,rows=47,31
points=[cape_point(i/(cols-1),j/(rows-1)) for j in range(rows) for i in range(cols)]
faces=[]
for j in range(rows-1):
    for i in range(cols-1):
        k=j*cols+i
        faces.append((k,k+1,k+cols+1,k+cols))
cape=mesh("Capa romana plegada",points,faces,cloth,(0,0,0),body,0)
cape.modifiers.clear()
cape.modifiers.new("Espesor de la capa",'SOLIDIFY').thickness=.012
for v in [.951,.977]:
    cord("Galón inferior de la capa",[cape_point(i/38,v) for i in range(39)],.007,gold)
if args.round==2:
    loft("Soporte de la cresta",[(2.577,.034,.062,0),(2.646,.054,.071,0),
          (2.731,.064,.078,0),(2.766,.051,.067,0)],bronze,exponent=.72)
    for side in [-1,1]:
        for row in range(2):
            x=side*(.161-row*.018)
            outline=[(u*side,v) for u,v in [(-.075,.041),(.056,.089),(.096,.019),
                     (.037,-.047),(-.062,-.056)]]
            bordered("Lámina lateral de la coraza",outline,(x,-.191,1.788-row*.104),
                     ivory,bronze)
        cord("Plegado del fajín de hombro",[(side*.131,-.136,2.115),
             (side*.238,-.101,2.208),(side*.354,-.063,2.176)],.034,cloth)
        for i in range(11):
            u=.50+side*(.028+.104*math.sin(i*.18))
            v=.69-i*.013
            ax,ay,az=cape_point(u,v)
            bx,by,bz=cape_point(u+side*.026,v-.027)
            segment("Laurel de capa",(ax,ay+.015,az),(bx,by+.016,bz),
                    .010,.003,gold,sides=9)
        x=side*.221
        for face in [-1,1]:
            bordered("Rodillera angular",[(-.074,.070),(.074,.071),(.059,-.054),
                     (0,-.083),(-.063,-.056)],(x,face*.147,.759),ivory,bronze)
            bordered("Puntera articulada",[(-.110,.041),(.107,.042),(.091,-.028),
                     (-.094,-.027)],(x,face*.142,.127),ivory,iron)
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
    aim(obj,(0,0,1.49))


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
camera.data.ortho_scale=3.83
scene.render.engine='CYCLES'
scene.cycles.samples=9
scene.cycles.use_denoising=True
scene.render.resolution_x=640
scene.render.resolution_y=850
scene.render.resolution_percentage=100
scene.render.image_settings.file_format='PNG'
views={"front":(0,-7,1.49),"side":(7,0,1.49),"back":(0,7,1.49),"quarter":(4,-6,2.35)}
camera.location=Vector(views["quarter"])*.92
aim(camera,(0,0,1.33))
body.scale=(.92,.92,.92)
camera.data.ortho_scale*=.92
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(args.out/"escipion.blend"))
for name,point in views.items():
    if args.view is not None and name != args.view:
        continue
    camera.location=Vector(point)*.92
    aim(camera,(0,0,1.33))
    if args.render:
        scene.render.filepath=str(args.out / f"{name}.png")
        bpy.ops.render.render(write_still=True)
