"""Sun Wukong reference model. Blender 5.3, metres, front is -Y."""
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


body = group("SUN WUKONG · chasis")
staff = group("BASTÓN · mano derecha", (-.70, -.23, 1.16))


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


red = material("Bermellón lacado", (.43,.045,.022), .34)
rim = material("Oro de molduras", (.55,.33,.105), .57)
light_gold = material("Oro de relieves", (.74,.49,.17), .51)
iron = material("Hierro de articulaciones", (.053,.06,.063), .64)
steel = material("Acero bruñido", (.23,.25,.25), .65)
silk = material("Seda escarlata", (.32,.026,.022))
jade = material("Cordón jade", (.037,.21,.155), .16)
quill = material("Pluma bronce", (.34,.20,.091), .12)
amber = material("Emisión ámbar", (.84,.38,.038), .15)
lamp = amber.node_tree.nodes.get("Principled BSDF")
lamp.inputs["Emission Color"].default_value=(1,.36,.028,1)
lamp.inputs["Emission Strength"].default_value=1.35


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
            cord("Galón dorado",[(x+sign*w*.83,y-.009,z) for (x,y,z),w in zip(path,widths)],.006,rim)
    return obj


def spiral(x,y,z,amount,sign=1,parent=body):
    points=[]
    for i in range(13):
        t=i/12
        a=t*math.tau*1.05
        radius=amount*(1-.82*t)
        points.append((x+sign*radius*math.cos(a),y,z+radius*math.sin(a)))
    cord("Voluta de nube",points,.0045,rim,parent)


loft("Peto lacado",[(1.32,.20,.135,0),(1.44,.265,.172,0),(1.63,.32,.202,0),
     (1.81,.322,.192,.016),(1.91,.234,.127,.014)],red,exponent=.73)
loft("Abdomen segmentado",[(1.17,.192,.133,0),(1.31,.204,.156,0),(1.57,.235,.177,0)],iron)
for z in [1.31,1.39,1.48]:
    plate("Vértebra ventral", [(-.12,.044),(.12,.044),(.105,-.041),(-.082,-.041)],.035,steel,(0,-.142,z))
loft("Casco con cresta",[(1.96,.115,.11,0),(2.08,.157,.144,0),(2.21,.148,.134,0),
     (2.28,.103,.103,0),(2.31,.063,.055,0)],red)
plate("Máscara simiesca", [(-.131,.10),(-.081,.127),(0,.09),(.081,.127),(.131,.10),
     (.109,-.06),(.068,-.13),(0,-.15),(-.068,-.13),(-.109,-.06)],.057,rim,(0,-.13,2.103))
loft("Hocico de máscara", [(-.061,.041,.036,0),(-.034,.075,.045,0),
     (.025,.074,.052,0),(.059,.04,.04,0)],light_gold,(0,-.163,2.054),sides=18)
cord("Ranura de la boca",[(-.047,-.202,2.032),(0,-.214,2.037),(.047,-.202,2.032)],.004,iron)
plate("Puente de la máscara",[(-.025,-.019),(0,-.035),(.026,-.019),(.014,.036),(-.014,.036)],.035,rim,(0,-.207,2.091))
loft("Cuello de juntas",[(1.86,.119,.105,0),(2.005,.106,.100,0)],iron)
loft("Cinturón lacado",[(1.15,.229,.155,0),(1.197,.255,.172,0),(1.25,.225,.16,0)],red)
plate("Hebilla de máscara", [(-.088,.096),(-.111,.037),(-.055,-.056),(0,-.089),
      (.055,-.056),(.111,.037),(.088,.096)],.055,rim,(0,-.191,1.183))
cloth_panel("Faldón frontal",[(0,-.192,1.16),(0,-.226,1.03),(0,-.239,.84),(0,-.25,.72)],
            [.079,.095,.093,.006],silk,True)
cloth_panel("Faldón posterior",[(0,.19,1.16),(0,.23,1.01),(0,.25,.82),(0,.26,.70)],
            [.082,.104,.102,.01],silk,True)
