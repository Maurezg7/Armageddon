"""Mechanical footwork, vaults and running combinations. +Y is forward."""
from math import sin, cos, pi, tau
# lean, guard angle, arm drive, step lift, bounce, flip axes, running combination
STYLES = {
    'sword': (17,-24,32,.36,.052,(-360,0,0),('jab','cross','elbow')),
    'chain': (12,26,43,.32,.058,(0,360,0),('frame','knee','trip')),
    'dual': (21,-12,37,.39,.047,(0,0,-360),('jab','hook','elbow')),
    'staff': (10,33,23,.40,.049,(0,-360,0),('front','cross','knee')),
    'whip': (24,-33,39,.30,.041,(0,360,360),('low','elbow','spin')),
    'scout': (13,16,47,.46,.072,(-360,0,360),('side','cross','spin')),
    'halberd': (19,-29,24,.33,.046,(0,0,360),('frame','low','knee')),
    'shield': (22,21,20,.31,.039,(360,0,0),('frame','elbow','drive')),
    'hammer': (28,-15,26,.29,.064,(-360,0,0),('body','hook','drive')),
    'harpoon': (16,-34,27,.37,.054,(0,-360,-360),('front','jab','cross')),
    'bow': (9,35,34,.43,.075,(360,0,-360),('side','low','heel')),
    'claws': (27,-13,41,.42,.056,(-360,0,-360),('body','cross','upper')),
}


