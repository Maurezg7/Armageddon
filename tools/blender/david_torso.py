"""David torso: separate armor assemblies over the approved blockout."""
import argparse
import math
import sys
from pathlib import Path

import bmesh
import bpy
from mathutils import Matrix, Vector


parser = argparse.ArgumentParser()
parser.add_argument("--out", type=Path, required=True)
parser.add_argument("--round", type=int, choices=(1, 2, 3), required=True)
parser.add_argument("--view", choices=("front", "profile", "back", "quarter", "back_quarter"))
parser.add_argument("--assemble", action="store_true")
parser.add_argument("--parts-round", default=1, type=int, choices=(1,2,3))
parser.add_argument("--samples", type=int, default=6)
parser.add_argument("--resolution", type=int, default=780)
opts = parser.parse_args(sys.argv[sys.argv.index("--") + 1:])
opts.out.mkdir(parents=True, exist_ok=True)
refined = opts.round >= 2
final = opts.round == 3
bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
scene.unit_settings.system = "METRIC"
scene.view_settings.view_transform = "AgX"


def group(name):
    collection = bpy.data.collections.new(name)
    scene.collection.children.link(collection)
    return collection


structure = group("01 | Pressure hull and waist")
front = group("02 | Front armor")
rear = group("03 | Propulsors and rear armor")
ornament = group("04 | Heraldry and fasteners")
studio = group("05 | Review studio")
datum = bpy.data.objects.new("Torso datum | Spine pivot", None)
structure.objects.link(datum)
datum.location.z = 1.40


def surface(name, color, metal, roughness, grain=.001, emission=0):
    mat = bpy.data.materials.new(name)
    mat.diffuse_color = (*color,1)
    mat.use_nodes = True
    tree = mat.node_tree
    bsdf = tree.nodes.get("Principled BSDF")
    bsdf.inputs["Base Color"].default_value = mat.diffuse_color
    bsdf.inputs["Metallic"].default_value = metal
    bsdf.inputs["Roughness"].default_value = roughness
    if emission:
        bsdf.inputs["Emission Color"].default_value = mat.diffuse_color
        bsdf.inputs["Emission Strength"].default_value = emission
    if grain:
        tex = tree.nodes.new("ShaderNodeTexNoise")
        tex.inputs["Scale"].default_value = 185
        tex.inputs["Detail"].default_value = 2
        coordinates = tree.nodes.new("ShaderNodeTexCoord")
        tree.links.new(coordinates.outputs["Object"],tex.inputs["Vector"])
        bump = tree.nodes.new("ShaderNodeBump")
        bump.inputs["Strength"].default_value = .19
        bump.inputs["Distance"].default_value = grain
        tree.links.new(tex.outputs["Fac"],bump.inputs["Height"])
        tree.links.new(bump.outputs["Normal"],bsdf.inputs["Normal"])
        ramp = tree.nodes.new("ShaderNodeMapRange")
        ramp.inputs["To Min"].default_value = roughness*.83
        ramp.inputs["To Max"].default_value = min(1,roughness*1.18)
        tree.links.new(tex.outputs["Fac"],ramp.inputs["Value"])
        tree.links.new(ramp.outputs["Result"],bsdf.inputs["Roughness"])
        if final and name.startswith(("Warm ivory","Drab olive","Cast bronze")):
            wear = tree.nodes.new("ShaderNodeTexNoise")
            wear.inputs["Scale"].default_value = 23
            wear.inputs["Detail"].default_value = 4
            tree.links.new(coordinates.outputs["Object"],wear.inputs["Vector"])
            pigment = tree.nodes.new("ShaderNodeValToRGB")
            low,high = pigment.color_ramp.elements
            low.position,high.position = .22,.69
            low.color = (*(channel*.58 for channel in color),1)
            high.color = (*(min(1,channel*1.12) for channel in color),1)
            tree.links.new(wear.outputs["Fac"],pigment.inputs["Fac"])
            tree.links.new(pigment.outputs["Color"],bsdf.inputs["Base Color"])
    return mat


