"""Archives '89. Anatomical lofts, hand-authored ornament and motion, Blender 4.5.
blender -b -t 2 --factory-startup --python-exit-code 1 -P tools/nephilim.py -- neo_babylon
The 2.4 m working space matches the original Humanoid. Scale in Godot per encounter.
"""
import bpy, sys, math, json, re, random
from math import sin, cos, pi, tau, radians
from mathutils import Vector as V, Euler
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools'))
import armature as arm
sys.path.insert(0,str(ROOT/'tools/blender'))
from surface_finish import finish
BOOK=json.loads((ROOT/'docs/archives89/data/armageddon_archives89.json').read_text())
ART=ROOT/'art/models/archives89/creatures'
SRC=ROOT/'production/blender/models/nephilim'
for path in [ART,SRC]:path.mkdir(parents=True,exist_ok=True)
# Species, skin, equipment, build. Order is the order of the supplied manifest.
lines=[
'''warrior a96947 spear.helmet.scales.shield.cape 1.13
elder 915538 axe.crown.cape 1.17
elder a9734b spear.wrap 0.84
warrior 935b3e club.shield.fur 1.34
warrior 92523a spear.scales 1.04
warrior 835642 shield.helmet.sword 1.12
scout c58e64 sling 0.85
scout 845034 dagger.fur 0.92''',
'''lion 826049 wings4.claws.sting 1.18
lion 7a4a2a mane.club 1.36
eagle b08446 wings.mane 1.04
lion b88151 claws.cape 0.88
warrior a55235 scales.sword 0.98
scorpion 643826 pincers.sting 1.1
eagle 795443 wings.claws 0.84
elder 554637 horns.dagger 1.0''',
'''cobra 282234 gold.crest 1.35
croc a78344 mane 1.13
cat bb8443 pharaoh 1.08
cat e2aa55 long.spots 0.81
lizard cba96a crest 0.9
croc 635437 spikes 1.05
warrior 695440 scales.shield 1.04
snake dba868 band 0.78''',
'''typhon 874234 wings.horns.fork 1.4
warrior 84736c scales.helmet 1.12
hydra 51653b spikes 1.06
cat a67c4a mane.goat.serpent 1.08
warrior 514943 club 1.3
bull 986742 horns.dagger 0.82
snake ab4124 spikes 0.94
eagle 504949 wings 1.07''',
'''fire 382933 sword.flame.horns 1.24
wolf 58515b chain.mane 1.12
snake 456681 crest 1.2
lizard 392537 wings.spikes 1.15
elder 80665e fur.club 1.12
warrior 626861 helmet.sword 0.87
wolf 635956 fur 0.86
fire 503532 flame.claws 0.9''',
'''oni ae2b1d horns.scales.kanabo.mane 1.3
oni 425984 horns.asym.sword 1.04
spider 573b36 fur 1
orochi 3f5c42 spikes.moss 1.12
oni bc3824 horns.kanabo 1.28
oni 335885 horn.sword.dual 0.79
oni d5a32f horns4.club 1.34
oni 486236 antlers.moss.dagger 0.86
oni 292337 claws.mane 0.77
tengu 744137 wings.beak.wrap 0.93''',
'''cobra 365e56 spikes.horns 1.13
warrior 912429 claws.mane 0.97
bull 56352b horns.club 1.32
naga 254339 gold 1
warrior 865037 horns.club 1.08
cobra 929253 band 0.88
buffalo 584436 horns 1.19
scout 963239 veil 0.94''',
'''croc 52583c spikes.jaws 1.33
wolf 283744 hand 0.87
bat 503140 wings.claws 1.15
snake 2d775e crest.moss 1.03
warrior 397371 scales.spear 1.03
lizard 8d5543 spikes 1.02
bat 3c3451 wings 0.8
snake 946547 band 0.93''',
'''elder 854d3b crown.cape.scales.mace 1.25
warrior 804937 shield.helmet.sword 1.23
elder bba084 bow 0.8
warrior 69412f scales.mace 1.11
warrior 7a4c38 scales.spear.helmet 1.0
elder 65473a claws.wrap 0.86
buffalo 55413c horns.spikes 1.31
scout 625873 veil.claws 0.95''']
GOLD='dca658'; COP='9c5829'; IRON='525461'; BONE='f2d198'; BLACK='201824'; LEATHER='45252a'; RED='872036'; LINEN='d8b475'
def shade(h,k):
    return tuple(min(1,(int(h[j:j+2],16)/255)**2.2*k) for j in [0,2,4])+(1.,)
