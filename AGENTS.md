# Instrucciones para agentes (Codex y otros)

Leé primero `CLAUDE.md`: arquitectura, convenciones y definición de terminado valen para todos.
Lore y roadmap: `docs/BIBLIA_DE_JUEGO.md`. Arte: `docs/ARTE_Y_MODELOS.md`.

## Antes de entregar
    godot --headless --path . --import
    godot --headless --path . res://tests/smoke_test.tscn     # PASS
    godot --headless --path . res://tests/feature_test.tscn   # PASS

## Tareas, de a una y en este orden
| # | Tarea | Terminada cuando |
|---|---|---|
| 1 | Sonido: golpes, dash, salto, telegrafiados, música | Cada acción suena; volumen en un Resource |
| 2 | Parry: dash justo antes del impacto aturde | Ventana en `.tres`; prueba automática |
| 3 | Lanzamiento aéreo con ataque pesado | Se puede seguir el combo en el aire |
| 4 | Mejoras entre sellos (elegir 1 de 3) | 9 mejoras como Resources |
| 5 | Menú, pausa y opciones de sensibilidad | Se puede jugar sin abrir el editor |
| 6 | Importar el GLB de Adán David con animaciones | Reemplaza `MechaModel` sin tocar estados |
| 7 | Prueba de rendimiento con 100 enemigos | Informe de FPS en GTX 1660 o equivalente |
| 8 | Export Windows y Linux para GameJolt | Build que arranca en una máquina limpia |

No agregar contenido de la lista "FUERA" de `CLAUDE.md` sin pedido explícito.

## Expansión de campaña (entrega de producción)
La campaña de nueve capítulos ya tiene un prototipo funcional; el modo Supervivencia anterior sigue disponible. Leer también:
- `docs/PLAN_PRODUCCION.md` (estado real y gates)
- `docs/GUION_CAMPANA.md`, `docs/PERSONAJES.md`, `docs/NIVELES_Y_MISIONES.md`
- `docs/DIRECCION_ARTISTICA.md`, `docs/REFERENCIAS_PROFESIONALES.md`
- `.agents/skills/armageddon-production/SKILL.md` y perfiles de `.claude/agents/`.
- Prueba adicional: `godot --headless --path . res://tests/campaign_test.tscn` # CAMPAÑA: PASS.
El pedido explícito de campaña autoriza los nueve capítulos. Otras exclusiones siguen vigentes. El orden de gates del slice se conserva para el trabajo posterior.

- Prueba ambiental: `godot --headless --path . res://tests/hazard_test.tscn` # PELIGROS: PASS.
