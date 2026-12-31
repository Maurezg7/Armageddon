# Movimiento de enemigos y guardianes

El soldado entra en diagonal. El Oni abre más la curva cuando se camufla. Con ficha y en recarga, ambos pueden retroceder en diagonal. Mientras esperan, corrigen la distancia al MECA al mismo tiempo que circulan. Humbaba alterna los ángulos de entrada de su ciclo.

| Guardián | Cómo se mueve |
|---|---|
| Og | Alterna el flanco y mantiene la presión. |
| Pazuzu | Salta desde más de siete metros si tiene tiempo para aterrizar. |
| Apofis | Serpentea con más frecuencia al cambiar de fase. |
| Tifón | Acelera desde lejos y acorta los pasos de cerca. |
| Surt | Cede terreno antes de volver a entrar. |
| Shuten | Alterna arranques laterales rápidos con una frenada. |
| Vritra | Corrige el rumbo hacia el centro del escenario. |
| Cipactli | Salta hacia la presa desde más de seis metros. |
| Semyaza y Azazel | Invierten la órbita en la segunda fase y oscilan en la tercera. |

Cada perfil de OgData ajusta la componente lateral con `orbit` y la distancia de referencia con `spacing`. Los saltos de desplazamiento no activan daño. Las paredes pueden acortar una embestida. El aviso muestra el alcance máximo en terreno libre y deja de girar 0,36 s antes del arranque. La pausa larga del ciclo usa la pose de recuperación.

## Edición

Cada archivo de Nephilim abre la acción Exhibición. Espacio reproduce el montaje y los marcadores identifican cada clip. En Godot, EnemyFootwork elige el paso según la velocidad real en los ejes del cuerpo. La física controla la altura de los saltos. El montaje muestra el repertorio de cada rig, incluidos movimientos que la IA solo usa en determinadas situaciones.

Desde la raíz del proyecto se pueden regenerar los modelos y las exhibiciones en dos carpetas distintas.

```sh
blender -b --factory-startup -P tools/generate_mechas.py -- --enemies --out art/models/enemies --source /tmp/armageddon-rigs
blender -b --factory-startup -P tools/preview_forms.py -- /tmp/armageddon-rigs /tmp/armageddon-exhibiciones
godot --headless --path . --import
```