def loft(b,c,path,n=9):
    # Section radii are perpendicular to the centre-line. Carry the transverse axis along it.
    # Sample the silhouette more finely on large muscle sections and curved weapons.
    if n > 4:
        radius=max(max(p[3:]) for p in path)
        n=max(n, 28 if radius>=.145 else 18 if radius>=.063 else 10)
    start=len(vertices); prev=None
    for i,p in enumerate(path):
        v=V(p[:3]); d=(V(path[min(i+1,len(path)-1)][:3])-V(path[max(0,i-1)][:3])).normalized()
        if prev is None: prev=V((1,0,0)) if abs(d.x)<.91 else V((0,1,0))
        u=(prev-d*prev.dot(d)).normalized(); w=d.cross(u);prev=u
        for j in range(n):
            a=j*tau/n
            vertices.append(v+u*cos(a)*p[3]+w*sin(a)*p[-1])
            colors.append(shade(c,(.68+.44*(i/(len(path)-1)))*(.95+.09*cos(a*3))))
            weights.setdefault(b,[]).append(len(vertices)-1)
            if i:
                t=start+i*n+j;f=start+i*n+(j+1)%n
                faces.append((t-n,f-n,f,t))
    faces.append(tuple(reversed(range(start,start+n))))
    faces.append(tuple(range(len(vertices)-n,len(vertices))))
def bulb(b,c,pos,rx,ry,rz,n=9):
    x,y,z=pos
    rings = 12 if max(rx,ry,rz) >= .13 else 8 if max(rx,ry,rz) >= .06 else 6
    angles=[pi*(i/rings-.5)*.953 for i in range(rings+1)]
    loft(b,c,[(x,y,z+rz*sin(a),rx*cos(a),ry*cos(a)) for a in angles],n)
def bar(b,c,a,z,r,q=None,n=8):
    loft(b,c,[(*a,r),(*z,q if q is not None else r)],n)
def thorn(b,c,a,z,r):
    bar(b,c,a,z,r,.003,6)
def bone(name,a,end,parent):
    bones[name]=(a,end,parent)
    return name
def horns(b,x,y,z,w,kind):
    for sign in [-1,1]:
        for j in range(2 if 'horns4' in kind else 1):
            s=sign*(.68 if j else 1)
            if 'horn' in kind and sign<0:continue
            if 'horn' in kind:s=0
            loft(b,BONE,[(x+.11*s*w,y+.03,z,.067*w),(x+.18*s*w,y+.05,z+.105,.045*w),(x+.21*s*w,y+.12,z+.25-j*.08,.003)],8)
            if 'antlers' in kind:thorn(b,BONE,(x+.16*s*w,y+.06,z+.10),(x+.31*s*w,y+.07,z+.18),.032)
