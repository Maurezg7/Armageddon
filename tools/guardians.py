"""Faceted, vertex-painted Nephilim. One skinned surface per enemy."""
from math import cos, sin, tau
import bpy
import armature

# Width, shell, trim, secondary plates, core
PROFILES = {
    'soldier': (1.06,'95503A','C99A60','5A3430','FFD285'),
    'oni': (.97,'604D76','D9BEA4','432644','E2A6FF'),
    'humbaba': (1.38,'596044','BC9A58','433C34','D8F783'),
    'crown': (1.32,'50444A','C28D48','362E30','FFBC42'),
    'storm': (1.04,'537070','B98555','35434D','88E4FF'),
    'serpent': (1.08,'484259','B77657','272231','C78AFF'),
    'forge': (1.45,'C7BFB4','BA884F','766960','FFAC36'),
    'ice': (1.31,'414958','AFD8EA','272838','FF7724'),
    'mask': (1.26,'913F33','D5BA91','352D31','FF9B47'),
    'monsoon': (1.45,'46686F','AC9968','273F49','58E8EB'),
    'beast': (1.49,'695347','B1784A','46523A','CEF36B'),
    'watcher': (1.16,'554F66','D3B898','393443','E3A2FF'),
}


def generate(m, args):
    for name, profile in PROFILES.items():
        if args.only and name != args.only:
            continue
        bpy.ops.wm.read_factory_settings(use_empty=True)
        w, *palette = profile
        shell, gold, dark, light = [m.mat(h, h) for h in palette]
        iron = m.mat("Obsidian", "29252B")
        rod, box, ico, taper, ring = m.rod, m.box, m.ico, m.taper, m.ring
        common = name in ('soldier', 'oni')
        bulk = 1 if common else 1.25
        m.joint_override = 'Hips'
        taper('Hip',(0,0,1.07),(.49*w,.39,.26),1,.77,dark,0)
        m.joint_override = 'Spine'
        taper('Trunk',(0,0,1.5),(.77*w,.49,.75),1.23,.49,iron,0)
        for i in range(4):
            taper('Scute',(0,.025,1.28+i*.143),((.51+i*.13)*w,.52+i*.04,.22),1.07,.78,
                  gold if i==0 else shell,0)
        ico('Carapace',(0,-.21,1.69),(.42*w,.26,.48),dark,1 if common else 2)
        ring('Socket',(0,.36,1.65),.14,.032,gold,(1.571,0,0))
        ico('Stone',(0,.37,1.65),(.095,.058,.128),light)
        m.joint_override = 'Head'
        ico('Skull',(0,.16,2.006),(.24,.27,.266),iron,2)
        taper('Jaw',(0,.313,1.94),(.27,.225,.26),1,.63,shell,0)
        for s in (-1,1):
            box('Eye',(s*.081,.429,2.041),(.139,.035,.036),light,0,(0,-s*.21,0))
            rod('Brow',(s*.012,.442,2.073),(s*.225,.30,2.17),.055,gold,.089,5)
            rod('Fang',(s*.095,.427,1.985),(s*.091,.45,1.821),.04,gold,.005,5)
            if name in ('soldier','oni','mask','ice','humbaba'):
                end=(s*.32,.1,2.25)
                rod('Horn',(s*.16,.15,2.1),end,.086,gold,.052,6)
                rod('Horn',end,(s*.295,.16,2.48 if name!='soldier' else 2.36),.055,gold,.002,6)
            suffix = armature.side_name(s)
            x = s*.23*w
            a = s*.54*w
            e = a + s*.07
            m.joint_override = 'Thigh'+suffix
            rod('Femur',(x,0,1.05),(x,0,.59),.176,iron,.14,7)
            taper('Tasset',(x,.04,.855),(.335*w,.434,.35),.9,1.08,shell,0)
            m.joint_override = 'Shin'+suffix
            rod('Leg',(x,0,.59),(x,0,.10),.165,dark,.108,7)
            ico('Knee',(x,.083,.58),(.177,.18,.17),gold)
            taper('Shin',(x,.05,.365),(.274*w,.346,.346),.96,1.13,shell,0)
            m.joint_override = 'Foot'+suffix
            taper('Boot',(x,.062,.098),(.34*w,.46,.196),.69,1.05,dark,0)
            for j in (-1,0,1):
                rod('Toe',(x+.094*j,.18,.11),(x+.118*j,.38,.031),.073,gold,.016,5)
            m.joint_override = 'Arm'+suffix
            rod('Arm',(a,0,1.78),(e,0,1.31),.18,iron,.123,7)
            ico('Shoulder',(a,0,1.764),(.31*bulk,.345,.313),shell,1 if common else 2)
            for layer in range(2):
                taper('Guard',(a,0,1.82-layer*.144),(.565*bulk,.59,.205),.79,1.07,
                      dark if layer else gold,0).rotation_euler.y=s*.33
            m.joint_override = 'Forearm'+suffix
            rod('Elbow',(e,0,1.38),(e,0,.986),.149,iron,.15,7)
            taper('Fist guard',(e,.02,1.15),(.375*bulk,.44,.36),.8,1.12,shell,0)
            rod('Cuff',(e,0,1.07),(e,0,1.014),.202*bulk,gold,verts=8)
            m.joint_override = 'Hand'+suffix
            ico('Knuckles',(e,.02,.894),(.19*bulk,.19*bulk,.175*bulk),dark)
            if name in ('oni','beast','monsoon','humbaba'):
                for j in (-1,0,1):
                    rod('Talon',(e+j*.081,.12,.9),(e+j*.128,.319,.54+.08*abs(j)),.06,gold,.001,5)
            m.joint_override = 'Head'
        m.joint_override = 'Spine'
        if name in ('humbaba','watcher','serpent'):
            ring('Aureole',(0,-.47,1.94),.62,.076,gold,(1.571,0,0))
            for i in range(7):
                t = (i-3)*.50
                rod('Ray',(.54*sin(t),-.45,1.94+.54*cos(t)),(.985*sin(t),-.52,1.94+.985*cos(t)),
                    .15,shell if i%2 else gold,.004,5)
        if name == 'storm':
            for s in (-1,1):
                for i in range(6):
                    start=(s*(.31+i*.09),-.28,1.88-i*.063)
                    end=(s*(1.69-i*.084),-.56,2.62-i*.265)
                    rod('Wing',start,end,.141,gold,.073,5)
                    rod('Wing seam',(start[0],-.17,start[2]),(end[0],-.47,end[2]),.053,shell,.01,5)
        if name in ('mask','forge','monsoon'):
            for s in (-1,1):
                for k in range(1 if name=='mask' else 3):
                    x=s*(.74-.223*k)
                    rod('Chimney',(x,-.32,1.44),(x,-.34,2.235),.12,dark,verts=8)
                    rod('Lamp',(x,-.34,2.18),(x,-.34,2.435-.065*k),.104,light,verts=8)
                    rod('Roof',(x,-.34,2.435-.065*k),(x,-.34,2.58-.065*k),.183,gold,.041,6)
        if name in ('beast','serpent','monsoon'):
            for i in range(5):
                taper('Terrace',(0,-.37,1.34+.17*i),(1.43-i*.175,.83,.181),.85,1,dark if i%2 else shell,0)
            m.joint_override = 'Head'
            for z in (1.876,2.08):
                taper('Snout',(0,.517,z),(.51,.645,.153),.82,1,shell,0)
                for i in range(5):
                    rod('Tooth',((i-2)*.092,.8,z),((i-2)*.092,.8,1.978),.046,gold,.004,5)
            if name=='serpent':
                m.joint_override = 'Spine'
                for i in range(18):
                    t=i*tau/18
                    ico('Coil',(.98*cos(t),.5*sin(t)-.24,1.23+.35*sin(2*t)),(.254,.22,.217),dark if i%3 else gold,2)
        if name=='watcher':
            m.joint_override = 'Spine'
            for s in (-1,1):
                ico('Twin mask',(s*.625,.142,2.182),(.215,.237,.36),gold,2)
                box('Eye',(s*.625,.365,2.216),(.273,.052,.038),light)
                for i in range(3):
                    rod('Root',(s*(.49+i*.12),.237,2.08),(s*(1.04+i*.085),.28,.82+i*.224),.072,gold,.005,6)
        if name=='crown':
            m.joint_override='Head'
            ring('Crown',(0,.16,2.181),.27,.046,gold)
            for i in range(9):
                t=i*tau/9
                x,y=.25*cos(t),.16+.25*sin(t)
                rod('Spike',(x,y,2.15),(1.2*x,y,2.48-.08*(i%2)),.056,gold,.027,5)
        if name in ('crown','soldier','ice','storm','mask'):
            m.joint_override='Weapon.R'
            x=.54*w+.07
            rod('Hilt',(x,.04,1.13),(x,.04,.18),.05,iron,verts=7)
            if name=='crown':
                box('Maul',(x,.04,.23),(.47,.40,.515),shell,.049)
                for z in (.063,.412):
                    box('Band',(x,.04,z),(.497,.422,.072),gold,.011)
            else:
                taper('Cleaver',(x,.04,.442),(.207,.087,.8),1.1,.13,gold,.007)
                box('Guard',(x,.04,.816),(.41,.11,.082),dark,.01)
        if name=='ice':
            for s in (-1,1):
                m.joint_override='Arm'+armature.side_name(s)
                for j in range(4):
                    rod('Glacier',(s*(.54*w+.089*j),-.08,1.86),(s*(.54*w+.17*j),-.07,2.37-.105*j),.13,gold,.005,5)
        armature.export(name,w,name,args.out,args.source,enemy=True)
