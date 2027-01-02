"""Leonidas reference model. Blender 5.3, metres, front is -Y."""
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


body = group("LEÓNIDAS · chasis")
staff = group("LANZA · mano izquierda", (.73, -.17, 1.39))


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


shield = group("ESCUDO · brazo derecho", (-.765, -.24, 1.48))

bronze = material("Bronce forjado", (.43,.24,.094), .58)
rim = material("Aristas pulidas", (.59,.375,.141), .63)
iron = material("Hierro ennegrecido", (.052,.051,.047), .68)
steel = material("Acero bruñido", (.35,.37,.38), .76)
hide = material("Cuero de campaña", (.17,.077,.033))
cloth = material("Lana carmesí", (.29,.026,.024))
shade = material("Forro rojo oscuro", (.13,.014,.018))
ink = material("Lambda rojo", (.47,.051,.027), .14)
gold = material("Bordado de laurel", (.64,.37,.11), .32)
ember = material("Conductores de ámbar", (.92,.17,.035), .22)
light=ember.node_tree.nodes.get("Principled BSDF")
light.inputs["Emission Color"].default_value=(1,.12,.012,1)
light.inputs["Emission Strength"].default_value=1.65

loft("Torso de coraza",[(1.36,.219,.138,0),(1.51,.268,.17,.004),(1.74,.358,.208,-.012),
     (1.952,.361,.226,0),(2.102,.266,.179,.019),(2.155,.193,.146,.028)],bronze,exponent=.75)
loft("Núcleo flexible abdominal",[(1.31,.192,.13,0),(1.48,.211,.147,0),(1.72,.249,.172,0)],iron)
for z,w,y in [(1.47,.122,-.149),(1.58,.141,-.159),(1.69,.161,-.188)]:
    plate("Lámina abdominal", [(-w,.039),(-w*.72,.072),(w*.72,.072),(w,.039),
          (w*.72,-.041),(0,-.061),(-w*.72,-.041)],.044,bronze,(0,y,z))
loft("Collar mecánico",[(2.02,.141,.138,0),(2.22,.125,.111,0)],iron)
loft("Casco de bronce",[(2.153,.105,.125,0),(2.264,.155,.154,0),(2.421,.160,.153,0),
     (2.514,.13,.127,0),(2.561,.083,.093,0),(2.58,.028,.044,0)],bronze,sides=24)
plate("Máscara interior", [(-.106,.123),(-.116,.021),(-.077,-.10),(0,-.152),
     (.077,-.10),(.116,.021),(.106,.123)],.044,iron,(0,-.138,2.34))
for side in [-1,1]:
    shape=[(side*.013,.155),(side*.078,.135),(side*.133,.084),(side*.126,-.025),
           (side*.074,-.151),(side*.036,-.178),(side*.041,-.035),(side*.029,.042)]
    plate("Mejillera biselada",shape,.036,bronze,(0,-.158,2.329))
    cord("Visor de ascuas",[(side*.022,-.187,2.355),(side*.065,-.191,2.376),
         (side*.112,-.181,2.397)],.012,ember)
    segment("Eje auricular",(side*.137,.008,2.338),(side*.176,.008,2.338),.059,.049,rim)
    cord("Nervio del casco",[(side*.037,-.158,2.479),(side*.112,-.102,2.465),
         (side*.159,-.038,2.431)],.006,rim)
plate("Puente nasal",[(-.028,.10),(0,.134),(.027,.10),(.016,-.045),(0,-.061),(-.016,-.045)],
      .037,rim,(0,-.174,2.388))
loft("Soporte del penacho",[(2.537,.047,.103,0),(2.596,.060,.136,.027)],bronze)
# Penacho longitudinal en abanico, estrecho de frente.
for i in range(23):
    t=i/22
    y=-.139+.331*t
    z=2.64+.142*math.sin(math.pi*t)**.82
    for j in [-1,0,1]:
        segment("Fibra del penacho",(j*.019,y*.72,2.574+.014*math.sin(math.pi*t)),
                (j*.038,y,z+.009*(j%2)),.014,.009,cloth if j!=0 else ink,sides=8)