def face(b,x,y,z,w,shape):
    beast=shape in ['lion','wolf','buffalo','bull','cat','croc','lizard','snake','eagle','bat','tengu','goat']
    snout=(.42 if shape=='croc' else .24 if beast else .128)*w
    bulb(b,skin,(x,y,z),.18*w,.166*w,.212*w,12)
    if shape in ['bat','wolf','lion','cat','buffalo','goat','bull']:
        for s in [-1,1]:
            thorn(b,skin,(x+.117*w*s,y,z+.11*w),(x+.239*w*s,y-.04,z+(.46 if shape=='bat' else .27)*w),.084*w)
    if shape in ['eagle','tengu']:
        loft(b,GOLD,[(x,y+.113*w,z,.09*w),(x,y+.31*w,z-.035,.06*w),(x,y+.33*w,z-.15,.006)],7)
    else:
        bulb(b,skin,(x,y+.109*w,z-.064*w),.15*w,snout,.078*w)
        bulb(b,BLACK,(x,y+.114*w,z-.112*w),.143*w,snout,.029*w,8)
        bulb(b,skin,(x,y+.103*w,z-.15*w),.133*w,snout*.92,.058*w,8)
        bulb(b,BLACK if beast else skin,(x,y+.095*w+snout,z-.029*w),.067*w,.043*w,.041*w)
        for s in [-1,1]:
            if shape in ['snake','croc','wolf','lizard','lion','oni','bull','bat']:
                for j in range(4 if shape=='croc' else 2):
                    ax=x+s*.104*w;ay=y+(.10+.16*j/3)*w
                    thorn(b,BONE,(ax,ay,z-.064*w),(ax,ay+.03*w,z-.169*w),.025*w)
            if shape=='oni':
                thorn(b,BONE,(x+.11*w*s,y+.18*w,z-.14*w),(x+.154*w*s,y+.262*w,z+.003*w),.035*w)
    for s in [-1,1]:
        bulb(b,BLACK,(x+s*.092*w,y+.136*w,z+.041*w),.068*w,.043*w,.046*w,7)
        bulb(b,'ed9c2d',(x+s*.09*w,y+.17*w,z+.041*w),.034*w,.017*w,.021*w,7)
        bulb(b,BLACK,(x+s*.09*w,y+.186*w,z+.041*w),.009*w,.005*w,.014*w,8)
        bulb(b,'f9f8e8',(x+s*.083*w,y+.19*w,z+.048*w),.004*w,.003*w,.004*w,6)
        # Socket rim, temple, cheekbone and folded lower lid.
        loft(b,skin,[(x+s*u*w,y+v*w,z+h*w,r*w) for u,v,h,r in
             [(.043,.164,.027,.008),(.092,.17,.013,.011),(.146,.129,.032,.013),(.159,.10,.054,.004)]])
        loft(b,skin,[(x+s*u*w,y+v*w,z+h*w,r*w) for u,v,h,r in
             [(.15,.075,.022,.03),(.143,.119,-.008,.036),(.111,.156,-.046,.019)]])
        bar(b,skin,(x+.018*s*w,y+.184*w,z+.046*w),(x+.17*s*w,y+.104*w,z+.113*w),.032*w,.048*w)
    if shape in ['buffalo','bull','goat']:
        for s in [-1,1]:
            loft(b,BONE,[(x+s*.118*w,y,z+.082*w,.072*w),(x+s*.34*w,y,z+.12*w,.06*w),(x+s*.44*w,y,z+.29*w,.026*w),(x+s*.4*w,y+.06,z+.34*w,.004)])
def plume(b,root,delta,col,width):
    v=V(root);d=V(delta)
    loft(b,col,[(*v,width*.42),(*(v+d*.35),width),(*(v+d*.78),width*.62),(*(v+d),.003)],6)
def wings(parent,z,pairs=1):
    for i in range(pairs):
        for s in [-1,1]:
            a=(s*.25,-.13,z-i*.33);h=z+.61-i*.9
            b=bone('Wing'+str(i)+str(s),a,(s*1.08,-.35,h),parent)
            bar(b,skin,a,(s*1.08,-.35,h),.119,.077)
            for j in range(13):
                t=j/12
                plume(b,(s*(.31+t*.72),-.17-t*.16,z-i*.33+t*(h-z+i*.33)),(s*(.48+.34*t),-.15,-.8+.92*t-i*.24),[BLACK,skin,LEATHER][j%3],.105)
