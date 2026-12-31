"""Directional footwork for jointed Nephilim. +Y is forward, +Z up."""
from math import cos, sin, tau, asin, degrees, sqrt

# Crouch, forward lean, guard rotation, right arm, left arm, arm spread, step rise.
BODY = {
    'soldier': (.095, 14,-23, 26, 35,17,.20),
    'oni':     (.213, 33, 27,-17, 53,42,.26),
    'humbaba': (.154, 24,-12,  5, 23,31,.16),
    'crown':   (.103,  7,-29, 25, 46,23,.21),
    'storm':   (.082, 15,  9,  6, 22,56,.30),
    'serpent': (.182, 24, 36, 33,  8,37,.23),
    'forge':   (.134, 17,-18, 31,  2,26,.16),
    'ice':     (.122, 11,-32,  9, 28,34,.22),
    'mask':    (.161, 21, 29, 39, 36,24,.26),
    'monsoon': (.153, 18, -3, 40, 38,22,.14),
    'beast':   (.235, 38,  8, 12,  8,43,.19),
    'watcher': (.076,  4,  0, 29, 29,47,.24),
}


def enemy_clips(base, style, stance, bend):
    drop,lean,yaw,right,left,spread,rise = BODY[style]
    def guard(breath=0):
        return stance(drop+.014*breath,lean+2*breath,yaw+3*breath,
                      right+4*breath,left-3*breath,32+5*breath,spread,44,-lean*.12,.13)
    def step(i,kind,frames):
        phase=i/frames
        lateral=kind.startswith('strafe')
        running=kind=='run'
        support=.30 if running else .5
        # World stride lengths at unit scale: 3 m, 1.20 m, 1.12 m and 1.0 m.
        stride={'run':3.,'walk':1.2,'backstep':-1.12,'strafe_l':-1.,'strafe_r':1.}[kind]
        rock=cos(tau*(phase-support*.5))
        compression=cos(2*tau*(phase-support*.5))
        d=drop+.035+compression*(.046 if running else .028)
        p=guard()
        p['height']=-d
        bob=6 if style in ('serpent','oni','beast') else 3
        p['Spine']=(-lean-(9 if running else 1)-compression*3,
                    rock*bob+(stride*9 if lateral else 0), yaw*.72+rock*12)
        p['Head']=(.58*lean,-rock*bob*.72,-yaw*.53-rock*9)
        for side,s in [('.R',1),('.L',-1)]:
            u=(phase+(.5 if s<0 else 0))%1
            if u<=support:
                offset=stride*(.5*support-u)
                lift=0.
            else:
                t=(u-support)/(1-support)
                offset=-stride*.5*support*cos(tau*.5*t)
                lift=rise*sin(tau*.5*t)**1.6*(1.55 if running else .82)
            if lateral:
                # Roll the leg chain about the hip while keeping the sole level.
                h=.9-d-lift
                length=sqrt(h*h+offset*offset)
                tilt=-degrees(asin(offset/length))
                bend(p,side,.9-length,0,0,0)
                p['Thigh'+side]=(p['Thigh'+side][0],tilt,0)
                p['Foot'+side]=(p['Foot'+side][0],-tilt,0)
            else:
                bend(p,side,d,offset,lift,-lift*52)
            drive=rock*s*(32 if running else 12)*(-1 if kind=='backstep' else 1)
            p['Arm'+side]=((right if s>0 else left)-drive,-s*(spread+4*rock),s*6)
            p['Forearm'+side]=(36+drive*.32,0,0)
        return p

    for name, keys in base:
        if name=='idle':
            yield name,[(i,guard(sin(i*tau/60))) for i in range(0,61,10)]
        elif name!='run':
            if name in ('cleave','slam','charge','stomp'):
                keys[0]=(0,guard())
                keys[-1]=(30,guard())
                for frame,p in keys[1:-1]:
                    x,y,z=p['Spine']
                    p['Spine']=(x-lean*.22,y+yaw*.12,z+yaw*.26)
                    if name=='charge':
                        p['Thigh.L']=(54 if frame<=12 else -24,0,0)
                        p['Shin.L']=(-72 if frame<=12 else -18,0,0)
                    if name=='slam' and frame<=12:
                        p['Arm.L']=(128,spread*.85,0)
            yield name,keys
    for kind in ('run','walk','backstep','strafe_l','strafe_r'):
        frames=18 if kind=='run' else 24
        yield kind,[(i,step(i,kind,frames)) for i in range(frames+1)]
    wind=stance(.32,31,-46,-24,52,26,43,55,-8,.22)
    low=stance(.41,47,57,54,-26,18,63,49,-14,.27)
    low['Arm.R']=(56,17,12)
    yield 'sweep',[(0,guard()),(9,wind),(12,wind),(16,low),(19,low),(30,guard())]
    crouch=stance(.31,lean+18,yaw*.7,right-29,left-32,30,spread,58,-8,.19)
    lift=stance(.08,lean+7,-yaw*.5,63,-14,24,spread+19,50,1,.14,.47)
    lift['Shin.L']=(-79,0,0)
    yield 'bound',[(0,guard()),(3,crouch),(8,lift),(14,lift),(19,crouch),(24,guard())]
    brace=stance(.24,lean+9,yaw*.4,47,57,68,spread,50,-8,.15)
    yield 'brace',[(0,guard()),(6,brace),(19,brace),(30,guard())]
