"""Ragnar concept blockout. Blender 5.3, metres, front is -Y."""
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
parser.add_argument("--detail", action="store_true")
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


steel = material("Acero pavonado", (.13, .17, .21), .55)
iron = material("Hierro de juntas", (.048, .055, .061), .64)
edge = material("Filo pulido", (.49, .53, .55), .72)
gold = material("Latón de bordes", (.50, .31, .12), .56)
hide = material("Manto · piel oscura", (.22, .16, .11))
wool = material("Mechones claros", (.42, .33, .23))
leather = material("Cuero curtido", (.27, .13, .065))
oak = material("Tablones de roble", (.36, .20, .098))
teal = material("Visor glacial", (.07, .51, .74), .28)
optic = teal.node_tree.nodes.get("Principled BSDF")
optic.inputs["Emission Color"].default_value = (.04, .43, 1, 1)
optic.inputs["Emission Strength"].default_value = 1.35


def group(name, position=(0, 0, 0)):
    item = bpy.data.objects.new(name, None)
    scene.collection.objects.link(item)
    item.location = position
    return item


body = group("RAGNAR · cuerpo")
axe = group("HACHA · mano derecha", (-.64, -.09, 1.24))
shield = group("ESCUDO · brazo izquierdo", (.75, -.24 if args.round == 2 else -.115, 1.40))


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


wide = .445 if args.round == 2 else .418
loft("Peto de perfiles curvos",[(1.50,.28,.17,0),(1.63,.33,.21,0),
     (1.81,.40,.247,-.018),(2.01,wide,.247,-.014),(2.15,.35,.195,.006),
     (2.23,.20,.14,.015)],steel,exponent=.78)
loft("Abdomen articulado",[(1.42,.24,.15,0),(1.48,.27,.19,0),(1.70,.30,.19,0)],iron)
loft("Cinturón portante",[(1.41,.315,.209,0),(1.45,.328,.221,0),(1.53,.314,.209,0)],leather)
loft("Cuello",[(2.14,.145,.135,0),(2.36,.126,.116,0)],iron)
loft("Casco abovedado",[(2.28,.115,.125,0),(2.35,.165,.145,0),(2.53,.17,.145,0),
     (2.62,.136,.118,0),(2.675,.075,.071,0),(2.69,.025,.028,0)],steel)
