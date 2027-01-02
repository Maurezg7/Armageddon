# Integración Godot y Blender
Estado observado: CampaignHost instancia levels/survival.tscn para cada capítulo, elimina decorado y enemigos, usa CampaignScenery/WaveDirector y perfiles. CampaignScenery declara decorado exterior con colisión de arena preservada. No es una ciudad explorable ni 27 misiones existentes.

## Arquitectura propuesta
- CampaignHost: conservar briefing, debrief, guardar, restart y Supervivencia. Migrar campaña para cargar MissionDefinition.scene independiente en vez de siempre ARENA; tras test de compatibilidad y fallback.
- MissionDefinition Resource: ID (urban_missions.json), realm_id, scene, spawn, objectives, encounters, checkpoints, dialogue, unlock, next_id.
- MissionDirector: estado de objetivos; señales objective_changed, objective_progress, route_unlocked, mission_completed o equivalente. No avanzar por WaveDirector.victory salvo que sea objetivo real. CombatDirector existente para aggro/slots/oleadas locales.
- ObjectiveDefinition/Runtime: id, kind, target_ids, prerequisites, required, policy de fallo/retry. Validar DAG y ruta. Sin límite de tiempo salvo diseño aprobado.
- DestructibleComponent y RouteGate: activar enlaces por transición; interacciones reutilizables Area3D y acción real de InputMap. Definir y testear binding nuevo cuando haga falta.
- Guardado versionado mission_id, checkpoint_id, objetivos, puertas, destrucciones y desbloqueos; migrar chapter_index antiguo conservando datos. Reiniciar restaura estado permitido y acceso.
- HUD ARMAGEDDON_UI_CODEX: progreso, señal objetivo, waypoint opcional, jefe real. No incrustar nombres/números en arte.
- Rutas propuestas: levels/campaign/urban/<realm>/<mission_id>.tscn, common/ (checkpoint, route_gate, interactable, destructible), art/environments/<realm>/, production/blender/<realm>/, data/missions/, tests/. Adaptar a repo existente.

## Kit Blender
1. Blockout en grid métrica; medir cámara y movimiento. Módulos con pivote/snap: puerta, esquina, pared, ventana, techo, escalera, rampa, puente, plaza y monumento.
2. Piloto: 4–6 casas de 1–3 plantas, 2–3 fachadas cívicas, 2 talleres, portales/arcadas, 2 callejones, props, 1 monumento callejero y 1 landmark grande. Dos interiores seleccionados, rutas de azotea, variantes dañadas/colapsadas.
3. Mallas originales OVA, PBR simples, atlas, LOD, proxies colisión y escala. .blend editable + GLB + renders + registro de licencias. No importar cientos de objetos únicos o paredes sin collider.
4. Geometría regional propia, no cambiar únicamente color de un zigurát para Japón. Conservar hito, sombras, contraste de rutas y espacios de cámara.
5. Scene fixture con David real y boss a escala de ficha; probar acceso, puertas, colisión, cámara, pathfinding y LOD antes de producir los 26 siguientes.
6. Cel shading original, suelo con lectura de ruta y textura legible. Compartir materiales.

## Gate piloto
Auditar/medir. Construir neo_babylon_2 con mercado, tres fortines, dos rutas, objetivos de puestos, Sihón/Anac (placeholders declarados si no hay modelos), 1 D2, 1 D3, checkpoint y salida. Mantener tests existentes, añadir misión urbana. Luego completar otras dos etapas de Neo-Babylon, Japón como prueba de ciudad vertical/madera, demás reinos respetando orden narrativo. No declarar arte final si aún usa placeholders.
