# ADR 001 · Mechanical Archives ’89

## Decisión del 31 de diciembre de 2026

La [biblia](archives89/ARMAGEDDON_BIBLIA_Y_PROMPTS.md) y el [manifiesto](archives89/data/armageddon_archives89.json) fijan las identidades y el orden de la nueva historia. Conservamos el juego clásico y el simulador como modos separados. Así se pueden comparar movimientos y recuperar partidas anteriores.

## Entradas desde el hangar

**Historia** abre directamente en el hangar con 24 retratos generados desde los GLB, vista 3D giratoria y selección de hasta tres MECAS. El botón de inicio identifica a la unidad activa. Al desplegar se monta una ruta de [ArchiveWorld](../levels/archives89/world/archive_world.gd) y una operación [ArchiveStory](../levels/archives89/story.gd) dentro de la arena. El director de oleadas queda inactivo. Las balizas disparan encuentros, guardan el progreso y cierran etapas. Es una adaptación de tres puntos por misión del guion largo. Cada soberano tiene una escena y un perfil de ataques. Los guardianes comparten la máquina de estados de RealmGuardian. Og conserva su clase y dos vínculos durante el combate final.

**Simulador** ofrece 125 fichas y nueve resúmenes. Los ejercicios combinan el nuevo escuadrón y sus habilidades con oleadas clásicas sobre el trazado de cada etapa. El selector recorta una ilustración por misión con rectángulos específicos para las variantes de la primera lámina. Se pueden repetir ejercicios desbloqueados. La historia sigue la siguiente etapa disponible.

**Campaña clásica** y **Supervivencia** mantienen su selección anterior y sus doce MECAS. El catálogo no sustituye los archivos de esos modos.

## Progreso y compatibilidad

- Historia guarda en `user://archives89_story.cfg`. El simulador utiliza `user://archives89.cfg`. La campaña clásica mantiene `user://armageddon_campaign.cfg`.
- El formato 2 acepta el formato anterior y el alias de David. Se valida la selección al cargar. La plantilla completa se habilita antes de leer el guardado. El avance determina las etapas disponibles. Se evitan escrituras sobre versiones desconocidas.
- David es la selección inicial. A pedido de Mauro los 24 MECAS están disponibles de entrada en Historia y Simulador. El rescate conserva su objetivo narrativo y la marca de progreso. Basán requiere las primeras 24 etapas.
- Un único cuerpo conserva cámara, colisiones y posición. El relevo voluntario requiere movimiento terrestre libre y espacio seguro. Las reservas conservan integridad, Gracia y recargas. Si el activo cae, entra una reserva apta. Si caen todos se reintenta desde el último punto registrado.
- Una baliza restaura la integridad de los supervivientes y revive al 50 % a los caídos. Cambiar de unidad no repara. Salir antes de una baliza descarta el avance desde la anterior. Los [parámetros](../data/archives89/relay_rules.tres) son comunes al equipo.
- En Linux se inicia sin sincronización vertical. La pausa permite activarla y guarda la elección local. Al desactivarla se limita la frecuencia a 75 FPS o la frecuencia del monitor si es superior. Se mantienen resolución, antialiasing, sombras y materiales.

## Costes conocidos

La adaptación conserva 12 bases de disciplina para las 24 habilidades de misión. Las familias de IA comparten patrones. Los escenarios modulares usan el mismo perímetro y requieren una pasada de arte y navegación. El [informe de producción](archives89/PRODUCTION_STATUS.md) distingue verificaciones automáticas, inspección visual y tareas abiertas.