loft("Banda del casco",[(2.51,.169,.147,0),(2.56,.172,.15,0),(2.58,.163,.14,0)],gold)
plate("Protector nasal", [(-.024,.11),(.024,.11),(.021,-.065),(0,-.092),(-.022,-.065)], .045,gold,(0,-.148,2.48))
for side in [-1,1]:
    plate("Visor",[(side*.026,0),(side*.125,.027),(side*.105,-.011),(side*.038,-.018)],.017,teal,(0,-.137,2.473))
    plate("Protección de mejilla",[(side*.036,0),(side*.138,.025),(side*.125,-.115),(side*.069,-.145)],.065,iron,(0,-.09,2.435))
    mantle_x = side * (.305 if args.round == 2 else .28)
    for y in [-.19,.155]:
        loft("Manto de piel",[(1.83,.089,.10,0),(1.96,.176,.125,0),
             (2.13,.205,.148,0),(2.27,.152,.119,0),(2.32,.077,.07,0)],
             hide,(mantle_x,y,0),sides=16)
        for i in range(5):
            x = mantle_x + (i-2)*.049
            segment("Mechón del manto",(x,y*1.51,2.18),(x+side*.053,y*1.51,1.88+.033*abs(i-2)),
                    .036,.008,wool if i%2 else hide)
    segment("Broche de latón",(side*.305,-.335,2.07),(side*.305,-.377,2.07),.058,.057,gold)
    # Hombreras abovedadas con capas inferiores y eje central visible.
    x=side*.55
    loft("Hombrera abovedada",[(1.94,.159,.185,.012),(2.002,.189,.21,0),
         (2.105,.179,.202,0),(2.195,.129,.159,0),(2.24,.067,.091,0)],steel,(x,0,0),exponent=.91)
    for i in range(2):
        z=1.91-i*.074
        loft("Lámina de hombrera",[(z,.13,.145,0),(z+.023,.161,.173,0),
             (z+.041,.155,.163,0)],gold if i==0 else steel,(x+side*i*.016,0,0))
    segment("Pivote de hombro",(x,-.214,1.94),(x,.192,1.94),.078,.078,iron)
    loft("Brazo blindado",[(1.62,.086,.092,0),(1.69,.117,.117,0),(1.86,.118,.129,0),(1.93,.098,.10,0)],steel,(x,0,0))
    segment("Bisagra de codo",(side*.484,0,1.635),(side*.689,0,1.635),.095,.092,iron)
    loft("Guardabrazo curvo",[(1.29,.078,.083,0),(1.42,.103,.122,0),
         (1.54,.109,.123,0),(1.61,.091,.101,0)],steel,(side*.608,-.032,0))
    loft("Mano mecánica",[(1.167,.053,.059,0),(1.22,.067,.070,0),(1.31,.062,.063,0)],iron,(side*.64,-.09,0))
    segment("Propulsor posterior",(side*.185,.22,1.78),(side*.193,.257,2.12),.104,.12,steel)
    plate("Salida fría del propulsor",[(-.035,-.05),(.036,-.05),(.039,.05),(-.037,.05)],.025,teal,(side*.185,.32,1.9))
    loft("Pernera superior",[(.95,.113,.132,0),(1.04,.143,.15,0),(1.26,.15,.162,0),
         (1.43,.147,.157,.02)],steel,(side*.199,0,0),exponent=.80)
    segment("Cojinete de rodilla",(side*.10,0,.943),(side*.341,0,.943),.093,.088,iron)
    loft("Greba de sección variable",[(.19,.122,.12,0),(.34,.132,.141,0),(.49,.157,.159,.015),
         (.69,.159,.164,.022),(.85,.128,.145,0),(.94,.086,.102,-.037)],
         steel,(side*.218,0,0),exponent=.74)
    plate("Rodillera con moldura",[(-.078,-.068),(.084,-.08),(.104,.045),(.065,.092),(-.065,.092),(-.102,.045)],.045,gold,(side*.217,-.144,.91))
    loft("Bota con puntera curva",[(.015,.147,.207,-.067),(.062,.158,.21,-.068),
        (.128,.142,.196,-.066),(.204,.123,.164,-.025),(.263,.096,.11,0)],steel,(side*.22,0,0),exponent=.66)
    for tooth in range(4):
        segment("Taco de tracción",(side*.22+(.06*tooth-.09),-.259,.03),
                (side*.22+(.06*tooth-.09),-.217,.035),.018,.023,iron)
    for y in [-.251 if args.round == 2 else -.206,.23 if args.round == 2 else .209]:
        segment("Correa cruzada",(side*.24,y,1.95),(-side*.26,y,1.59),.031,.032,leather)
    segment("Trenza trasera",(side*.041,.124,2.64),(side*.083,.225,2.15),.039,.022,wool)
    if args.round == 2:
        for i in range(6):
            z = 2.66 - .015 * i
            y = -.05 - .017 * i
            x_braid = side * (.019 + .004 * (i % 2))
            segment("Trenza sobre la bóveda",(x_braid+side*.020,y+.019,z+.009),
                    (x_braid,y-.016,z-.017),.024,.014,wool, sides=10)
        for i in range(3):
            segment("Capa inferior de piel",(mantle_x+side*.085,-.245,2.05-i*.05),
                    (mantle_x+side*.12,-.252,1.87-i*.057),.040,.006,
                    wool if i==0 else hide, sides=10)
    for braid in range(2):
        x=side*(.048+.048*braid)
        segment("Trenza de barba",(x,-.149,2.37),(x+side*.017,-.254,2.13-.025*braid),.038,.020,wool)

for i in range(5):
    x=(i-2)*.096
    plate("Tira de faldón",[(-.033,.18),(.033,.18),(.031,-.077),(0,-.124),(-.031,-.077)],
          .026,leather,(x,-.196+abs(x)*.19,1.26- .025*(2-abs(i-2))))
    segment("Faldón posterior",(x,.207,1.47),(x,.214,1.11+.016*abs(i-2)),.037,.026,leather)

# Escudo circular: las secciones viven en el sistema local del equipo.
def shield_disk(name,radius,depth,offset,mat):
    obj=loft(name,[(-depth*.5,radius,radius,0),(depth*.5,radius,radius,0)],mat,
             (0,offset,0),shield,64)
    obj.rotation_euler.x=math.pi/2
    return obj

if args.round == 2:
    shield.location.x = .91
