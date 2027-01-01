# ARMAGEDDON · Mechanical Archives ’89

**Alpha jugable para Godot 4.8 y Blender 4.5 LTS.** Abrí `project.godot` y pulsá **F5**. El juego abre directamente el hangar de Historia con los 24 MECAS disponibles y la misión correspondiente a tu progreso.

## Historia

1. Elegí un MECA por nombre o retrato. Podés arrastrar la vista 3D para girarlo.
2. Para formar un escuadrón elegí **+ Añadir** y tocá otro retrato. Hay tres puestos. La × quita al integrante de ese puesto.
3. Seleccioná el integrante que debe iniciar la misión. El botón de inicio muestra su nombre. Por ejemplo, elegí **Ragnar**, agregá a **San Martín** y pulsá **Iniciar misión / San Martín**. Una vez en tierra, pulsá **1** para relevarlo con Ragnar.
4. Avanzá hacia la baliza, despejá la zona y mantené **R** dentro del círculo con los pies en el suelo. La segunda baliza del hangar rescata al equipo de mantenimiento. El menú muestra la etapa actual y permite reanudar desde la última baliza confirmada.

- **WASD y mouse** para moverte y mirar, **Espacio** para saltar y **Shift** para esquivar.
- **Clic izquierdo** encadena golpes. Con Merlin en tierra dispara el elemento activo y genera Gracia al acertar. El **derecho** lanza o hace una caída. **E** ejecuta una técnica y **F** remata.
- **Z, X y C** seleccionan y lanzan las tres especiales por 40, 30 y 35 de Gracia. **Tab o rueda** alternan sin gastar Gracia en tierra. **Q** repite la elegida. **V** cuesta 100 y ejecuta a las tropas vulnerables en su área. Los jefes y subjefes reciben daño y conservan sus protecciones.
- [Poderes de los nueve reinos](docs/archives89/PODERES_ENEMIGOS.md) detalla las técnicas de las 38 tropas, los 27 subjefes y los nueve soberanos, con una respuesta para cada ataque. Salí de las marcas antes del impacto, saltá las ondas bajas y aprovechá la marca de vulnerabilidad tras una carga.
- [Armas, artes marciales y poderes de los 24 MECAS](docs/archives89/ARTES_Y_ARMAS.md) incluye las referencias culturales y los límites de cada interpretación.
- **1, 2, 3** o **cruceta izquierda, arriba, derecha** para relevar en tierra. Hay seis segundos de espera entre relevos voluntarios. **Esc** abre la pausa y los ajustes. **F3** muestra u oculta los FPS y contadores.
- En las escoltas mantenete a menos de 12 m del transporte. En el trono de Basán localizá cada vínculo que protege a Og y mantené **R** para romperlo.

La campaña tiene 27 etapas en nueve reinos, 24 MECAS y 74 adversarios. Es una primera versión con escenarios modulares, familias de animación compartidas y tres encuentros por etapa. Historia es el único modo del menú. Las partidas anteriores se conservan por separado.