ivory = surface("Warm ivory | ceramic paint",(.63,.56,.43),.16,.46)
olive = surface("Drab olive | ceramic paint",(.20,.225,.129),.17,.51)
bronze = surface("Cast bronze | chased relief",(.43,.25,.091),.72,.35)
bronze_dark = surface("Dark bronze | recess",(.205,.101,.033),.69,.47)
steel = surface("Steel | polished rod",(.29,.34,.36),.84,.29)
gun = surface("Graphite | parkerized alloy",(.056,.064,.071),.57,.44)
gasket = surface("Dark | pressure seal",(.016,.020,.022),.09,.67)
amber = surface("Amber | service indicator",(.79,.23,.042),.13,.36,0,.42)


def finish(name, bm, materials, collection, mirror=False, bevel=.003, subdivision=0):
    bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
    for edge in bm.edges:
        if edge.is_manifold:
            edge.smooth = edge.calc_face_angle() <= math.radians(45)
    for face in bm.faces:
        face.smooth = True
    geo = bpy.data.meshes.new(name)
    bm.to_mesh(geo)
    bm.free()
    obj = bpy.data.objects.new(name,geo)
    collection.objects.link(obj)
    obj.parent = datum
    obj.matrix_parent_inverse = datum.matrix_world.inverted()
    for mat in materials:
        geo.materials.append(mat)
    if mirror:
        modifier = obj.modifiers.new("Bilateral mounting", "MIRROR")
        modifier.mirror_object = datum
    if subdivision:
        smoothing = obj.modifiers.new("Supported curved shell","SUBSURF")
        smoothing.levels = subdivision
        smoothing.render_levels = subdivision
    if bevel:
        modifier = obj.modifiers.new("Machined edge radius","BEVEL")
        modifier.limit_method = "ANGLE"
        modifier.angle_limit = math.radians(28)
        modifier.width = bevel
        modifier.segments = 3
        modifier.harden_normals = True
    weighted = obj.modifiers.new("Weighted plate normals","WEIGHTED_NORMAL")
    weighted.keep_sharp = True
    return obj


def panel(name, outline, y, depth, mat, collection=front, mirror=False,
          inset=.008, pocket=0, slant=0, bevel=.003):
    """Extrude a custom XZ profile, then inset and recess its working face."""
    if refined and bevel>=.002 and len(outline)>=5:
        dense = []
        for i,point in enumerate(outline):
            corner = Vector(point)
            incoming = corner.lerp(Vector(outline[i-1]),.11)
            outgoing = corner.lerp(Vector(outline[(i+1)%len(outline)]),.11)
            for j in range(4):
                t=j/3
                dense.append(tuple((1-t)**2*incoming + 2*t*(1-t)*corner + t*t*outgoing))
        outline = dense
    sign = 1 if y > 0 else -1
    center_x = sum(x for x,z in outline)/len(outline)
    bm = bmesh.new()
    base = [bm.verts.new((x,y-sign*depth+slant*(x-center_x),z)) for x,z in outline]
    face = bm.faces.new(base)
    # Duplicate the closed outline with edge extrusion, leaving the inner seat capped.
    edges = list(face.edges)
    result = bmesh.ops.extrude_edge_only(bm,edges=edges)
    new_verts = [item for item in result["geom"] if isinstance(item,bmesh.types.BMVert)]
    bmesh.ops.translate(bm,verts=new_verts,vec=(0,sign*depth,0))
    pairs = {(v.co.x,v.co.z):v for v in new_verts}
    cap = bm.faces.new([pairs[(v.co.x,v.co.z)] for v in base])
    materials = [mat,gun,gasket]
    if inset:
        bmesh.ops.inset_individual(bm,faces=[cap],thickness=inset,depth=0)
        bmesh.ops.translate(bm,verts=list(cap.verts),vec=(0,-sign*pocket,0))
        if refined and not pocket:
            bmesh.ops.translate(bm,verts=list(cap.verts),vec=(0,sign*min(.009,depth*.18),0))
        if pocket:
            cap.material_index = 1
            bmesh.ops.inset_individual(bm,faces=[cap],thickness=inset*.67,depth=0)
            bmesh.ops.translate(bm,verts=list(cap.verts),vec=(0,-sign*pocket*.36,0))
            cap.material_index = 2
    return finish(name,bm,materials,collection,mirror,bevel)


