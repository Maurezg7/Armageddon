# Contrato de integración Godot

Verificar estructura y versión realmente instaladas. No reemplazar arquitectura ni reescribir escenas si un adaptador basta.

## Contrato de asset
- IDs de MECAS y mapas tal como constan en manifiesto; para jefes/subjefes/tropas usar IDs derivados del nombre de archivo prompt (sin extensión), registrar alias antes de migrar. Evitar nombres visibles como clave de guardado.
- Modelo visual: Node3D hijo de actor, pivote en suelo salvo excepción por especie, unidades metros y frente validado. Skeleton3D/AnimationPlayer cuando aplique; usar AnimationTree sólo si mejora estados/mezclas, no duplicar lógica de combate.
- Colisiones jugables (CharacterBody3D/cápsulas/volúmenes de hitbox/hurtbox) son independientes de malla y pueden ajustarse por ficha mediante Resources. No colisión cóncava dinámica; usar proxy adecuado. Los hits no dependen de polígonos visuales.
- Definir una interfaz de clips y markers por unidad para señales de ataque, dash, recuperación y muerte. Eventos jugables controlados por estado y Resources; sincronizar ventanas sin depender de un nombre de clip no validado. Root motion desactivado por defecto si el controlador ya controla desplazamiento; coordinar excepciones.
- Preservar renderer Compatibility, materiales PBR base como fallback y shader cel original. Shader y contorno han de probarse con render real. Un visor/CRT no debe emitir luz dinámica por cada enemigo.
- Centralizar Resources: MechaDefinition, CharacterStats, SkillDefinition, EnemyDefinition, BossPhaseDefinition, LevelDefinition. Nombres son propuesta de contrato: reutilizar tipos existentes compatibles y migrar referencias.

## Escuadrón
Roster con 24 IDs y desbloqueos sin duplicados, seleccionables 1–3. Un CharacterBody activo y un sistema de presentación que carga las unidades; reserva sólo datos o modelos precargados de forma medida, no IA permanente. Integridad y Gracia por integrante, cooldown de relevo global configurable, mantener cooldown/estados por integrante. No cambio durante ejecución/hitstun; verificar posición segura. No curación gratis por swap. Si todos caen, checkpoint. Guardados versionados, cargar partida antigua con David por defecto; preservar original. UI CRT, acceso teclado y opción mando si se acuerda.

## Campaña
Conservar modo Supervivencia; nueva campaña con 9 reinos, 3 niveles por reino como plan, datos de orden y precondiciones. Usar LevelDefinition con ID, escena, entrada, objetivos, checkpoint, permisos de transición, jefe/encuentro y diálogo. Completar 8 reinos para abrir Basán. No usar la escena de Og como alias para todos los jefes. Final de Og y epílogo sin otro jefe.

## Pruebas
- Importar y cargar todos los recursos de la iteración; comprobar no referencias rotas y escalas.
- Relevo: selección 0, 4, duplicados e ID bloqueado no válidos; 1, 2 y 3 válidos; daño preservado, recargas, incapacitación, llegada segura; guardado/carga.
- Campaña: orden, desbloqueos únicos, checkpoint, reintento, transiciones y final.
- Enemigos: señales, ventanas, colisiones, navegación, liberación de slots, muerte.
- Render real: control, zoom, legibilidad, FPS y frametime. Headless no prueba apariencia.