for side in (-1,1):
    shoulder = side*(.398 if args.round==2 else .418)
    plate("Ceja de oro",[(0,0),(side*.119,.043),(side*.111,.011),(side*.028,-.016)],
          .025,light_gold,(0,-.166,2.218))
    plate("Visor en guardia",[(side*.022,0),(side*.091,.026),(side*.078,.004),(side*.035,-.012)],
          .009,amber,(0,-.186,2.168))
    spiral(side*.046,-.158,2.205,.026,side)
    segment("Aleta del casco",(side*.151,-.006,2.106),(side*.205,.038,2.287),.031,.004,rim)
    segment("Alojamiento de pluma",(side*.084,-.01,2.25),(side*.10,-.006,2.36),.021,.019,rim)

    plume_spread = .46 if args.round==2 else .39
    curve = [(side*.10,0,2.34),(side*.156,.019,2.49),
             (side*.256,.045,2.565),(side*.351,.07,2.49),(side*plume_spread,.08,2.24)]
    cord("Raquis arqueado",curve,.011,quill)
    # Hojas de pluma encadenadas a ambos lados del raquis.
    for section in range(len(curve)-1):
        a,b=Vector(curve[section]),Vector(curve[section+1])
        for n in range(5):
            t=(n+.1)/5
            p=a.lerp(b,t)
            tangent=(b-a).normalized()
            normal=Vector((-tangent.z,0,tangent.x))
            width=.047*(1-.15*section)*(1-.38*t)
            for sign in [-1,1]:
                end=p+normal*sign*width+tangent*.060
                blade=[(0,0),((end-p).x,(end-p).z),((end-p).x*.65+tangent.x*.037,(end-p).z*.65+tangent.z*.037)]
                plate("Barba de pluma",blade,.005,red if section==0 and n<3 else (quill if (n+sign)%2 else rim),p)
    cloth_panel("Cinta de la hombrera",
                [(side*.10,.15,2.07),(side*.34,.16,2.19),(side*.57,.074,2.12),
                 (side*.54,-.019,1.94),(side*.58,.057,1.60),(side*.78,.09,1.48),(side*.86,.14,1.34)],
                [.022,.044,.051,.052,.044,.04,.006],silk)
    loft("Hombrera de lacas",[(1.62,.123,.13,0),(1.71,.155,.16,0),(1.84,.145,.17,0),
         (1.95,.084,.101,.025)],red,(shoulder,0,0),exponent=.75)
    loft("Remate de hombrera",[(1.62,.126,.136,0),(1.66,.14,.152,0),(1.70,.146,.157,0)],
         rim,(shoulder,0,0))
    # Máscara zoomorfa formada por frente, ojos, hocico y mandíbula.
    loft("Testa de guardián",[(1.76,.112,.063,0),(1.80,.145,.083,0),(1.90,.138,.093,0),
         (1.968,.065,.071,.008)],rim,(shoulder,-.116,0))
    loft("Hocico de guardián",[(1.76,.073,.039,0),(1.795,.098,.051,0),(1.824,.081,.046,0)],
         light_gold,(shoulder,-.188,0))
    for eye in [-1,1]:
        segment("Ojo del guardián",(shoulder+eye*.061,-.194,1.866),
                (shoulder+eye*.088,-.177,1.88),.013,.009,amber)
    spiral(shoulder,-.202,1.914,.046,side)
    segment("Eje de hombro",(shoulder,-.135,1.727),(shoulder,.15,1.727),.066,.064,iron)
    loft("Brazo",[(1.44,.066,.071,0),(1.55,.086,.091,0),(1.69,.086,.092,0)],red,(side*.423,0,0))
    segment("Pivote de codo",(side*.368,0,1.44),(side*.52,0,1.44),.071,.068,iron)
    hand_x = -.64 if side<0 else .535
    fore_x = -.54 if side<0 else .49
    segment("Núcleo de antebrazo",(side*.453,0,1.438),(hand_x,-.128 if side<0 else -.035,1.19),.076,.061,red)
    plate("Guardabrazo dorado",[(-.047,.12),(.068,.126),(.067,-.086),(.026,-.108),(-.051,-.077)],.04,rim,(fore_x,-.101,1.31))
    segment("Muñeca",(hand_x,-.12 if side<0 else -.04,1.22),(hand_x,-.15 if side<0 else -.046,1.13),.055,.051,iron)
    for n in range(4):
        z=1.11+n*.027
        x= -.655 if side<0 else .552+n*.006
        y= -.238 if side<0 else -.06
        segment("Falange articulada",(x+.034,y,z),(x-.066 if side<0 else x+.027,y-.012,z-.012),.016,.014,iron)
    # Flancos de la cadera y faldón de placas móviles.
    cloth_panel("Tapeta lateral",[(side*.153,-.048,1.19),(side*.229,-.082,1.09),
                  (side*.302,-.091,.91),(side*.329,-.078,.76),(side*.307,-.054,.69)],
                  [.077,.101,.112,.118,.007],silk,True)
    cloth_panel("Cinta larga posterior",[(side*.22,.227,1.64),(side*.30,.26,1.33),
                  (side*.48,.20,1.04),(side*.70,.15,.84),(side*.744,.23,.67)],
                  [.019,.032,.043,.057,.005],silk)
    cord("Faja verde",[(side*.084,-.205,1.18),(side*.20,-.203,1.101),
         (side*.318,-.161,1.026)], .018,jade)
    loft("Muslera curva",[(.73,.09,.103,0),(.88,.128,.135,0),(1.07,.131,.131,.012),
         (1.199,.10,.093,.012)],red,(side*.178,0,0),exponent=.72)
    segment("Rodamiento de rodilla",(side*.091,0,.755),(side*.262,0,.755),.077,.075,iron)
    plate("Rodillera dorada",[(-.072,.06),(-.053,.107),(.061,.101),(.08,.035),(.047,-.072),
          (-.042,-.082)],.038,rim,(side*.178,-.113,.75))
    loft("Greba en cuña",[(.14,.096,.115,-.02),(.27,.111,.128,-.008),(.50,.138,.15,.01),
         (.64,.108,.128,0),(.71,.077,.097,0)],red,(side*.183,0,0),exponent=.78)
    segment("Pistón trasero",(side*.178,.103,.18),(side*.178,.126,.608),.029,.031,steel)
    for ring in range(8):
        z=.22+ring*.044
        loft("Fuelle de pantorrilla",[(z,.041,.035,0),(z+.013,.051,.042,0),(z+.027,.039,.035,0)],
             iron,(side*.178,.135,0),sides=13)
    loft("Bota segmentada",[(.014,.119,.159,-.05),(.056,.129,.166,-.055),(.121,.112,.154,-.045),
         (.198,.092,.107,-.012)],iron,(side*.184,0,0),exponent=.7)
    loft("Puntera lacada",[(.065,.101,.139,-.061),(.115,.106,.141,-.067),(.156,.09,.129,-.036)],
         red,(side*.184,0,0),exponent=.73)
    plate("Banda dorada del tobillo",[(-.107,.029),(.094,.029),(.107,-.022),(-.108,-.024)],.037,
          rim,(side*.184,-.118,.182))
    for n in range(4):
        segment("Taco de la suela",(side*.184+(n-1.5)*.048,-.209,.027),
                (side*.184+(n-1.5)*.048,-.127,.032),.014,.018,steel)
    # Dos toberas de espalda con rejilla cálida.
    rear_y=.229 if args.round==2 else .21
    loft("Módulo de propulsión",[(1.49,.071,.058,0),(1.55,.102,.083,0),(1.79,.106,.086,0),
         (1.85,.075,.064,0)],iron,(side*.162,rear_y,0),exponent=.65)
    for i in range(4):
        segment("Ranura de propulsor",(side*.162-.046,rear_y+.087,1.58+i*.056),
                (side*.162+.046,rear_y+.087,1.58+i*.056),.012,.012,amber)
    segment("Tobera cardánica",(side*.177,.22,1.53),(side*.243,.282,1.36),.059,.077,steel)
    spiral(side*.152,-.218,1.764,.060,side)
    spiral(side*.192,-.208,1.685,.045,-side)
    for y in [-.176,.181]:
        spiral(side*.049,y, .85,.027,side)