def humanoid():
    width=build
    for b in rig.data.bones:bones[b.name]=None
    hair='a89b8a' if species=='elder' else 'be4220' if 'flame' in features else '425632' if 'moss' in features else '261e21'
    torso='Spine'
    loft(torso,skin,[(0,0,1.02,.25*width,.17),(0,0,1.24,.26*width,.18),(0,0,1.46,.38*width,.23),(0,0,1.69,.49*width,.26),(0,0,1.82,.38*width,.19),(0,0,1.93,.13,.13)],16)
    for s in [-1,1]:
        side=arm.side_name(s)
        bulb(torso,skin,(.204*s*width,.161,1.647),.238*width,.139,.158)
        for k in range(3):bulb(torso,skin,(.096*s,.183,1.267+k*.102),.106,.059,.074,8)
        a=.54*width*s;e=a+s*.07
        leg=.23*width*s
        amp=1.38 if 'asym' in features and s>0 else .95 if species=='scout' else 1
        for stem,x,y,top,rad in [('Arm',a,e,1.76,.177),('Forearm',e,e,1.33,.139),('Thigh',leg,leg,1.02,.20),('Shin',leg,leg,.59,.152)]:
            b=stem+side
            R=rad*amp if stem in ['Arm','Forearm'] else rad*width**.5
            bottom={'Arm':1.33,'Forearm':1,'Thigh':.59,'Shin':.12}[stem]
            loft(b,skin,[(y,0,bottom-.05,R*.52),(y,0,bottom+.04,R*.73),((x+y)/2,.016,top-.19,R),(x,0,top-.063,R*.93),(x,0,top+.034,R*.61)],10)
            if stem in ['Forearm','Shin']:
                for j in range(3):
                    t=bottom+.045+j*.042
                    bar(b,GOLD if j!=1 else LEATHER,(y,0,t),(y,0,t+.04),R*(.85+.08*j),R*(.91+.08*j),10)
        bulb('Arm'+side,skin,(a,0,1.74),.207*amp,.199*amp,.199*amp)
        # Deltoid insertion, biceps, triceps and paired scapular ridges.
        for sign in (-1,1):
            loft('Arm'+side,skin,[(e,sign*.073,1.35,.038*amp),(e,sign*.105,1.48,.09*amp),
                ((a+e)/2,sign*.104,1.57,.10*amp),(a,sign*.088,1.72,.051*amp)],16)
        loft(torso,skin,[(s*.115*width,-.11,1.87,.074),(s*.26*width,-.164,1.73,.124),
             (s*.28*width,-.146,1.57,.092),(s*.19*width,-.102,1.34,.035)],18)
        bulb('Hand'+side,skin,(e,.032,.93),.102*amp,.12*amp,.137*amp)
        bulb('Foot'+side,LEATHER,(leg,.072,.095),.152,.241,.095)
        for j in range(4):
            bulb('Hand'+side,skin,(e-s*.042,.097,.86+j*.041),.08,.075,.032,6)
            if 'claws' in features:thorn('Hand'+side,BONE,(e+.042*(j-1.5),.11,.88),(e+.06*(j-1.5),.2,.67),.022)
            bulb('Foot'+side,skin,(leg+(j-1.5)*.056,.233,.074),.038,.09,.048,6)
        if 'shield' in features and s<0:
            b='Forearm.L'
            for y,r,c in [(.12,.506,GOLD),(.166,.473,IRON if 'helmet' in features else LEATHER),(.2,.38,COP),(.237,.338,LEATHER),(.265,.14,GOLD)]:
                bar(b,c,(e,y,1.24),(e,y+.06,1.24),r,r*.94,24)
            for j in range(16):bulb(b,GOLD,(e+.423*cos(j*pi/8),.231,1.24+.423*sin(j*pi/8)),.026,.022,.026,6)
        if s>0 or 'dual' in features:
            b='Weapon'+side
            if 'sling' in features or 'bow' in features:
                L=.69 if 'bow' in features else .27
                loft(b,LEATHER,[(e,.05,.94-L,.016),(e,.15,.94,.038),(e,.05,.94+L,.016)])
                bar(b,LINEN,(e,.05,.94-L),(e,.05,.94+L),.008)
            if features.intersection(['spear','club','mace','kanabo','axe','sword','dagger']):
                end=2.12 if 'spear' in features else 1.38 if 'dagger' in features else 1.76
                bar(b,LEATHER,(e,.07,.29 if 'spear' in features else .69),(e,.07,end),.035,.046)
                for j in range(4):bar(b,GOLD,(e,.07,1.04+j*.051),(e,.07,1.068+j*.051),.049)
                if features.intersection(['spear','sword','dagger']):
                    span=.086 if 'spear' in features else .105
                    base=end-.12 if 'spear' in features else 1.1
                    loft(b,IRON,[(e,.07,base,.058,.039),(e,.07,base+.13,span,.034),(e,.07,end+.17,.072,.033),(e,.07,end+.45,.003,.004)],4)
                    bar(b,GOLD,(e-.125,.07,base),(e+.125,.07,base),.028)
                elif 'axe' in features:
                    for u in [-1,1]:
                        loft(b,GOLD,[(e,.07,1.64,.09,.046),(e+u*.16,.07,1.65,.14,.069),(e+u*.302,.07,1.65,.235,.033)],8)
                else:
                    bar(b,IRON,(e,.07,1.38),(e,.07,1.97),.117,.174)
                    for j in range(5):
                        for i in range(7):
                            t=i*tau/7
                            thorn(b,GOLD if 'mace' in features else IRON,(e+.11*cos(t),.07+.11*sin(t),1.49+j*.108),(e+.205*cos(t),.07+.205*sin(t),1.49+j*.108),.038)
    bulb('Hips',LEATHER,(0,0,1.026),.363*width,.244,.20)
    for i in range(14):
        a=tau*i/14
        plume('Hips',(sin(a)*.28*width,cos(a)*.185,1.17),(sin(a)*.156*width,cos(a)*.146,-.469+.10*sin(a*4)),[LEATHER,RED,COP][i%3],.107)
    bar('Hips',GOLD,(0,0,1.112),(0,0,1.196),.352*width,.331*width,16)
    if 'scales' in features:
        for j in range(6):
            for i in range(11):
                t=(i-5)*.295+(j%2)*.103
                x=(.314+j*.032)*width*sin(t); y=(.228+j*.014)*cos(t)
                loft(torso,GOLD if (i+j)%3 else COP,[(x,y,1.15+.088*j,.025,.018),(x,y,1.216+.088*j,.084,.052),(x,y-.03,1.312+.088*j,.082,.052)],6)
    if 'cape' in features or 'veil' in features:
        for j in range(13):
            x=(j-6)*.069
            loft(torso,RED if j%2 else '651d30',[(x*1.45,-.41,.63+(.32 if species=='warrior' else 0)+.04*sin(j),.087,.052),(x*1.23,-.327,1.37,.085,.043),(x,-.166,1.805,.081,.065)],7)
    face('Head',0,.025,2.092,1.09,species)
    for i in range(17):
        a=(i-8)*.255
        plume('Head',(.143*sin(a),-.028-.106*cos(a),2.262),(.134*sin(a),-.084*cos(a),-.357-.121*cos(a)),hair,.081)
    if species in ['elder','lion'] or 'fur' in features or 'mane' in features:
        for i in range(13):
            a=(i-6)*.204
            plume('Head',(.146*sin(a),.065+.157*cos(a),2.028),(.03*sin(a),.072,-.252-.158*cos(a)),hair,.053)
    if 'helmet' in features or 'crown' in features:
        bar('Head',GOLD,(0,.022,2.191),(0,.022,2.284),.227,.208,18)
        for j in range(12):
            a=tau*j/12
            if 'crown' in features:thorn('Head',IRON,(.189*cos(a),.022+.189*sin(a),2.257),(.209*cos(a),.022+.209*sin(a),2.44+.052*(j%2)),.059)
            else:bar('Head',COP,(.18*cos(a),.022+.18*sin(a),2.226),(.035*cos(a),.022+.035*sin(a),2.36),.058,.043)
    if features.intersection(['horn','horns','horns4','antlers']):horns('Head',0,0,2.192,1,features)
    if 'wings' in features or 'wings4' in features:wings(torso,1.741,2 if 'wings4' in features else 1)
    if 'sting' in features:tail('Hips',1.03,0,True)