def loft(name, sections, material, collection, mirror=False, curved=False):
    """Stack shaped contours, adding support loops on the curved shell."""
    profiles = []
    for low,high in zip(sections,sections[1:]):
        for t in ((0,.10,.5,.9) if curved else (0,)):
            profiles.append(tuple(a+t*(b-a) for a,b in zip(low,high)))
    profiles.append(sections[-1])
    bm = bmesh.new()
    loops = []
    for z,cx,cy,w,d in profiles:
        loop = []
        for k in range(32):
            a = math.tau*k/32
            x,y = math.cos(a),math.sin(a)
            loop.append(bm.verts.new((cx+w*.5*math.copysign(abs(x)**.79,x),
                                      cy+d*.5*math.copysign(abs(y)**.79,y),z)))
        loops.append(loop)
    bm.faces.new(list(reversed(loops[0])))
    for a,b in zip(loops,loops[1:]):
        for k in range(32):
            j=(k+1)%32
            bm.faces.new((a[k],a[j],b[j],b[k]))
    bm.faces.new(loops[-1])
    return finish(name,bm,[material],collection,mirror,.002 if not curved else 0,int(curved))


def tube(name, path, radius, material, collection=structure, mirror=False, smooth=True):
    """Sample a swept profile, with curved hose paths and round machined stems."""
    centers = [Vector(p) for p in path]
    if smooth and len(centers)>2:
        points = []
        for i,(a,b) in enumerate(zip(centers,centers[1:])):
            p = centers[max(0,i-1)]
            q = centers[min(len(centers)-1,i+2)]
            for j in range(6):
                t = j/6
                points.append(.5*((2*a)+(-p+b)*t+(2*p-5*a+4*b-q)*t*t+
                                    (-p+3*a-3*b+q)*t*t*t))
        centers = points+centers[-1:]
    bm = bmesh.new()
    loops = []
    tangent_axis = None
    for i,p in enumerate(centers):
        axis = (centers[min(i+1,len(centers)-1)]-centers[max(0,i-1)]).normalized()
        tangent_axis = (axis.orthogonal().normalized() if tangent_axis is None else
                        (tangent_axis-axis*tangent_axis.dot(axis)).normalized())
        normal_axis = axis.cross(tangent_axis)
        loops.append([bm.verts.new(p+radius*(math.cos(math.tau*j/16)*tangent_axis+
                                            math.sin(math.tau*j/16)*normal_axis))
                      for j in range(16)])
    bm.faces.new(list(reversed(loops[0])))
    for a,b in zip(loops,loops[1:]):
        for k in range(16):
            j=(k+1)%16
            bm.faces.new((a[k],a[j],b[j],b[k]))
    bm.faces.new(loops[-1])
    return finish(name,bm,[material],collection,mirror,min(.0015,radius*.33))


def bolt(name,x,y,z,mirror=False,collection=ornament):
    s=1 if y>0 else -1
    tube(name,[(x,y-s*.003,z),(x,y+s*.006,z)],.0075,gun,collection,mirror)
    tube(name+" | head",[(x,y+s*.005,z),(x,y+s*.009,z)],.0043,bronze,collection,mirror)


def piston(name,a,b,mirror=True):
    a,b=Vector(a),Vector(b)
    tube(name+" | cylinder",[a,a.lerp(b,.64)],.027,gun,structure,mirror)
    tube(name+" | exposed rod",[a.lerp(b,.48),b],.014,steel,structure,mirror)
    for i,t in enumerate((.11,.56,.91)):
        tube(name+f" | collar {i+1}",[a.lerp(b,t),a.lerp(b,t+.06)],.031 if i<2 else .019,
             bronze if i==1 else gun,structure,mirror)


bpy.context.view_layer.update()
loft("01 Pressure cell | supported shell",[(1.38,0,-.014,.303,.251),(1.46,0,-.032,.36,.29),
     (1.66,0,-.043,.48,.337),(1.88,0,-.049,.57,.369),(2.007,0,-.041,.47,.342),
     (2.064,0,-.026,.288,.271)],gun,structure,curved=True)
loft("02 Collar | cockpit locking rim",[(1.984,0,-.014,.292,.249),(2.01,0,-.013,.352,.287),
     (2.046,0,-.014,.339,.283),(2.074,0,-.014,.298,.262)],ivory,front,curved=True)
loft("Spine | lower waist frame",[(1.345,0,0,.30,.252),(1.39,0,-.002,.347,.269),
     (1.495,0,-.01,.335,.269),(1.528,0,-.019,.365,.286)],gun,structure)
