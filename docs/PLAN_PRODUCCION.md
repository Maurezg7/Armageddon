# Plan de producción de Armageddon

## Estado de la versión alfa

- La campaña comprende nueve capítulos con escenarios, plataformas, oleadas, guardianes, diálogos de radio subtitulados y epílogo. Supervivencia conserva sus siete sellos.
- Se pueden elegir los doce MECAS desde la primera partida. Cada uno tiene atributos y una habilidad propia. Hay 24 modelos animados en GLB procedentes de Blender, incluidos tres enemigos comunes y los nueve guardianes.
- Cada guardián tiene tres fases. Además de los ataques físicos del controlador de Og, hay 27 técnicas con huellas, orientación, ritmo y efectos configurables en los perfiles de los jefes.
- La esquiva precisa, el lanzamiento, el combo aéreo, la ejecución, la elección de reliquias, la pausa y los ajustes están integrados. La partida se guarda al iniciar una misión, elegir una reliquia y superar un capítulo.
- Se incluyen música y efectos originales, los guiones de Blender, las láminas de concepto y perfiles de exportación para Linux y Windows. Las mediciones y el alcance de las pruebas figuran en `VERIFICACION.md`.

## Pendientes de producción

Los frentes comparten un perímetro de combate con distintas distribuciones interiores. Faltan recorridos largos entre arenas, doblaje, validación completa en Windows y partidas humanas de principio a fin para ajustar dificultad y duración. Las inundaciones y fracturas se resuelven con zonas de impacto, empuje y ralentización. La campaña aún requiere revisión antes de publicarse.

## Hitos de referencia del diseño original

La siguiente tabla conserva los criterios de diseño iniciales. El estado comprobado figura arriba y en el registro de verificación.

| Gate | Feature y encargado | Dependencia | Aceptación |
|---|---|---|---|
| Slice 1 | audio original: audio-director / gameplay | eventos existentes | todas las acciones con SFX, volumen, sin clipping |
| Slice 2 | parry de dash: combat-designer | recursos de reacción | ventana en .tres, test justo dentro/fuera |
| Slice 3 | launcher + cadena aérea | parry | combo aéreo reproducible, estados cancelables |
| Slice 4 | 9 reliquias, 3 ofrecidas entre sellos | wave director | no repetir elección, efecto visible y persistente |
| Slice 5 | menú pausa/ajustes, sensibilidad y lectura | UI/UX | pausa real, teclado/mouse, foco, ajustes guardados |
| Slice 6 | Adán David rigged + animado | character artist | GLB rig, 12 clips, heridas/ataques sincronizados |
| Slice 7 | 100 enemigos a 60 FPS | performance | FPS reales en objetivo GTX 1660; percentiles y condiciones |
| Alpha 1 | reemplazar colisión base por nueve mapas | level design | un capítulo completo con navegación y hazard distintos |
| Alpha 2 | nueve jefes únicos | boss design | al menos 3 ataques de identidad por guardián, cada uno testeado |
| Alpha 3 | segundo MECA Lobo | gameplay | mismo contrato Player, arma y habilidad distinta, test |
| Alpha 4 | resto de MECAS como soportes y luego jugables | Alpha 3 | diseño, rig, animación, balance, desbloqueos |
| Alpha 5 | narrativa radio, cinematics y finales | narrative | textos localizables, subtítulos saltables y QA |
| Beta | todas las misiones y accesibilidad | alpha | 3 playthroughs completos sin blockers ni softlocks, no pérdida de save |
| RC | export Windows/Linux y lanzamiento GameJolt | beta | builds limpios, licencia de assets y política plataforma revisadas |

## Rutina de entrega
1. Crear branch `feature/<area>-<capitulo>` desde develop; evitar modificar rama base.
2. Un objetivo por rama. Adjuntar captura, log, prueba y recursos.
3. Gate con `godot --headless --path . --import`; después smoke, feature, campaign y hazard.
4. QA manual: 720p y 1080p, teclado, mouse, muerte y reinicio, nuevo juego, continuar partida, escenas y calibración.
5. Perfilado nativo: 4, 25, 50, 100 enemigos; 720p y 1080p, renderer GL Compatibility, luces/partículas/sombras por separado, avg FPS y p95 frame-time, GPU/CPU/driver; separar editor de export. No dar por logrado 60 FPS con ejecución headless.
6. Integrar solo tras aprobar PR. Actualizar estado de docs y manifest de licencias.

## Criterio de terminado final
Cada capítulo tiene misión distinta y recorrido, cinematic/briefing, combate, un guardián original con 3 fases, recompensa, checkpoint, legibilidad y performance. Los 12 MECAS tienen identidad, modelos con rig, animación y al menos una habilidad diferencial si son jugables. Un único final canónico. Export verificable, audio final, créditos, licencias y QA.
