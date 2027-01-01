"""David stage-four assemblies, measured against the approved blockout."""
import math

import bmesh
import bpy
from mathutils import Matrix, Vector


def build_components(revision, group, panel, loft, tube, finish, surface, datum,
                     ivory, olive, bronze, bronze_dark, steel, gun, gasket):
    refined=revision>=2
    final=revision==3
    helmet=group("06 | Helmet and crown")
    arms=group("07 | Shoulder, arm and hand")
    pelvis=group("08 | Pelvis and belt equipment")
    legs=group("09 | Leg and foot")
    cloth=group("10 | Brooch and mantle")
    sling=group("11 | Forearm launcher")
    sword=group("12 | Hip sword")
    boleadora=group("13 | Detachable boleadora")
    visor=surface("Cockpit | green optical glass",(.13,.24,.056),.19,.25,0,.36)
    canvas=surface("Mantle | oxblood dyed textile",(.185,.029,.027) if refined else (.27,.043,.037),0,.79,.001)
    leather=surface("Belt | dyed leather",(.15,.077,.042),0,.69,.001)
    embroidery=surface("Mantle | bronze thread",(.46,.26,.091),.29,.63,.0005)

    def plate(name, outline, y, depth, material, collection, mirrored=False, **options):
        return panel(name,outline,y,depth,material,collection,mirrored,**options)

    def limb_loft(name, profiles, material, collection, mirrored=True, curved=True):
        return loft(name,[(z,x,y,w,d) for x,y,z,w,d in profiles],
                    material,collection,mirrored,curved)

    def link(name, a, b, radius, material, collection, mirrored=False):
        return tube(name,[a,b],radius,material,collection,mirrored)

    def fasteners(prefix, positions, collection, mirrored=False):
        for i,(x,y,z) in enumerate(positions):
            s=1 if y>=0 else -1
            link(f"{prefix} | fastening seat {i+1}",(x,y-s*.003,z),(x,y+s*.006,z),
                 .007,gun,collection,mirrored)
            link(f"{prefix} | bolt {i+1}",(x,y+s*.005,z),(x,y+s*.009,z),
                 .004,bronze,collection,mirrored)

    def pivot(collection, name, parent=None, location=(0,0,0)):
        marker=bpy.data.objects.new(name,None)
        collection.objects.link(marker)
        marker.empty_display_size=.045
        marker.location=location
        marker.parent=parent
        bpy.context.view_layer.update()
        return marker

    def mount(objects, marker):
        bpy.context.view_layer.update()
        for obj in objects:
            world=obj.matrix_world.copy()
            obj.parent=marker
            obj.matrix_world=world

    def articulation(name, x, y, z, radius, width, collection):
        link(name+" | fork",(x-width*.5,y,z),(x+width*.5,y,z),radius,gun,collection,True)
        link(name+" | journal",(x+width*.46,y,z),(x+width*.56,y,z),radius*.83,
             steel,collection,True)
        link(name+" | bronze bearing",(x+width*.55,y,z),(x+width*.68,y,z),
             radius*.67,bronze,collection,True)
        link(name+" | center cap",(x+width*.67,y,z),(x+width*.72,y,z),
             radius*.44,bronze_dark,collection,True)

    def armor_band(name, x, y, z, width, depth, height, collection, material,
                   mirrored=True):
        return loft(name,[(z-height*.5,x,y,width*.86,depth*.9),(z-height*.25,x,y,width,depth),
                   (z+height*.25,x,y,width,depth),(z+height*.5,x,y,width*.93,depth*.92)],
                   material,collection,mirrored,True)

    # Head and crown. The optic sits inside a collar and beneath a curled brow.
    loft("Head | pressure helmet",[(2.086,0,.026,.142,.148),(2.117,0,.025,.215,.238),
         (2.197,0,-.019,.288,.289),(2.304,0,-.03,.304,.309),
         (2.377,0,-.04,.264,.285)],gun,helmet,curved=True)
    loft("Head | formed ceramic brow",[(2.249,0,-.015,.327,.324),
         (2.278,0,-.02,.338,.334),(2.348,0,-.043,.286,.3),
         (2.394,0,-.049,.224,.236),(2.409,0,-.056,.158,.181)],
         ivory,helmet,curved=True)
    plate("Head | inset visor gasket",[(-.142,2.27),(-.119,2.218),(-.045,2.196),
          (.045,2.196),(.119,2.218),(.142,2.27),(.101,2.266),(0,2.251),
          (-.101,2.266)],.141,.058,gasket,helmet,inset=.004,bevel=.002)
    plate("Head | green visor",[(-.126,2.259),(-.107,2.23),(-.042,2.21),(.042,2.21),
          (.107,2.23),(.126,2.259),(.082,2.254),(0,2.242),(-.082,2.254)],
          .175 if refined else .17,.022,visor,helmet,inset=.003,bevel=.0017)
    plate("Head | vented cheek shells",[(.066,2.119),(.12,2.097),(.165,2.16),
          (.174,2.247),(.147,2.269),(.106,2.222),(.085,2.169)],.133,.081,
          ivory,helmet,True,inset=.006,pocket=.003 if refined else .008,slant=-.28)
    for n in range(3):
        z=2.147+n*.014
        tube(f"Head | cheek louver {n+1}",[(.104,.162,z),(.138,.151,z+.016)],
             .0029,steel,helmet,True)
    plate("Head | tapered chin",[(-.081,2.156),(-.064,2.094),(-.021,2.074),
          (.021,2.074),(.064,2.094),(.081,2.156),(.044,2.17),(-.044,2.17)],
          .147,.066,ivory,helmet,inset=.008,pocket=0 if refined else .006)
    articulation("Head | rotary ear seal",.145,-.029,2.22,.074,.065,helmet)
    plate("Head | ceramic temple covers",[(.157,2.161),(.19,2.181),(.202,2.24),
          (.188,2.292),(.153,2.307),(.139,2.252)],.064,.086,ivory,helmet,True,
          inset=.007,pocket=.008,slant=-.11)
    armor_band("Crown | rolled fillet and band",0,-.034,2.389,.335,.310,.070,
               helmet,bronze,False)
    for sign in (-1,1):
        tube("Crown | raised fillet",[(.157*math.sin(math.tau*i/72),
             -.034+.149*math.cos(math.tau*i/72),2.389+sign*.028-.015*math.cos(math.tau*i/72))
             for i in range(73)],.0038,bronze_dark,helmet,False,False)
    for i in range(11):
        a=math.tau*i/11
        h=.068+.044*max(math.cos(a),0)**8 if refined else .077+.064*max(math.cos(a),0)**8
        base=[(-.050,0),(-.020,.020),(-.026,h*.72),(0,h),(.023,h*.73),
              (.017,.022),(.05,0),(0,-.021)]
        crest=plate(f"Crown | forged point {i+1}",[(x,2.398+z) for x,z in base],
                    .143,.020,bronze,helmet,inset=.003,pocket=0 if refined else .004,bevel=.0017)
        crest.data.transform(Matrix.Translation((0,-.032,0))@Matrix.Rotation(a,4,'Z'))
        if i%2==0:
            x,y=.155*math.sin(a),-.032+.149*math.cos(a)
            link(f"Crown | punched rivet {i+1}",(x,y,2.377),
                 (x+.005*math.sin(a),y+.006*math.cos(a),2.377),.006,bronze,helmet)
    if final:
        plate("Crown | raised central cartouche",[(0,2.508),(.022,2.47),(.023,2.408),
              (0,2.386),(-.023,2.408),(-.022,2.47)],.119,.026,bronze,helmet,
              inset=.003,pocket=.003,bevel=.0021)
        plate("Crown | burnished cartouche face",[(0,2.485),(.014,2.46),(.012,2.419),
              (0,2.406),(-.012,2.419),(-.014,2.46)],.134,.013,bronze,helmet,
              inset=.002,bevel=.0014)
    head_pivot=pivot(helmet,"Neck | head pivot",datum,(0,0,.69))
    mount([obj for obj in helmet.objects if obj.type=="MESH"],head_pivot)

    # Arms: shoulder caps suspended over bearing rings and the primary arm link.
    articulation("Shoulder | ring and trunnion",.414,.007,1.939,.102,.151,arms)
    loft("Shoulder | flared inner skirt",[(1.782,.481,-.002,.116,.21),
         (1.829,.46,-.008,.232,.297),(1.917,.426,-.018,.25,.312),
         (2.017,.388,-.021,.164,.247)],olive,arms,True,True)
    loft("Shoulder | rolled ceramic pauldron",[(1.837,.433,-.002,.28,.32),
         (1.871,.437,-.002,.312,.352),(1.961,.416,-.012,.281,.322),
         (2.057,.387,-.018,.229,.258),(2.101,.365,-.023,.124,.168)],
         ivory,arms,True,True)
    pauldron_edge=[(.315,2.06),(.33,1.963),(.364,1.91),(.431,1.92),(.503,1.873),
                   (.566,1.878),(.572,1.909),(.548,1.924),(.502,1.927),
                   (.438,1.96),(.384,1.95),(.359,2.004),(.341,2.079)]
    plate("Shoulder | chased bronze trim",pauldron_edge,.166 if refined else .144,.032,bronze,arms,True,
          inset=.005,pocket=.004,slant=-.16,bevel=.0024)
    tube("Shoulder | rolled trim bead",[(x,y+(.022 if refined else 0),z) for x,y,z in
         ((.329,.173,2.053),(.347,.171,1.969),(.379,.165,1.935),(.435,.157,1.946),
          (.509,.142,1.911),(.559,.132,1.901))],
         .004,bronze,arms,True)
    for i in range(5):
        x=.388+i*.031
        z=1.936-.036*i/4
        plate(f"Shoulder | trim engraving {i+1}",[(x,z+.009),(x+.018,z+.002),
              (x+.007,z-.01),(x-.005,z-.003)],.163+(.022 if refined else 0)-.012*i/4,.008,bronze_dark,
              arms,True,inset=0,bevel=.001)
    if final:
        plate("Shoulder | rear bronze flange",[(.313,2.062),(.336,1.982),(.371,1.942),
              (.458,1.934),(.535,1.879),(.563,1.891),(.547,1.923),(.469,1.971),
              (.393,1.977),(.36,2.027),(.343,2.084)],-.16,.034,bronze,arms,True,
              inset=.005,pocket=.004,slant=.13,bevel=.0025)
        for t in (math.pi/2,-math.pi/2):
            tube("Shoulder | star cartouche",[(.459+.025*math.cos(t+math.tau*i/3),
                 .152,1.994+.026*math.sin(t+math.tau*i/3)) for i in range(4)],
                 .0024,bronze,arms,smooth=False)
    loft("Upper arm | tapered plate",[(1.672,.472,.006,.121,.151),
         (1.704,.469,.019,.16,.187),(1.825,.438,.012,.176,.19),
         (1.883,.419,.002,.121,.142)],ivory,arms,True,True)
    tube("Upper arm | articulated inner cable",[(.436,-.044,1.899),(.492,-.07,1.825),
         (.511,-.069,1.731),(.484,-.032,1.646)],.011,gasket,arms,True)
    articulation("Elbow | exposed toothed pivot",.475,.002,1.64,.067,.129,arms)
    for i in range(4):
        z=1.588+.026*i
        tube(f"Elbow | bus rib {i+1}",[(.437,.052,z),(.475,.061,z+.002),(.503,.051,z)],
             .005,gun,arms,True)
    loft("Forearm | beveled ceramic shell",[(1.301,.522,.028,.135,.157),
         (1.334,.517,.029,.174,.193),(1.502,.493,.015,.188,.207),
         (1.566,.477,.005,.174,.185),(1.599,.473,-.005,.126,.139)],
         ivory,arms,True,True)
    armor_band("Forearm | isolated wrist seal",.522,.027,1.29,.151,.161,.054,arms,gasket)
    plate("Forearm | mount cheek",[(.493,1.551),(.522,1.582),(.558,1.539),
          (.582,1.38),(.546,1.353),(.512,1.397)],.102,.037,olive,arms,True,
          inset=.006,pocket=.006,slant=-.12)
    fasteners("Arm",[(.456,.112,1.767),(.491,.134,1.368),(.545,.117,1.451)],arms,True)
    loft("Hands | armored metacarpal",[(1.123,.55,.039,.092,.080),
         (1.149,.547,.037,.128,.104),(1.241,.532,.031,.117,.105),
         (1.283,.522,.027,.099,.1)],gun,arms,True,True)
    plate("Hands | ceramic back plate",[(.486,1.243),(.546,1.259),(.584,1.211),
          (.58,1.151),(.514,1.148),(.487,1.182)],.087,.033,ivory,arms,True,inset=.006)
    for side in (-1,1):
        for i in range(4):
            x=side*(.512+i*.023)
            knuckle=(x,.046,1.153)
            middle=(x+side*.004,.064,1.107-.004*i)
            tip=(x+side*.002,.096 if side>0 else .066,1.073-.004*i)
            tube(f"Hand {side:+} | phalanx {i+1} | upper",[knuckle,middle],.0109,gun,arms)
            tube(f"Hand {side:+} | phalanx {i+1} | lower",[middle,tip],.0092,gun,arms)
        tube(f"Hand {side:+} | thumb",[(side*.495,.043,1.21),(side*.479,.065,1.163),
             (side*.486,.089,1.131)],.013,gun,arms)

    # Pelvic load bearing frame, separate curved skirts, belt and cable guides.
    loft("Pelvis | hip load frame",[(1.112,0,.001,.32,.257),(1.211,0,.004,.531,.331),
         (1.329,0,-.014,.491,.319),(1.386,0,-.022,.375,.285)],gun,pelvis,curved=True)
    for y in (.18,-.186):
        plate("Pelvis | individual hip shield",[(.074,1.345),(.23,1.398),(.283,1.351),
              (.252,1.273),(.145,1.231),(.099,1.262)],y,.066,ivory,pelvis,True,inset=.009)
        plate("Pelvis | floating central skirt",[(-.104,1.353),(.104,1.353),(.088,1.258),
              (.061,1.125),(-.061,1.125),(-.088,1.258)],y+.029 if y>0 else y-.029,
              .074,ivory,pelvis,inset=.010)
        plate("Pelvis | olive toe of skirt",[(-.06,1.219),(.06,1.219),(.054,1.117),
              (-.054,1.117)],y+.061 if y>0 else y-.061,.035,olive,pelvis,inset=.005)
    armor_band("Pelvis | service belt",0,-.005,1.325,.49,.353,.074,pelvis,leather,False)
    plate("Pelvis | belt buckle",[(-.052,1.369),(.052,1.369),(.045,1.305),(-.047,1.305)],
          .205,.047,bronze,pelvis,inset=.006,pocket=.006)
    plate("Belt | receiver and field pouch",[(.263,1.398),(.348,1.39),(.389,1.305),
          (.36,1.181),(.285,1.187),(.253,1.263)],-.159,.095,leather,pelvis,
          inset=.009,pocket=.010,slant=.14)
    plate("Belt | pouch closure",[(.269,1.401),(.349,1.393),(.359,1.344),(.316,1.327),
          (.278,1.353)],-.192,.052,leather,pelvis,inset=.007)
    plate("Belt | thigh accessory",[(.279,1.373),(.358,1.358),(.396,1.201),
          (.423,.993),(.39,.934),(.358,.954),(.324,1.166)],.142,.077,gun,pelvis,
          inset=.008,pocket=.011,slant=-.17)
    fasteners("Pelvis",[(.206,.194,1.363),(.217,-.196,1.355)],pelvis,True)

    # Thigh plates use shaped cross sections. Mechanical hard stops remain visible.
    articulation("Hip | cantilever bearing",.239,-.001,1.307,.083,.114,legs)
    limb_loft("Thigh | rear curved service shell",[(.319,-.018,.81,.151,.16),
         (.313,-.039,.888,.209,.228),(.268,-.048,1.153,.231,.241),
         (.25,-.047,1.248,.201,.21)],gun,legs,True,True)
    if final:
        limb_loft("Thigh | posterior ceramic shell",[(.314,-.073,.815,.147,.138),
                 (.309,-.085,.842,.193,.169),(.295,-.087,.976,.217,.186),
                 (.276,-.074,1.079,.201,.174),(.27,-.061,1.102,.156,.141)],
                 ivory,legs)
        plate("Thigh | rear guide recess",[(.277,.967),(.315,.98),(.347,.961),
              (.358,.862),(.322,.836),(.293,.856)],-.169,.036,gun,legs,True,
              inset=.006,pocket=.009,slant=.08)
    limb_loft("Thigh | tapered ceramic shell",[(.314,.042,.829,.177,.191),
         (.309,.055,.877,.219,.234),(.277,.05,1.054,.243,.261),
         (.249,.035,1.202,.245,.257),(.245,.028,1.253,.195,.226)],
         ivory,legs,True,True)
    restraint_offsets=(.061,) if final else (.044,-.050)
    for y in restraint_offsets:
        armor_band("Thigh | shaped restraint",.278,y,1.055,.251,.278,.039 if final else .047,
                   legs,leather)
    plate("Thigh | olive registration inset",[(.221,1.223),(.326,1.2),(.325,1.126),
          (.243,1.14)],.177,.041,olive,legs,True,inset=.006)
    articulation("Knee | dual side bearing",.32,.038,.75,.096,.194,legs)
    limb_loft("Knee | articulated inner arch",[(.332,.021,.637,.147,.165),
         (.326,.034,.714,.18,.185),(.319,.042,.797,.184,.188),
         (.315,.032,.871,.143,.146)],gun,legs,True,True)
    limb_loft("Knee | wraparound olive guard",[(.335,.119,.593,.126,.132),
         (.329,.161,.647,.177,.173),(.324,.168,.781,.22,.178),
         (.317,.136,.859,.185,.153),(.315,.103,.884,.135,.112)],
         olive,legs,True,True)
    plate("Knee | olive crest panel",[(.235,.827),(.316,.851),(.409,.807),
          (.38,.69),(.325,.649),(.271,.68)],.246,.028,olive,legs,True,inset=.007)
    for s in (-1,1):
        x=s*.321
        if s>0:
            for t in (math.pi/2,-math.pi/2):
                path=[(x+.047*math.cos(t+math.tau*i/3),.264,.761+.047*math.sin(t+math.tau*i/3))
                      for i in range(4)]
                tube("Knee | star inlay",path,.0034,bronze,legs,smooth=False)
        else:
            tube("Knee | lyre inlay",[(x-.041,.264,.803),(x-.032,.266,.735),
                 (x,.267,.713),(x+.032,.266,.735),(x+.041,.264,.803)],.0034,bronze,legs)
            for i in range(-2,3):
                link("Knee | lyre string",(x+i*.012,.264,.792),(x+i*.009,.265,.725),
                     .0017,bronze,legs)
    limb_loft("Shin | curved ceramic greave",[(.38,.037,.231,.187,.198),
         (.369,.027,.293,.211,.244),(.357,.044,.434,.202,.223),
         (.347,.021,.528,.236,.275),(.341,.004,.607,.253,.303),
         (.33,.032,.67,.197,.253)],ivory,legs,True,True)
    limb_loft("Calf | posterior olive shroud",[(.398,-.09,.442,.125,.16),
         (.396,-.106,.504,.181,.217),(.382,-.102,.594,.216,.233),
         (.368,-.081,.672,.171,.209),(.346,-.055,.703,.116,.15)],olive,legs,True,True)
    plate("Shin | recessed cooling duct",[(.293,.532),(.361,.547),(.415,.528),
          (.426,.427),(.387,.396),(.314,.414)],.187 if final else .151,.064,gun,legs,True,inset=.008,pocket=.012)
    for i in range(4):
        z=.439+i*.021
        link(f"Shin | duct louver {i+1}",(.321,.168 if final else .144,z),(.393,.168 if final else .144,z+.006),.003,steel,legs,True)
    plate("Calf | rear service inspection door",[(.278,.596),(.358,.627),(.423,.586),
          (.411,.456),(.363,.415),(.31,.449)],-.191,.056,ivory,legs,True,inset=.008,pocket=.010)
    articulation("Ankle | hinge",.38,-.025,.23,.070,.171,legs)

    def boot(name, profiles, material):
        obj=limb_loft(name,profiles,material,legs)
        anchor=Vector((.38,-.025,0))
        obj.data.transform(Matrix.Translation(anchor)@Matrix.Rotation(math.radians(-18),4,"Z")@
                           Matrix.Translation(-anchor))
        return obj

    boot("Foot | wraparound olive toe",[(.38,.123,.034,.307,.644),(.38,.138,.068,.304,.686),
         (.38,.124,.108,.285,.633),(.38,.09,.142,.258,.524)],olive)
    boot("Foot | curved ceramic instep",[(.38,.114,.091,.273,.602),(.38,.098,.128,.273,.527),
         (.38,.03,.184,.223,.344),(.38,-.015,.23,.183,.238)],ivory)
    boot("Foot | continuous rubber subsole",[(.38,.139,.014,.302,.664),(.38,.143,.03,.316,.686),
         (.38,.143,.054,.304,.677)],gasket)
    for i in range(7):
        y=-.14+i*.077
        width=.232+.044*math.sin(math.pi*i/6)
        boot(f"Foot | traction bar {i+1}",[(.38,y,0,width,.052),(.38,y,.011,width+.015,.060),
             (.38,y,.026,width,.054)],gun)
    if final:
        plate("Ankle | overlapping armored cuff",[(.261,.222),(.302,.281),(.412,.29),
              (.485,.245),(.507,.194),(.479,.175),(.418,.207),(.324,.202),(.294,.182)],
              .124,.076,ivory,legs,True,inset=.006,bevel=.003)
        plate("Calf | lateral olive knee wing",[(.413,.758),(.463,.681),(.454,.553),
              (.416,.472),(.38,.552),(.398,.648)],.078,.132,olive,legs,True,
              inset=.008,slant=-.5,bevel=.005)
    fasteners("Leg",[(.283,.183,1.176),(.29,.182,.9),(.372,.154,.315)],legs,True)

    # Mechanical launcher, independent thrown projectile and hip-carried sword.
    def rail_frame(name, a, b, r, material):
        return link(name,a,b,r,material,sling)
    a=Vector((.767,.075,.951))
    b=Vector((.568,.08,1.406))
    v=b-a
    for k,dx in enumerate((-.041,.04)):
        p=a+Vector((dx,.023,0))
        q=b+Vector((dx,.023,0))
        rail_frame(f"Launcher | guide rail {k+1}",p,q,.019,steel)
        for i,t in enumerate((.05,.34,.69,.92)):
            rail_frame(f"Launcher | guide shoe {k+1}.{i+1}",p+v*t,p+v*(t+.055),.024,
                       bronze if i in (0,3) else gun)
    plate("Launcher | curved receiver casing",[(.507,1.4),(.574,1.45),(.645,1.389),
          (.682,1.268),(.667,1.201),(.594,1.193),(.541,1.282)],.092,.083,gun,sling,
          inset=.009,pocket=.011,slant=-.10)
    for i,t in enumerate((.15,.47,.81)):
        p=a+v*t
        q=p+v*.054
        rail_frame(f"Launcher | transverse yoke {i+1}",p,q,.046,bronze if i==0 else olive)
    armor_band("Launcher | forearm cuff",.523,.024,1.361,.186,.209,.047,sling,leather,False)
    if final:
        for i,dx in enumerate((-.041,.04)):
            p=a+Vector((dx,.023,0))
            rail_frame(f"Launcher | collared muzzle {i+1}",p-v*.047,p+v*.02,.028,bronze)
            rail_frame(f"Launcher | muzzle shadow {i+1}",p-v*.053,p-v*.045,.017,gasket)
    launcher_pivot=pivot(sling,"Launcher | forearm attachment",datum,(.523,.024,-.039))
    mount([obj for obj in sling.objects if obj.type=="MESH"],launcher_pivot)
    grip=(.544,.102,1.133)
    release=pivot(boleadora,"Boleadora | release pivot",None,grip)
    release["attachment"]="RightHand"
    for i,(x,y,z) in enumerate(((.628,.118,.698),(.562,.155,.641))):
        tube(f"Boleadora | cord {i+1}",[grip,(.552-i*.02,.107,1.032),
             (x-.021,y-.017,z+.193),(x,y,z+.065)],.0065,leather,boleadora)
        for j in range(5):
            link(f"Boleadora | binding {i+1}.{j+1}",(x,y,z+.064+j*.006),
                 (x,y,z+.068+j*.006),.0096,bronze,boleadora)
        loft(f"Boleadora | steel weight {i+1}",[(z-.061,x,y,.045,.044),
             (z-.039,x,y,.105,.101),(z,x,y,.126,.12),(z+.037,x,y,.107,.102),
             (z+.061,x,y,.044,.043)],steel,boleadora,curved=True)
        for k in (-1,1):
            tube(f"Boleadora | weight cage {i+1}.{k}",[(x,y,z+.063),
                 (x+k*.045,y+.026,z+.027),(x+k*.053,y+.025,z-.028),
                 (x,y+.01,z-.064)],.0063,bronze,boleadora)
    mount([obj for obj in boleadora.objects if obj.type=="MESH"],release)
    grip_top=Vector((-.316,.144,1.455))
    guard=Vector((-.39,.157,1.208))
    tip=Vector((-.595,.151,.46))
    link("Sword | tang and wrapped grip",guard,grip_top,.019,leather,sword)
    for i in range(8):
        p=guard.lerp(grip_top,.15+i*.092)
        link(f"Sword | grip ring {i+1}",p,p+(grip_top-guard)*.027,.021,bronze,sword)
    link("Sword | shaped pommel",grip_top,grip_top+Vector((.006,0,.048)),.026,bronze,sword)
    plate("Sword | forged swept guard",[(-.328,1.242),(-.348,1.268),(-.395,1.234),
          (-.456,1.252),(-.486,1.235),(-.47,1.192),(-.422,1.192),(-.39,1.169),
          (-.354,1.196)],.154,.068,bronze,sword,inset=.008,pocket=.008)
    blade=bmesh.new()
    axis=(tip-guard).normalized()
    across=Vector((axis.z,0,-axis.x)).normalized()
    rings=[]
    for t,w,d in ((0,.056,.017),(.126,.057,.016),(.65,.047,.011),(.883,.035,.007),(1,.001,.001)):
        p=guard.lerp(tip,t)
        rings.append([blade.verts.new(p+across*x+Vector((0,y,0))) for x,y in
                      ((-w,0),(-w*.62,-d),(w*.62,-d),(w,0),(w*.62,d),(-w*.62,d))])
    blade.faces.new(list(reversed(rings[0])))
    for a,b in zip(rings,rings[1:]):
        for j in range(6):
            i=(j+1)%6
            blade.faces.new((a[j],a[i],b[i],b[j]))
    blade.faces.new(rings[-1])
    finish("Sword | tapered six-facet blade",blade,[steel],sword,bevel=.0018)
    tube("Sword | inset fuller edge",[(guard.x,guard.y+.017,guard.z),
         (guard.x*.62+tip.x*.38,.169,guard.z*.62+tip.z*.38),
         (guard.x*.18+tip.x*.82,.161,guard.z*.18+tip.z*.82)],.003,gun,sword)
    if final:
        for s in (-1,1):
            path=[]
            for t,w in ((.06,.054),(.135,.057),(.66,.046),(.879,.035),(.988,.004)):
                q=guard.lerp(tip,t)+across*(s*w*.96)
                path.append((q.x,q.y+.002,q.z))
            tube("Sword | bright ground edge",path,.0023,steel,sword,smooth=False)
    sword_pivot=pivot(sword,"Sword | hip attachment",datum,(-.329,.137,-.024))
    mount([obj for obj in sword.objects if obj.type=="MESH"],sword_pivot)

    # One unilateral mantle, with real outline losses. The main rear thrusters stay exposed.
    steps_u,steps_t=60,70
    cloth_mesh=bmesh.new()
    sheet=[]
    def drape(u,t):
        x=(-.47+.18*u)*(1-t)+(-.95+.68*u)*t
        y=-.293+.231*(1-u)**4*(1-t)**5-.101*math.sin(2.28*t)
        y+=((.024+.031*t)*math.sin(math.tau*(3.6*u+.18*t))+
            .015*math.sin(math.tau*(8*u-.32*t)))
        z=2.084-(1.40-.22*u)*t+.033*math.sin(math.pi*u)*(1-t)
        z-=.182*t**5*math.sin(math.pi*(u*.95+.13))**2
        z+=(.044*math.sin(46*u)+.023*math.sin(101*u))*t**7
        if refined:
            # Broaden the front-facing turn at the arm without covering the pack.
            y+=.068*(1-u)**5*math.sin(math.pi*t)
        return (x,y,z)

    for j in range(steps_t+1):
        t=j/steps_t
        sheet.append([cloth_mesh.verts.new(drape(i/steps_u,t)) for i in range(steps_u+1)])
    for j in range(steps_t):
        for i in range(steps_u):
            u,t=(i+.5)/steps_u,(j+.5)/steps_t
            tear=any(abs((u-x)/w)+abs((t-z)/h)<1 for x,z,w,h in
                     ((.08,.962,.021,.039),(.28,.995,.027,.08),(.65,.9,.014,.027),(.86,.982,.029,.071)))
            if not tear:
                cloth_mesh.faces.new((sheet[j][i],sheet[j+1][i],sheet[j+1][i+1],sheet[j][i+1]))
    isolated=[v for v in cloth_mesh.verts if not v.link_edges]
    bmesh.ops.delete(cloth_mesh,geom=isolated,context="VERTS")
    cape=finish("Mantle | tailored asymmetric sweep",cloth_mesh,[canvas],cloth,bevel=0)
    cape.modifiers.remove(cape.modifiers[-1])
    smoothing=cape.modifiers.new("Cloth subdivision","SUBSURF")
    smoothing.levels=smoothing.render_levels=1
    cape.modifiers.new("Fabric thickness","SOLIDIFY").thickness=.0035
    for k in range(7):
        tube(f"Mantle | gathered shoulder fold {k+1}",[(-.259,.229,1.972+k*.003),
             (-.367,.202-k*.007,2.065+k*.009),(-.455,.078-k*.02,2.107+k*.004),
             (-.419,-.125-k*.018,2.107),drape(.13+k*.079,.035)],
             .014+.0012*k,canvas,cloth)
    clasp=(-.255,.245,1.994)
    for i,(r,y) in enumerate(((.055,.266),(.046,.279),(.032,.29),(.018,.3))):
        link(f"Mantle | clasp casting {i+1}",clasp,(-.255,y,1.994),r,
             bronze_dark if i==0 else bronze,cloth)
    for i in range(14):
        t=math.tau*i/14
        x,z=-.255+.04*math.cos(t),1.994+.04*math.sin(t)
        link(f"Mantle | clasp rivet {i+1}",(x,.276,z),(x,.285,z),.0035,bronze,cloth)
    for k,u in enumerate((.037,.065)):
        tube(f"Mantle | woven border {k+1}",[(x,y-.003,z) for x,y,z in
             (drape(u,t/100) for t in range(11,89))],.0029,embroidery,cloth,smooth=False)
    if final:
        for k,u in enumerate((.893,.917)):
            tube(f"Mantle | inner border {k+1}",[(x,y-.004,z) for x,y,z in
                 (drape(u,t/100) for t in range(14,83))],.0027,embroidery,cloth,smooth=False)
        for i in range(4):
            t=.44+i*.073
            x,y,z=drape(.065,t)
            tube(f"Mantle | border scroll {i+1}",[(x,y-.005,z),(x+.018,y-.009,z+.012),
                 (x+.026,y-.006,z-.002)],.0021,embroidery,cloth)


    if refined:
        def thread(name, coordinates, radius=.0027):
            path=[]
            for u,t in coordinates:
                x,y,z=drape(.49+u*.29,.51+t*.106)
                path.append((x,y-.006,z))
            tube("Mantle | "+name,path,radius,embroidery,cloth)

        thread("embroidered lion profile",[(.57,.66),(.34,.83),(.26,.7),(.12,.77),
               (.16,.51),(-.02,.65),(-.19,.49),(-.16,.36),(-.49,.30),
               (-.57,.12),(-.46,-.02),(-.61,-.13),(-.5,-.31),(-.26,-.35),
               (-.05,-.53),(.14,-.58),(.3,-.76),(.43,-.7),(.42,-.55),
               (.61,-.40),(.71,-.14),(.59,.27),(.57,.66)])
        thread("lion eye",[(-.43,-.15),(-.24,-.21),(-.12,-.16)])
        thread("lion jaw",[(-.49,.17),(-.26,.20),(-.12,.29)])
        for k in range(5):
            t=k/4
            thread(f"lion mane {k+1}",[(.15+.18*t,-.47+.16*t),
                   (.38+.17*t,-.34+.26*t),(.42+.17*t,.1+.17*t),
                   (.25+.21*t,.67+.1*t)],.0023)
        for s in (-1,1):
            outline=[(s*(.4+.54*math.sin(i*math.pi/32)),.98-i*.066) for i in range(32)]
            thread(f"laurel {s:+}",outline,.0025)
            for k,(u,t) in enumerate(outline[5:29:4]):
                for d in (-1,1):
                    thread(f"laurel {s:+}.{k}.{d}",[(u,t),(u+s*.09,t-.083*d),
                           (u+s*.142,t-.19*d)],.0025)


    # Articulation guides from the approved blockout. Meshes retain edit-time mirroring.
    guides=group("14 | Articulation guides")
    joints={"Shoulder":(.435,0,1.94),"Elbow":(.475,.005,1.64),
            "Wrist":(.522,.035,1.30),"Hip":(.24,0,1.34),
            "Knee":(.32,.035,.75),"Ankle":(.38,-.025,.23)}
    for name,(x,y,z) in joints.items():
        for side,sign in (("R",1),("L",-1)):
            marker=pivot(guides,f"{name}.{side} | joint datum",datum,(sign*x,y,z-1.4))
            marker.hide_render=True
