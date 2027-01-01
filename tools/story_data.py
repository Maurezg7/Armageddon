"""Generate playable checkpoints, squad composition and typed stats from the production manifest."""
from pathlib import Path
import re,json
root=Path(__file__).resolve().parents[1]
src=root/'docs/archives89'
out=root/'data/archives89/story'
out.mkdir(parents=True,exist_ok=True)
book=json.loads((src/'data/armageddon_archives89.json').read_text())
quotes=(src/'docs/GUION_CAMPANA.md').read_text().splitlines()
quotes=[s for s in quotes if re.match(r'^\*\*\d+\.',s)]
assert len(quotes)==27
tasks="""Reactivá la alimentación|Rescatá al equipo de mantenimiento|Abrí la esclusa
Restablecé el enlace oeste|Recuperá la torre de Sihón|Liberá la antena de Anac
Entrá en la plaza|Exponé el ancla de Talmai|Rompé el ancla de Goliat
Calibrá el anemómetro|Escoltá la caravana|Abrí el paso al convoy
Localizá a los exploradores|Abrí la senda de cedros|Recuperá el puesto de vigilancia
Atravesá el patio|Liberá a los cautivos|Rompé el nodo del viento
Asegurá el convoy|Mové la primera esclusa|Restablecé el canal
Retirá el sello funerario|Pasá el umbral de Ammit|Despejá la salida
Activá el espejo solar|Recuperá el terreno firme|Destruí el ancla del eclipse
Reactivá el muelle|Poné en marcha la grúa|Asegurá la rampa
Recuperá el puente de piedra|Detené la fundición|Despejá la salida de la Hidra
Sellá la grieta|Activá la grúa superior|Quebrá el ancla del volcán
Asegurá el barco|Guiá la evacuación|Cerrá el refugio
Protegé el refugio norte|Rompé las cadenas|Liberá el paso helado
Desviá la lava|Recuperá el acceso a la forja|Apagá el ancla de Muspel
Marcá los faroles|Cortá la segunda patrulla|Abrí el paso a la fortaleza
Asegurá el primer puente|Interrumpí la regeneración|Cortá las redes
Entrá en la garganta|Liberá el paso de Orochi|Destruí el ancla de la corte
Restaurá la radio|Escoltá al grupo aislado|Asegurá la ribera
Bloqueá la compuerta inferior|Aislá los duplicados|Reabrí el cauce
Desviá el primer canal|Despejá la cámara|Rompé el ancla del monzón
Recuperá el embarcadero|Llevá provisiones al refugio|Conectá la antena
Asegurá la calzada|Despejá la garganta|Reactivá la terraza
Reconectá la costa|Aislá la señal del lago|Cerrá el último nodo regional
Recuperá los suministros|Escoltá a los supervivientes|Cruzá la meseta
Abrí la puerta de Ahimán|Tomá el puesto de Sesai|Liberá el acceso al trono
Destruí el vínculo occidental|Destruí el vínculo oriental|Sellá el trono de Og""".splitlines()
def quote(v):return json.dumps(v,ensure_ascii=False)
def header(cls,script):
    return f'[gd_resource type="Resource" script_class="{cls}" format=3]\n[ext_resource type="Script" path="res://data/{script}.gd" id="base"]\n'
