"""Reference-edition geometry, executed in the David builder's model space."""


def inlay(points, y, thickness=.006, color=gold):
    hose([(x, y, z) for x, z in points], thickness, color, 12)


def outline(points, y, thickness=.006, color=gold):
    inlay(points + points[:1], y, thickness, color)


def rosette(x, y, z, r, petals):
    contour = []
    for i in range(petals * 16 + 1):
        a = tau * i / (petals * 16)
        d = r * (.72 + .28 * cos(a * petals))
        contour.append((x + d * cos(a), z + d * sin(a)))
    inlay(contour, y, r * .095)
    pin((x, y-.005, z), (x, y+.004, z), r*.22, brass, 24)


joint = 'Head'
# Continuous crown band wrapped around the helmet. Spires rise from the band.
steps = 160
def crown_ring(radius_x, radius_y, z):
    return [(radius_x * sin(tau*i/steps), -.02 + radius_y*cos(tau*i/steps),
             z-.026*cos(tau*i/steps)) for i in range(steps)]

bridge([crown_ring(.175,.194,2.204), crown_ring(.194,.217,2.219),
        crown_ring(.199,.22,2.283), crown_ring(.187,.204,2.296)],
       [umber, bronze, brass])
for level, radii in [(2.223,(.196,.219)), (2.279,(.201,.222))]:
    ring = crown_ring(*radii, level)
    hose(ring+ring[:1], .004, gold, 10)
for i in range(12):
    a = (i/12)*tau
    tip = 2.385 + .144*max(0,cos(a))**15 + .059*abs(sin(a))**8
    def mount(offset, z, extra=0):
        t = a+offset
        return ((.199+extra)*sin(t), -.02+(.221+extra)*cos(t), z-.026*cos(t))
    profile = [(-.19,2.277),(-.072,2.335),(-.105,tip-.046),
               (0,tip),(.105,tip-.046),(.072,2.335),(.19,2.277), (0,2.256)]
    bridge([[mount(u,z,d) for u,z in profile] for d in (-.013,.004)], bronze)
    hose([mount(u,z,.006) for u,z in profile+profile[:1]], .004, brass, 10)
    p = V(mount(.255,2.25,.004))
    pin(p, p+V((sin(a),cos(a),0))*.007,.009,gold,16,.006)
panel([(0,2.171),(-.043,2.212),(-.04,2.283),(0,2.328),
       (.04,2.283),(.043,2.212)],.213,.043,umber)
outline([(0,2.182),(-.033,2.216),(-.03,2.277),(0,2.315),
         (.03,2.277),(.033,2.216)],.238,.006)
panel([(0,2.202),(-.019,2.227),(-.016,2.27),(0,2.294),
       (.016,2.27),(.019,2.227)],.241,.011,gold)
for s in (-1,1):
    panel([(s*x,z) for x,z in [(.062,1.957),(.125,1.941),(.182,2.02),
          (.176,2.079),(.107,2.046)]],.205,.068,iv)
    for k in range(4):
        inlay([(s*.117,1.972+k*.016),(s*.15,1.988+k*.016)],.243,.0035,graphite)

joint = 'Spine'
crest = [(-.193,1.762),(-.16,1.541),(-.108,1.511),(0,1.548),
         (.108,1.511),(.16,1.541),(.193,1.762),(.129,1.785),
         (.074,1.741),(-.074,1.741),(-.129,1.785)]
panel(crest,.33,.059,shade)
panel([(x*.93,1.65+(z-1.65)*.93) for x,z in crest],.361,.033,iv)
# Profile relief with individually swept locks, muzzle, ear and recessed eye.
relief_start = len(batches["Hull"].p)
relief_faces = len(batches["Hull"].faces)
for k in range(12):
    t = -.86 + k*.33
    x=.042+.068*cos(t)
    z=1.651+.083*sin(t)
    hose([(x-.03,.383,z+.013),(x,.408,z),(x+.014,.414,z-.032),
          (x+.006,.392,z-.056)], .012, bronze if k%3 else gold, 12)
