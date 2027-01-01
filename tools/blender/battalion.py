"""Original coalition field kits. One visual profile per codex ID.
Enamel, secondary plate, trim, optics, build, helmet, shoulder, payload, weapon, guard.
"""
from math import pi, sin, cos, tau
from types import SimpleNamespace

PROFILES = {
    "ragnar": "3D4346 677481 BF8038 FFA541 1.16 helm yacht breather axe claws",
    "merlin": "29485A 89929E C28B42 FFB445 .79 hood vane comms beacon harpoon",
    "leonidas": "A57946 475440 CCA05A F9BF72 1.08 crest bastion shield spear staff",
    "ramses": "CAAC70 344965 CDA354 68CEDB 1.03 crown stack shroud sceptre whip",
    "musashi": "243149 84362A BB744A FD9321 .89 mask lamellar scabbard katana scout",
    "arjuna": "376F62 435364 B28A4E 91FFCD .8 scope vane quiver bow bow",
    "gilgamesh": "B2854F AC9E7F 694D36 FFB941 1.17 helm bastion braced fist hammer",
    "rostam": "B88842 613F33 B85D3C A7EF9B 1.12 hood asymmetric breather mace dual",
    "sun_wukong": "974A35 516044 C49F5A FFC85F .83 mask vane boosters pole scout",
    "cuauhtemoc": "31594D 46484C B16F43 E4ED71 1.0 beak stack mantle teeth shield",
    "san_martin": "6997AC CABFA6 7892A1 D3F3FD .95 visor low bergen sabre chain",
    "cuchulainn": "385945 525A5D B8A453 D7ED9A .82 crest vane greaves spear claws",
    "el_cid": "913E30 6E6E70 8E643C FF9850 1.03 crest lamellar buckler tizona dual",
    "ilya_muromets": "3E4349 374C3F ABA55C F48844 1.23 hood bastion turbines piston hammer",
    "yi_sun_sin": "243F59 476660 B68354 FFAD5B 1.13 scope lamellar deck guns harpoon",
    "lapu_lapu": "778486 A86F37 DEAB60 FE873B .86 visor low guard twins whip",
    "pachacutec": "AD6946 76736A 5A6143 FBB854 1.13 crown stack greaves hammer halberd",
    "sundiata": "AA874F 606748 794637 FEB853 .94 helm yacht mane spear sword",
    "nzinga": "772D41 384148 B56043 E4F287 .84 mask asymmetric comms spear chain",
    "taytu": "DDD4BD 676945 626D7C FF9654 1.06 scope yacht comms cannon bow",
    "zumbi": "644B3A 324D3D 373932 B6E382 .87 hood asymmetric mantle talons halberd",
}
def profile(unit):
    a,b,c,l,width,helmet,shoulder,pack,weapon,guard=PROFILES[unit].split()
    return SimpleNamespace(main=a,secondary=b,trim=c,light=l,width=float(width),helmet=helmet,
                           shoulder=shoulder,pack=pack,weapon=weapon,guard=guard)
def tint(h,k):
    return ''.join('%02X'%min(255, round(int(h[j:j+2],16)*k)) for j in (0,2,4))
