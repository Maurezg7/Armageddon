# Ragnar · Maestro de detalle

El maestro parte del blockout revisado y conserva el hacha de una mano y el escudo redondo en soportes separados. El acero pavonado, el latón, el roble, la piel y el cuero tienen materiales de estudio propios. Los ajustes procedurales siguen editables en Blender.

## Cambios de la revisión

- El acero pasó a un microrelieve más bajo para que se lean los reflejos de los bordes.
- Las trenzas ganaron cruces y aros en vez de depender del volumen de base.
- Se adelantaron los mechones de las capas exteriores para hacer visible la superposición.
- Se añadieron aletas laterales de greba, una placa de esternón y bandas de tobillo.
- El escudo incorpora tirantes radiales, juntas de tablón, umbo, remaches y herrajes interiores.

Los eslabones de cota están modelados. El maestro sigue en pose de revisión. El rig, la optimización e integración en Godot son etapas de producción separadas.

```bash
/usr/bin/blender -b --factory-startup --python-exit-code 1 -P tools/blender/ragnar_blockout.py -- --out production/blender/reviews/ragnar_detalle --round 2 --detail --render
```
