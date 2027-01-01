# Arte y producción 3D — Real Robot / cassette futurism

## Gramática visual
- **MECAS:** volumen militar funcional, masas que protegen al piloto, actuadores visibles a ambos lados de las juntas, accesos de mantenimiento, mangueras, ventilación, blindaje interpuesto, remaches, desgaste en bordes, señales de calado industrial. Nada de alas angelicales ni halos. Armamento ficticio con escala funcional, sin copiar diseños de MADOX-01, Bubblegum Crisis u otras franquicias; las referencias sólo fijan la época, el género y los medios de dibujo.
- **Orgánicos:** silueta basada en atributos de folclore local: cabeza, patas, cuernos, serpientes, manos, alas y número de extremidades, diferenciación de escalas. Piel, escamas, pelo y plumas, armaduras antiguas hechas a mano, heridas leves y cicatrices en lugar de gore. Sin cables, pistones, pantallas ni metal mecánico. Talos, tradicional autómata, se reinterpreta explícitamente como ser orgánico cubierto por coraza antigua, no como máquina. No imponer maldad a todas las representaciones de una especie.
- **Mundo humano:** equipos militares compactos, verde oliva #596047, metal #45474A, bronce apagado #AD8851, CRT verde #8DBC78, ámbar #D89B4C; interruptores físicos, tubos, metal oxidado.
- **Reinos:** mezclar terreno natural y ruinas con arquitectura histórica investigada y símbolos originales no sagrados inventados. Mezcla sólo en fronteras narrativas explícitas. No poblarlos con robots.
- **Render:** 2–3 bandas de sombra de cel shading, contorno oscuro fino ajustado por profundidad en personajes, reflejo metálico pintado/suave, texturas mate, detalle de tamaño medio, ruido fílmico sutil opcional. Preservar contraste de silueta y señales de ataque, no bloquear el juego con grano o bloom.
- **HUD:** indicadores monocromos CRT verde/ámbar, paneles industriales con iconos legibles, números grandes y contraste suficiente, tres ranuras. Opción de desactivar grano/parpadeo, sin depender exclusivamente de color.

## Pipeline de arte
1. Aprobar silueta mediante hoja de concepto (las láminas incluidas son dirección, no mallas ni vistas ortográficas finales).
2. Generar turnaround específico por archivo de prompt. Revisar vista frontal, lateral y trasera, que no cambien articulaciones, armas, número de ojos/cabezas o proporciones.
3. Blender: bloquear formas y articulaciones con primitivas, modelar malla final original y materiales, retopología; evitar exportar una nube de tornillos de alto coste. En mecha, piezas rígidas con pivotes y huesos independientes. En orgánico, rig por especie con deformaciones correctas y articulaciones auxiliares en alas/colas.
4. Texturas: atlas y UVs consistentes; metal y roughness separados de la piel, colores base moderados. No quemar la luz isométrica de la imagen conceptual en textura albedo.
5. Exportar GLB con escala en metros, origen apropiado, nombre estable e ID del manifiesto. Armas por separado; animaciones Idle, Walk/Run, Attack, Hit, Death y habilidades propias. Mecas: Jump, Dash, Land, SwapOut/SwapIn; bosses: avisos, fases y recuperación.
6. Godot: importar GLB; inspeccionar material, animaciones, orientación, root motion, colisiones simplificadas y navegación. Integrar escena visual como hijo, sin cambiar FSM ni Player por personaje. Señales de daño separadas de la malla.
7. Presupuesto preliminar, no medido: MECA 12–25k triángulos LOD0, boss 25–45k según especie, tropa 3–8k, piezas 300–2000 triángulos; LOD1 ~50%, LOD2 ~20%. Ajustar según GPU objetivo; atlas 1K–2K, sólo exceder con comparación de rendimiento. Instanciar objetos de entorno con culling por zonas y limitar luces dinámicas.
8. QA: mínimo una animación visible, escala y hitboxes correctas, ninguna tropa atravesando el terreno, ocho cabezas visibles para Orochi en la mejor lectura, contraataque claro, ningún panel de jefe orgánico mecánico. Pruebas de FPS y frametime en hardware real; medir antes de afirmar mejora.

Los prompts constituyen especificación de producción; no se afirma que Meshy, Blender u otro modelo de IA generen una malla final apta automáticamente. Revisar licencias y coherencia antes de usarlos. No se suministra ningún GLB nuevo terminado en este paquete.
