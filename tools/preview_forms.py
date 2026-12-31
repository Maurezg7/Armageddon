"""Add a Blender-only motion reel to editable rigs after GLB export.
blender -b -P tools/preview_forms.py -- INPUT_BLENDS OUTPUT_BLENDS
"""
from pathlib import Path
import re
import sys
import bpy

source, destination = map(Path, sys.argv[sys.argv.index('--')+1:])
destination.mkdir(exist_ok=True, parents=True)
data = Path(__file__).resolve().parents[1] / 'data' / 'mecas'
for f in sorted(source.glob('*.blend')):
    profile_path = data / (f.stem+'.tres')
    enemy = not profile_path.exists()
    profile = '' if enemy else profile_path.read_text()
    height = 0 if enemy else float(re.search(r'form_height = (.*)', profile)[1])
    bpy.ops.wm.open_mainfile(filepath=str(f))
    rig = bpy.data.objects['Rig']
    scene = bpy.context.scene
    assert len(rig.pose.bones) == 17 and len(bpy.data.actions) == (15 if enemy else 23)
    reel = bpy.data.actions.new('Exhibición')
    reel.use_fake_user = True
    # Copy local joint curves. Only this preview bakes the vertical arc into the hips.
    tracks = {}
    sequence = [('idle',0,14), ('light_1',15,15), ('light_2',31,15),
                                  ('light_3',47,18), ('technique',68,43),
                                  ('aerial',118,46), ('idle',167,12), ('run',180,16), ('run',196,16),
                                  ('run',212,16), ('vault',229,27), ('land',257,9),
                                  ('jump',267,24), ('land',292,9), ('double_jump',302,25),
                                  ('land',328,9), ('wall_jump',338,26), ('land',365,9),
                                  ('rush_1',375,15), ('rush_2',391,15), ('rush_3',407,21),
                                  ('idle',429,14)]
    if enemy:
        sequence = [('idle',0,16), ('walk',17,26), ('run',44,16), ('run',60,16),
                    ('strafe_l',77,23), ('strafe_r',101,23), ('backstep',125,24),
                    ('bound',150,24), ('sweep',175,32), ('charge',208,36),
                    ('slam',245,32), ('brace',278,32), ('idle',311,12)]
    for name, start, duration in sequence:
        scene.timeline_markers.new(name, frame=start)
        action = bpy.data.actions[name]
        for curve in action.fcurves:
            key = (curve.data_path, curve.array_index)
            if key not in tracks:
                tracks[key] = reel.fcurves.new(key[0], index=key[1])
            target = tracks[key]
            for i in range(duration+1):
                t = i/duration
                value = curve.evaluate(t*action.frame_range[1])
                if name in ('technique','aerial') and key == ('pose.bones["Hips"].location',1):
                    value += 4 * height * t * (1-t)
                if name in ('bound','vault','jump','wall_jump','double_jump') and key == ('pose.bones["Hips"].location',1):
                    value += 4 * 2.15 * t * (1-t)
                sample = target.keyframe_points.insert(start+i, value, options={'FAST'})
                sample.interpolation = 'LINEAR'
    for curve in tracks.values():
        curve.update()
    rig.animation_data.action = reel
    scene.frame_end = 323 if enemy else 443
    scene.frame_set(0)
    for area in bpy.context.screen.areas:
        if area.type == 'VIEW_3D':
            view = area.spaces.active.region_3d
            view.view_location = (0,0,1.95)
            view.view_distance = 6.4
    for frame in (0,162) if enemy else (0, 89, 141, 242, 279, 315, 351):
        scene.frame_set(frame)
        z = rig.pose.bones['Hips'].matrix.translation.z
        assert (z > 2.0 if frame else .7 < z < 1.1), (f, frame, z)
    scene.frame_set(0)
    bpy.ops.wm.save_as_mainfile(filepath=str((destination/f.name).resolve()), compress=True)
    print('CHECK', f.stem, flush=True)
