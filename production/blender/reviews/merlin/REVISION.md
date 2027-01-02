# Merlin · Maestro de estudio

Modelo construido a partir de las referencias frontal y trasera del autor. La escala es 2,55 m a la capucha, 2,65 m con los cuernos. El báculo tiene pivote propio en la mano izquierda. La capa está en pose de estudio.

La primera pasada fijó el casco, la silueta acampanada de los hombros y el largo de la capa. En la segunda se acercaron las hombreras al cuello, se aumentó la separación de la capa por detrás, se reforzó el ribete de hombros, se escalonaron las grebas y se añadió la órbita del cristal. La lámina trasera se usó para colocar el prisma, las ranuras de los propulsores y el medallón astral.

La capa usa un material procedural y geometría para el astrolabio, los crecientes y las estrellas. Las emisiones se revisan en Blender. Pendientes el rig, el horneado y la integración en Godot.

```bash
/usr/bin/blender -b --factory-startup --python-exit-code 1 -P tools/blender/merlin_reference.py -- --out production/blender/reviews/merlin --round 2 --render
```