def packed(ls):return "PackedStringArray("+', '.join(map(quote,ls))+")"
for r,realm in enumerate(book['realms']):
    key=realm['id']
    troops=[next(p.stem for p in (src/'prompts/tropas').glob(key+'_*.md') if p.read_text().startswith('# '+e['name']+' —')) for e in realm['troops']]
    subs=[next((src/'prompts/subjefes').glob(f'{key}_{i}_*.md')).stem for i in (1,2,3)]
    boss=next((src/'prompts/jefes').glob(f'{key}_*.md')).stem
    for j,level in enumerate(realm['levels']):
        i=r*3+j
        q=quotes[i].split('Objetivo: ')[1]
        radio=re.findall('«([^»]+)»',q)
        brief=q.split('. ')[0]+'.'
        t=troops
        if j==0:
            squads=[[t[0]],[t[1],t[2]],[t[0],t[3]]] if r==0 else [[t[0],t[1]],[t[2],t[3]],t[4:] or [t[1],t[2],t[3]]]
        if j==1:squads=[[subs[0]],[subs[1]],[subs[2]]] if r>=7 else [[t[1],t[3]],[subs[0]],[subs[1]]]
        if j==2:squads=[[t[2],t[0]],[subs[2]] if r<7 else [t[1],t[3]],[boss]]
        text=header('ArchiveOperation','archives89/operation')+'\n[resource]\nscript = ExtResource("base")\n'
        text+=f'id = "{level["id"]}"\nbriefing = {quote(brief)}\nradio = {quote("   /   ".join(radio[:2]) or realm["revelation"])}\n'
        text+='tasks = '+packed(tasks[i].split('|'))+'\nsquads = '+packed([','.join(g) for g in squads])+'\n'
        if i in [0,3,4,6,12,18,21,24]:text+='rescue_point = 1\n'
        if i in [3,6,12,18,21,24]:text+='escort = true\n'
        if j==2:text+='seal = true\n'
        (out/(level['id']+'.tres')).write_text(text)
    for i,unit in enumerate([*troops,*subs,boss]):
        name=unit+'.tres'
        if unit==boss:
            path=root/('data/enemies/og.tres' if r in (0,8) else f'data/campaign/{key}_boss.tres')
            text=path.read_text().replace('id = &"og"',f'id = &"{unit}"')
            before, profile = text.split('[resource]\n')
            text=before+'[resource]\n'+re.sub('display_name = ".*"', 'display_name = '+quote(realm['boss']['name'].upper()),profile)
            if r == 8:
                text += 'motif = "watcher"\n'
            if key == 'norte':
                text=text.replace('Aguja polar','Espada de ceniza').replace('Deshielo','Lenguas de fuego').replace('Fisuras gemelas','Fisuras de Muspel').replace('motif = "ice"', 'motif = "muspel"')
                text=re.sub(r'tint = Color\(.*?\)', 'tint = Color(1, 0.36, 0.12, 1)', text)
            scene_dir=root/'actors/enemies/archives89'
            scene_dir.mkdir(exist_ok=True)
            base='nephilim_og' if r==8 else 'realm_guardian'
            (scene_dir/(unit+'.tscn')).write_text(f'''[gd_scene format=3]

[ext_resource type="PackedScene" path="res://actors/enemies/{base}.tscn" id="base"]
[ext_resource type="Resource" path="res://data/archives89/story/{name}" id="profile"]

[node name="{unit}" instance=ExtResource("base")]
data = ExtResource("profile")
''')
            if r==0:
                text=text.replace('1200.0','560.0').replace('La vara del rey','Estocada de Gat').replace('Puertas de Basán','El muro del campeón').replace('Corona quebrada','Lluvia de jabalinas')
                text=text.replace('attack = ExtResource("cleave")','attack = ExtResource("charge")',1)
                text=text.replace('0, 0, 0, 0)','-2, 0, 0, 0, 2, 0, 0, 0.25)',1)
            (out/name).write_text(text);continue
        if unit in subs:
            no=subs.index(unit)
            e=realm['subbosses'][no]
            text=(root/'data/enemies/humbaba.tres').read_text().replace('id = &"humbaba"',f'id = &"{unit}"')
            text=text.replace('display_name = "Humbaba"', 'display_name = '+quote(e['name']))
            text=text.replace('400.0',str(190+no*30+r*24)+'.0').replace('move_speed = 2.2',f'move_speed = {2.45+no*.3:.2f}')
            moves=['slam','sweep','stomp']
            moves=moves[(r+no)%3:]+moves[:(r+no)%3]
            for j,atk in enumerate(moves,1):
                ref={'slam':'3_slam','sweep':'4_sweep','stomp':'5_stomp'}[atk]
                text=re.sub(f'("Resource_s{j}"\\]\nscript = .*\nattack = ).*',lambda m:m[1]+f'ExtResource("{ref}")',text)
            text=text.replace('pause_after = 1.2',f'pause_after = {1.5-.04*r+no*.06:.2f}')
            (out/name).write_text(text);continue
        e=realm['troops'][i]
        ranged=any(x in unit for x in ['hondero','tengu','escarlata','alado','ki_oni','remanente','murcielago'])
        big=any(x in unit for x in ['guardia','centinela','bruto','bestia','bufalo','aka_oni','jotunn'])
        reach=10 if ranged else 3.3 if big else 2.55
        text=header('EnemyData','enemy_data')+'''[ext_resource type="Script" path="res://data/enemy_attack_data.gd" id="attack"]

[sub_resource type="Resource" id="hit"]
script = ExtResource("attack")
'''
        text+=f'id = &"{unit}_attack"\ndisplay_name = {quote(e["role"])}\ndamage = {10+r+i}.0\nwindup = {1.13 if ranged else .85 if big else .54}\nrecovery = {.96 if big else .64}\n'
        text+=f'trigger_range = {reach}\nhitbox_offset = Vector3(0, 0.95, {-reach*.5})\nhitbox_size = Vector3({1.65 if ranged else 3.4 if big else 2.2}, 1.9, {reach})\ntelegraph_style = 1\n'
        text+=f'lunge_speed = {0 if ranged else 3.3}\ntrack_ratio = 0.45\n'
        if any(x in unit for x in ['naga','escorpion','midori','serpiente','sierpe']):text+='on_hit_slow_multiplier = 0.6\non_hit_slow_time = 1.7\n'
        text+=f'\n[resource]\nscript = ExtResource("base")\nid = &"{unit}"\ndisplay_name = {quote(e["name"])}\nmax_health = {(90 if big else 46 if ranged else 60)+r*4}\n'
        text+=f'move_speed = {3.15 if big else 4.1 if ranged else 4.85}\nstop_distance = {reach*.61:.2f}\naggro_range = 65.0\nattack_cooldown = {1.58 if ranged else 1.13}\nattacks = Array[ExtResource("attack")]([SubResource("hit")])\n'
        (out/name).write_text(text)

# Personalizar después de crear cada ficha base, incluidas las tres fases.
from realm_arts import apply
apply(out,book,src)
