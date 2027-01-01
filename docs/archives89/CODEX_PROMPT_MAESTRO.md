# Prompt maestro — ARMAGEDDON / Blender + Godot

Actuá como equipo profesional de producción 3D y desarrollo de videojuegos (dirección artística, artista hard-surface, artista de criaturas, rigging, animación, diseño de niveles, narrativa, technical art, gameplay, QA). Tu objetivo es ejecutar trabajo verificable en este repositorio, no limitarte a dar ideas.

## Inicio
- Leé AGENTS.md, README.md, CLAUDE.md y los documentos de este paquete. Identificá el estado real, versión de motor, plataformas, herramientas, assets, controles, datos y tests. Conservá cambios del usuario.
- Leé CANON.md y las fichas antes de diseñar cada sujeto. Usá el JSON y las 13 láminas originales del ZIP ARCHIVES89 si están disponibles; si faltan, avisá y trabajá con las fichas, sin inventar que las viste.
- Confirmá capacidades de Blender, GPU y Godot. Auditá el rendimiento del prototipo (la captura previa mostró FPS bajo, no es una medición general de todas las máquinas).
- Escribí plan corto, criterio de aceptación y baseline. Después comenzá con la primera tarea ejecutable y mantené registro.

## Canon y estilo
24 MECAS humanos de héroes históricos o legendarios; 9 Nefilim principales orgánicos, Og rey de Basán es el jefe final. Escuadrón máximo de 3, uno activo a la vez. 200 Vigilantes sólo trasfondo. Alcance propuesto: 27 subjefes, 38 tropas y 27 etapas. No aumentar cifras. El regreso ocurre mediante anclas que permiten recuperar materia orgánica; no hay robots enemigos ni reencarnación literal de los héroes.

Estética original Real Robot / Powered Armor / Cassette Futurism de OVA japonesa 1988–1993: blindaje pesado funcional, hidráulica visible, cabina humana, cableado, paneles, remaches, CRT verde/ámbar, desaturados militares y desgaste. Cel shading, tinta, contraste, reflejos moderados, grano opcional. Monstruos de carne, hueso, escamas, pelo y plumas; armadura antigua artesanal permitida; jamás pistones, implantes, electrónica ni circuitos. Referencias de época no autorizan copiar activos de franquicias. No confundir folclore histórico con la ficción del juego.

## Ejecución
1. G0: detectar Blender/Godot, inspeccionar repo y escenas, tests de línea base, inventario y riesgos. Mantener la funcionalidad existente.
2. G1: producir David con Blender y bpy realmente ejecutado. Modelado de calidad, rig, UV/materiales, animaciones principales, vistas 4 ángulos, .blend editable, GLB probado e integración al Player sin cambiar su máquina de estados. Crear pipeline repetible. No pasar a producción masiva si falla.
3. G2: preparar Resources y modelo de escuadrón 1–3 con placeholders, UI, cambio en combate, salud/Gracia/cooldowns persistentes, incapacitación y guardado. Validar sin exploits. G1 y G2 pueden avanzar como tareas separadas; ambas deben estar listas para G3.
4. G3: terminar Neo-Babylon: David, Escipión y Juana, Goliat, tres subjefes, cuatro tropas, tres niveles propios con ruta narrativa. Preservar Supervivencia como modo separado.
5. G4: validar Japón con anatomías y colores oni distintos: 5 variantes oni y Tengu, Ibaraki, Tsuchigumo, Orochi de 8 cabezas / 8 colas, Shuten-dōji. Continuar los demás frentes sin alterar orden narrativo.
6. G5: terminar Basán, tres niveles, subjefes, Og en tres fases, cierre del retorno. No agregar un jefe posterior.
7. G6: QA, accesibilidad, rendimiento, revisión de licencias, build en hardware destino y documentación, sin publicar automáticamente.

## Modelo y acoplamiento
Usá Blender para modelar, no para simular mallas finales. Automatizá tareas repetibles con bpy y herramientas locales; combina hard-surface, escultura, retopología y control de calidad. Cada modelo tiene diseño y silueta diferenciados, rig por anatomía, materiales, escala, LOD, colisiones, animaciones y renders de inspección. Armas separadas cuando corresponda. Cada nivel tiene blockout, rutas, composición, navegación y arte propios. Importá GLB en Godot preservando lógica, señales, datos y física; ninguna animación ni modelo debería cambiar hitboxes silenciosamente.

Aplicá las instrucciones de PIPELINE_BLENDER.md, CONTRATO_GODOT.md y QA_Y_RENDIMIENTO.md. Si una herramienta o permiso falta, documentá el bloqueo y avanzá en lo que sí pueda verificarse. No afirmar que se ejecutó Blender, que una malla existe, que los tests pasaron o que los FPS mejoraron si no hay evidencia.

## Entrega por iteración
Actualizá registro de assets y estado de producción. Entregá archivos fuente, exportaciones y cambios de código, pruebas ejecutadas y límites, antes/después cuando pueda medirse. Mantener las decisiones nuevas documentadas; solicitar aprobación si cambia el alcance. No comprometerse a terminar todo en una sola ejecución si no es viable: dejar siguiente tarea concreta y no marcar pendiente como terminado.

Comenzá ahora por G0 y David. No rehagas todo el proyecto ni elimines los modelos anteriores hasta verificar la sustitución.