def tail(parent,z,offset,raised=False,i=0):
    prev=V((offset,-.32,z))
    for j in range(6):
        t=(j+1)/6
        p=V((offset*(1+t)+.23*sin(t*5+i),-.32-1.74*t,z+1.16*t*t if raised else .12+(z-.12)*(1-t)**2))
        if raised:p.y+=t**4*.76
        b=bone(f'Tail{i}_{j}',prev,p,parent)
        r=(.19-.14*t)*(.59 if species=='orochi' else 1)
        bar(b,skin,prev,p,r+.038,r)
        bulb(b,skin,p,r*1.13,r*1.13,r*1.13,7)
        prev=p;parent=b
    if raised:thorn(b,BONE,p,p+V((0,.36,-.16)),.085)
    if 'hand' in features:
        for k in range(5):thorn(b,skin,p,p+V(((k-2)*.083,-.22,.19)),.046)
    if 'serpent' in features:face(b,p.x,p.y,p.z,.68,'snake')

def animal():
    serp=species in ['snake','cobra','orochi','hydra','naga']
    arthro=species in ['spider','scorpion']
    water=species in ['croc','lizard']
    z=.43 if serp else (.62 if arthro or water else .99)
    root=bone('Root',(0,0,z),(0,0,z+.22),None)
    length=.98 if water else .76
    bulb(root,skin,(0,-.19,z),.49*build,length,.388,14)
    bulb(root,skin,(0,.294,z+.08),.46*build,.48,.443,12)
    for j in range(8):
        y=-.81+j*.189
        if features.intersection(['spikes','crest','jaws','moss']):
            for sign in [0,1,-1]:
                p=(sign*.245,y,z+.294-.07*abs(sign))
                thorn(root,BONE if 'spikes' in features else skin,p,(p[0]*1.47,y-.14,p[2]+.31+.09*cos(j)),.106)
        if 'spots' in features or 'jaws' in features:
            for s in [-1,1]:bulb(root,BLACK,(s*.455,y,z+.036*sin(2*j)),.055,.089,.076,6)
    if 'wings' in features:wings(root,z+.22)
    if not serp:
        count=4 if arthro else 2
        for s in [-1,1]:
            for i in range(count):
                y=(i/(count-1)-.5)*1.02
                origin=V((s*.312,y,z))
                knee=V((s*(.99 if arthro else .44),y*(1.83 if arthro else .88),1.09 if arthro else z*.56))
                toe=V((s*(1.49-.39*abs(y) if arthro else .496),y*(2.43 if arthro else 1.19),.076))
                leg=bone('Limb%d_%d'%(s,i),origin,knee,root)
                ankle=bone('Paw%d_%d'%(s,i),knee,toe,leg)
                bar(leg,skin,origin,knee,.13 if arthro else .226,.068 if arthro else .13)
                bulb(leg,skin,knee,.117,.105,.109)
                bar(ankle,skin,knee,toe,.09 if arthro else .135,.025 if arthro else .085)
                if not arthro:
                    bulb(ankle,skin,toe,.13,.21,.076)
                    for k in [-1,0,1]:thorn(ankle,BONE,toe+V((k*.071,.081,.017)),toe+V((k*.075,.288,-.063)),.042)
            if 'pincers' in features:
                for j in [0,1]:
                    plume(root,(s*.236,.44,z),(s*(.21+j*.38),.8,.11),skin,.168)
    heads={'orochi':8,'hydra':7,'naga':3}.get(species,1)
    for i in range(heads):
        f=(i-(heads-1)*.5)
        high=1.67+.32*cos(i*2) if serp else (.92 if 'long' in features else .316)
        parent=root
        start=V((f*.065,.31,z))
        for j in range(4):
            t=(j+1)/4
            p=V((f*.48*t+.139*sin(t*5+i)*t,.31+(.69 if not arthro else .47)*t-.224*sin(t*pi),z+high*t))
            n=bone('Neck%d_%d'%(i,j),start,p,parent)
            radius=(.144 if heads>1 else .325)*build*(1-.42*t)
            bar(n,skin,start,p,radius*1.28,radius)
            bulb(n,skin,p,radius*1.09,radius*1.09,radius,8)
            if species in ['cobra','naga'] and j>=2:
                bulb(n,skin,p,(.62 if heads==1 else .214),.155,.34)
            start=p;parent=n
        b=bone('Skull%d'%i,p,p+V((0,.37,0)),parent)
        kind='snake' if serp else 'warrior' if 'pharaoh' in features else species
        face(b,*p,.88 if heads>1 else 1.62,kind)
        if 'horns' in features:horns(b,p.x,p.y,p.z+.171,1.46,features)
        if 'mane' in features or 'pharaoh' in features:
            for j in range(16):
                a=tau*j/16
                plume(b,(p.x+.215*cos(a),p.y-.091,p.z+.238*sin(a)),(.224*cos(a),-.21,.24*sin(a)),GOLD if 'pharaoh' in features else LEATHER,.124)
        if arthro:
            for j in range(6):
                bulb(b,'eeb35b',(p.x+(j-2.5)*.062,p.y+.253,p.z+.139),.033,.047,.036,7)
                if j in [0,5]:
                    thorn(b,BONE,(p.x+(j-2.5)*.072,p.y+.245,p.z),(p.x+(j-2.5)*.047,p.y+.413,p.z-.351),.076)
    if 'goat' in features:face(root,0,-.274,z+.632,1.12,'goat')
    if species!='spider':
        tails=8 if species=='orochi' else 1
        for i in range(tails):tail(root,z,(i-(tails-1)*.5)*.152,'sting' in features or 'hand' in features or 'serpent' in features,i)

