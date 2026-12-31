# Arte y modelos 3D

La campaña usa modelos con esqueleto y animaciones de Blender. El modelo procedural del jugador se conserva en la escena original de práctica. Para regenerar los 24 GLB y editar las acciones, seguí `art/models/mecas/README.md`.

## Flujo de referencia para nuevos conceptos

1. Imagen de concepto (frente, perfil, espalda).
2. Imagen a 3D (Meshy, TRELLIS u otro). Revisar que la licencia permita vender el juego.
3. Limpieza en Blender: escala en metros, origen en los pies, mirar a -Z en Godot.
4. Exportar GLB a `art/<nombre>/` y reemplazar `MechaModel.build` o `EnemyModel.build`.

## Presupuesto
| Modelo | Altura | Triángulos | Textura |
|---|---|---|---|
| MECA | 2,4 m | 15.000 | 2048 |
| Soldado / Oni | 1,9 m | 3.000 | 512 |
| Humbaba | 4,2 m | 12.000 | 1024 |
| Og | 6,2 m | 20.000 | 2048 |

Los soldados son muchos en pantalla: ahí el presupuesto no se negocia.

## Prompt base
    Model sheet for a 3D game character. {SUJETO}. SAME character in front, side and back
    orthographic views, A-pose, arms away from torso. Plain light gray background, flat
    lighting, no perspective, no text. Stylized, readable silhouette, rigid separated parts.
    Palette: dark red #A31D10, gold #B8862E, bone #DBD4BD, near black #1A1612.

| Modelo | {SUJETO} |
|---|---|
| Adán David | Biblical war mecha, lion crest of Judah, bone and gold armor, glowing chest core |
| Soldado | Nephilim foot soldier, hunched giant, two horns, crude bronze blade |
| Oni | Lean horned demon hunter, long claws, hooked blade |
| Humbaba | Colossal forest guardian, seven-ray mane, stone skin, huge forearms |
| Og | Giant king of Bashan, iron crown, war maul made from an iron bed frame |
