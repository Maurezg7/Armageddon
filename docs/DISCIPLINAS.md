# Disciplinas de los MECAS

En el suelo, usá **E** desde la guardia, en carrera o durante la recuperación de un ataque. En el aire, saltá con **Espacio** y pulsá **E**. WASD orienta la acción. Sin entrada se usa la dirección de la cámara. Arquero se aparta del blanco al dar la patada.

Las dos variantes comparten la recarga indicada en el HUD. Se admite una acrobacia por vuelo. La técnica aérea conserva los saltos y esquivas que quedaban. Q conserva la habilidad divina y Shift la esquiva con desvío.

| MECA | Inspiración | E en el suelo | E en el aire | Recarga en segundos |
|---|---|---|---|---:|
| Adán David | Kenjutsu | Corte circular | Tajo en voltereta | 2.3 |
| Aguas | Kusarigamajutsu | Cadena envolvente | Rueda de marea | 2.8 |
| Arquero | Savate | Salto de reversa | Fouetté aéreo | 2.1 |
| Celo | Eskrima | Aspas gemelas | Tijera inversa | 2 |
| Gacela | Taekwondo | Talón descendente | Patada tornado | 1.95 |
| Legión | Naginatajutsu | Arco de alabarda | Media luna invertida | 3 |
| Lobo | Boxeo | Gancho en giro | Zarpazo mortal | 1.9 |
| Nave | Sōjutsu | Rueda de arpón | Estocada giratoria | 2.4 |
| Olivo | Pankration | Golpe de escudo | Plancha de ónice | 3 |
| Pectoral | Bōjutsu | Rueda de bastón | Pértiga celeste | 2.6 |
| Sierpe | Wushu | Barrido serpentino | Espiral de seda | 2.5 |
| Yugo | Shuai jiao | Vuelco de hierro | Martillo orbital | 3.5 |

Las coreografías son interpretaciones de fantasía para máquinas con armas. Los giros se animan sobre las caderas en Blender. Godot calcula el desplazamiento, la parábola, las colisiones y los impactos. Los efectos incluyen atracción, lanzamiento, doble impacto, empuje, protección y aturdimiento. Los jefes conservan su resistencia al control.

## Movimientos y combinaciones de carrera

Mantené una dirección hasta superar el 68 % de la velocidad normal del MECA y pulsá el botón izquierdo tres veces. La primera entrada cubre más distancia. Encadená cada clic durante el golpe anterior. Si empezás desde parado, conservás el combo con el arma. Los rodillazos y el uppercut permiten seguir al rival con un salto. Los barridos y las entradas de lucha aturden a tropas comunes. La tecla E permite cancelar la recuperación con una técnica.

Con Espacio en carrera o durante una esquiva terrestre, el MECA hace un salto acrobático. Pulsá otra vez para el giro del doble salto. Si tocás una pared en el aire, Espacio activa un rebote lateral. Podés interrumpir el giro con un ataque. El aterrizaje flexiona las piernas y deja los controles disponibles.

| MECA | Tres clics en carrera |
|---|---|
| Adán David | Jab → Directo → Codo |
| Aguas | Encuadre → Rodillazo → Barrido |
| Arquero | Patada lateral → Patada baja → Talón |
| Celo | Jab → Gancho → Codo |
| Gacela | Patada lateral → Directo → Patada giratoria |
| Legión | Encuadre → Patada baja → Rodillazo |
| Lobo | Golpe al cuerpo → Directo → Uppercut |
| Nave | Patada frontal → Jab → Directo |
| Olivo | Encuadre → Codo → Entrada de lucha |
| Pectoral | Patada frontal → Directo → Rodillazo |
| Sierpe | Patada baja → Codo → Patada giratoria |
| Yugo | Golpe al cuerpo → Gancho → Entrada de lucha |

## Fuentes y adaptación

La [introducción de UFC a las MMA](https://www.ufc.com/intro-to-mma) describe familias de combate y su combinación. Para el juego se tomaron como referencias los [cambios de altura entre golpes y lucha](https://www.ufc.com/news/secret-success-inside-look-sage-northcutts-fighting-style) y la [continuidad entre un giro y un rodillazo](https://www.ufc.com/news/uriah-hall-now-its-prime-time). El encuadre es un empuje con el antebrazo para abrir espacio. La [lucha de suelo y las transiciones de guardia](https://www.ufc.com/news/breakdown-penn-vs-fitch) son otra familia de técnicas. En esta versión el combate permanece de pie y en el aire. Las armas y piruetas son recursos de ficción. Las combinaciones son originales y constituyen una selección de técnicas.

## Reproducir en Blender

Abrí el archivo del MECA y pulsá Espacio. La acción Exhibición reúne los movimientos en 14,8 segundos. Cada marcador identifica un clip. Las dos acciones individuales se llaman technique y aerial. Solo la exhibición tiene la elevación integrada, para que el motor no la aplique dos veces.

Para crear nuevas exhibiciones después de regenerar los archivos de trabajo con generate_mechas.py, ejecutá desde la carpeta del proyecto.

```sh
blender -b --factory-startup --python-exit-code 1 -P tools/preview_forms.py -- ../Armageddon-Blender/MECAS ../Armageddon-Blender/Exhibiciones
godot --headless --fixed-fps 60 --path . res://tests/discipline_test.tscn
```
