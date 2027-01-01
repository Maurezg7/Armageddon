# David · Etapa 4 · Conjunto completo

El maestro ensambla la cabeza y la corona, los brazos con sus articulaciones, la pelvis, las piernas, las botas, la capa, el lanzador y la espada alrededor del torso aprobado. El método conserva perfiles propios extruidos e insertados con BMesh, biseles de tres segmentos, normales ponderadas, bordes suavizados por ángulo y subdivisión con soporte para carcasa curva. Las placas y el equipo están nombrados y separados por conjuntos. Las guías marcan hombros, codos, muñecas, caderas, rodillas y tobillos de ambos lados. Las placas bilaterales conservan Mirror hasta el acondicionamiento de juego.

## Ronda 1

Abrí frente, perfil, espalda y tres cuartos bajo luz de estudio y comparé con ambas láminas.

| Diferencia observada | Corrección aplicada |
|---|---|
| Las carcasas de muslo y greba tenían sus cotas en un orden distinto al generador, por lo que aparecían fuera de eje. | Convertí los perfiles de extremidades de X/Y/Z a la convención Z/X/Y en un único lugar. |
| Las punteras quedaban desplazadas en altura por la misma discrepancia. | Apliqué la conversión antes de girar cada bota alrededor del eje del tobillo. |
| La corona tenía puntas demasiado altas y oscurecidas por un rebaje continuo. | Ajusté la altura a 2,51 m con el casco y recuperé bronce en la cara de las puntas. |
| El ribete frontal de las hombreras se cortaba al entrar en la cerámica. | Desplacé el perfil, el reborde y los grabados hacia la superficie exterior. |
| La capa carecía del medallón visto desde la espalda. | Añadí el perfil del león y laurel como hilos que siguen los pliegues del paño. |

## Ronda 2

| Diferencia observada | Corrección aplicada |
|---|---|
| La corona se leía como un aro de puntas similares desde el frente. | Añadí el cartucho central en punta y su cara de bronce bruñido. |
| Las correas atravesaban parcialmente las placas de los muslos. | Separé una sola correa sobre cada carcasa y corregí su envolvente. |
| Las aberturas de las grebas apenas se veían de frente. | Acerqué al exterior los conductos y sus lamas y añadí el solape de tobillo. |
| Desde atrás, el muslo dejaba demasiado bastidor oscuro visible y el borde de hombro era liso. | Añadí carcasas posteriores de marfil, una tapa de servicio y el reborde de bronce trasero. |
| El lanzador carecía de los remates gruesos de la referencia y la espada se leía como un plano estrecho. | Añadí casquillos de bronce a las guías y caras de filo con reflejo propio. |

## Separación del equipo

La colección `13 | Detachable boleadora` contiene dos cordones, dos pesos, sus jaulas y ataduras bajo `Boleadora | release pivot`. El lanzador está en una colección propia y la espada cuelga de su anclaje de cadera. En Blender se comprobó que mover el pivote desplaza las 18 piezas de la boleadora y deja el lanzador en su sitio. El lanzamiento en juego pertenece a integración.

## Validación y presupuesto

El maestro abrió en Blender 5.3.1 con 408 mallas y 530 682 triángulos evaluados. La envolvente vertical evaluada es de 0 a 2,509 m. Se comprobaron los límites de altura de muslos, grebas y botas para prevenir la regresión de la primera ronda. El presupuesto de 30 000–60 000 triángulos corresponde al personaje completo de Godot y es parte del acondicionamiento de juego en la etapa 5, junto con el horneado, el rig y el GLB.

## Reproducción

```bash
/usr/bin/blender -b --factory-startup --python-exit-code 1 -P tools/blender/david_torso.py -- --round 3 --assemble --parts-round 3 --out production/blender/reviews/david_character
/usr/bin/blender -b --factory-startup --python-exit-code 1 -P tools/blender/david_torso.py -- --round 3 --assemble --parts-round 3 --view quarter --samples 4 --resolution 760 --out production/blender/reviews/david_character
```

Las otras vistas publicadas usan `--view front`, `--view profile` y `--view back`.
