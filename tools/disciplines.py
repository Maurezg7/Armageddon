"""Choreography for the twelve weapon rigs. Blender +Y forward, Z up."""
from math import sin, pi
# guard (drop, lean, twist, right, left, elbow, spread, blade, head, stride),
# strike order, ground / air turns in degrees, extension at peak.
FORMS = {
 'sword': ((.075,7,-26,30,18,55,12,48,0,.19), ('draw','cut','split'), (0,0,-360),(-360,0,0),'split'),
 'chain': ((.12,12,29,-21,48,31,32,25,0,-.23), ('sweep','hook','wheel'), (0,0,360),(0,360,0),'wheel'),
 'dual': ((.09,9,-8,39,54,53,24,42,0,.20), ('cut','reverse','cross'), (0,0,360),(0,0,-360),'cross'),
 'staff': ((.07,3,32,28,52,24,19,39,0,-.19), ('poke','wheel','split'), (0,-360,0),(-360,0,0),'poke'),
 'whip': ((.16,21,-37,12,62,37,35,31,-6,.26), ('hook','sweep','kick'), (0,0,-360),(0,360,360),'kick'),
 'scout': ((.06,3,25,27,48,65,14,38,0,-.21), ('knee','kick','heel'), (-360,0,0),(0,0,360),'heel'),
 'halberd': ((.105,10,-32,44,16,30,17,44,0,.26), ('poke','cut','wheel'), (0,0,-360),(360,0,0),'cut'),
 'shield': ((.145,13,22,8,63,48,14,15,0,-.24), ('bash','hook','knee'), (0,0,360),(-360,0,0),'bash'),
 'hammer': ((.19,18,-15,24,31,29,29,33,0,.21), ('hook','bash','split'), (-360,0,0),(0,0,-360),'split'),
 'harpoon': ((.075,12,-38,39,-28,20,22,25,0,.25), ('poke','reverse','kick'), (0,360,0),(0,0,360),'poke'),
 'bow': ((.08,4,37,49,16,40,28,25,0,-.22), ('kick','knee','heel'), (360,0,0),(0,0,-360),'kick'),
 'claws': ((.21,29,-18,36,48,45,40,12,-6,.29), ('hook','reverse','cross'), (0,0,-360),(-360,0,0),'hook'),
}


def form_clips(base, style, stance):
    guard, strikes, ground, air, finish = FORMS[style]
    def ready():
        return stance(*guard)

    def strike(kind):
        p = ready()
        lean, twist, right, left, elbow, spread = {
            'draw':(8,46,62,-17,11,54), 'cut':(20,56,91,-25,9,16),
            'reverse':(17,-57,-21,98,12,18), 'cross':(23,4,97,88,13,6),
            'wheel':(12,49,72,34,7,74), 'poke':(24,32,105,-36,4,6),
            'split':(34,14,99,58,4,10), 'hook':(18,52,74,21,54,38),
            'sweep':(32,-52,50,-18,16,65), 'bash':(28,-26,21,108,14,12),
            'kick':(-18,22,18,52,58,21), 'heel':(-23,-34,51,11,48,38),
            'knee':(-6,12,51,28,58,12)
        }[kind]
        p.update(Spine=(-lean,0,twist), Head=(lean*.55,0,-twist*.72))
        p['Arm.R']=(right,-spread,0)
        p['Arm.L']=(left,spread,0)
        if kind=='cross':
            p['Arm.R']=(94,25,-8)
            p['Arm.L']=(77,-24,8)
        for side in ('.R','.L'):
            p['Forearm'+side]=(elbow,0,0)
        if kind in ('kick','heel','knee'):
            side='.L' if kind=='heel' else '.R'
            p['Thigh'+side]=(125 if kind!='kick' else 98, 16 if side=='.L' else -9,0)
            p['Shin'+side]=(-119 if kind=='knee' else -9,0,0)
            p['Foot'+side]=(-35,0,0)
        return p

    for name, keys in base:
        if name=='idle':
            poses=[]
            for frame in (0,15,30,45,60):
                p=ready()
                breath=sin(frame*pi/30)
                p['Spine']=(-guard[1]+2*breath,0,guard[2]+4*breath)
                p['Forearm.R']=(guard[5]+6*breath,0,6)
                poses.append((frame,p))
            keys=poses
        elif name.startswith('light_') or name=='heavy_1':
            heavy=name=='heavy_1'
            kind=finish if heavy else strikes[int(name[-1])-1]
            end=keys[-1][0]
            impact=11 if heavy else (6 if end==17 else 4)
            prep=ready()
            prep['Spine']=(-9,0,-strike(kind)['Spine'][2]*.88)
            if kind in ('split','cut','draw'):
                prep['Arm.R']=(136,-24,0)
            elif kind in ('kick','heel'):
                side='.L' if kind=='heel' else '.R'
                prep['Thigh'+side]=(85,0,0)
                prep['Shin'+side]=(-113,0,0)
            keys=[(0,ready()),(impact-2,prep),(impact,strike(kind)),
                  (impact+2,strike(kind)),(end,ready())]
        yield name,keys
    for clip,angles in [('technique',ground),('aerial',air)]:
        keys=[]
        # Tuck into the rotation, open the striking limb, decelerate into guard.
        for i in range(31):
            t=i/30
            u=max(0,min(1,(t-.09)/.8))
            rot=u*u*(3-2*u)
            p=ready()
            if 3<=i<=26:
                p=strike(finish if clip=='technique' else strikes[2])
                for side,offset in [('.R',1),('.L',-1)]:
                    if i<12 or i>21 or p['Thigh'+side][0]<80:
                        p['Thigh'+side]=(69+offset*32,-offset*18,0)
                        p['Shin'+side]=(-97+offset*14,0,0)
                        p['Foot'+side]=(-12,0,0)
                if angles[1]:
                    p['Arm.R']=(105,-55,0)
                    p['Arm.L']=(117,55,0)
                if angles[0] and i<19:
                    p['Spine']=(-28,0,0)
                    p['Arm.R']=(27,-22,0)
                    p['Arm.L']=(27,22,0)
                if not angles[0] and not angles[1] and i in range(8,20):
                    p['Arm.R']=(72,-69,0)
                    p['Arm.L']=(48,62,0)
                p['height']=-.035
            p['Hips']=tuple(v*rot for v in angles)
            keys.append((i,p))
        yield clip,keys
