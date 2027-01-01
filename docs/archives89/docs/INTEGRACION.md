# Integración con el Godot existente

No reemplazar el proyecto ni borrar los 12 GLB del prototipo. Este es un paquete de especificaciones y arte, no actualización ejecutable.

1. Crear rama de arte/canon; copiar este directorio a docs/archives89 o una carpeta equivalente. Revisar el conflicto con la biblia anterior (12 MECAS y Vigilantes finales). El canon aprobado nuevo prevalece; hacer ADR explícito, guardar la biblia histórica como antecedente.
2. Validar JSON y definir Resource para MECA, jefe, subjefe, tipo de tropa y nivel; migración de ID del antiguo Adán David a david preservando partidas.
3. Validar el piloto David Blender→Godot (G1) y probar equipo de tres con mallas prototipo (G2). Ambos gates deben completarse antes del vertical slice ampliado y de producir los 24 modelos definitivos.
4. Vertical slice: David, Escipión, Juana de Arco; Goliat orgánico, tres subjefes, 4 tropas, tres niveles distintos. Modelos animados y pruebas de rendimiento antes del resto.
5. Japón: probar un jefe humanoide grande, 5 variantes oni con forma diferenciada, un yōkai tengu, araña y serpiente (subjefes). No clonar una malla de Og.
6. Completar seis reinos restantes, luego Basán, manteniendo el total. Revisar anclas, narrativa y desbloqueos. Integrar assets por PR, no todos en un commit opaco.
7. Ejecutar los tests actuales de import, smoke, feature, campaign y hazard según AGENTS.md. Agregar pruebas para roster, swaps, niveles, unlocks y final. Medir FPS en hardware destino y revisar licencias antes de export.

Los nombres de archivos y los IDs definen el vínculo entre prompt y JSON. Los presupuestos son objetivos iniciales por revisar. No hay cambios al código original en este paquete.