lion = [(-.104,1.664),(-.091,1.687),(-.063,1.693),(-.045,1.715),
        (.006,1.732),(.032,1.746),(.051,1.735),(.045,1.696),
        (.065,1.672),(.039,1.613),(.013,1.584),(-.004,1.623),
        (-.055,1.628),(-.063,1.647),(-.09,1.645)]
panel(lion,.402,.034,bronze)
inlay([(-.101,1.663),(-.075,1.659),(-.057,1.668),(-.014,1.664),
       (.012,1.688),(.036,1.695)],.422,.005,gold)
inlay([(-.083,1.646),(-.063,1.645),(-.043,1.651)],.423,.003,umber)
inlay([(-.064,1.683),(-.037,1.691),(-.018,1.687)],.422,.004,umber)
inlay([(.019,1.712),(.033,1.732),(.038,1.718)],.423,.004,brass)
relief = batches["Hull"]
for i in range(relief_start, len(relief.p)):
    x,y,z = relief.p[i]
    relief.p[i] = (-x,y,z)
for i in range(relief_faces, len(relief.faces)):
    relief.faces[i] = tuple(reversed(relief.faces[i]))

for s in (-1,1):
    vine = [(s*(.175+.142*t/24),1.58+.12*(t/24)**1.7) for t in range(25)]
    inlay(vine,.276,.0035,bronze)
    for k,(x,z) in enumerate(vine[4:23:3]):
        d=1 if k%2 else -1
        panel([(x,z),(x+s*.012,z+d*.025),(x+s*.034,z+d*.036),
               (x+s*.029,z+d*.014)],.278,.007,gold)

# Stepped ceramic breastplate and exposed waist actuators.
for s in (-1,1):
    def mirrored_panel(shape, y, depth, color):
        panel([(s*x,z) for x,z in shape],y,depth,color)
    mirrored_panel([(.161,1.752),(.285,1.792),(.339,1.671),(.317,1.592),
                    (.176,1.57),(.123,1.622)],.291,.073,olive)
    mirrored_panel([(.173,1.735),(.281,1.771),(.318,1.675),(.306,1.648),
                    (.169,1.616),(.146,1.643)],.335,.026,sage)
    inlay([(s*.166,1.617),(s*.309,1.648),(s*.318,1.671)],.35,.004,bronze)
    for j in range(5):
        x=.171+j*.023
        z=1.647+j*.009
        mirrored_panel([(x,z),(x+.018,z+.011),(x+.023,z+.04),
                        (x+.006,z+.028)],.35,.008,bronze)
    piston((s*.131,.278,1.195),(s*.256,.298,1.476),.027)
    mirrored_panel([(.064,1.521),(.136,1.531),(.168,1.483),
                    (.13,1.41),(.053,1.413)],.335,.058,iv)
    for x,z in [(.28,1.762),(.301,1.587),(.127,1.46)]:
        bolt(s*x,.35,z,.009)
panel([(-.123,1.403),(-.092,1.316),(.092,1.316),(.123,1.403),
       (.078,1.444),(-.078,1.444)],.31,.075,umber)
panel([(-.108,1.397),(-.08,1.333),(.08,1.333),(.108,1.397),
       (.065,1.427),(-.065,1.427)],.36,.026,shade)
joint = 'Hips'
for s in (-1,1):
    shield=[(s*x,z) for x,z in [(.072,1.111),(.23,1.164),(.30,1.131),
                               (.275,1.045),(.137,.996),(.102,1.022)]]
    panel(shield,.191,.085,shade)
    panel([(s*(.177+(abs(x)-.177)*.91),1.08+(z-1.08)*.89)
           for x,z in shield],.239,.026,iv)
    bolt(s*.221,.255,1.124,.017)
panel([(-.108,1.096),(-.081,.959),(-.063,.896),(.057,.896),
       (.088,.985),(.108,1.096),(.062,1.118),(-.062,1.118)],.251,.045,iv)
panel([(-.067,.957),(.067,.957),(.049,.904),(-.049,.904)],.277,.022,moss)
joint = 'Spine'

