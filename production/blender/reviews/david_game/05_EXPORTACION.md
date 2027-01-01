# David · Etapa 5 · Paquete para Godot

El paquete consta de un GLB del personaje con ejes de Godot, un GLB para la boleadora y el archivo de Blender de la malla de juego. El maestro de alta densidad de la etapa 4 sigue siendo la fuente para revisar superficies y rehacer los mapas. La armadura se exporta con secciones identificadas por articulación, un esqueleto de 17 huesos y 30 clips adaptados al nuevo pivote de cada junta.

## Texturas y mallas

El atlas de armadura se hornea en Blender a 2048 × 2048. Contiene albedo sRGB, normal tangencial, emisión sRGB y un mapa lineal con rugosidad en G y metalicidad en B. Los canales se incluyen en el GLB. La boleadora usa una copia a 1024 × 1024 del atlas y tiene el origen en el punto de agarre. El archivo editable de juego contiene los mapas empaquetados.

El lanzador y la espada son submallas independientes. La espada articula con la cadera; el lanzador con el antebrazo derecho. La capa es una submalla con pesos entre columna y cadera. `BoleadoraSocket` sigue a la mano derecha durante los clips. El GLB separado de la boleadora permite instanciarla, colocarla en el socket y moverla por separado. El paquete se importa como un recurso visual.

## Dos rondas de revisión

La primera ida y vuelta abrió en Blender los GLB recién exportados y revisó frente, perfil, espalda y tres cuartos. Contrasté las zonas de detalle con el maestro y las dos ilustraciones. También importé los archivos en Godot 4.8 y adelanté el clip de ataque para comprobar el movimiento del socket.

| Observación de la primera ronda | Ajuste en la segunda ronda |
|---|---|
| La reducción uniforme quitaba segmentación útil en corona y máscara. | Reservé más triángulos para el casco y los perfiles de la corona. |
| Los cantos de grebas, brazales y botas eran las zonas más sensibles a la reducción. | Aumenté la densidad de esas carcasas dentro del presupuesto total. |
| La capa compartía malla y movimiento rígido con el torso. | Separé la malla y distribuí sus pesos entre columna y cadera. |
| La boleadora llevaba una copia completa de los atlas del personaje. | Reduje sus mapas a 1024², conservando sus coordenadas UV. |
| El estudio de ida y vuelta lavaba la separación entre marfil y oliva. | Bajé la exposición del estudio de revisión para comparar el color con las láminas. |

La primera pasada de densidad selectiva produjo 60 512 triángulos contando la boleadora. Ajusté las proporciones de reducción y volví a hornear con la malla dentro del límite. En la segunda ronda también hice continua la representación de cuaterniones entre fotogramas en los clips retargeteados.

## Reproducción

Ejecutar desde la raíz. Las etapas escriben en las carpetas explícitas de trabajo y entrega.

```bash
/usr/bin/blender -b -t 6 --factory-startup --python-exit-code 1 -P tools/blender/david_game.py -- --stage prepare --work /tmp/david-atlas --out /tmp/david-game
for map in albedo orm normal emission; do
  /usr/bin/blender -b -t 6 --factory-startup --python-exit-code 1 -P tools/blender/david_game.py -- --stage bake --map "$map" --work /tmp/david-atlas --out /tmp/david-game
done
/usr/bin/blender -b -t 6 --factory-startup --python-exit-code 1 -P tools/blender/david_game.py -- --stage export --work /tmp/david-atlas --out /tmp/david-game
godot --headless --path . --script res://tools/blender/verify_david_game.gd -- /tmp/david-game
```

El script `tools/blender/david_game_preview.py` abre ambos GLB y genera las vistas de estudio. El presupuesto global, por pieza y por accesorio se registra en `manifest.json`.

## Verificación final

Godot 4.8 devolvió `DAVID: PASS` al abrir los dos GLB. Contó **56 898 triángulos en el personaje y 1 388 en la boleadora**, una capa con skin propia, 17 huesos y 30 clips. La comprobación adelantó un ataque y verificó que el socket se mueve mientras el objeto instanciado se mantiene desacoplado. Los cuatro mapas incrustados de cada GLB se verificaron leyendo sus dimensiones. Las vistas [frontal](./front.png), [perfil](./profile.png), [espalda](./back.png) y [tres cuartos](./quarter.png) se renderizaron volviendo a importar los archivos de entrega.

El import del proyecto devolvió 0 y registró el aviso del puerto de escucha bloqueado por el entorno. Las escenas de humo, feature, campaña y peligros devolvieron 0 con PASS. Quedan por comprobar la apariencia y el rendimiento dentro de una partida con render real.
