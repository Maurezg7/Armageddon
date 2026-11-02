# ARMAGEDDON — Fase 1: prototipo de combate

Godot **4.4+** · GDScript · renderer GL Compatibility (liviano).

## Cómo abrirlo
1. Abrí Godot 4.4 o superior → *Import* → seleccioná `project.godot`.
2. La primera vez importa los assets (unos segundos). Después, **F5**.

## Controles (teclado y mouse)
| Acción | Entrada |
|---|---|
| Mover | WASD |
| Cámara | Mouse |
| Ataque ligero (encadená hasta 3) | Clic izquierdo |
| Ataque pesado | Clic derecho |
| Esquivar (i-frames, sin dirección = paso atrás) | Espacio / Shift |
| Liberar / recapturar mouse | Esc / clic |

Combos: `L → L → L` (Tajo de gloria) · `L → H` y `L → L → H` (Golpe del juicio).

## Estructura
```
autoload/    EventBus (señales globales), InputSetup, GameFeel (hitstop)
components/  Health, Hitbox, Hurtbox, Layers  → reutilizables por jugador, enemigos y jefes
actors/      player (StateMachine: Move / Attack / Dodge, CameraRig), enemies (BaseEnemy)
data/        attack_data.gd + attacks/*.tres   → todo el balance del combate
levels/      neo_babylon.tscn (arena de práctica)
ui/          HUD, números de daño flotantes
tests/       smoke_test (combate de punta a punta, headless)
```

## Balancear sin tocar código
Abrí `data/attacks/*.tres` en el editor: daño, tiempos (windup / active / recovery),
tamaño del hitbox, knockback, hitstop y a qué ataque encadena cada uno.

## Prueba automática
```
godot --headless --path . res://tests/smoke_test.tscn
```
Simula un combo de 3 golpes y una esquiva; debe terminar con `RESULTADO: PASS`.

## Placeholders
El MECA y los enemigos son geometría primitiva. Los modelos reales se reemplazan en
`actors/player/player.tscn` (nodo `Visual`) y `actors/enemies/training_dummy.tscn`
sin tocar la lógica.

## Próxima fase (Combate)
IA básica de enemigos (Soldado Nephilim, Oni, Humbaba), ataques enemigos sobre el
Hitbox/Hurtbox existentes, estados Hurt/Dead del jugador y auto-apuntado.
