# Neo-Babylon 01 · Hangar de los supervivientes

La primera misión de Historia usa un recorrido nuevo de seis tramos. David reactiva tres relés, evacúa dos grupos de técnicos y enfrenta a Sihón en la plaza de carga. La salida requiere completar estos hitos. El patio de mantenimiento es opcional y se abre atacando la chapa. La chapa y las herramientas recogidas se conservan al recargar. Los técnicos están representados por figuras provisionales.

El trazado usa módulos procedurales y colisiones físicas de Godot. El zigurát y el portal de la terminal son GLB originales generados con Blender. La ruta se despliega a lo largo de unos 140 m. El refugio está cubierto a nivel del recorrido. La versión subterránea y el acabado de las fachadas e interiores quedan pendientes. Los enemigos reutilizan el movimiento y la lógica de combate existentes.

Los guardados de Historia anteriores conservan la campaña, el escuadrón y los niveles superados. Si hay un checkpoint del Hangar anterior, se retoma el Hangar nuevo desde el inicio. Los checkpoints de las otras misiones conservan su significado. Esta integración añade los datos del Hangar a los guardados nuevos de Historia.

La prueba de Historia recorre los seis tramos con las acciones de movimiento del jugador. Inyecta el impacto en la chapa, evacúa a los grupos, reinicia antes de Sihón, verifica las puertas restauradas, comprueba que el jefe bloquea la salida y termina en Murallas de Gat. El daño a enemigos se inyecta para probar el avance. Queda pendiente ajustar la dificultad y el recorrido de enemigos durante un playtest humano.

Una muestra gráfica de 120 cuadros por posición a 1280 × 720 en Radeon Vega 11, GL Compatibility y con VSync desactivado, dio p95 de 9,02 ms en el hangar, 10,62 ms en talleres y 9,76 ms en la plaza. Son posiciones de revisión, no una medición de toda la partida.

Murallas de Gat conserva el piloto urbano anterior, ahora con Anac como único subjefe. Los otros 26 trazados lineales, los colapsos dirigidos D3, la navegación específica del mapa y la revisión artística final quedan pendientes.
