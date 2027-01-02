# Prompt de ejecución para Codex — campaña urbana destructible

Actuá como diseñador senior de niveles, artista 3D, technical artist y programador Godot. Leé AGENTS.md, CLAUDE.md, canon ARCHIVES89, paquete UI y esta carpeta. Inspeccioná repo, versiones y estado real. Queremos una campaña de acción 3D en ciudades semiabiertas, no repetición de arena de oleadas.

Conservá 24 MECAS humanos, 9 jefes orgánicos, 27 subjefes, 38 arquetipos, 27 niveles propuestos (3 por reino). Og final. No copiar mapas ni misiones distintivas de otros juegos; emplear principios de género: combate de gran escala, rutas alternativas, objetivos y destrucción ambiental.

Usá docs/27_NIVELES_URBANOS.md y data/urban_missions.json. Cada nivel: calles transitables, edificios con colisiones, monumentos orientativos, plazas, alternativas, interiores y azoteas seleccionados. Escala según fichas, arquitectura regional original, cámara tercera persona. La ciudad es parte de la batalla.

Auditá CampaignHost/CampaignScenery: copia inspeccionada reutiliza survival.tscn. Conservá Supervivencia, FSM, EventBus, HealthComponent, EnemyDirector, datos de combate y UI. Implementá MissionDefinition/MissionDirector, carga de mapas independientes, objetivos y checkpoints persistentes, no victoria por matar todo. Rescate, escolta, defender, activar, abrir pasos y cerrar anclas según especificación. Mostrar objetivo/progreso en HUD.

Primero blockout neo_babylon_2: mercado, tres fortines, canal, monumento, tejados, callejones y checkpoint; Sihón y Anac (placeholders declarados si faltan modelos). Probá locomoción, cámara, colisión y navegación. Luego un D2 de fachada que abre atajo y un D3 dirigido con alternativa segura; no destruir objetivo/checkpoint ni generar softlock. Sistema por estados, no física de cada ladrillo. Tests de misión, destrucción, ruta, reinicio, guardado. Medí FPS/frametime real; resolver cuello de botella antes de ampliar.

Tras validar blockout, producir kit urbano original en Blender (.blend + GLB), módulos, proxies, LOD, texturas e integración. Ejecutar Blender cuando exista, no simular archivos ni resultados. Completar Neo-Babylon 01–03 y Goliat, después Japón como prueba técnica, luego demás etapas en orden de campaña. Evitar producción masiva antes de aprobar piloto. No alterar roster ni trabajo previo del usuario.

Entregá cambios incrementales, fuentes editables, pruebas, métricas, límites y siguiente acción. No publicar, fusionar ni instalar dependencias sin autorización. No pintar la misma arena con otras texturas: ciudades y objetivos deben ser parte del combate.