shield.rotation_euler.z=math.radians(36 if args.round == 2 else -10)
shield_disk("Aro de hierro",.48,.052,0,iron)
shield_disk("Paño de roble",.447,.055,-.02,oak)
for x in [-.28,-.14,0,.14,.28]:
    height=math.sqrt(.435**2-x**2)
    segment("Junta de tablones",(x,-.051,-height),(x,-.051,height),.0035,.0035,iron,shield,8)
for i in range(20):
    t=i*math.tau/20
    x,z=.466*math.cos(t),.466*math.sin(t)
    segment("Remache del aro",(x,-.023,z),(x,-.064,z),.010,.011,edge,shield,8)
boss=loft("Umbo convexo",[(0,.14,.14,0),(.026,.135,.135,0),(.069,.081,.081,0),
    (.082,.029,.029,0)],edge,(0,-.043,0),shield,32)
boss.rotation_euler.x=math.pi/2
for angle in [-39,39]:
    t=math.radians(angle)
    d=Vector((.39*math.sin(t),0,.39*math.cos(t)))
    segment("Tirante trasero",-d+Vector((0,.032,0)),d+Vector((0,.032,0)),.022,.022,iron,shield)

if args.round == 2:
    segment("Asa interior",(-.075,.078,-.11),(-.075,.078,.11),.028,.028,iron,shield)
    for z in [-.12,.13]:
        segment("Anclaje de cuero",(-.17,.082,z),(.10,.082,z),.021,.015,leather,shield)

# Hacha de una mano con hoja asimétrica. El origen es el centro del agarre.
axe.rotation_euler.y = math.radians(32)
segment("Asta de fresno",(0,0,.34),(0,0,-.67),.028,.036,oak,axe)
segment("Empuñadura de cuero",(0,0,.10),(0,0,-.21),.037,.038,leather,axe)
segment("Ojo del hacha",(0,0,-.53),(0,0,-.69),.068,.054,iron,axe)
outline=[(.028,.072),(-.12,.154),(-.238,.146),(-.276,.082),(-.265,-.035),
         (-.217,-.161),(-.128,-.245),(-.086,-.183),(-.099,-.095),(-.024,-.059),(.040,-.052)]
plate("Hoja curva del hacha",outline,.043,edge,(0,0,-.60),axe)
inset=[(x*.83+.013,z*.84) for x,z in outline]
plate("Cara pavonada",inset,.045,steel,(0,0,-.60),axe)