def bind():
    bpy.context.view_layer.objects.active=rig
    bpy.ops.object.mode_set(mode='EDIT')
    for name,desc in bones.items():
        if not desc:continue
        a,end,parent=desc
        b=rig.data.edit_bones.new(name);b.head=a;b.tail=end
        if parent:b.parent=rig.data.edit_bones[parent]
    bpy.ops.object.mode_set(mode='OBJECT')
    mesh=bpy.data.meshes.new(asset)
    mesh.from_pydata(vertices,[],faces);mesh.update()
    model=bpy.data.objects.new(asset,mesh)
    bpy.context.collection.objects.link(model)
    model.parent=rig
    for b,idx in weights.items():model.vertex_groups.new(name=b).add(idx,1,'REPLACE')
    model.modifiers.new('Bones','ARMATURE').object=rig
    attr=mesh.color_attributes.new(name='Tint',type='FLOAT_COLOR',domain='POINT')
    for point,color in zip(attr.data,colors):point.color=color
    mat=bpy.data.materials.new('Pigments')
    mat.use_nodes=True
    tree=mat.node_tree
    attr=tree.nodes.new('ShaderNodeVertexColor')
    attr.layer_name='Tint'
    tree.links.new(attr.outputs['Color'],tree.nodes['Principled BSDF'].inputs['Base Color'])
    mesh.materials.append(mat)
    mesh.uv_layers.new()
    finish([model],organic=True)
    return model