# Dense tailored cloth with a flared hem, longitudinal folds and cutouts.
joint = 'Spine'
cape = Batch()
batches['Cape'] = cape
width_steps, length_steps = 112, 110
verts, faces, colors = [], [], []
for j in range(length_steps+1):
    t = j/length_steps
    for i in range(width_steps+1):
        u = i/width_steps
        edge = (sin(49*u)+.5*sin(103*u)+.35*sin(191*u))*.024
        x = (-.34+.96*u)*(1-t) + (-.5+1.51*u)*t
        y = -.42+.48*u**8*(1-t)**3-.13*sin(pi*t)
        y += (.019+.057*t)*sin(tau*(5.2*u+.32*t))
        y += .016*sin(tau*(12*u-.7*t))
        # Clear the raised exhaust grille while preserving the shoulder gather.
        y -= .104 * sin(pi*u)**1.25 * (1-t)**3
        z = 1.92-(1.16+.22*u)*t+.079*sin(pi*u)*(1-t)
        z += edge * t**9
        verts.append((-x,y,z))
holes = [(0.23,.94,.012,.028),(.68,.91,.009,.036),(.91,.89,.011,.023),
         (.94,.98,.012,.061),(.38,.995,.023,.083),(.78,1,.018,.042)]
fold_colors = ['4A171A','571C21','632527','70292C','7D3434','8B3C3A']
for j in range(length_steps):
    for i in range(width_steps):
        u,t=(i+.5)/width_steps,(j+.5)/length_steps
        if any(abs((u-x)/w)+abs((t-z)/h)<1 for x,z,w,h in holes):
            continue
        n=j*(width_steps+1)+i
        faces.append((n,n+1,n+width_steps+2,n+width_steps+1))
        k = 3+int(2.4*cos(tau*(5.2*u+.32*t))+.55*sin(70*u+16*t))
        colors.append(fold_colors[max(0,min(5,k))])
used = {index: new for new,index in enumerate(sorted({v for face in faces for v in face}))}
cape.part([verts[i] for i in used], [tuple(used[i] for i in f) for f in faces], colors)
# Forward gathered cloth and layered circular clasp over the right-of-image shoulder.
joint = 'Spine'
for k in range(8):
    hose([(-.31,.278,1.765),(-.43,.293-k*.006,1.815+k*.017),
          (-.56,.236-k*.014,1.847+k*.018),(-.62,.118-k*.021,1.869+k*.015),
          (-.58,-.045-k*.037,1.93+k*.008),(-.51,-.38,1.94)], .014+k*.0013,
         fold_colors[2+k%4], 16)
for a,b,r,col in [(.256,.285,.079,umber),(.285,.305,.071,bronze),
                  (.305,.313,.064,brass),(.313,.322,.051,bronze),
                  (.322,.335,.03,gold)]:
    pin((-.314,a,1.777),(-.314,b,1.777),r,col,48)
for k in range(16):
    a=tau*k/16
    x,z=-.314+.047*cos(a),1.777+.047*sin(a)
    pin((x,.32,z),(x,.33,z),.0055,brass,12,.0035)

for s in (-1,1):
    suf=motion.side_name(s)
    joint='Arm'+suf
    # Layered shoulder cuff with a narrow rolled edge and floral chasing.
    x=s*.575
    rim=[(x+s*a,z) for a,z in [(-.151,1.897),(-.102,1.802),(-.059,1.757),
                               (.046,1.781),(.156,1.739),(.172,1.774),
                               (.137,1.801),(.044,1.823),(-.042,1.804),
                               (-.087,1.847),(-.123,1.925)]]
    panel(rim,.231,.054,bronze)
    outline(rim,.262,.004)
    for k in range(4):
        rosette(x+s*(.022+.035*k),.266,1.802-.012*k,.011,5)
    joint='Shin'+suf
    x=s*.23
    badge=[(x-.075,.663),(x-.066,.539),(x,.513),(x+.066,.539),
           (x+.075,.663),(x,.695)]
    panel(badge,.218,.02,olive)
    outline(badge,.232,.003,bronze)
    if s==1:
        for a in (pi/2,-pi/2):
            outline([(x+.052*cos(a+tau*i/3),.603+.052*sin(a+tau*i/3))
                     for i in range(3)],.234,.004)
    else:
        inlay([(x-.046,.646),(x-.042,.593),(x-.025,.566),(x+.025,.566),
               (x+.042,.593),(x+.046,.646)],.235,.005)
        inlay([(x-.047,.645),(x,.636),(x+.047,.645)],.235,.004)
        for k in range(-2,3):
            inlay([(x+k*.013,.636),(x+k*.008,.574)],.236,.002)
    joint='Thigh'+suf
    rosette(x+s*.087,.244,.978,.029,8)