loft("Columna de mochila",[(1.32,.10,.042,0),(1.45,.122,.069,0),(1.78,.103,.069,0),
     (1.91,.067,.052,0)],steel,(0,.22,0),exponent=.6)
plate("Placa dorsal de nube",[(-.084,.037),(-.053,.063),(.061,.06),(.092,.018),
    (.05,-.054),(-.05,-.05)],.04,red,(0,.286,1.806))
spiral(0,.313,1.82,.032,1)

loft("Asta lacada telescópica",[(-1.14,.031,.031,0),(-1.02,.034,.034,0),
     (1.22,.033,.033,0),(1.39,.033,.033,0)],red,parent=staff,sides=24)
for end in [-1,1]:
    z=1.24 if end>0 else -1.0
    loft("Casquillo terminal",[(z-.17,.041,.041,0),(z-.144,.046,.046,0),
        (z+.142,.045,.045,0),(z+.17,.039,.039,0)],rim,parent=staff,sides=28)
    for dz in [-.15,-.098,.084,.14]:
        center=z+dz
        loft("Virola de oro",[(center-.012,.043,.043,0),(center,.052,.052,0),
             (center+.014,.046,.046,0)],light_gold,parent=staff,sides=28)
    cord("Repujado de virola",[(.046*math.cos(i*.18),.046*math.sin(i*.18),z-.086+i*.0032)
          for i in range(62)],.0038,light_gold,staff)
    joint=z-.27*end
    loft("Junta telescópica",[(joint-.052,.035,.035,0),(joint-.025,.042,.042,0),
         (joint+.035,.042,.042,0),(joint+.052,.035,.035,0)],iron,parent=staff)
