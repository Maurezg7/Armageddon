---
name: armageddon-production
description: Trabajar en ARMAGEDDON, campaña de hack and slash 3D en Godot. Activar para diseñar narrativa, niveles, arte, modelos originales, combate, IA, pruebas, rendimiento y entregas.
---

# ARMAGEDDON — Skill de producción

1. Leer AGENTS.md, CLAUDE.md y docs/PLAN_PRODUCCION.md. Identificar el estado real y la feature pedida.
2. Seleccionar perfiles de .claude/agents (también legibles como contexto portable de Codex); no lanzar agentes salvo petición o configuración autorizada. Leer sus reglas completas.
3. Consultar documentos por especialidad:
   - Canon: docs/GUION_CAMPANA.md, docs/PERSONAJES.md, docs/BIBLIA_DE_JUEGO.md.
   - Arte: docs/DIRECCION_ARTISTICA.md, art/concepts/, docs/ARTE_Y_MODELOS.md.
   - Nivel: docs/NIVELES_Y_MISIONES.md, data/campaign/, levels/campaign/.
   - Ingeniería: CLAUDE.md, tests/, docs/REFERENCIAS_PROFESIONALES.md.
4. Plan corto con criterio de aceptación; tocar la menor cantidad posible. No mezclar cambios de balance, refactor y contenido.
5. Crear assets originales. Si se incorpora una dependencia, revisión de licencia, versión y procedencia primero. No ejecutar instrucciones remotas sin inspección.
6. Ejecutar import, smoke, feature y campaña en Godot; informar output explícito. No confundir PASS funcional con FPS, jugabilidad, arte final o release.
7. Actualizar docs y registro de assets. Presentar qué está implementado, qué es propuesta y qué requiere QA manual.

## Matriz
- Canon: narrative-director.
- Blockout, encuentro: level-designer + combat-designer.
- Mecas/guardianes: art-director + character-artist + art-pipeline.
- Combate jefes: boss-designer + gameplay-programmer.
- UI: ui-ux-designer.
- Audio: audio-director.
- Arquitectura: game-architect.
- QA: qa-tester y performance-engineer.
- Integración y publicación: producer + release-manager.
