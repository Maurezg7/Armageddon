"""Repertorio de Historia. El orden sigue a cada ejército del manifiesto de Archives ’89.

Cada fila elige técnica, huella, gesto del rig, efecto, avance, lateral, vuelo,
giro, alcance de activación y respuesta al impacto. Posiciones en metros.
"""
from pathlib import Path
import json
import re

# Las líneas en blanco separan tropas, oficiales y tres fases del soberano.
# Los signos del giro y del paso lateral distinguen las dos guardias.
REALMS = {
'neo_babylon': ('ffb958', """
Punta de bronce|lane charge spear 2.1 0 0 0 4.6 push
Cerrojo de hierro|wall brace shield 1.3 -.45 0 0 4.1 repel
Piedra de Gat|spot cleave shot -1 1.4 0 -28 12 push
Paso de Anac|slash sweep blade 1.8 -2.1 0 56 5.2 cut

Hacha de Hesbón|slash cleave blade 2.4 .6 0 85 6.3 repel
Segunda punta|fork charge spear 2.8 -.65 0 -13 8.2 push
Falla de Talmai|waves stomp stone .8 0 .55 0 8 jump

Estocada de Gat|lane charge spear 5.4 0 0 0 13 expose
Muro del campeón|gates brace shield 2.3 1 0 25 14 repel
Lluvia de jabalinas|volley cleave shot -1.4 -1.9 0 -48 18 push
"""),
'mesopotamia': ('70e1d2', """
Sello de arcilla|spot stomp stone 1.3 .25 0 0 3.9 repel
Aguijón de estepa|hook sweep poison 1.4 -1.2 0 62 5 venom
Ráfaga del alado|lane bound gust 3.8 .8 .69 -20 9.4 repel
Emboscada del cedro|slash cleave fang 2.6 1.4 .36 -55 5.8 pull

Garra del bosque|clamp slam fang 1.7 -.6 0 25 7 pull
Caída de Anzû|cross bound gust 5.1 1.6 .92 -42 11 expose
Lamento de Lamashtu|fan brace gust -.8 -1.75 0 30 9 snare

Viento del este|waves sweep gust 1 3.2 .62 115 15 repel
Picada del vendaval|fork bound gust 6 -1.2 1.02 -26 16 expose
Ojo de Pazuzu|wheel slam gust -1.1 2 .82 355 18 pull
"""),
'egipto': ('f9d169', """
Cuchilla de duna|slash sweep sand 1.3 1.95 0 -79 4.9 cut
Mordida del delta|clamp charge fang 2.5 -.23 0 0 4.8 pull
Disco del eclipse|wall brace sand .85 .8 0 34 4.4 repel
Surco oculto|hook sweep sand 2.2 -1.6 0 99 5.7 snare

Fauces de Ammit|clamp charge fang 4 .45 0 -24 7.4 pull
Camino de la Esfinge|lane charge sand 4.9 0 0 0 9 expose
Cuello de látigo|hook sweep fang .95 2.6 0 145 7.8 push

Anillos de arena|wheel sweep sand .5 -2.6 0 -310 12 jump
Colmillos de Apofis|fork charge fang 5 1.4 0 25 15 expose
Noche del delta|spiral brace sand -1.6 3.4 0 210 16 veil
"""),
'grecia': ('ff784a', """
Puño de basalto|spot slam stone 1.6 0 .38 -18 4.4 repel
Quiebro del sátiro|hook cleave blade 1.2 -2.25 .31 75 5.5 push
Lengua de magma|lane sweep flame .7 .55 0 40 6.7 burn
Descenso de ceniza|slash bound flame 3.5 -1.2 .75 39 10 push

Talón de bronce|lane stomp stone 5.2 .4 0 0 9.8 expose
Tres cuellos de Lerna|volley slam fang 1.2 -1.7 0 -45 9.3 venom
Aliento de Quimera|fan charge flame 3.1 1.1 0 38 9 burn

Pulso del Etna|waves stomp stone 1.5 .2 .5 0 13 jump
Colas de Tifón|scissors sweep flame 1.2 -2.2 0 247 15 burn
Rugido de la caldera|fan slam gust -1 1.5 .55 -60 17 repel
"""),
'norte': ('ff582a', """
Maza de escarcha|wall slam stone 1.8 .55 0 15 4.7 snare
Paso del túmulo|fork cleave blade 2.3 -.5 0 33 5.4 pull
Colmillo del fiordo|slash bound fang 3 -1.3 .57 38 6.4 push
Ascua errante|spot brace flame -.6 1.6 0 -20 7.2 burn

Salto de Fenrir|cross bound fang 5.5 -1.1 .8 14 10.4 expose
Marea de Jörmungandr|waves sweep water 1.55 2.1 0 -166 10 jump
Garras de Níðhöggr|scissors cleave fang 2.3 -2.15 .45 88 8.6 venom

Espada de ceniza|slash cleave flame 3 .8 0 104 13 burn
Oleadas de Muspel|waves sweep flame .9 -1.8 0 -152 15 jump
Fragua de Surtr|cross slam flame 2.2 0 .7 22 17 burn
"""),
'japon': ('fb6e98', """
Martillo carmesí|spot slam stone 2.15 0 .4 0 4.9 repel
Iaijutsu azul|slash cleave blade 2.7 1.6 0 -71 6.2 cut
Cuña amarilla|lane charge spear 3.85 .4 0 -7 8.9 repel
Nudo del bosque|hook sweep web 1.7 -1.9 0 115 6 snare
Agujas de tinta|fork brace shot -1.15 -1.35 0 15 9.2 venom
Abanico del tengu|fan bound gust 2.8 1.55 .85 -58 10.2 repel

Brazo de Ibaraki|hook cleave fang 2.45 1.95 0 -97 7.3 pull
Telar de Tsuchigumo|cross brace web -1.25 2.1 0 -90 9.6 snare
Ocho gargantas|octet slam fang 1.15 -1.7 0 130 11 venom

Kanabō del monte Ōe|spot slam stone 3.2 0 .42 18 11 expose
Guardia de los oni|gates brace mask -1 1.45 0 -37 14 snare
Revés de Shuten-dōji|scissors cleave mask 3 -2.4 0 194 16 repel
"""),
'india': ('4aabff', """
Presa de barro|spot stomp water .8 .2 0 0 4.2 snare
Espiral nagá|hook sweep poison 1.8 1.65 0 -137 5.6 venom
Ariete de la crecida|lane charge water 4.3 .1 0 0 7.6 repel
Doble escarlata|fork cleave mask -.7 -1.85 0 35 9.8 push

Reflejos de Raktabija|echo brace mask -1.3 1.6 0 48 9.7 echo
Cuernos de Mahishasura|fork charge stone 5.7 .5 0 0 10.6 expose
Pozas de Kaliya|volley sweep poison .7 -2.2 0 132 10 venom

Canal de presión|waves stomp water .8 .35 0 0 14 jump
Marea de Vritra|lane charge water 5.8 -.75 0 -13 15 repel
Aguas cautivas|clamp sweep water -1.6 2.6 0 288 17 pull
"""),
'americas': ('49dda8', """
Remo lacustre|slash sweep water 1.4 -1.85 0 82 5.1 repel
Corona de espinas|fan slam fang 1.5 .6 0 -24 5.8 venom
Sombra del cenote|spot bound fang 4.2 1.35 .78 -33 10.8 pull
Nudo del andén|hook brace water .55 1.7 0 -104 6.8 snare

Mano de Ahuízotl|hook sweep water .6 -2.8 0 125 9 pull
Picada de Camazotz|scissors bound fang 5.75 1.3 .98 -45 11.4 expose
Giro de Amaru|wheel sweep water 2 -1.2 .3 -280 10 jump

Cola de Cipactli|hook sweep water 2.2 2.7 0 -177 13 jump
Mandíbula primordial|clamp charge fang 4.8 .1 0 9 15 expose
Temblor de la isla|spiral stomp stone .7 -.6 .67 90 17 repel
"""),
'basan': ('dca3ff', """
Lanza refaíta|lane charge spear 3.2 -.45 0 16 6 push
Vínculo de marfil|cross brace web -1.4 1.2 0 -34 8.3 mend
Ruptura de Argob|wall charge stone 3.6 -.3 0 18 6.7 repel
Polvo del trono|fork sweep shot -1.55 1.8 0 -53 11.7 pull

Bastión de Ahimán|gates brace shield 2.2 .9 0 12 7.9 repel
Arco de Sesai|volley cleave shot -1.65 -1 0 22 15 push
Anillos de Rafá|spiral stomp stone .95 0 .59 -74 10.7 jump

Lecho de hierro|wall slam stone 3.6 -.6 0 42 13 repel
Puertas de Basán|gates brace web -1.2 1.8 0 -30 16 pull
Corona quebrada|wheel stomp mask 1.1 0 .73 360 19 jump
"""),
}