if args.round == 2:
    grill = [(-.067,.035),(.055,.049),(.072,.021),(.052,-.043),(-.072,-.052)]
    for side in [-1,1]:
        # Capas de la admisión, con el interior retrasado respecto del marco.
        cx=side*.188
        face=[(side*x,z) for x,z in grill]
        plate("Marco de admisión",face,.032,rim,(cx,-.187,1.607))
        plate("Hueco de admisión",[(x*.78,z*.72) for x,z in face],.027,iron,(cx,-.208,1.607))
        for row in range(3):
            z=1.586+row*.021
            cord("Lama dorada",[(cx-.043,-.224,z-.007*side),(cx+.044,-.222,z+.007*side)],.004,light_gold)
        cord("Galón de pecho",[(side*.285,-.139,1.775),(side*.248,-.167,1.726),
             (side*.129,-.217,1.69),(side*.007,-.224,1.713)],.008,rim)
        # Filas de placas con solape en el exterior de cada tapeta.
        for row in range(5):
            for col in range(3):
                x=side*(.188+row*.024)+(col-1)*.044
                z=1.086-row*.055-(col%2)*.012
                leaf=[(-.023,.029),(.023,.029),(.025,-.003),(.012,-.024),(-.013,-.024),(-.024,-.002)]
                plate("Escama lacada",leaf,.015,red if row%2 else silk,(x,-.127+row*.004,z))
        for row in range(3):
            x=side*(.397+row*.028)
            plate("Lámina de hombrera",[(-.039,.035),(.039,.035),(.043,-.006),
                  (.021,-.036),(-.024,-.026)],.019,silk,(x,-.165,1.755-row*.044))
        # Pómulo, mandíbula y arco de ceja en planos separados.
        plate("Pómulo tallado",[(side*.058,.019),(side*.115,.057),(side*.095,-.031),
              (side*.056,-.052)],.025,light_gold,(0,-.166,2.113))
        cord("Cresta de ceja",[(side*.018,-.18,2.212),(side*.061,-.19,2.229),
             (side*.118,-.162,2.244)],.009,rim)
        cord("Borde de mandíbula",[(side*.10,-.158,2.062),(side*.071,-.173,2.013),
             (side*.029,-.16,1.982)],.011,red)
        spiral(side*.075,-.269,.835,.048,side)
        spiral(side*.162,.325,1.797,.018,side)
    plate("Nudo dorado del peto",[(-.086,.027),(-.057,.048),(0,.032),(.057,.048),
          (.086,.027),(.045,-.026),(0,-.065),(-.045,-.026)],.034,rim,(0,-.218,1.777))
    for z in [-.94,1.24]:
        for turn in range(3):
            arc=[]
            for i in range(21):
                t=i/20
                angle=t*math.tau
                arc.append((.049*math.cos(angle),.049*math.sin(angle),
                            z+turn*.043-.06+.016*math.sin(angle*2+turn)))
            cord("Nube de oro en el bastón",arc,.0038,light_gold,staff)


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
camera.data.ortho_scale=3.18
scene.render.engine='CYCLES'
scene.cycles.samples=12
scene.cycles.use_denoising=True
scene.render.resolution_x=640
scene.render.resolution_y=850
scene.render.resolution_percentage=100
scene.render.image_settings.file_format='PNG'
views={"front":(0,-7,1.42),"side":(7,0,1.42),"back":(0,7,1.42),"quarter":(4,-6,2.1)}
camera.location=views["quarter"]
aim(camera,(0,0,1.42))
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(args.out/"sun_wukong.blend"))
for name,point in views.items():
    if args.view is not None and name != args.view:
        continue
    camera.location=point
    aim(camera,(0,0,1.42))
    if args.render:
        scene.render.filepath=str(args.out / f"{name}.png")
        bpy.ops.render.render(write_still=True)