for side in [-1,1]:
    cx=side*(.426 if args.round==2 else .409)
    chest=[(-.141,.082),(-.080,.113),(.078,.099),(.146,.023),(.120,-.058),
         (.017,-.094),(-.112,-.066)]
    plate("Petral superpuesto",[(side*x,z) for x,z in chest],.042,bronze,(side*.15,-.20,1.894))
    cord("Junta del petral",[(side*.03,-.226,1.825),(side*.175,-.23,1.802),
         (side*.272,-.206,1.848)],.005,rim)
    loft("Hombrera curva",[(1.793,.146,.14,.008),(1.842,.165,.176,0),(1.955,.168,.178,0),
         (2.065,.12,.136,0),(2.155,.053,.072,0)],bronze,(cx,0,0),exponent=.83)
    for z,w in [(1.743,.162),(1.809,.173)]:
        loft("Lámina escalonada",[(z,w*.95,.135,0),(z+.023,w,.159,0),
            (z+.064,w*.9,.149,0)],rim,(cx,0,0),exponent=.76)
    segment("Eje de hombro",(cx,-.182,1.824),(cx,.166,1.824),.064,.066,iron)
    segment("Casquillo frontal",(cx,-.180,1.824),(cx,-.217,1.824),.053,.051,rim)
    loft("Placa del brazo",[(1.47,.071,.073,0),(1.54,.103,.105,0),(1.74,.092,.103,0)],bronze,(side*.466,0,0))
    a=Vector((side*.491,-.005,1.458))
    b=Vector((-.625,-.092,1.228) if side<0 else (.694,-.162,1.39))
    segment("Mecanismo de codo",a+Vector((-.077,0,0)),a+Vector((.079,0,0)),.074,.072,iron)
    segment("Guardabrazo",a.lerp(b,.13),a.lerp(b,.80),.086,.068,bronze)
    segment("Borde de muñeca",a.lerp(b,.72),b,.065,.049,rim)
    for finger in range(4):
        z=b.z+.030-finger*.022
        segment("Falange blindada",(b.x-.036,b.y-.035,z),(b.x+.063,b.y-.039,z-.008),.014,.013,bronze)
    loft("Muslera de cuña",[(.75,.104,.118,0),(.88,.143,.145,0),(1.119,.143,.154,.008),
         (1.324,.109,.122,.012)],bronze,(side*.196,0,0),exponent=.68)
    segment("Bisagra de rodilla",(side*.098,0,.743),(side*.301,0,.743),.086,.081,iron)
    plate("Cara de rodilla",[(-.078,.093),(.075,.093),(.096,.038),(.066,-.087),
          (0,-.112),(-.067,-.082)],.044,bronze,(side*.197,-.131,.76))
    loft("Greba de perfiles tensados",[(.158,.09,.109,-.021),(.29,.104,.123,-.004),
          (.53,.133,.141,.02),(.664,.132,.124,.006),(.724,.095,.1,0)],
          bronze,(side*.206,0,0),exponent=.75)
    cord("Nervio de greba",[(side*.271,-.101,.617),(side*.268,-.121,.501),
          (side*.247,-.096,.342),(side*.248,-.129,.195)],.009,rim)
    plate("Indicador de pierna",[(-.021,-.026),(.018,-.023),(.017,.025),(-.018,.027)],
          .011,ember,(side*.217,-.126,.561))
    loft("Bota de puntera angular",[(.012,.127,.177,-.057),(.058,.132,.183,-.065),
          (.131,.114,.155,-.048),(.214,.092,.103,0)],iron,(side*.207,0,0),exponent=.54)
    loft("Puntera forjada",[(.058,.119,.159,-.067),(.109,.116,.162,-.066),(.155,.085,.126,-.046)],
          bronze,(side*.207,0,0),exponent=.64)
    for n in range(5):
        x=side*.207+(.049*(n-2))
        segment("Taco de suela",(x,-.229,.025),(x,-.13,.025),.012,.021,iron)
    # Los propulsores quedan fuera del pliegue alto del manto.
    loft("Propulsor dorsal",[(1.744,.073,.055,0),(1.811,.093,.076,0),(2.017,.094,.074,0),
         (2.059,.067,.060,0)],iron,(side*.163,.235,0),exponent=.64)
    for n in range(5):
        segment("Rejilla encendida",(side*.163-.045,.312,1.82+n*.035),
                (side*.163+.045,.312,1.82+n*.035),.010,.01,ember)
    for z,y in [(1.397,-.142),(1.476,-.154),(1.572,-.169)]:
        segment("Actuador lateral",(side*.207,y,z-.064),(side*.241,y+.018,z+.05),.020,.025,iron)
    segment("Broche del manto",(side*.232,-.225,2.035),(side*.232,-.26,2.035),.045,.047,rim)

