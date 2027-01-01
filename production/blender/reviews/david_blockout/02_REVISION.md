# David · Etapa 2 · Blockout en revisión

Este modelo comprueba masas, escala, ejes y posición del equipo. La coraza, la capa, el visor y los herrajes son envolventes de trabajo. El detalle de torso pertenece a la etapa 3 y requiere aprobación.

El plano de simetría está en X = 0, el frente mira hacia +Y y la planta está en Z = 0. Los pivotes de hombro, codo, muñeca, cadera, rodilla y tobillo tienen objetos asociados con su origen local en el eje. Los objetos bilaterales llevan Mirror. La capa, la espada y la honda son asimétricas.

## Ronda 1

| Vista | Diferencia respecto de la ilustración | Ajuste de esta ronda |
|---|---|---|
| Frente | Pies paralelos y casi debajo de las rodillas | Separar rodillas y tobillos, y abrir la punta de los dos pies. |
| Frente | Las cúpulas se veían altas, pegadas al cuello | Mover la coronación hacia afuera y bajar el extremo superior. |
| Tres cuartos | El visor claro quedaba aislado sobre el casco | Añadir masa oscura empotrada y dar volumen propio a los módulos de sien. |
| Perfil | La capa se arqueaba demasiado lejos de la espalda | Reducir la separación media entre tela y torso, pendiente de contrastar con perfil. |
| Tres cuartos | La guarda se perdía en la silueta plana de la espada | Separar una masa para la guarda y marcar su relación con el anclaje de cadera. |

## Lámina trasera y perfiles

La nueva lámina incluye una espalda grande y dos perfiles pequeños. El perfil derecho da una lectura aproximada de 0,30–0,34 m para el casco sin corona, 0,59–0,64 m para el torso desde la cara anterior hasta la mochila, 0,33–0,39 m de masa máxima en pantorrilla y 0,65–0,75 m de punta a talón. Usé 2,51 m entre corona y suelo. La línea, la resolución de la miniatura y la pose permiten estimar rangos, no espesores de fabricación.

| Discrepancia entre vistas | Resolución del blockout |
|---|---|
| La capa del frente se lee ancha detrás de las piernas. En la espalda es unilateral y deja a la vista la mochila y la columna. | Prevalece la caída unilateral de la lámina trasera. El broche conserva su lado en el frente. |
| El faldón frontal acaba cerca de la rodilla y el extremo de la espalda baja más, hacia media pantorrilla. | Apliqué un bajo irregular con una cola trasera más larga. |
| Las botas se leen compactas de frente y sensiblemente más largas en perfil. | Conservo el ancho frontal y extiendo la puntera en profundidad sin mover el eje del tobillo. |
| El volumen trasero de los propulsores no es discernible de frente. | La vista trasera define dos propulsores altos, la espina y las carcasas oliva inferiores. |
| La espada se distingue de frente y queda en buena parte oculta en la vista trasera. | Mantengo el anclaje en la cadera y dejo que la capa tape parte de la hoja desde atrás. |

Primera revisión con la lámina. Cambié el recorrido de la capa, separé los volúmenes de mochila y espina, marqué los pistones lumbares, ajusté el casco en profundidad y di masa posterior a las pantorrillas.

Segunda revisión. Tras abrir el perfil, la espalda y tres cuartos, extendí las botas a 0,69 m en el eje del pie, afiné la separación de los propulsores, bajé el extremo de la capa, añadí las placas traseras del cinturón y separé las carenas laterales de las pantorrillas.

## Boleadora desmontable

La colección `BOLEADORA | detachable` contiene un pivote en el agarre, dos cordones y dos pesos. El lanzador queda fuera de esa jerarquía. Se verificó en Blender que mover el pivote desplaza sus cuatro piezas sin desplazar el lanzador. La lógica de lanzamiento y el cuerpo de juego se resolverán al integrar el accesorio.

## Generación local

```bash
/usr/bin/blender -b --factory-startup --python-exit-code 1 -P tools/blender/david_blockout.py -- --round 5 --out production/blender/reviews/david_blockout
/usr/bin/blender -b --factory-startup --python-exit-code 1 -P tools/blender/david_blockout.py -- --round 5 --view front --out production/blender/reviews/david_blockout
```

Las vistas disponibles son `front`, `side`, `back` y `quarter`. La opción `--silhouette` añade una pasada con fondo transparente para componer la silueta.

## Ronda 2

| Vista | Diferencia observada | Ajuste de esta ronda |
|---|---|---|
| Frente | La placa central ocupaba menos ancho y alto que en el dibujo | Amplié la envolvente manteniendo el cuello y el arranque del abdomen como límites. |
| Frente y tres cuartos | Faltaba la masa alargada suspendida del muslo izquierdo del dibujo | Agregué una envolvente independiente orientada desde el anclaje de cadera. |
| Tres cuartos | La hombrera tapaba el recorrido de la capa entre el broche y la espalda | Agregué una sola envolvente de tela recogida sobre el hombro. |
| Frente y perfil | La rodillera terminaba demasiado pronto por debajo de la articulación | Alargué su envolvente hacia la greba y mantuve el pivote de la rodilla. |
| Frente | Los pies y la mano del lado de la espada se leían demasiado paralelos al eje | Aumenté la apertura de las puntas y desplacé el extremo de esa mano hacia afuera. |

La revisión incluye las cuatro vistas de estudio, la [silueta frontal a igual altura](./silueta_comparada.png) y la [comparación de perfil y espalda](./perfil_espalda_comparados.png).

El archivo abrió con Blender 5.3.1. Esta entrega se mantiene en etapa 2 y espera aprobación antes del detalle de torso.