def movement(style, guard, stance, bend):
    lean, angle, drive, lift, bob, axes, chain = STYLES[style]
    def ready():
        return stance(*guard)
    def mix(a,b,t):
        t=max(0,min(1,t))
        t=t*t*(3-2*t)
        out={}
        for k in a.keys() | b.keys():
            if k=='height':
                out[k]=a[k]*(1-t)+b[k]*t
            else:
                out[k]=tuple(x*(1-t)+y*t for x,y in zip(a.get(k,(0,0,0)),b.get(k,(0,0,0))))
        return out

    def run(frame):
        t=frame/16
        cycle=cos(2*tau*(t-.125))
        drop=.098+bob*cycle
        drive_phase=cos(tau*(t-.125))
        p=ready()
        p['height']=-drop
        p['Spine']=(-lean-3*cycle,4*drive_phase,angle*.63+14*drive_phase)
        p['Head']=(lean*.72,-3*drive_phase,-angle*.51-11*drive_phase)
        for side,sign in [('.R',1),('.L',-1)]:
            u=(t+(.5 if sign<0 else 0))%1
            if u<=.25:
                x,h,toe=.50-4*u,0,0
            else:
                swing=(u-.25)/.75
                x=-.5*cos(pi*swing)-.15*sin(tau*swing)
                h=lift*sin(pi*swing)**1.35
                toe=-39*sin(pi*swing)+12*sin((swing-.5)*tau)
            bend(p,side,drop,x,h,toe)
            guarded=(style=='shield' and sign<0) or (style in ('staff','bow','halberd','harpoon') and sign>0)
            reach=guard[3 if sign>0 else 4]
            p['Arm'+side]=(reach*(.9 if guarded else .33)-drive_phase*sign*drive*(.24 if guarded else 1),-sign*(12+guard[6]*.42),0)
            p['Forearm'+side]=(guard[5]+21-12*sign*drive_phase,0,sign*8)
        return p
    yield 'run',[(i,run(i)) for i in range(17)]

    def flight(t,turn,kind):
        p=ready()
        side=1 if angle<0 else -1
        if kind=='wall_jump':
            side=-side
        tuck=ready()
        tuck['height']=-.025
        tuck['Spine']=(-lean-9,side*11,angle*.6)
        tuck['Head']=(lean*.52,-side*6,-angle*.4)
        for s,v in [('.R',1),('.L',-1)]:
            lead=v==side
            tuck['Thigh'+s]=(103 if lead else 16,-v*(11+drive*.24),0)
            tuck['Shin'+s]=(-103 if lead else -77,0,0)
            tuck['Foot'+s]=(-19,0,0)
            tuck['Arm'+s]=(-29 if lead else 97,-v*(24+drive*.42),0)
            tuck['Forearm'+s]=(guard[5] if lead else 31,0,0)
        opened=mix(tuck,ready(),.27)
        opened['Spine']=(8,side*16,-angle*.72)
        opened['Arm.R']=(47,-73,0)
        opened['Arm.L']=(58,74,0)
        lead='.R' if side>0 else '.L'
        opened['Thigh'+lead]=(85 if style in ('scout','bow','whip') else 49,-side*29,0)
        opened['Shin'+lead]=(-9,0,0)
        p=mix(p,tuck,t/.25)
        p=mix(p,opened,(t-.45)/.31)
        p=mix(p,ready(),(t-.76)/.24)
        u=max(0,min(1,(t-.08)/.82))
        p['Hips']=tuple(a*u*u*(3-2*u) for a in turn)
        return p
    for name,turn in [('jump',(0,0,0)),('double_jump',axes),
                      ('vault',(-360,0,0) if axes[0]==0 else (0,0,360 if angle>0 else -360)),
                      ('wall_jump',(0,360 if angle>0 else -360,0))]:
        yield name,[(i,flight(i/24,turn,name)) for i in range(25)]
    fall=flight(.75,(0,0,0),'jump')
    yield 'fall',[(0,fall),(12,mix(fall,ready(),.55))]
    low=stance(.27+bob,lean+16,angle*.45,26,-14,39,35,48,-10,.24)
    yield 'land',[(0,mix(fall,ready(),.8)),(3,low),(6,mix(low,ready(),.36)),(11,ready())]

    for number,kind in enumerate(chain,1):
        pose=ready()
        prep=ready()
        prep['Spine']=(-lean,0,-35 if number%2 else 32)
        if kind in ('jab','cross','hook','body','upper','frame','elbow','drive'):
            left=kind in ('jab','frame','hook')
            side='.L' if left else '.R'
            sign=-1 if left else 1
            pitch,arm,fore,spread={
                'jab':(11,99,6,4),'cross':(21,110,3,8),'hook':(10,72,71,39),
                'body':(34,91,12,11),'upper':(-9,65,66,7),'frame':(22,102,22,15),
                'elbow':(15,101,131,49),'drive':(46,99,51,24)}[kind]
            if kind in ('upper','body','drive'):
                prep=low.copy()
            if kind=='drive':
                pose=stance(.29,46,5,90,90,48,24,30,0,.26)
            pose['Spine']=(-pitch,sign*6,sign*(49 if kind in ('hook','elbow') else 29))
            pose['Head']=(pitch*.54,0,-sign*20)
            pose['Arm'+side]=(arm,-sign*spread,0)
            pose['Forearm'+side]=(fore,0,sign*12)
        else:
            thigh,shin,spread,lean_back,twist={
                'low':(53,-13,24,15,33),'front':(94,-7,3,18,5),
                'side':(96,-8,38,29,46),'knee':(121,-123,8,6,14),
                'trip':(36,-16,34,27,51),'spin':(103,-6,33,22,53),
                'heel':(123,-12,17,33,31)}[kind]
            prep['Thigh.R']=(83,-8,0)
            prep['Shin.R']=(-116,0,0)
            pose['Spine']=(lean_back,-14,twist)
            pose['Head']=(-lean_back*.65,8,-twist*.64)
            pose['Thigh.R']=(thigh,-spread,0)
            pose['Shin.R']=(shin,0,0)
            pose['Foot.R']=(-28,0,0)
            pose['Arm.L']=(49,53,0)
            pose['Arm.R']=(-18,-34,0)
        keys=[]
        for i in range(19):
            t=i/18
            p=mix(ready(),prep,t/.19)
            p=mix(p,pose,(t-.19)/.17)
            p=mix(p,ready(),(t-.51)/.49)
            if kind=='spin':
                u=min(1,t/.46)
                p['Hips']=(0,0,360*u*u*(3-2*u))
            keys.append((i,p))
        yield 'rush_'+str(number),keys