# Ancho, largo y trazos (x, z, giro, demora). La marca se fija al empezar el aviso.
PATTERNS = {
    'lane': (1.65, 6, [(0,0,0,0)]),
    'spot': (3, 3, [(0,0,0,0)]),
    'wall': (5.4, 1.9, [(0,0,0,0)]),
    'slash': (1.95, 5.9, [(0,0,39,0)]),
    'hook': (1.7, 4.7, [(0,0,67,0),(1.9,.9,-12,.31)]),
    'clamp': (1.9, 4.3, [(-1.85,0,-18,0),(1.85,0,18,0),(0,0,0,.39)]),
    'fork': (1.6, 6.4, [(0,0,0,0),(-2.1,0,15,.32)]),
    'cross': (1.65, 6.8, [(0,0,0,0),(0,0,90,.27)]),
    'fan': (1.45, 6.5, [(0,0,0,0),(-2,.6,-33,.22),(2,.6,33,.22)]),
    'waves': (1.85, 8, [(0,0,90,0),(0,2.5,90,.34),(0,-2.5,90,.51)]),
    'scissors': (1.8, 8.4, [(0,0,-42,0),(0,0,42,.46)]),
    'volley': (2.45, 2.6, [(0,0,0,0),(-2.4,-1,0,.31),(2.4,1,0,.62)]),
    'wheel': (1.4, 9, [(0,0,45*i,.21*i) for i in range(4)]),
    'gates': (1.85, 7.2, [(-3,0,0,0),(3,0,0,0),(0,0,90,.45)]),
    'spiral': (2.7, 2.7, [(0,0,0,0),(2.6,0,23,.16),(0,2.6,45,.32),(-2.6,0,67,.48),(0,-2.6,90,.64)]),
    'octet': (1.4, 6, [(0,0,22.5*i,.146*i) for i in range(8)]),
    'echo': (2.3, 4.5, [(0,0,0,0),(-3,0,-25,.41),(3,0,25,.41)]),
}
# Impulso, multiplicador de velocidad al recibir el golpe, consejo de esquiva.
EFFECTS = {
    'push': (8,1,'Salí de la línea'),
    'veil': (3,.5,'Seguí la espiral en la arena'),
    'mend': (3,.7,'Interrumpí la curación del custodio'),
    'repel': (18,1,'Esquivá hacia un costado'),
    'cut': (6,1,'Cruzá el filo con Shift'),
    'pull': (-17,.8,'Evitá el agarre'),
    'jump': (9,1,'Saltá la onda baja'),
    'venom': (4,.58,'Salí del veneno'),
    'snare': (3,.46,'Evitá la zona de freno'),
    'expose': (13,1,'Esquivá y golpeá al quedar marcado'),
    'burn': (7,1,'Dejá el suelo encendido'),
    'echo': (5,.72,'Salí entre los reflejos'),
}


