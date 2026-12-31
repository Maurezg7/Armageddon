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
  - Jugador: estados Hurt/Dead con reinicio. Todo en `data/player/reaction.tres` (aturdimiento, i-frames,
    knockback, esquiva). El aturdimiento de 0,35 s se queda: al usuario le gusta.
  - Soldado Nephilim: IA con estados Circle/Chase/Attack/Hurt/Dead; datos en `data/enemies/soldier.tres`
    y `data/enemy_attacks/`.
  - `EnemyDirector` (`data/director/director.tres`): fichas de ataque (máx. 3), el que más espera la recibe,
    timeout, anillo de espera, separación con grilla espacial. HUD cuenta vía `enemies_alive_changed`.
  - Flanqueo: con la vida del MECA <= `flank_health_threshold` (50 %) los soldados con ficha van a una
    posición lateral/trasera (ángulo, paso entre flanqueadores y distancia en `soldier.tres`). El Director
    reparte lados. Solo atacan una vez fuera del arco frontal (`flank_min_attack_angle_deg`).
  - Hitstop (`data/game_feel.tres`): gana el pedido de mayor duración restante y una cadena continua no
    supera `max_total_hitstop` (0,15 s). Hitbox enemigos sin feedback global.
  - Neo-Babylon con 4 soldados. El smoke test cubre fichas, desempate, devolución, hitstop y flanqueo.
  - Oni (`nephilim_oni.tscn`, `data/enemies/oni.tres`, `OniData`): se camufla cada 20 s (8 s) y sigue siendo
    golpeable; se revela al recibir un golpe y al empezar un ataque. Prioriza el barrido bajo (peso 3 vs 1).
    Su telegrafiado es un marcador plano en el suelo (derivado de `hitbox_offset`/`hitbox_size`), visible aun
    camuflado. El barrido aplica slow al MECA (x0.65 por 1,5 s, en el `.tres` del ataque).
  - Slow del MECA: estado simple en `Player` (`apply_slow`), no acumula multiplicadores, refresca duración,
    afecta solo la carrera (no la esquiva ni los avances de ataque). Invulnerabilidad con único punto de
    escritura: `Player.set_invulnerable()`.
- Diferido (retomar con los talones de Og): segundo Hurtbox de piernas y deduplicación de daño por
  HealthComponent en `Hitbox`.
- Auto-apuntado (`actors/player/aim_assist.gd`, `data/player/aim_assist.tres`): al iniciar cada ataque busca
  UNA vez en el registro del Director al enemigo vivo más alineado con el input (o la cámara si no hay input)
  dentro de un cono (50° de ancho total) y un rango (6 m). Corrige el rumbo solo en parte (60 %, tope 20°) y el
  avance frena a 1,3 m del objetivo. Los dummies no están en el registro, así que no se auto-apuntan.
- Humbaba (`nephilim_humbaba.tscn`, `HumbabaData` en `data/enemies/humbaba.tres`): sin IA. Estados Pattern/Attack/Dead
  (sin Circle, Chase, Hurt ni fichas). Ciclo fijo en `steps` (ataque + `pause_after`); tras el último paso, `cycle_pause`
  larga y quieto. Armadura: el golpe solo lo destella. No recibe separación (`apply_separation = false`).
  Está en Neo-Babylon (Humbaba1, z=-28) y se engancha solo al MECA (aggro 40 m).
- Indicador de slow del MECA: overlay azul (`slow_tint_color`, `slow_tint_fade_time` en `reaction.tres`) que se apaga al
  expirar; el destello de daño tiene prioridad sobre el tinte.
- Fase 2 completa en código. Pendiente: probar a mano (ver abajo).
- MECA al ser golpeado: destello rojo breve (`hurt_flash_*` en `reaction.tres`) e invulnerabilidad de 0,45 s
  que sigue corriendo aunque el aturdimiento (0,35 s) termine antes.
- Pendiente a revisar: la muerte es un corte seco (sin cámara lenta ni fundido).
- Sin verificar a mano: sensación de Humbaba (ventanas de esquiva con windup 1,1-1,5 s, daño 18-24, 400 HP, pisotón cuadrado en vez de circular), lectura del tinte azul, cómo se siente el auto-apuntado (cono, 60 % de corrección, 1,3 m de freno), cómo se ve el Oni camuflado (alfa en GL Compatibility), si el marcador de suelo se lee
  y si el barrido bajo es justo, cómo se siente el slow, cómo se ve el destello del MECA, lectura del telegrafiado, balance (12 de daño, 3 atacantes), si el círculo de espera,
  la separación y el flanqueo se ven naturales (el flanqueador puede rozar al MECA al rodearlo), que no te
  encierren, rendimiento con muchos enemigos, recaptura real del mouse tras reiniciar.
- Fase 3-4 (rama `mejoras/vertical-slice`): movilidad aérea, Gracia, Lanza de Belén, ejecuciones,
  Supervivencia de 7 sellos, Og en 3 fases, modelos y escenario procedurales. Controles: Espacio salta,
  Shift hace dash. Pruebas en `tests/feature_test.tscn`. Sin verificar a mano: sensación de la movilidad,
  balance de oleadas y de Og, legibilidad de la cámara y FPS en GPU real.

## Expansión de campaña
La escena principal ahora es `levels/campaign/campaign.tscn` (nueve capítulos de arena, briefing con ilustración, jefe, debriefing y checkpoint local). La escena Supervivencia sigue disponible directamente.
La expansión se rige por la versión de canon en `docs/GUION_CAMPANA.md` y el estado/roadmap en `docs/PLAN_PRODUCCION.md`. Los archivos `data/campaign/*.tres` son la fuente de verdad del prototipo jugable; los documentos de arte y niveles describen el objetivo final. Correr `tests/campaign_test.tscn` además de los tests existentes.