def motion(biped,style):
    if biped:arm.animate(rig,style,True)
    else:
        rig.animation_data_create()
        for name,keys in arm.enemy_clips(arm.clips(True),style,arm.stance,arm.bend_leg):
            act=bpy.data.actions.new(name);act.use_fake_user=True
    for act in list(bpy.data.actions):
        rig.animation_data.action=act
        n=act.name
        gait=n in ('run','walk','strafe_l','strafe_r','backstep')
        length=int(act.frame_range[1]) if biped else 60 if n=='idle' else 18 if n=='run' else 24 if gait or n=='bound' else 30
        for k in range(13):
            t=k/12; a=t*tau; beat=sin(a)
            hit=sin(pi*max(0,min(1,(t-.29)/.48))) if n in ['charge','cleave','slam','stomp','sweep'] else 0
            for b in rig.pose.bones:
                key=b.name
                if bones.get(key)==None:continue
                ang=(0,0,0)
                if key=='Root':
                    ang=(hit*19,77*min(1,t*1.6) if n=='dead' else 0,beat*3)
                    rise=(.055 if gait else .028)*(1-cos(2*a))+.091*hit
                    b.location=b.bone.matrix_local.to_quaternion().inverted() @ V((0,hit*.25,rise))
                    b.keyframe_insert('location',frame=t*length)
                if key.startswith(('Paw','Limb')):
                    s,i=map(int,re.findall(r'-?\d+',key)); stride=s*(-1)**i*beat*(21 if gait else 1.5)
                    ang=(stride if key.startswith('Limb') else -stride*.65,s*max(0,stride)*.55,0)
                if key.startswith('Wing'):
                    s=-1 if '-' in key else 1
                    ang=(0,s*(sin(a)*19-31*hit),s*beat*8)
                if key.startswith('Neck'):
                    i,j=map(int,re.findall(r'\d+',key));ang=(-hit*11+beat*2,4*sin(a+i+j*.45),0)
                if key.startswith('Skull'):ang=(hit*23,beat*5,beat*9)
                if key.startswith('Tail'):
                    i,j=map(int,re.findall(r'\d+',key));ang=(2*sin(a+j*.6),0,9*sin(a+i+j*.65))
                basis=b.bone.matrix_local.to_quaternion()
                b.rotation_quaternion=basis.inverted() @ Euler(tuple(map(radians,ang))).to_quaternion() @ basis
                b.keyframe_insert('rotation_quaternion',frame=t*length)
    rig.animation_data.action=bpy.data.actions['idle']
    bpy.context.scene.frame_set(0)