for i in range(4):
    z=1.387+i*.032
    loft(f"Waist | floating rib {i+1}",[(z,0,-.014,.335+.008*i,.275),
         (z+.019,0,-.014,.365+.008*i,.3),(z+.025,0,-.014,.341+.008*i,.278)],
         gasket,structure)
piston("Front | abdominal actuator",(.113,.151,1.383),(.239,.219,1.646))
piston("Rear | lumbar actuator",(.102,-.157,1.382),(.226,-.199,1.647))
tube("Pressure | service hose",[(.246,-.15,1.803),(.273,-.159,1.716),
     (.267,-.143,1.592),(.201,-.079,1.432)],.016,gasket,structure,True)
tube("Pressure | exposed return",[(.217,.13,1.681),(.265,.121,1.614),
     (.228,.108,1.513),(.166,.104,1.42)],.011,gun,structure,True)

panel("Front | pectoral pressure seal",[(.093,1.968),(.239,1.985),(.313 if refined else .327,1.911),
      (.32 if refined else .335,1.773),(.284 if refined else .297,1.651),(.174,1.62),(.085,1.742)],.195,.057,gasket,front,True)
panel("Front | olive cheek armor",[(.111,1.959),(.236,1.973),(.313,1.902),
      (.32,1.78),(.277,1.733),(.158,1.741)],.232,.075,olive,front,True,
      inset=.010,slant=-.38 if refined else -.27)
panel("Front | lower pectoral service hatch",[(.161,1.721),(.282,1.714),
      (.308,1.748),(.306,1.685),(.264,1.617),(.196,1.627)],.205,.074,
      olive,front,True,inset=.011,pocket=.012,slant=-.23)
panel("Front | removable upper receiver",[(.216,1.996),(.263 if refined else .277,2.031),
      (.292 if refined else .31,1.997),(.306 if refined else .329,1.897),(.286,1.858),(.242,1.885)],.147,.083,
      ivory,front,True,inset=.009,pocket=.010)
panel("Front | stamped pilot hatch", [(-.163,1.952),(-.143,1.788),(-.098,1.731),
      (-.049,1.751),(.049,1.751),(.098,1.731),(.143,1.788),(.163,1.952),
      (.11,1.96),(.06,1.927),(-.06,1.927),(-.11,1.96)],.294 if final else .282,
      .076,ivory,front,inset=.012,bevel=.004)
panel("Front | upper abdominal plate",[(-.103,1.746),(.103,1.746),(.137,1.69),
      (.093,1.615),(.048,1.642),(-.048,1.642),(-.093,1.615),(-.137,1.69)],
      .242,.071,ivory,front,inset=.007)
panel("Front | lower abdominal armor",[(-.113,1.616),(-.076,1.528),(.076,1.528),
      (.113,1.616),(.071,1.645),(-.071,1.645)],.216,.072,bronze if refined else bronze_dark,front,inset=.009)
panel("Front | service lock",[(-.075,1.517),(.075,1.517),(.066,1.442),(-.066,1.442)],
      .175,.055,gun,front,inset=.009,pocket=.009)
for i,(x,z) in enumerate(((.113,1.922),(.112,1.783),(.239,1.719),(.279,1.902))):
    bolt(f"Front | fastener {i+1}",x,.307 if i<2 and final else .282 if i<2 else .218,z,True)
for i in range(4):
    z=2.017-i*.010
    tube(f"Collar | slotted rim {i+1}",[(.029,.132,z),(.085,.132,z)],.0028,gun,front,True)

# Chased lion in profile. The concave silhouette and mane are physical relief.
relief_y = .307 if final else .295
lion_objects = set(ornament.objects)
lion=[(-.083,1.848),(-.072,1.866),(-.058,1.87),(-.048,1.889),(-.025,1.902),
      (.005,1.907),(.024,1.917),(.035,1.906),(.035,1.893),(.054,1.883),
      (.066,1.857),(.063,1.822),(.047,1.792),(.018,1.775),(.026,1.801),
      (-.002,1.792),(.002,1.815),(-.03,1.806),(-.043,1.833),(-.065,1.834)]