def detail_pass():
    """Apply etched trim, layered fur, mail, leather hardware and finish."""
    import random

    randomizer = random.Random(89)
    dark = material("Recesos · acero oscuro", (.032,.038,.041), .52)
    brass = material("Filete grabado", (.57,.37,.16), .56)
    pale = material("Pelo claro", (.50,.39,.27))
    umber = material("Pelo tostado", (.13,.087,.052))
    rivet = material("Remache pulido", (.33,.34,.33), .71)
    chain = material("Malla ennegrecida", (.23,.25,.26), .72)

    def line(name, points, radius, mat, parent=body, closed=False):
        data = bpy.data.curves.new(name, "CURVE")
        data.dimensions = '3D'
        data.resolution_u = 1
        data.bevel_depth = radius
        data.bevel_resolution = 2
        poly = data.splines.new('POLY')
        poly.points.add(len(points)-1)
        for point, xyz in zip(poly.points, points):
            point.co = (*xyz, 1)
        poly.use_cyclic_u = closed
        obj = bpy.data.objects.new(name, data)
        scene.collection.objects.link(obj)
        obj.parent = parent
        data.materials.append(mat)
        return obj

    def knot(name, x, y, z, w, h, parent=body):
        for offset in [0,math.pi]:
            points=[]
            for i in range(80):
                t=math.tau*i/80
                points.append((x+w*math.sin(t+offset),
                    y-.004*math.cos(t*3+offset),
                    z+h*math.sin(2*t+offset+math.pi/6)))
            line(name, points, .005, brass,parent,True)

    def pull_loop(x,y,z,w,h):
        line("Hebilla de latón",[(x-w,y,z-h),(x+w,y,z-h),(x+w,y,z+h),
                                (x-w,y,z+h)],.011,brass,closed=True)
        line("Aguja de la hebilla",[(x-w,y-.008,z),(x+w*.56,y-.01,z)],.006,rivet)

    def microtexture(mat, scale, distance, grain=(1,1,1)):
        nodes = mat.node_tree.nodes
        links = mat.node_tree.links
        coordinates = nodes.new("ShaderNodeTexCoord")
        mapping = nodes.new("ShaderNodeVectorMath")
        mapping.operation = 'MULTIPLY'
        mapping.inputs[1].default_value = grain
        noise = nodes.new("ShaderNodeTexNoise")
        noise.inputs["Scale"].default_value = scale
        noise.inputs["Detail"].default_value = 2
        bump = nodes.new("ShaderNodeBump")
        bump.inputs["Strength"].default_value = .25
        bump.inputs["Distance"].default_value = distance
        links.new(coordinates.outputs["Generated"], mapping.inputs[0])
        links.new(mapping.outputs[0], noise.inputs["Vector"])
        links.new(noise.outputs["Fac"], bump.inputs["Height"])
        links.new(bump.outputs["Normal"], nodes.get("Principled BSDF").inputs["Normal"])

    microtexture(steel, 29, .0045)
    microtexture(gold, 30, .004)
    microtexture(oak, 7, .025, (10,3,.8))
    microtexture(leather, 27, .024)
    microtexture(hide, 27, .022, (5,5,.8))
    plate("Placa central de coraza",[(-.145,.105),(-.095,.142),(.095,.142),(.145,.105),
          (.106,-.041),(.035,-.099),(-.035,-.099),(-.106,-.041)],.022,dark,(0,-.215,1.667))
    plate("Remate del esternón",[(-.071,.03),(.071,.03),(.101,-.005),(.057,-.057),
          (-.057,-.057),(-.101,-.005)],.028,brass,(0,-.242,1.65))
    pull_loop(0,-.239,1.472,.067,.040)
    pull_loop(-.096,-.278,1.746,.037,.023)
    for side in [-1,1]:
        # Paño de malla en la cadera. Los eslabones comparten una sola malla por paño.
        verts, faces = [], []
        for row in range(9):
            for col in range(8):
                x=side*.23+(col-3.5)*.015+(.006 if row%2 else 0)
                z=1.403-row*.017
                y=-.173 + .43*abs(x-side*.22) + row*.002
                start=len(verts)
                for ring in range(8):
                    a=math.tau*ring/8
                    for tube in range(4):
                        b=math.tau*tube/4
                        r=.010+.0021*math.cos(b)
                        verts.append((x+r*math.cos(a), y+.0021*math.sin(b)+.004*math.sin(a)*(1 if row%2 else -1), z+r*math.sin(a)))
                for ring in range(8):
                    for tube in range(4):
                        n=(ring+1)%8
                        t=(tube+1)%4
                        faces.append((start+ring*4+tube,start+n*4+tube,start+n*4+t,start+ring*4+t))
        mesh("Cota · paño de eslabones",verts,faces,chain,(0,0,0),body,0)
        # La caída irregular del pelo se construye por capas de pequeñas cuñas.
        center=side*.305
        for panel in [-1,1]:
            for strand in range(27):
                x=center+randomizer.uniform(-.135,.14)
                z=randomizer.uniform(1.945,2.28)
                y=panel*(.285 + .063*(1.0-min(1.0,abs(x-center)/.15)))
                length=randomizer.uniform(.067,.14)
                tilt=side*randomizer.uniform(.008,.047)
                width=randomizer.uniform(.010,.023)
                shape=[(-width,.008),(0,.027),(width,.008),(width*.71,-length*.52),
                       (tilt,-length),(-width*.6,-length*.58)]
                plate("Mechón biselado",shape,.012,[wool,pale,umber][strand%3],(x,y,z))
        for z, extent in [(.69, .15),(.42,.13)]:
            x=side*(.218+extent*.79)
            plate("Ala lateral de greba",[(-.035,.145),(.043,.12),(.056,.029),(.028,-.12),
                  (-.021,-.14),(-.046,-.04)],.075,dark,(x,-.034,z))
            plate("Borde bruñido de greba",[(-.014,.113),(.021,.108),(.03,.04),(.006,-.097),
                  (-.016,-.116),(-.022,-.033)],.03,steel,(x,-.081,z))
        plate("Banda de latón de tobillo",[(-.109,.044),(.099,.044),(.126,-.02),(.102,-.046),
              (-.105,-.046),(-.128,-.020)],.036,brass,(side*.22,-.183,.212))
        for braid in range(2):
            x=side*(.048+.048*braid)
            for i in range(6):
                z=2.348-i*.028
                y=-.191-i*.011
                wave=side*.017*(1 if i%2 else -1)
                segment("Cruce de trenza",(x+wave,y+.007,z+.015),(x-wave,y-.018,z-.013),
                        .024-i*.002,.012,wool if i%2 else hide,sides=10)
            segment("Anillo de trenza",(x+side*.012,-.253,2.151-.022*braid),
                    (x+side*.012,-.257,2.133-.022*braid),.025,.023,brass,sides=14)
        for y in [-.151,.165]:
            knot("Entrelazado de greba",side*.218,y,.53,.052,.105)
        for x in [side*.16,side*.26]:
            segment("Pistón de gemelo",(x,.132,.26),(x,.155,.62),.017,.024,edge)
            segment("Cuerpo del pistón",(x,.154,.45),(x,.160,.75),.031,.027,iron)
        for n in range(3):
            z=1.35+n*.071
            plate("Correa de antebrazo",[(-.083,-.014),(.089,-.014),(.093,.014),(-.077,.015)],
                  .032,leather,(side*.608,-.157,z))
        knot("Filete de guardabrazo",side*.608,-.174,1.50,.037,.074)
        # Cerco de hombro separado, con doble moldura.
        for z,width in [(2.046,.168),(2.115,.137)]:
            points=[]
            for i in range(33):
                a=math.tau*i/32
                points.append((side*.55+width*math.cos(a),.201*math.sin(a),z+.034*math.cos(a*2)))
            line("Cordón curvo de hombrera",points,.010,brass,closed=True)
        knot("Insignia de hombrera",side*.55,-.213,2.077,.061,.054)
        for n in range(5):
            x=side*.22+(n-2)*.036
            segment("Relieve de suela",(x,-.24,.017),(x,.041,.017),.014,.018,iron,sides=8)
        # Alforja redondeada y tapa, con hebilla funcional a escala.
        loft("Alforja de cuero",[(1.26,.056,.041,0),(1.30,.081,.048,0),
             (1.43,.085,.053,0),(1.485,.065,.041,0)],leather,(side*.319,-.105,0),exponent=.55)
        pull_loop(side*.321,-.164,1.366,.021,.027)
    for idx in range(5):
        x=(idx-2)*.096
        for z in [1.39,1.33,1.27,1.21]:
            y=-.212+abs(x)*.19
            segment("Remache de faldón",(x,y+.008,z),(x,y-.008,z),.010,.009,rivet,sides=8)
        plate("Punta de faldón",[(-.025,.047),(.025,.047),(.022,-.009),(0,-.033),(-.024,-.010)],
              .016,rivet,(x,-.213+abs(x)*.19,1.17-.025*(2-abs(idx-2))))
    for i in range(4):
        t=i*math.pi/2+math.pi/4
        x,z=.19*math.cos(t),.19*math.sin(t)
        knot("Marca pintada en roble",x,-.056,z,.042,.071,shield)
    for t in [math.pi/4,3*math.pi/4,5*math.pi/4,7*math.pi/4]:
        a=(.14*math.cos(t),-.060,.14*math.sin(t))
        b=(.443*math.cos(t),-.052,.443*math.sin(t))
        segment("Refuerzo radial del escudo",a,b,.020,.015,iron,shield,sides=8)
    line("Entrelazado grabado en el hacha",[(-.17+.043*math.cos(t*math.tau/40),-.025,
         -.59+.086*math.sin(t*math.tau/40)) for t in range(40)],.003,iron,axe,True)
    for i in range(11):
        z=-.185+i*.026
        line("Costura helicoidal del agarre",[(.038*math.cos(a*math.tau/20),
            .038*math.sin(a*math.tau/20),z+.026*a/20) for a in range(21)],.003,hide,axe)


if args.detail:
    detail_pass()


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
    aim(obj,(0,0,1.35))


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
camera.data.ortho_scale=3.55 if args.round == 2 else 3.02
scene.render.engine='CYCLES'
scene.cycles.samples=16 if args.detail else 8
scene.cycles.use_denoising=True
scene.render.resolution_x=720 if args.detail else 580
scene.render.resolution_y=930 if args.detail else 760
scene.render.resolution_percentage=100
scene.render.image_settings.file_format='PNG'
views={"front":(0,-7,1.42),"side":(7,0,1.42),"back":(0,7,1.42),"quarter":(4,-6,2.1)}
for name,point in views.items():
    camera.location=point
    aim(camera,(0,0,1.35))
    if args.render:
        scene.render.filepath=str(args.out / f"{name}.png")
        bpy.ops.render.render(write_still=True)
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(args.out/("ragnar_detalle.blend" if args.detail else "ragnar_blockout.blend")))