loft("Marco dorsal central",[(1.728,.092,.043,0),(1.834,.131,.064,0),(2.018,.122,.059,0),
     (2.086,.082,.051,0)],bronze,(0,.236,0),exponent=.67)
loft("Cinturón",[(1.247,.235,.157,0),(1.282,.257,.181,0),(1.348,.239,.17,0)],hide,exponent=.7)
plate("Hebilla de bronce",[(-.069,.048),(.067,.048),(.058,-.036),(0,-.055),(-.058,-.036)],.048,rim,(0,-.183,1.302))
for j in range(7):
    x=(j-3)*.075
    z=1.176+.024*abs(j-3)
    shape=[(-.028,.145),(.028,.145),(.026,-.111),(0,-.16),(-.026,-.114)]
    for face_y in [-.184+abs(x)*.12,.167-abs(x)*.05]:
        plate("Pteruges de cuero",shape,.031,hide,(x,face_y,z))
        cord("Galón de faldón",[(x-.026,face_y-.02,z-.111),(x,face_y-.021,z-.157),
             (x+.026,face_y-.02,z-.111)],.007,rim)
        segment("Remache inferior",(x,face_y-.013,z-.103),(x,face_y-.027,z-.104),.010,.009,rim,sides=10)

# Capa heroica. Menos ancho al anclar, más longitud y vuelo en el borde libre.
def cape_point(u,t, offset=0):
    flare=.378+.241*t
    swing=(.26 if args.round==2 else .17)*t*t
    x=.09+swing+u*flare
    y=.135+.28*math.sin(t*math.pi*.65)+.044*math.sin(u*14+t*6)*math.sin(t*math.pi*.8)
    y-=.10*abs(u)*t
    z=2.11 + .065*u - t*(1.43+.20*u) + .085*math.cos(u*21)*t**8
    return (x,y+offset,z)


