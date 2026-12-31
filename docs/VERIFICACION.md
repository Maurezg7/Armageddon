# Verificación de Armageddon · alfa del 31 de diciembre de 2026

El proyecto se probó en Linux con Godot 4.8 estable, Blender 4.5 LTS y renderizador GL Compatibility. Los formatos de intercambio son GLB y los archivos editables se entregan en el paquete de Blender.

## Pruebas automáticas

| Escena | Comprobaciones | Cobertura |
|---|---:|---|
| smoke | 138 | Movimiento, combos, estados, IA, daño y reinicio |
| feature | 20 | Lanza, ejecución, oleadas y fases de Og |
| campaign | 64 | Nueve frentes, sus perfiles, oleadas y epílogo |
| hazard | 4 | Aviso, daño, invulnerabilidad y evasión |
| arsenal | 45 | MECAS, habilidades, desvío, combos y reliquias |
| guardian | 145 | 27 técnicas, selección de fase, aviso, impacto, evasión y muerte |
| checkpoint | 18 | Persistencia entre oleadas, reintentos, datos inválidos y aislamiento de Supervivencia |
| discipline | 121 | Técnicas terrestres y aéreas, impacto, altura, estelas, recarga, aterrizaje y cargas de salto |
| movement | 169 | Carrera, salto, doble salto, rebote, apoyo, tres golpes en carrera y cancelación aérea con los doce modelos |
| footwork | 125 | Pasos locales, saltos sin daño, aterrizaje, carril de embestida, recuperación y nueve entradas |
| **Total** | **849** | **10 escenas de prueba** |

Desde la carpeta que contiene `project.godot`, ejecutar en una terminal Bash.

```sh
set -e
godot --headless --path . --import
for test in smoke feature campaign hazard arsenal checkpoint; do
  godot --headless --path . "res://tests/${test}_test.tscn"
done
godot --headless --fixed-fps 60 --path . res://tests/guardian_test.tscn
godot --headless --fixed-fps 60 --path . res://tests/discipline_test.tscn
godot --headless --fixed-fps 60 --path . res://tests/movement_test.tscn
godot --headless --fixed-fps 60 --path . res://tests/footwork_test.tscn
```

La prueba de campaña elimina a los enemigos por código para verificar la progresión. La de guardianes desactiva exclusivamente la pausa de impacto que usa tiempo real para poder acelerar los fotogramas de física. La de persistencia usa su propio archivo de guardado. Falta hacer partidas humanas completas para evaluar el equilibrio.

## Rendimiento gráfico con el nuevo movimiento de los adversarios

AMD Ryzen 5 7520U, Radeon 610M, Mesa 26.2.8 y OpenGL 4.6. Medición desde el proyecto con ventana, sin sincronización vertical. La escena coloca soldados en Neo-Babylon, detiene la generación de oleadas y protege al jugador. Tras 65 fotogramas de calentamiento por grupo se miden 120. El percentil 95 expresa el tiempo por debajo del cual se completó el 95 % de los fotogramas.

| Soldados | 720p, FPS medios | 720p, p95 en ms | 1080p, FPS medios | 1080p, p95 en ms |
|---:|---:|---:|---:|---:|
| 4 | 76,9 | 18,3 | 63,6 | 22,2 |
| 25 | 95,3 | 13,5 | 63,2 | 17,6 |
| 50 | 91,8 | 16,5 | 62,9 | 18,2 |
| 100 | 76,7 | 19,4 | 59,2 | 19,3 |

```sh
godot --path . --disable-vsync res://tests/crowd_benchmark.tscn -- 720
godot --path . --disable-vsync res://tests/crowd_benchmark.tscn -- 1080
```

En la primera medición con 100 soldados se obtuvieron 23,3 FPS a 720p y 36,8 a 1080p. Con 36 enemigos o más el director separa las tropas comunes mediante una cuadrícula espacial y anillos de espera. Se mantienen las colisiones con el entorno, el jugador y los jefes. La decoración estática se agrupa por material mediante MultiMesh. Las ventanas de medición son breves y las posiciones de la IA varían. No se garantizan 60 FPS sostenidos a 1080p.

## Modelos, imagen y exportación

- Blender verificó 24 esqueletos de 17 huesos y el anclaje de las piezas. Se inspeccionaron poses de reposo, carrera, ataque y caída. Los doce MECAS tienen 23 clips cada uno y los doce adversarios tienen 15. Comparten movimientos base.
- En Godot se revisaron el hangar, la llegada, el combate, las marcas de los guardianes, la pausa, la elección de reliquias, el cierre y los créditos.
- Linux x86-64 incluye los datos en un solo ejecutable. Se comprobó que la selección del MECA se conserva al cerrar y volver a entrar usando una carpeta de datos aislada.
- El ejecutable de Windows x86-64 se exportó desde Linux. Falta probarlo en Windows.
