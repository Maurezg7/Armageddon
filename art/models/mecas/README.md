# Personajes de Armageddon

Blender 4.5 LTS genera los doce MECAS, tres Nephilim y nueve guardianes. Cada GLB tiene un armature de 17 huesos y pesos rígidos de un hueso por vértice. Las articulaciones se animan en el espacio local. El motor resuelve desplazamiento, colisión, cámara y daño. El frente apunta a +Y en Blender y a −Z en Godot.

## Regenerar con fuentes editables fuera de la carpeta de Godot

Desde la raíz del proyecto, usá una carpeta de destino vacía para los archivos de Blender.

```sh
blender -b --factory-startup --python-exit-code 1 -P tools/generate_mechas.py -- --out art/models/mecas --source ../Armageddon-Blender/MECAS
blender -b --factory-startup --python-exit-code 1 -P tools/generate_mechas.py -- --enemies --out art/models/enemies --source ../Armageddon-Blender/Nephilim
godot --headless --path . --import
```

Para generar solo un modelo agregá `--only adan_david` o el identificador que corresponda. En los archivos de trabajo, Espacio reproduce la acción de reposo. En los editables distribuidos reproduce la exhibición. Para elegir otra acción, seleccioná el esqueleto Rig y usá Dope Sheet → Action Editor. La vista inicial oculta los controles superpuestos. Activá las superposiciones con el botón de los dos círculos si necesitás ver la estructura.

## Mallas y clips

Los MECAS conservan cinco lotes con materiales compartidos por pieza y tienen entre 3776 y 4788 triángulos. Sus 23 acciones son idle, run, jump, fall, dash, plunge, land, light_1, light_2, light_3, heavy_1, lance, execute, hurt, dead, technique, aerial, vault, double_jump, wall_jump, rush_1, rush_2 y rush_3. El paquete editable incluye una exhibición adicional por MECA. Ver docs/DISCIPLINAS.md.

Cada enemigo usa una superficie con color por vértice y entre 1172 y 3068 triángulos. Sus 15 acciones son idle, walk, run, backstep, strafe_l, strafe_r, bound, brace, sweep, hurt, dead, cleave, stomp, charge y slam. Los editables incluyen una exhibición adicional. Ver docs/ENEMIGOS.md. Las variantes de jefe comparten el esqueleto y el controlador de ataque. El perfil de cada frente elige el cuerpo y define alcance, tiempos y secuencias.

Los diseños toman como base los conceptos y el generador de la campaña aportados por Mauro. Los modelos son estilizados, con colores planos, relieves y materiales de Blender. Los perfiles de jugabilidad se encuentran en data/mecas y data/campaign.