def build_art(row, tier, realm, phase=0):
    title, parameters = row.split('|')
    shape, clip, fx, advance, lateral, flight, twist, reach, effect = parameters.split()
    width, length, marks = PATTERNS[shape]
    push, slow, hint = EFFECTS[effect]
    # Los jefes ocupan más suelo, pero dejan rutas libres entre trazos.
    scale = (1, 1.24, 1.54)[tier] + .025 * float(reach)
    sign = -1 if float(twist) < 0 else 1
    if effect == 'burn':
        marks = marks + [(x,z,angle,delay+.84) for x,z,angle,delay in marks]
    packed = [round(v,3) for x,z,a,t in marks for v in (x*scale*sign,z*scale,a*sign,t)]
    tint = bytes.fromhex(REALMS[realm][0])
    colors = ', '.join(str(round(v/255,4)) for v in tint)
    windup = (.78,1.07,1.40)[tier] + float(reach)*.012 - phase*.105
    if clip in ('brace','slam','stomp'):
        windup += .1
    recovery = (.58,.94,1.2)[tier] + (.65 if effect=='expose' else 0)
    damage = (11,17,20)[tier]+list(REALMS).index(realm)*.8+phase*2
    if effect in ('burn','venom','snare'):
        damage *= .78
    height = .64 if effect=='jump' else 2.4
    if fx == 'shot':
        hint = 'Usá una columna o salí de la marca'
    return f'''title = "{title}"
tint = Color({colors}, 1)
size = Vector3({width*scale:.3f}, {height}, {length*scale:.3f})
strokes = PackedVector4Array({', '.join(map(str,packed))})
warning = {windup:.3f}
active = {0.21 if effect != "burn" else 0.32}
recovery = {recovery:.2f}
damage = {damage:.1f}
push = {push}
slow = {slow}
slow_time = {1.8 if slow < 1 else 0}
clip = &"{clip}"
effect = &"{effect}"
visual = &"{fx}"
travel = Vector4({float(advance)}, {float(lateral)}, {float(flight)}, {float(twist)})
reach = {reach}
hint = "{hint}"
'''