def build_cape():
    cols, rows=51, 24
    verts=[cape_point(-1+2*i/(cols-1),j/(rows-1)) for j in range(rows) for i in range(cols)]
    faces=[]
    for j in range(rows-1):
        for i in range(cols-1):
            # Dos roturas estrechas sólo en el último tramo del faldón.
            if j>=rows-3 and i in (7,8,39) and args.round==2:
                continue
            a=j*cols+i
            faces.append((a,a+1,a+1+cols,a+cols))
    obj=mesh("Capa carmesí · paño largo",verts,faces,cloth,(0,0,0),body,0)
    obj.modifiers.clear()
    obj.data.materials.append(shade)
    mod=obj.modifiers.new("Espesor y forro",'SOLIDIFY')
    mod.thickness=.012
    mod.material_offset=1
    for u in [-.97,.97]:
        cord("Ribete lateral del manto",[cape_point(u,j/30,.009) for j in range(31)],.009,gold)
    for t in [.876,.907]:
        cord("Doble ribete inferior",[cape_point(-.96+1.92*i/50,t,.011) for i in range(51)],.006,gold)
    for i in range(20):
        u=-.93+.092*i
        path=[(u,.878),(u+.062,.878),(u+.062,.905),(u+.015,.905),(u+.015,.890),(u+.045,.890)]
        cord("Greca bordada",[cape_point(a,b,.014) for a,b in path],.0039,gold)
    # El emblema sigue la superficie de la tela y se lee en la espalda.
    for side in [-1,1]:
        cord("Lambda bordada",[cape_point(side*(.27*(1-t)),.73-.21*t,.015)
             for t in [i/18 for i in range(19)]],.012,gold)
        for i in range(9):
            u=side*(.34+.020*i)
            t=.77-.025*i
            a=Vector(cape_point(u,t,.011))
            b=Vector(cape_point(u+side*.068,t-.026,.012))
            mid=(a+b)*.5
            leaf_width=Vector((.007,0,.009))
            mesh("Hoja bordada",[a,mid+leaf_width,b,mid-leaf_width],[(0,1,2,3)],gold,(0,0,0),body,0)


build_cape()
for j in range(4):
    cord("Pliegue del cuello",[(.32,-.09,2.071+j*.018),(.18,-.168,2.032+j*.021),
         (0,-.234,1.974+j*.024),(-.152,-.19,1.998+j*.025),(-.31,-.041,2.073+j*.021)],
         .025 if j<2 else .019,cloth)
for j in range(3):
    cord("Paño recogido al hombro",[(.12,.225,2.068+j*.017),(.27,.199,2.099+j*.018),
         (.349,.103,2.092+j*.024),(.309,-.093,2.027+j*.025)],.022,cloth)

# Escudo convexo en bronce, con borde alto y lambda en la cara frontal.
shield.rotation_euler.z=math.radians(-38 if args.round==2 else -26)
disc=loft("Plato convexo",[(-.044,.228,.327,0),(-.022,.363,.521,0),(.014,.383,.552,0),
     (.054,.377,.543,0),(.087,.309,.451,0),(.104,.112,.17,0)],bronze,parent=shield,sides=64)
disc.rotation_euler.x=math.pi*.5
ring=loft("Aro del escudo",[(.013,.381,.552,0),(.024,.392,.561,0),(.051,.394,.562,0),(.068,.370,.538,0)],
          rim,parent=shield,sides=64)
ring.rotation_euler.x=math.pi*.5
for side in [-1,1]:
    cord("Lambda de escudo",[(side*.166,-.087,-.215),(side*.115,-.105,-.02),
         (side*.054,-.111,.178),(0,-.113,.286)],.021,ink,shield)
    cord("Filete de lambda",[(side*.181,-.085,-.213),(side*.128,-.103,-.018),
         (side*.064,-.109,.18),(0,-.116,.296)],.004,gold,shield)
    segment("Asa trasera",(side*.10,.067,-.12),(side*.10,.067,.12),.023,.023,hide,shield)
for i in range(20):
    a=math.tau*i/20
    x,z=.373*math.cos(a),.535*math.sin(a)
    segment("Remache del escudo",(x,-.045,z),(x,-.079,z),.012,.012,rim,shield,sides=10)

loft("Asta de la lanza",[(-1.29,.024,.024,0),(-.88,.025,.025,0),(.89,.03,.03,0),
     (1.13,.028,.028,0)],bronze,parent=staff,sides=18)
for z in [-1.27,-1.16,-.17,.24,.83,.95,1.06]:
    loft("Virola de lanza",[(z-.019,.031,.031,0),(z,.043,.043,0),
         (z+.021,.033,.033,0)],rim,parent=staff,sides=20)