[Acabado de modelos y materiales](docs/archives89/PIPELINE_BLENDER.md#acabado-de-los-modelos-de-historia) · [Estado y mediciones](docs/archives89/PRODUCTION_STATUS.md) · [Fuentes Blender y modelos por ID](docs/archives89/REGISTRO_ASSETS.md) · [Decisiones de integración](docs/ADR-001-archives89.md) · [Biblia de producción](docs/archives89/README.md)

## Material de desarrollo

El simulador y la campaña clásica quedan disponibles para las pruebas de regresión desde el proyecto fuente. La versión jugable inicia y vuelve siempre a Historia. Las instrucciones sobre el prototipo que siguen son para desarrollo.

## Producción
- `docs/PLAN_PRODUCCION.md`: estado y roadmap verificable.
- `docs/GUION_CAMPANA.md`, `docs/PERSONAJES.md`, `docs/NIVELES_Y_MISIONES.md`: narrativa y diseño de 9 misiones.
- `docs/DIRECCION_ARTISTICA.md`, `art/concepts/`, `art/models/mecas/`: arte original y 3D base.
- `docs/REFERENCIAS_PROFESIONALES.md`, `docs/PROMPT_MAESTRO_CODEX.md`: investigación, agentes y workflow.
- `godot --headless --path . res://tests/campaign_test.tscn`: recorrido automático de campaña.

## Base de combate original

Godot **4.8** · GDScript · renderer GL Compatibility (liviano).

## Cómo abrirlo
1. Abrí Godot 4.8 → *Import* → seleccioná `project.godot`.
2. La primera vez importa los assets (unos segundos). Después, **F5**.

## Controles (teclado y mouse)
| Acción | Entrada |
|---|---|
| Mover | WASD |
| Combo en carrera | Al tomar velocidad, tres clics izquierdos seguidos |
| Salto acrobático | Espacio al correr o durante el dash |
| Giro aéreo / rebote | Espacio otra vez en el aire o contra la pared |
| Cámara | Mouse |
| Ataque ligero (encadená hasta 3) | Clic izquierdo |
| Ataque pesado | Clic derecho |
| Saltar · doble salto · rebote en pared | Espacio |
| Dash con i-frames (suelo y aire; sin dirección = paso atrás) | Shift |
| Cancelar dash con impulso | Espacio durante el dash |
| Combo aéreo / caída demoledora | Clic izquierdo / derecho en el aire |
| Habilidad del MECA (40 de Gracia iniciales) | Q |
| Técnica de disciplina / acrobacia | E en el suelo / E durante el salto |
| Ejecutar enemigo debilitado | F |
| Pausar y volver al menú | Esc |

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
La prueba de combate debe terminar con `RESULTADO: PASS`. Para ejecutar las nueve pruebas y medir el rendimiento, consultá `docs/VERIFICACION.md`.

## Modelos y pruebas

Los 24 GLB se generan con los scripts en `tools/`. Los actores animados se instancian bajo `Visual`. La escena de práctica conserva el modelo de prueba para probar overlays por pieza. Ver `art/models/mecas/README.md` y `docs/VERIFICACION.md`.

## Fase 2 (Combate) — completa
- **MECA**: estados Hurt (aturdimiento 0,35 s) y Dead (reinicio del nivel a los 2 s), i-frames de 0,45 s,
  destello rojo al recibir daño, tinte azul mientras dura un slow. Todo en `data/player/reaction.tres`.
- **Auto-apuntado**: al iniciar un ataque corrige parcialmente el rumbo hacia el enemigo más alineado
  (`data/player/aim_assist.tres`).
- **Enemigos** (`actors/enemies/`, balance en `data/enemies/*.tres` y `data/enemy_attacks/*.tres`):
  - *Soldado Nephilim*: Circle / Chase / Attack / Hurt / Dead. Flanquea con el MECA bajo el 50 % de vida.
  - *Oni*: se camufla cada 20 s, prioriza un barrido bajo que aplica slow.
  - *Humbaba*: sin IA. Repite un ciclo fijo (golpe vertical, barrido lateral, pisotón, pausa larga de
    3,5 s para castigar). Telegrafiado de más de 1 s con marcador de suelo. No se aturde ni pide fichas.
    Cambiar orden, ataques o pausas = editar `data/enemies/humbaba.tres`.
- **EnemyDirector**: máx. 3 atacantes a la vez (fichas), anillo de espera, separación con grilla espacial.

## Modo Supervivencia
Siete sellos en `data/survival.tres`; el séptimo es Og (3 fases, `data/enemies/og.tres`).
Su temblor es bajo: se salta. `levels/neo_babylon.tscn` sigue como arena de práctica.

## Documentos
`docs/BIBLIA_DE_JUEGO.md` · `docs/ARTE_Y_MODELOS.md` · `AGENTS.md`

- `godot --headless --path . res://tests/hazard_test.tscn`: peligro visible antes del impacto, daño, invulnerabilidad y evasión.