def apply(out, book, src):
    guide = ['# Poderes de los nueve reinos', '',
             'Adaptaciones de las [fichas del bestiario](docs/BESTIARIO.md) y de las mecánicas del universo ficticio de Armageddon. Las técnicas son originales del juego. Los enemigos comparten gestos del rig, combinados con trayectorias, tiempos y zonas de impacto propios.', '',
             'Las tropas alternan su técnica con un ataque normal. Los oficiales abren con su especial y la recuperan tras completar su ciclo. Los soberanos cambian de arte en cada fase. La posición de las marcas se fija al inicio del aviso. El suelo en llamas vuelve a golpear tras 0,84 segundos. Un atacante expuesto recibe daño adicional al terminar la carga.', '']
    titles = set()
    for r in book['realms']:
        key = r['id']
        rows = [line for line in REALMS[key][1].splitlines() if line]
        units = [next(p.stem for p in (src/'prompts/tropas').glob(key+'_*.md') if p.read_text().startswith('# '+t['name']+' —')) for t in r['troops']]
        units.extend(next((src/'prompts/subjefes').glob(f'{key}_{i}_*.md')).stem for i in (1,2,3))
        units.append(next((src/'prompts/jefes').glob(key+'_*.md')).stem)
        assert len(rows) == len(units)+2
        guide.extend(['## '+r['title'], '', '| Enemigo | Especial | Cómo responder |', '| --- | --- | --- |'])
        for i, uid in enumerate(units):
            path = out/(uid+'.tres')
            text = path.read_text()
            tier = 0 if i < len(r['troops']) else (2 if uid == units[-1] else 1)
            actor = re.search(r'display_name = "([^"]+)"',text.split('[resource]')[-1])[1]
            for phase in range(3 if tier==2 else 1):
                row = rows[i+phase]
                art = build_art(row,tier,key,phase)
                title, hint = [re.search(k+' = "([^"]+)"',art)[1] for k in ('title','hint')]
                assert title not in titles
                titles.add(title)
                label = actor + (f' · fase {phase+1}' if tier==2 else '')
                guide.append(f'| {label} | {title} | {hint} |')
                if tier == 2:
                    pattern = rf'(id="art_{phase+1}"\]\nscript = [^\n]+\n).*?\n\n'
                    text, count = re.subn(pattern,lambda m:m[1]+art+'\n',text,flags=re.S)
                    assert count==1, (uid,phase)
                else:
                    before,body = text.split('[resource]\n')
                    pos = before.index('[sub_resource')
                    extra = '[ext_resource type="Script" path="res://data/guardian_art.gd" id="art"]\n\n'
                    before = before[:pos].rstrip()+'\n'+extra+before[pos:]
                    text = before+'[sub_resource type="Resource" id="signature"]\nscript = ExtResource("art")\n'+art+'\n[resource]\n'+body.rstrip()+'\nsignature = SubResource("signature")\n'
                    text = re.sub(r'load_steps=(\d+)',lambda m:'load_steps='+str(int(m[1])+2),text)
            path.write_text(text)
        guide.append('')
    assert len(titles)==92
    guide.extend(['## Respuestas al combate', '',
        '- Raktabija acumula una réplica al perder vida. En su siguiente invocación aparecen dos reflejos adicionales. Los golpes encadenados no multiplican el coste de la escena.',
        '- En la segunda fase de Shuten-dōji llegan dos escoltas. La tercera cambia el ritmo del kanabō.',
        '- El custodio del ancla recupera vida para la tropa cercana más herida cuando termina el aviso. Interrumpirlo evita la curación.',
        '- Apofis se hunde entre las marcas de arena en la tercera fase. Su posición de impacto permanece señalizada.',
        '- Los disparos de Gat y Sesai respetan la cobertura. En Basán siguen activas las dos anclas de Og.', ''])
    (src/'PODERES_ENEMIGOS.md').write_text('\n'.join(guide))