loft("Agarre envuelto",[(-.27,.036,.036,0),(.22,.037,.037,0)],hide,parent=staff)
for row in range(9):
    z=-.253+row*.053
    cord("Costura del agarre",[(.038*math.cos(i*math.tau/14),.038*math.sin(i*math.tau/14),
         z+.054*i/14) for i in range(15)],.0029,iron,staff)
plate("Punta de lanza",[(-.033,-.083),(-.07,.002),(-.043,.158),(0,.318),(.035,.148),
      (.053,-.004),(.025,-.075)],.034,steel,(0,0,1.129),staff)
plate("Nervio de punta",[(-.012,-.052),(-.02,.008),(0,.267),(.015,.02),(.011,-.04)],
      .042,rim,(0,0,1.129),staff)
plate("Canal ámbar de la lanza",[(-.011,-.038),(.011,-.038),(.012,.054),(0,.08),(-.011,.047)],
      .018,ember,(0,-.031,1.05),staff)
segment("Regatón",(0,0,-1.273),(0,0,-1.383),.036,.005,rim,staff,10)
staff.rotation_euler.y=math.radians(5 if args.round==2 else 2)
if args.round==2:
    loft("Cuerpo del penacho",[(2.57,.04,.092,0),(2.64,.049,.134,.015),
         (2.70,.047,.157,.019),(2.736,.038,.122,.021),(2.753,.024,.099,.021)],
         cloth,exponent=.77)
    for side in [-1,1]:
        cord("Veta grabada del petral",[(side*.079,-.226,1.962),(side*.151,-.235,1.998),
             (side*.235,-.215,1.946)],.004,iron)
        cord("Canal de hombrera",[(side*.32,-.12,1.995),(side*.426,-.161,1.984),
             (side*.535,-.119,1.957)],.009,ember)
        for k in range(3):
            z=1.735-k*.10
            plate("Inserto del flanco",[(0,-.023),(side*.086,-.04),(side*.102,.016),
                  (side*.021,.043)],.029,rim,(side*.166,-.155,z))
        plate("Inserto pulido de greba",[(-.055,.095),(.052,.095),(.058,.029),(.028,-.13),
               (-.034,-.124),(-.056,.015)],.037,rim,(side*.204,-.105,.381))
        plate("Banda de tobillo",[(-.098,.038),(.101,.038),(.114,-.001),(.082,-.047),
              (-.083,-.044),(-.118,0)],.032,bronze,(side*.209,-.14,.167))
        for i in range(6):
            angle=.44+i*.20
            x=side*.350*math.sin(angle)
            z=-.47+.235*(1-math.cos(angle))
            a=Vector((x,-.105,z))
            b=Vector((x+side*.051,-.110,z+.06))
            mid=(a+b)*.5
            tang=Vector((.009,0,.008))
            mesh("Laurel del escudo",[a,mid+tang,b,mid-tang],[(0,1,2,3)],gold,(0,0,0),shield,0)
    for i in range(5):
        a=(i-2)*.084
        cord("Costura del cuello",[(a,-.25,2.024),(a+.029,-.251,2.013)],.0038,bronze)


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
camera.data.ortho_scale=3.54
scene.render.engine='CYCLES'
scene.cycles.samples=9
scene.cycles.use_denoising=True
scene.render.resolution_x=640
scene.render.resolution_y=850
scene.render.resolution_percentage=100
scene.render.image_settings.file_format='PNG'
views={"front":(0,-7,1.42),"side":(7,0,1.42),"back":(0,7,1.42),"quarter":(4,-6,2.1)}
camera.location=views["quarter"]
aim(camera,(0,0,1.42))
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(args.out/"leonidas.blend"))
for name,point in views.items():
    if args.view is not None and name != args.view:
        continue
    camera.location=point
    aim(camera,(0,0,1.42))
    if args.render:
        scene.render.filepath=str(args.out / f"{name}.png")
        bpy.ops.render.render(write_still=True)