panel("Insignia | lion profile",lion,relief_y,.018,bronze,ornament,inset=.003,bevel=.002)
for i in range(8):
    t=i/7
    x=.018+.019*math.sin(t*2.4)
    z=1.898-t*.051
    tube(f"Insignia | swept mane {i+1}",[(x-.017,relief_y+.005,z+.004),
         (x+.013,relief_y+.009,z-.016),(x+.024,relief_y+.008,z-.043),
         (x+.008,relief_y+.004,z-.067)],.0038,bronze,ornament)
tube("Insignia | brow and eye",[(-.053,relief_y+.005,1.874),(-.035,relief_y+.007,1.88),
     (-.026,relief_y+.006,1.878)],.0027,bronze_dark,ornament)
tube("Insignia | muzzle chase",[(-.072,relief_y+.006,1.842),(-.054,relief_y+.007,1.843),
     (-.039,relief_y+.005,1.852)],.0026,bronze_dark,ornament)

if refined:
    reflect = Matrix.Diagonal((-1,1,1,1))
    for obj in set(ornament.objects)-lion_objects:
        obj.data.transform(reflect)
        obj.data.flip_normals()


def laurel(prefix,x0,y0,z0,dy,dz,collection):
    points = [(x0+i*.016,y0+i*dy,z0+i*dz+i*i*.00054) for i in range(8)]
    tube(prefix+" | stem",points,.0027,bronze,collection,True)
    for i,(x,y,z) in enumerate(points[1:-1],1):
        for s in (-1,1):
            outline=[(x,z),(x+.009,z+s*.024),(x+.025,z+s*.030),(x+.018,z+s*.010)]
            panel(prefix+f" | leaf {i} {s}",outline,y,.005,bronze,collection,True,
                  inset=0,slant=dy/.016,bevel=.0013)


laurel("Front | chased laurel",.153,.28 if refined else .243,1.777,-.004,.008,ornament)
# Exhaust mounts, ducts, recessed apertures and individually seated rear plates.
loft("Rear | central spine armor",[(1.423,0,-.154,.097,.076),(1.556,0,-.192,.135,.105),
     (1.735,0,-.247,.147,.121),(1.95,0,-.257,.156,.146),
     (2.053,0,-.189,.139,.109)],gun,rear,curved=True)
for i,(z,w) in enumerate(((1.46,.074),(1.54,.108),(1.64,.111),(1.747,.108),
                          (1.866,.104),(1.989,.134))):
    panel(f"Rear | spine service plate {i+1}",[(-w*.5,z-.028),(w*.5,z-.028),
          (w*.55,z+.018),(w*.31,z+.035),(-w*.31,z+.035),(-w*.55,z+.018)],
          -.27 if i<2 else -.334 if i<5 else -.303,.059,
          bronze_dark if i==0 else steel,rear,inset=.007,pocket=.010 if i in (1,3,5) else 0)
loft("Rear | paired propulsor carrier",[(1.69,.128,-.235,.116,.124),
     (1.755,.134,-.243,.151,.168),(1.948,.131,-.255,.159,.175),
     (2.041,.129,-.209,.129,.141)],gun,rear,True,True)
panel("Rear | propulsor thermal shield",[(.072,2.019),(.135,2.048),(.197,2.008),
      (.212,1.904),(.171,1.811),(.097,1.79),(.078,1.852)],
      -.345,.078,ivory,rear,True,inset=.009,slant=.14)
panel("Rear | exhaust throat",[(.088,1.821),(.169,1.838),(.189,1.792),
      (.17,1.741),(.119,1.732),(.086,1.764)],-.363 if refined else -.325,.104,gun,rear,True,
      inset=.011,pocket=.026 if final else .019,slant=.08)
for i in range(3):
    z=1.765+i*.017
    tube(f"Rear | throat deflector {i+1}",[(.108,-.347 if refined else -.307,z),(.165,-.347 if refined else -.307,z+.003)],
         .004,steel,rear,True)
panel("Rear | lower propulsor fairing",[(.164,1.807),(.234,1.875),(.285,1.88),
      (.261,1.756),(.203,1.641),(.145,1.617),(.112,1.676)],-.257,.084,olive,
      rear,True,inset=.009,slant=.27)
panel("Rear | shoulder service cap",[(.196,2.007),(.247,2.066),(.289,2.044),
      (.323,1.951),(.276,1.914),(.221,1.936)],-.202,.082,gun,rear,True,inset=.009,pocket=.012)