def fit(p, kit, attach):
    box, shell, pin, panel, bolt, hose, piston = kit
    iv,olive,bronze,glow=p.main,p.secondary,p.trim,p.light
    steel,black,silver,iron='535C61','0B1115','9DA7A7','30363C'
    light=tint(iv,1.36);shade=tint(iv,.66)
    attach('Head')
    shell([iron,black,steel],(1.913,0,.04,.198,.263),(2.021,0,.044,.309,.338),(2.13,0,.016,.376,.37),(2.246,0,-.015,.269,.291))
    shell([shade,iv,light],(2.129,0,.036,.381,.402),(2.182,0,.024,.404,.429),(2.258,0,-.011,.346,.376),(2.31,0,-.028,.208,.264))
    if p.helmet in ('helm','visor','hood'):
        shell(glow,(2.064,0,.091,.321,.279),(2.088,0,.091,.351,.283),cut=.30)
        if p.helmet=='helm':
            box((0,.235,2.039),(.056,.06,.208),bronze,.12)
            for sign in [-1,1]:
                pin((sign*.16,-.004,2.183),(sign*.265,-.055,2.274),.042,bronze,7,.016)
        if p.helmet=='hood':
            shell([shade,iv],(2.088,0,.053,.482,.517),(2.13,0,.056,.489,.539),(2.239,0,.042,.332,.426))
            box((0,.247,1.991),(.219,.07,.088),iron,.11)
            for k in range(5):box(((k-2)*.036,.284,1.991),(.015,.013,.059),steel)
    elif p.helmet=='scope':
        box((0,.22,2.086),(.36,.09,.086),iron,.18)
        for x,r in [(.089,.074),(-.069,.038),(-.137,.026)]:
            pin((x,.235,2.103),(x,.341,2.103),r,black,12)
            pin((x,.337,2.103),(x,.345,2.103),r*.74,glow,12)
        pin((-.158,-.148,2.18),(-.174,-.185,2.34),.014,iron,6,.007)
    else:
        for s in [-1,1]:
            panel([(s*.015,2.065),(s*.155,2.121),(s*.151,2.077),(s*.042,2.034)],.222,.029,glow)
            panel([(s*.024,1.958),(s*.15,2.001),(s*.212,2.159),(s*.091,2.029)],.191,.068,iv)
        if p.helmet=='mask':
            shell([shade,olive],(1.941,0,.221,.067,.062),(2.061,0,.228,.236,.069),(2.102,0,.232,.309,.049))
            for s in [-1,1]:pin((0,.254,2.123),(s*.254,.217,2.363),.031,bronze,6,.004)
        elif p.helmet=='beak':
            panel([(.098,2.141),(.32,2.165),(.434,2.024),(.31,2.058),(.204,2.021)],0,.09,bronze,'X')
            for s in [-1,1]:
                for j in range(3):pin((s*.178,-.031,2.194-.036*j),(s*(.262+.015*j),-.315,2.349-j*.071),.042,olive,6,.007)
        elif p.helmet=='crown':
            for s in [-1,1]:
                for j in range(4):
                    box((s*(.184+.017*j),.005,2.209-.078*j),(.086,.319,.084),bronze if j%2==0 else olive,.15)
            box((0,.127,2.291),(.13,.16,.088),bronze,.16)
        elif p.helmet=='crest':
            panel([(-.231,2.12),(-.178,2.36),(.047,2.415),(.18,2.339),(.203,2.174),(.053,2.227)],0,.059,bronze,'X')
    for s in [-1,1]:
        pin((s*.144,-.022,2.075),(s*.207,-.022,2.075),.087,iron,10)
        pin((s*.206,-.022,2.075),(s*.218,-.022,2.075),.052,bronze,10)
    attach('Spine')
    # Plate hatch is pressure sealed. Upper corner slots conceal locking dogs.
    shell([shade,iv,light],(1.318,0,.237,.217,.123),(1.42,0,.241,.405,.225),(1.688,0,.251,.536,.241),(1.812,0,.235,.479,.183))
    panel([(-.173,1.709),(-.151,1.575),(0,1.469),(.151,1.575),(.173,1.709)],.373,.029,olive)
    for s in [-1,1]:
        bolt(s*.199,.363,1.721,.012)
        panel([(s*.018,1.52),(s*.137,1.631),(s*.14,1.687),(s*.014,1.59)],.4,.024,bronze)
        if p.pack=='mane':
            for j in range(4):
                panel([(s*.045,1.724-.054*j),(s*(.235-.028*j),1.747-.069*j),(s*(.143-.03*j),1.61-.076*j)],.414,.023,bronze)
    box((0,.395,1.723),(.081,.039,.025),glow)
    if p.pack in ('comms','quiver','scabbard'):
        for s in [-1,1]:
            for j in range(2):
                x=s*(.176+j*.064)
                end=(x+s*(.14+.075*j),-.395,2.29+.22*j)
                pin((x,-.366,1.576),end,.032 if p.pack=='scabbard' else .016,steel,7)
                pin(end, (end[0]+s*.03,end[1],end[2]+.118),.037,bronze,8,.018)
        if p.pack=='comms':
            # Two compact docked scout drones with a ring of four lift ducts.
            for s in [-1,1]:
                x=s*.283
                box((x,-.473,1.884),(.226,.266,.12),iv,.2)
                for u in [-1,1]:
                    for v in [-1,1]:
                        a=x+u*.103;b=-.48+v*.095
                        pin((a,b,1.831),(a,b,1.933),.071,iron,12)
                        pin((a,b,1.931),(a,b,1.942),.053,steel,12)
                        pin((a,b,1.941),(a,b,1.951),.021,bronze,8)
                box((x,-.608,1.889),(.048,.015,.029),glow)
    if p.pack in ('breather','turbines','boosters'):
        for s in [-1,1]:
            x=s*.204
            pin((x,-.413,1.284),(x,-.413,2.061),.148,iron,12)
            for z in [1.28,1.42,1.79,1.977]:
                pin((x,-.413,z),(x,-.413,z+.061),.158,bronze if z==1.79 else steel,12)
            pin((x,-.413,2.059),(x,-.413,2.063),.11,black,12)
    if p.pack in ('bergen','mantle','shroud','deck'):
        for j in range(4):
            shell([shade,iv],(1.209+j*.163,0,-.415,.827-j*.065,.282),(1.248+j*.163,0,-.413,.837-j*.065,.286),(1.423+j*.163,0,-.366,.73-j*.065,.261))
            for s in [-1,1]:bolt(s*(.295-j*.024),-.531,1.336+j*.163,.012,-1)
        if p.pack=='bergen':
            pin((-.351,-.48,1.906),(.351,-.48,1.906),.123,olive,14)
            for s in [-1,1]:pin((s*.179,-.48,1.906),(s*.221,-.48,1.906),.128,iron,12)
    for s in [-1,1]:
        suf='.R' if s==1 else '.L'
        attach('Arm'+suf)
        a=s*.543
        if p.shoulder in ('bastion','asymmetric','yacht') and (p.shoulder!='asymmetric' or s<0):
            shell([shade,iv,light],(1.532,a+s*.168,0,.414,.59),(1.596,a+s*.162,0,.431,.614),(1.899,a+s*.116,0,.48,.54),(2.021,a+s*.073,0,.333,.432),cut=.14)
            box((a+s*.133,.297,1.748),(.197,.064,.18),iron,.12)
            for j in range(5):box((a+s*.133,.329,1.688+j*.031),(.16,.017,.013),steel)
            for j in range(2):box((a+s*(.037+.056*j),.263,1.935),(.033,.03,.105),bronze)
        elif p.shoulder in ('lamellar','stack'):
            for j in range(4):
                x=a+s*(.193-.035*j)
                shell([shade,olive if j%2==0 else iv,light],(1.449+j*.135,x,0,.267,.573),(1.496+j*.135,x,0,.29,.581),(1.636+j*.135,x-s*.066,0,.239,.459))
                for u in [-1,1]:bolt(x+u*.092,.284,1.501+j*.135,.013)
        elif p.shoulder=='vane':
            for i in range(3):
                panel([(a+s*.062,1.686+i*.085),(a+s*.26,1.893+i*.082),(a+s*.371,2.123+i*.077),(a+s*.019,1.778+i*.085)],-.128,.077,iv if i!=1 else bronze)
        if p.pack in ('greaves','braced','mantle','boosters'):
            attach('Shin'+suf)
            box((s*.359,.035,.356),(.116,.316,.276),olive,.18)
            for k in range(3):
                pin((s*(.33+.027*k),.109,.233),(s*(.33+.027*k),.134,.521),.019,bronze if k==0 else steel,8)
            attach('Foot'+suf)
            box((s*.392,.014,.123),(.092,.39,.136),iv,.14)
            piston((s*.426,-.167,.105),(s*.426,.185,.132),.024)
        if p.pack in ('turbines','braced','breather','guard'):
            attach('Forearm'+suf)
            shell([shade,iv],(.927,s*.665,0,.284,.291),(1.086,s*.682,0,.314,.311),(1.286,s*.681,0,.257,.291))
            for k in range(3):
                piston((s*(.617+k*.058),.174,.986),(s*(.617+k*.058),.178,1.261),.024)
    if p.weapon in ('guns','cannon'):
        attach('Spine')
        for s in ([-1,1] if p.weapon=='guns' else [-1]):
            x=s*.502
            box((x,-.174,2.067),(.39,.769,.306),olive,.16)
            box((x,-.21,2.225),(.341,.683,.048),iv,.19)
            if p.weapon=='guns':
                for j in range(3):
                    for k in [-1,1]:
                        pin((x+(j-1)*.106,.181,2.065+k*.057),(x+(j-1)*.106,.253,2.065+k*.057),.047,steel,10)
                        pin((x+(j-1)*.106,.252,2.065+k*.057),(x+(j-1)*.106,.258,2.065+k*.057),.034,black,10)
            else:
                pin((x,.203,2.057),(x,1.267,2.148),.081,steel,12,.052)
                for k in range(4):
                    pin((x,.31+k*.254,2.066+k*.022),(x,.427+k*.254,2.075+k*.022),.097,bronze if k==3 else iron,12)
    # Each prop is a separate skinned batch for inspection and fit tests.
    for s in [-1,1]:
        attach('Weapon.R' if s>0 else 'Weapon.L')
        x=s*.61;y=.046
        w=p.weapon if s>0 or p.weapon in ('fist','twins','katana','talons') else p.pack
        pin((x,y,.783),(x,y,1.086),.034,iron,10)
        for j in range(4):pin((x,y,.789+j*.037),(x,y,.801+j*.037),.039,bronze,10)
        if w in ('spear','beacon','pole','sceptre'):
            pin((x,y,-.332),(x,y,1.671),.037,steel,9)
            for j in range(6):
                z=.034+.274*j
                pin((x,y,z),(x,y,z+.062),.048,bronze,10)
            if w=='spear':
                shell([silver,white_enamel],(-.817,x,y,.008,.011),(-.419,x,y,.187,.083),(-.298,x,y,.113,.076))
                pin((x,y,1.64),(x,y,1.731),.046,iron,9,.021)
            elif w=='sceptre':
                box((x,y,1.726),(.237,.161,.228),bronze,.12)
                for j in range(4):box((x-.074+j*.048,.143,1.728),(.024,.028,.158),glow)
            elif w=='beacon':
                for j in range(4):
                    z=1.65+.1*j
                    pin((x,y,z),(x,y,z+.063),.122-j*.017,iv if j%2 else bronze,10)
                pin((x,y,1.988),(x,y,2.298),.013,iron,7,.009)
            else:
                pin((x,y,-.463),(x,y,-.301),.081,bronze,12,.068)
        elif w in ('mace','axe','hammer','piston'):
            pin((x,y,.038),(x,y,1.316),.046,iron,10)
            for j in range(5):pin((x,y,.306+j*.081),(x,y,.331+j*.081),.057,bronze,10)
            if w=='axe':
                for sign in [-1,1]:
                    panel([(x,.204),(x+sign*.153,.279),(x+sign*.357,.316),(x+sign*.404,.197),(x+sign*.347,-.114),(x+sign*.304,-.148),(x+sign*.143,-.035),(x,-.014)],y,.095,steel)
                    panel([(x+sign*.357,.316),(x+sign*.404,.197),(x+sign*.347,-.114),(x+sign*.288,-.092),(x+sign*.341,.184)],y+.052,.012,silver)
            elif w=='hammer':
                box((x,y,.114),(.573,.31,.334),steel,.16)
                for sign in [-1,1]:
                    box((x+sign*.313,y,.114),(.096,.344,.366),bronze,.12)
                    for a in [-1,1]:bolt(x+sign*.258,.207,.114+.103*a,.023)
            else:
                pin((x,y,-.154),(x,y,.28),.187,steel,12,.156)
                for j in range(8):
                    a=j*tau/8
                    piston((x+.171*cos(a),y+.171*sin(a),-.089),(x+.164*cos(a),y+.164*sin(a),.265),.032)
                    if w=='mace':
                        for k in range(2):pin((x+.15*cos(a),y+.15*sin(a),.114*k),(x+.245*cos(a),y+.245*sin(a),.114*k),.061,bronze,7,.014)
        elif w in ('katana','twins','sabre','tizona','teeth'):
            length=.681 if w=='twins' or s<0 else 1.064
            bend=.251 if w=='sabre' else .104 if w=='katana' else 0
            box((x,y,.742),(.28,.137,.041),bronze,.14)
            for j in range(8):
                z=.736-length*(j+1)/8
                a=x+s*bend*(j/8)**2;b=x+s*bend*((j+1)/8)**2
                pin((a,y,z+length/8),(b,y,z),.074 if w=='teeth' else .054,silver if w!='teeth' else iron,6,.008 if j==7 else .055)
                if w=='teeth':box((b+.072,y,z+.061),(.107,.083,.093),iv,.09)
                if w=='tizona':pin((a,y+.058,z+length/8),(b,y+.058,z),.009,bronze,5)
        elif w in ('shield','buckler'):
            x-=.145
            for i in range(7):
                z=.557+i*.13
                span=.267 if w=='shield' else (.208-(i-3)**2*.013)
                box((x,.046,z),(.12,.045+span*1.71,.135),iv if i%3 else bronze,.12)
            pin((x-.041,.046,.956),(x-.105,.046,.956),.139,steel,12,.082)
        elif w=='bow':
            for v in [-1,1]:
                hose([(x,y,.94),(x,y+.219,.94+v*.36),(x,y+.168,.94+v*.79),(x,y-.104,.94+v*1.078)],.033,olive)
                pin((x,y-.104,.94+v*1.078),(x,y-.104,.94),.008,bronze,5)
                pin((x,y+.218,.94+v*.36),(x,y+.180,.94+v*.595),.048,bronze)
        elif w in ('talons','fist'):
            box((x+s*.081,.06,.944),(.262,.337,.286),iv,.13)
            for i in range(4):
                a=x+s*(-.025+.065*i)
                pin((a,.194,.961),(a,.314,.847),.034,iron,8)
                if w=='talons':pin((a,.314,.847),(a,.36,.494),.036,silver,6,.003)
                else:pin((a,.307,.851),(a,.27,.752),.046,bronze,8)
        else:
            box((x+s*.093,y,.962),(.11,.224,.163),olive,.1)
            pin((x+s*.11,.156,.965),(x+s*.11,.19,.965),.036,bronze)
            for j in range(3):box((x+s*.16,-.024+j*.05,.971),(.024,.034,.069),steel)
white_enamel='D2DDDA'
