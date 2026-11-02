# ARMAGEDDON — contexto del proyecto

Hack and slash 3D en tercera persona: MECHAS bíblicos contra gigantes Nephilim.
Se vende en GameJolt (no Steam por ahora). Equipo chico, desarrollo con IA.

## Alcance actual: vertical slice
DENTRO: modo Supervivencia (oleadas), un MECA (Adán David), un mapa (Neo-Babylon),
3 tipos de enemigo (Soldado Nephilim, Oni, Humbaba), un jefe (Og, 3 fases), 1 habilidad
divina (Lanza de Belén), ejecuciones. Duración objetivo: 30-45 min.
FUERA (no implementar sin pedido explícito): multijugador, móvil, mapa estratégico,
economía de trueque, 24 naciones, finales múltiples, DLC, microtransacciones.

## Stack
Godot 4.4+, GDScript tipado, renderer GL Compatibility, solo teclado y mouse.
Objetivo de rendimiento: 60 FPS con ~100 enemigos en una GTX 1660 o equivalente.

## Comandos
- Importar: `godot --headless --path . --import`
- Prueba de humo: `godot --headless --path . res://tests/smoke_test.tscn` (debe terminar en PASS)
- Los autoloads NO existen en modo `--script`: los tests y herramientas corren como escenas.

## Arquitectura (no romper)
- `autoload/`: EventBus (señales globales), InputSetup, GameFeel (hitstop).
- `components/`: HealthComponent, Hitbox, Hurtbox, Layers. Reutilizables por jugador, enemigos y jefes.
- `actors/`: StateMachine por nodos (State → PlayerState → estados concretos), BaseEnemy.
- `data/`: Resources (.tres). TODO el balance vive acá, nunca hardcodeado en scripts.
- Comunicación entre sistemas por señales/EventBus; los nodos no se buscan por path ajeno.

## Convenciones de código
- Tipado estático siempre; indentación con tabs; nombres en inglés, comentarios en español.
- Tras `transition_to()` el estado hace `return`.
- Cambios de `monitoring`, `monitorable` o shapes dentro de callbacks de física: `set_deferred`.
- Nada de `get_nodes_in_group` ni allocations en `_process`/`_physics_process` de enemigos.
- Los .tscn se editan en el editor de Godot; evitá reescribirlos a mano salvo cambios mínimos.

## Forma de trabajo
1. Plan corto antes de código cuando el cambio toca varios componentes.
2. Una feature por vez, probada antes de pasar a la siguiente.
3. Código completo: sin pseudocódigo, sin TODOs, sin ejemplos de juguete.
4. Si detectás una mala decisión técnica, explicala y proponé la alternativa.
5. Decí siempre qué NO pudiste verificar (sensación de juego, visuales, GPU) y hay que probar a mano.

## Definition of done
Smoke test en PASS, sin errores ni warnings nuevos en consola, balance en .tres,
sin regresiones en lo existente y nota de qué queda para probar a mano.

## Estilo visual
Paleta: rojo oscuro #A31D10, dorado #B8862E, hueso #DBD4BD, fondo casi negro #1A1612.
Contraste: Yehudá Libre = líneas rectas y geometría sagrada; Monte Hermón = formas orgánicas retorcidas.

## Progreso (rama `develop`)
- Fase 1: combate base (MECA, combos, esquiva, hitstop, cámara). Probada a mano, fluida.
- Fase 2, hecho:
  - Jugador: estados Hurt/Dead con reinicio (balance en `data/player/reaction.tres`). El aturdimiento
    de 0,35 s se queda: al usuario le gusta.
  - Soldado Nephilim: IA con estados Circle/Chase/Attack/Hurt/Dead, `EnemyAttackData`, `EnemyData`.
  - `EnemyDirector` (`data/director/director.tres`): fichas de ataque (máx. 3 por defecto), el que más
    espera la recibe primero, revocación por timeout, anillo de espera y separación con grilla espacial.
  - Fichas devueltas al terminar Recover, al ser aturdido y al morir. HUD cuenta enemigos con IA vía
    `EventBus.enemies_alive_changed` (ya sin `get_nodes_in_group`; los dummies no se cuentan).
  - Hitstop: `GameFeel` ignora pedidos mientras hay uno activo; hitbox enemigos sin feedback global.
  - Neo-Babylon con 4 soldados. Smoke test cubre fichas, desempate, devolución y time_scale.
- Pendiente Fase 2: flanqueo del Soldado si el MECA está dañado, Oni (invisibilidad, piernas),
  Humbaba (patrón fijo), auto-apuntado.
- Pendiente a revisar: la invulnerabilidad de Hurt se corta a los 0,35 s (diseñada para 0,45 s).
- Sin verificar a mano: lectura del telegrafiado, balance (12 de daño, 3 atacantes), si el círculo de espera
  y la separación se ven naturales, que no te encierren, rendimiento con muchos enemigos, recaptura del mouse.