laurel("Rear | lower fairing laurel",.142,-.291 if refined else -.264,1.659,.004,.015,rear)
for i,(x,z) in enumerate(((.104,2.007),(.168,1.914),(.237,1.848),(.132,1.745))):
    bolt(f"Rear | fastener {i+1}",x,-.347 if i<2 else -.245 if i==2 else -.322,z,True)
tube("Rear | service light",[(.073,-.342,1.889),(.092,-.342,1.913)],.004,
     amber,rear,True)
if refined:
    intake = panel("Side | air intake seat", [(-.090,1.878),(.093,1.887),
                   (.125,1.846),(.101,1.752),(-.072,1.747),(-.11,1.801)],
                   .253,.037,gun,front,True,inset=.011,pocket=.013)
    intake.data.transform(Matrix.Rotation(-math.pi/2,4,'Z'))
    for i in range(5):
        z=1.774+.019*i
        tube(f"Side | armored louver {i+1}",[(.25,-.063,z),(.264,.077,z+.006)],
             .0043,steel,front,True)
    for i in range(4):
        z=1.674+i*.011
        tube(f"Front | radiator grille {i+1}",[(.207,.192,z),(.258,.183,z+.008)],
             .0037,steel,front,True)
    tube("Rear | ceramic finial",[(.113,-.349,1.879),(.129,-.35,1.921),
         (.115,-.348,1.966),(.132,-.346,2.001)],.004,bronze,rear,True)
if final:
    panel("Front | recessed abdominal inspection cover", [(-.061,1.728),(.061,1.728),
          (.078,1.706),(.062,1.685),(-.062,1.685),(-.078,1.707)],.256,.026,
          ivory,front,inset=.006,pocket=.009,bevel=.0018)
    panel("Insignia | lion cheek relief",[(-.064,1.854),(-.045,1.876),(-.014,1.881),
          (.005,1.866),(-.004,1.836),(-.029,1.826),(-.034,1.843)],
          .321,.015,bronze,ornament,inset=.003,bevel=.0018)
    tube("Insignia | eye chasing",[(-.054,.326,1.872),(-.040,.331,1.875),(-.031,.329,1.873)],
         .0025,bronze_dark,ornament)
    tube("Insignia | ear rim",[(-.006,.323,1.892),(.011,.326,1.907),(.017,.323,1.892)],
         .0029,bronze,ornament)
    tube("Insignia | jaw chasing",[(-.066,.322,1.842),(-.047,.329,1.839),(-.031,.33,1.849)],
         .0024,bronze_dark,ornament)
    for i,z in enumerate((1.789,1.833,1.877)):
        tube(f"Side | vertical reinforcement {i+1}",[(.259,-.145,z-.006),(.277,-.113,z),
             (.285,-.075,z+.015)],.0049,gun,front,True)
    for i,(z,seat) in enumerate(((1.593,-.241),(1.675,-.272),(1.779,-.304),(1.903,-.311))):
        tube(f"Rear | stepped spine flange {i+1}",[(.045,seat+.035,z-.016),
             (.068,seat-.01,z),(.047,seat+.014,z+.014)],.011,gun,rear,True)
    tube("Rear | ceramic shield chase",[(.123,-.352,1.85),(.148,-.361,1.901),
         (.142,-.362,1.942),(.154,-.352,1.987)],.005,bronze,rear,True)
    panel("Rear | top bridge ferrule", [(-.073,2.068),(.073,2.068),(.103,2.021),
          (.077,1.986),(-.077,1.986),(-.103,2.021)],-.281,.053,ivory,rear,
          inset=.009,pocket=.015)
    panel("Front | chin-facing pilot latch",[(-.071,1.994),(.071,1.994),(.060,1.968),
          (-.06,1.968)],.146,.047,bronze,front,inset=.006,pocket=.008)

if opts.assemble:
    sys.path.insert(0,str(Path(__file__).resolve().parent))
    from david_components import build_components
    build_components(opts.parts_round, group, panel, loft, tube, finish, surface, datum,
                     ivory, olive, bronze, bronze_dark, steel, gun, gasket)

