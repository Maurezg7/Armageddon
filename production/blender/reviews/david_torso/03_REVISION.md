# David · Etapa 3 · Torso maestro

El torso usa el pivote de columna del blockout, en Z = 1,40 m. El peto, los actuadores, el armazón y la mochila están separados en colecciones editables. El acabado físico se revisa bajo luz de estudio. Los materiales de la fuente son PBR procedurales de pintura cerámica, metal oscuro, bronce, acero, sellos y un indicador emisivo.

El generador construye perfiles propios con BMesh, extruye los contornos con `extrude_edge_only` y crea las caras y alojamientos con `inset_individual`. Los perfiles estampados tienen bandas de soporte. Los bordes duros se determinan por ángulo y llevan Bevel de tres segmentos y Weighted Normal. Cuatro formas curvas conservan subdivisión con anillos de soporte. Se usa Mirror para las fijaciones y placas bilaterales, con la insignia asimétrica como volumen independiente. Las placas muestran en geometría los huecos de servicio, el drenaje entre capas, las ventilaciones laterales y las bocas traseras.

## Ronda 1

Comparé frente, perfil, espalda y tres cuartos con la ilustración frontal y la lámina de espalda.

| Diferencia concreta | Corrección |
|---|---|
| El león miraba hacia el lado opuesto al de la ilustración. | Reflejé el perfil y el barrido de la melena. |
| Las placas grandes se leían como láminas rectas en tres cuartos. | Redondeé las esquinas del perfil y elevé el interior del inset para formar un canto curvo. |
| Los pectorales estaban lisos y la rama quedaba tapada por la pendiente. | Ajusté el recorrido y la profundidad del relieve de laurel para seguir la placa. |
| Los cuerpos de los propulsores tapaban los escapes. | Desplacé las bocas hacia la cara trasera y situé las lamas dentro del rebaje. |
| El perfil mostraba un tramo grande de casco negro sin transición entre pectoral y espalda. | Añadí una toma lateral con cinco lamas y corregí el contorno de los soportes superiores. |

## Ronda 2

Abrí las cuatro vistas nuevamente antes de preparar la revisión final.

| Diferencia concreta | Corrección |
|---|---|
| Los tornillos del escudo quedaban casi enterrados en el canto levantado. | Elevé las cabezas hasta la nueva superficie del escudo. |
| La cara del león seguía leyendo como una silueta plana. | Modelé volumen de mejilla y líneas distintas para ojo, oreja y mandíbula. |
| El panel intermedio del abdomen no mostraba una abertura. | Añadí una tapa encastrada con un alojamiento físico. |
| Entre los propulsores faltaba el puente superior de marfil que aparece en la lámina. | Incorporé una pieza con rebaje central y separé las bridas escalonadas de la espina. |
| Los escudos superiores traseros y la pintura tenían una lectura uniforme. | Añadí un relieve a los escudos y variaciones discretas de pigmento y rugosidad en Blender. |

## Validación y alcance

Blender 5.3.1 abrió la fuente. Sus 126 mallas base tienen aristas manifold. La suma evaluada del maestro es de 110 666 triángulos con los modificadores activos. El tope de 30 000–60 000 corresponde al protagonista completo de Godot. Queda pendiente preparar su malla optimizada y hornear el detalle en etapa 5. La etapa 3 conserva la geometría editable que define el acabado.

## Reproducción

```bash
/usr/bin/blender -b --factory-startup --python-exit-code 1 -P tools/blender/david_torso.py -- --round 3 --out production/blender/reviews/david_torso
/usr/bin/blender -b --factory-startup --python-exit-code 1 -P tools/blender/david_torso.py -- --round 3 --view quarter --resolution 700 --samples 4 --out production/blender/reviews/david_torso
```

Vistas disponibles: `front`, `profile`, `back`, `quarter` y `back_quarter`.

En Godot 4.8, el import del proyecto devolvió 0. Las escenas de humo, feature, campaña y peligros mostraron PASS. El primer intento de humo se interrumpió durante los renders. El segundo completó la escena.
