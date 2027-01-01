# QA, rendimiento, accesibilidad y Definition of Done

## Baseline
Registrar OS, CPU, GPU, memoria, render, versión Godot/Blender, resolución, preset y escena. Ejecutar tests existentes sin cambiar archivos de usuario. El objetivo histórico es 60 FPS, pero no prometerlo sin prueba. La captura original muestra FPS bajo en esa ejecución concreta; investigar CPU, física, draw calls, shader, sombras, culling y procesos, sin atribuir causa por la imagen sola.

## Comparación
Medir en el mismo hardware/escenario/configuración: FPS medio, 1% low si se puede, ms de CPU/GPU y física, draw calls, triángulos, memoria y entidades activas. Tres recorridos repetibles con duración y cantidad de enemigos conocidas. FPS de headless no es evidencia de render. Si no existe GPU o ventana, marcar pendiente de prueba manual.

## Acceptance gates
- Concepto: rasgos de ficha, visual original, sin copiar franquicias, silueta legible.
- Malla: editable, dimensiones correctas, UV, normales, materiales, LOD, sin agujeros involuntarios ni geometría imposible.
- Rig: poses extremas, articulación sin deformación notable, animaciones y número de clips.
- GLB: importa sin errores, nombres/escala correctos, texturas presentes; conservar fuente.
- Gameplay: hitboxes, alcance, telegrafiados, navegación, respuesta, control y latencia, señales, muerte, checkpoints.
- Arte final: lectura a distancia, contraste, HUD legible, color no es único indicador, sin luces/interferencias que oculten peligro, reducir grano/parpadeo.
- Integración: pruebas de regresión, nuevas pruebas específicas, actualización de registros y evidencia reproducible.
- Release: licencias, build en equipo real, distribución autorizada. No publicar sin autorización.

## Gestión de riesgos
Limitar luces dinámicas, separar colisiones, instanciar por zona, LOD, limitar partículas y huesos activos, medir antes de usar pooling o shaders caros. Mantener recursos pequeños y cargas progresivas. Si el estilo afecta percepción de ataque, priorizar claridad. No añadir contenido para ocultar errores de arquitectura.

## Informe por gate
Estado (pendiente/bloqueado/en curso/validado), compromiso, archivos, comandos, salidas, prueba manual y mediciones, hallazgos, riesgos, trabajo no probado, siguiente tarea. No marcar validado a partir de una sola ilustración o import.