# The mounting pivot and shell origin are retained in metres.
def light(name, location, watts, size):
    data=bpy.data.lights.new(name,"AREA")
    data.energy=watts*(5.4 if opts.assemble else 1)
    data.shape="DISK"
    data.size=size*(1.8 if opts.assemble else 1)
    obj=bpy.data.objects.new(name,data)
    studio.objects.link(obj)
    obj.location=Vector(location)*(1.7 if opts.assemble else 1)
    obj.rotation_euler=(Vector((0,0,1.25 if opts.assemble else 1.72))-obj.location).to_track_quat("-Z","Y").to_euler()


world=bpy.data.worlds.new("Neutral studio")
world.use_nodes=True
world.node_tree.nodes.get("Background").inputs[0].default_value=(.25,.27,.30,1)
world.node_tree.nodes.get("Background").inputs[1].default_value=.6
scene.world=world
light("Large key",(1.4,2.5,3.4),91,1.8)
light("Neutral fill",(-2,1,2.4),79,1.6)
light("Rear key",(-.7,-2.2,2.9),103,1.55)
light("Low fill",(0,-1,.85),25,1.8)
camera=bpy.data.cameras.new("Orthographic torso inspection")
camera.type="ORTHO"
camera.ortho_scale=3.13 if opts.assemble else .96
obj=bpy.data.objects.new("Orthographic torso inspection",camera)
studio.objects.link(obj)
scene.camera=obj
angle=math.radians({None:33,"front":0,"profile":90,"back":180,
                    "quarter":33,"back_quarter":145}[opts.view])
distance=9 if opts.assemble else 3
obj.location=(math.sin(angle)*distance,math.cos(angle)*distance,1.60 if opts.assemble else 1.86)
obj.rotation_euler=(Vector((0,0,1.26 if opts.assemble else 1.712))-obj.location).to_track_quat("-Z","Y").to_euler()
if opts.assemble:
    floor_mat=surface("Studio | neutral slate",(.145,.155,.166),0,.83,0)
    floor_mesh=bpy.data.meshes.new("Studio floor")
    floor_mesh.from_pydata([(-120,-120,-.007),(120,-120,-.007),(120,120,-.007),(-120,120,-.007)],
                           [],[(0,1,2,3)])
    floor_mesh.materials.append(floor_mat)
    floor=bpy.data.objects.new("Studio floor",floor_mesh)
    studio.objects.link(floor)
    toward=Vector((-math.sin(angle),-math.cos(angle),0))
    across=Vector((math.cos(angle),-math.sin(angle),0))
    sweep_mesh=bpy.data.meshes.new("Studio sweep")
    sweep_mesh.from_pydata([toward*d+across*w+Vector((0,0,z))
                            for d,z in ((2,0),(2.8,0),(3.3,.12),(3.7,.43),
                                        (3.95,.9),(4.05,1.43),(4.15,8))
                            for w in (-10,10)],[],[(i,i+1,i+3,i+2) for i in range(0,12,2)])
    sweep_mesh.materials.append(floor_mat)
    sweep=bpy.data.objects.new("Studio sweep",sweep_mesh)
    studio.objects.link(sweep)
    for face in sweep_mesh.polygons:
        face.use_smooth=True
scene.render.engine="CYCLES"
scene.cycles.samples=opts.samples
scene.cycles.use_denoising=True
scene.render.resolution_x=scene.render.resolution_y=opts.resolution
scene.render.resolution_percentage=100
scene.render.image_settings.file_format="PNG"
if opts.view:
    scene.render.filepath=str((opts.out/(opts.view+".png")).resolve())
    bpy.ops.render.render(write_still=True)
else:
    for member in studio.objects:
        member.hide_set(True)
    for screen in bpy.data.screens:
        for area in screen.areas:
            if area.type=="VIEW_3D":
                space=area.spaces.active
                space.overlay.show_overlays=False
                space.shading.color_type="MATERIAL"
                space.region_3d.view_location=(0,0,1.26 if opts.assemble else 1.72)
                space.region_3d.view_distance=4.7 if opts.assemble else 1.51
                space.region_3d.view_rotation=obj.rotation_euler.to_quaternion()
    bpy.context.preferences.filepaths.save_version=0
    bpy.ops.wm.save_as_mainfile(filepath=str((opts.out/("david_character.blend" if opts.assemble else "david_torso.blend")).resolve()))
