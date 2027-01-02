# Escipión · estudio editable

[Maestro](escipion.blend) · [Comparación](comparacion.jpg) · [Frente](front.png) · [Perfil](side.png) · [Espalda](back.png) · [Tres cuartos](quarter.png)

El panel principal enseña el frente aunque lleva el rótulo de espalda. Se usaron las miniaturas para el perfil y la capa posterior, y el primer plano de la mochila para los propulsores y la corona de laurel.

| Primera ronda | Segunda ronda |
|---|---|
| La cresta se leía separada del casco. | Se introdujo un soporte de latón. |
| Quedaba demasiado chasis descubierto junto al peto. | Se añadieron láminas laterales de coraza. |
| La capa quedaba como una superficie continua. | Se añadieron pliegues en los hombros y las ramas de laurel atrás. |
| El antebrazo tapaba parte del scutum. | Se desplazó el escudo hacia afuera y se corrigió su giro. |
| Las piernas se leían como superficies lisas. | Se incorporaron rodilleras angulares y punteras articuladas. |

El gladius con canto emisivo, el scutum, los seis pila y las fundas tienen sus propios pivotes. El maestro tiene 236.612 triángulos evaluados. El grabado y el desgaste fino siguen pendientes, junto con la optimización, el rig y el GLB jugable.

```bash
/usr/bin/blender -b --factory-startup --python-exit-code 1 -P tools/blender/escipion_reference.py -- --out /tmp/escipion --round 2 --render
```