joint='Weapon.R'
e=.61
pin((e,.045,.76),(e,.045,1.10),.032,umber,28)
for k in range(9):
    pin((e,.045,.793+k*.027),(e,.045,.802+k*.027),.035,bronze,24)
pin((e,.045,1.065),(e,.045,1.12),.043,bronze,12,.027)
guard=[(-.16,.758),(-.135,.817),(-.071,.798),(0,.823),(.071,.798),
       (.135,.817),(.16,.758),(.087,.747),(0,.706),(-.087,.747)]
panel([(e+x,z) for x,z in guard],.045,.091,bronze)
outline([(e+x,z) for x,z in guard],.095,.005,brass)
def blade_section(z,w,depth):
    return [(e-w,.048,z),(e-w*.61,.048-depth,z),(e+w*.61,.048-depth,z),
            (e+w,.048,z),(e+w*.61,.048+depth,z),(e-w*.61,.048+depth,z)]
bridge([blade_section(z,w,d) for z,w,d in [(-.335,.002,.001),(-.185,.048,.021),
        (.43,.058,.027),(.65,.069,.028),(.739,.062,.025)]], silver)
inlay([(e,.696),(e,.624),(e,.23),(e,-.12)],.078,.004,graphite)
for s in (-1,1):
    inlay([(e+s*.041,.7),(e+s*.031,.63),(e+s*.027,.48)],.08,.003,bronze)

joint='Weapon.L'
e=-.76
box((e,.073,.88),(.119,.147,.251),graphite,.18)
box((e,.152,.882),(.092,.037,.197),olive,.16)
for s in (-1,1):
    x=e+s*.041
    pin((x,.075,.522),(x,.087,1.023),.02,steel,24)
    for z in (.51,.559,.708,.957):
        pin((x,.076,z),(x,.076,z+.032),.028,bronze,20)
pin((e,.075,.493),(e,.075,.557),.056,steel,32,.049)
pin((e,.075,.486),(e,.075,.498),.042,black,32)
pin((-.61,.045,.926),(e,.056,.926),.027,graphite,20)
for k in range(2):
    x=-.595-k*.083
    end=(x-.025,.13+.048*k,.444-.073*k)
    path=[(-.615,.106,.875),(-.62-k*.022,.133,.745),
          (x,.145,.608),end]
    hose(path,.007,umber,14)
    for j in range(5):
        z=end[2]+.008*j
        pin((end[0],end[1],z),(end[0],end[1],z+.005),.01,bronze,14)
    shell([steel,silver,steel,graphite],
          (end[2]-.113,end[0],end[1],.023,.023),
          (end[2]-.097,end[0],end[1],.073,.073),
          (end[2]-.062,end[0],end[1],.103,.103),
          (end[2]-.021,end[0],end[1],.083,.083),
          (end[2],end[0],end[1],.027,.027),cut=.28)
    hoop=[(end[0]+.051*sin(tau*i/64),end[1],end[2]-.057+.058*cos(tau*i/64))
          for i in range(65)]
    hose(hoop,.006,bronze,12)


# The reference carries the sword on the left and the sling on the right.
for name, mount in [('Plate sword', 'Weapon.L'), ('Sling', 'Weapon.R')]:
    batch = batches[name]
    batch.p = [(-v[0], v[1], v[2]) for v in batch.p]
    batch.faces = [tuple(reversed(face)) for face in batch.faces]
    batch.groups.clear()
    batch.groups[mount] = list(range(len(batch.p)))
