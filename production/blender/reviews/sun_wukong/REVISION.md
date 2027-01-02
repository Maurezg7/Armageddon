# Sun Wukong · Maestro de estudio

Modelo original según las láminas aportadas por el autor. Altura aproximada de 2,30 m hasta la coronilla y 2,57 m con plumas. El bastón telescópico es una pieza independiente con su pivote en el agarre de la mano derecha. El telescopado y las cintas aún están en pose de estudio.

## Comparación de pasadas

| Hallazgo en la primera pasada | Ajuste de la segunda |
|---|---|
| El arco de las plumas se leía demasiado estrecho. | Se abrieron los extremos laterales y se prolongó el raquis. |
| Las mejillas y la mandíbula se perdían en un solo plano. | Se añadieron pómulos, cejas y bordes de mandíbula separados. |
| El centro del peto tenía una superficie continua. | Se separaron las admisiones con marco, hueco, lamas y galón. |
| Las tapetas laterales se veían lisas. | Se añadieron hileras de escamas solapadas. |
| La mochila se confundía con la placa dorsal de perfil. | Se dio más profundidad a los módulos de propulsión. |

La revisión conserva lacado bermellón, jade y relieves de oro en materiales editables. Los motivos son geometría. El archivo es para revisión de forma y acabado. Pendientes el rig, la simulación de cintas y la versión de Godot.

```bash
/usr/bin/blender -b --factory-startup --python-exit-code 1 -P tools/blender/sun_wukong_reference.py -- --out production/blender/reviews/sun_wukong --round 2 --render
```
