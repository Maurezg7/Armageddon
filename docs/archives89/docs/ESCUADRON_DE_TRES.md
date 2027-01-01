# Sistema de escuadrón (diseño, pendiente de programación)

- Escuadrón de uno a tres MECAS distintos; el jugador controla uno a la vez. No duplicar modelo activo ni convertir compañeros en ejércitos NPC permanentes.
- En hangar seleccionar tres unidades desbloqueadas, ordenar ranuras 1/2/3 y consultar rol, integridad, Gracia y habilidades.
- David inicia; Escipión y Juana de Arco se habilitan durante el prólogo. A partir de ahí, cada uno de los siete reinos habilita tres unidades distintas (lista de aliados del JSON); 3 + 7×3 = 24, sin nuevas unidades en Basán. Desbloqueos son colaboraciones de la coalición, no limitación de un héroe a su nacionalidad.
- En combate, teclas 1/2/3 o cruceta para cambiar, HUD de pantalla de radio con tres retratos y estado. Relevo si la unidad está disponible, no en ejecución ni en hitstun; punto de llegada seguro, misma posición/cámara cuando sea viable. Si ninguna posición es válida, no efectuar cambio.
- Cada integrante conserva integridad, capacidad de Gracia y recargas al volver al hangar o a la reserva; cambiar no reinicia daño, estados ni habilidades. En la reserva no regenera integridad de forma gratuita. En checkpoint se recupera según una regla explícita común, no mediante cambiar repetidamente.
- Relevo al caer: integrante incapacitado hasta checkpoint; si todos caen, reintento desde checkpoint. Tiempo inicial sugerido de espera común: 6 segundos, configurable y sujeto a playtest.
- Atención y combate: 3 categorías mínimas de utilidad (ruptura/defensa, movilidad/precisión, soporte/control); cada unidad es viable aunque los ataques de cada enemigo favorezcan enfoques diferentes. Ningún jefe exige una combinación única. En el tramo de Og el equipo de tres facilita cerrar las anclas, pero no es una llave obligatoria si se elige jugar solo.
- No replicar el HUD, combos, mapas, animaciones o nombres de otro videojuego. Sistema original de relevo táctico.
- Guardado: IDs persistentes de las unidades desbloqueadas, integridad y recursos del escuadrón, ranura activa, capítulo, nivel y checkpoint. Validar existencia e IDs únicos al cargar.
- Pruebas: 0/4/duplicados rechazados; seleccionar 1–3; cambio correcto; ciclo repetido no cura; incapacitación; recarga persistente; carga de partidas antiguas con David; final accesible solo tras cierre de siete reinos y prólogo.