def build_one():
    global rig,vertices,faces,colors,weights,bones
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.context.scene.render.fps=30
    bpy.context.scene.frame_end=59
    vertices=[];faces=[];colors=[];weights={};bones={}
    biped=species in ['warrior','elder','scout','lion','eagle','typhon','fire','oni','tengu','bull','bat']
    if biped:
        rig=arm.make_rig(build)
        humanoid()
        if 'fork' in features:
            for s in [-1,1]:tail('Hips',1.04,s*.27,False,s)
    else:
        rig=bpy.data.objects.new('Rig',bpy.data.armatures.new('Organic'))
        bpy.context.collection.objects.link(rig)
        animal()
    model=bind()
    motion(biped,style)
    scene=bpy.context.scene
    for area in bpy.context.screen.areas:
        if area.type=='VIEW_3D':
            sp=area.spaces.active;sp.overlay.show_overlays=False
            sp.shading.color_type='VERTEX';sp.shading.show_cavity=True
            sp.region_3d.view_location=(0,0,1.1);sp.region_3d.view_distance=5.15
            sp.region_3d.view_rotation=V((2,-5,-1)).to_track_quat('-Z','Y')
    bpy.context.preferences.filepaths.save_version=0
    bpy.ops.wm.save_as_mainfile(filepath=str(SRC/(asset+'.blend')),compress=True)
    bpy.ops.export_scene.gltf(filepath=str(ART/(asset+'.glb')),export_format='GLB', export_animation_mode='ACTIONS', export_frame_range=False, export_force_sampling=True, export_anim_single_armature=True,export_skins=True)
    print('CREATURE',asset,len(bones),len(bpy.data.actions),sum(len(f)-2 for f in faces),flush=True)

args=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else []
for realm,profiles in zip(BOOK['realms'],lines):
    key=realm['id']
    for j,desc in enumerate(profiles.splitlines()):
        if j==0:paths=(ROOT/'docs/archives89/prompts/jefes').glob(key+'_*.md')
        elif j<=3:paths=(ROOT/'docs/archives89/prompts/subjefes').glob(key+f'_{j}_*.md')
        else:
            label=realm['troops'][j-4]['name']
            paths=(p for p in (ROOT/'docs/archives89/prompts/tropas').glob(key+'_*.md') if p.read_text().startswith('# '+label+' —'))
        asset=next(paths).stem
        if args and key not in args and asset not in args:continue
        species,skin,kit,w=desc.split();build=float(w);features=set(kit.split('.'))
        style='beast' if species in ['wolf','croc','buffalo','lizard'] else 'storm' if 'wings' in features else 'serpent' if species in ['snake','cobra','orochi','hydra'] else 'oni' if species in ['oni','scout','spider'] else 'crown' if j==0 else 'humbaba' if j<4 else 'soldier'
        build_one()
