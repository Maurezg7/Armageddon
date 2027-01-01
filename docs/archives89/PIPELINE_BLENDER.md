# Pipeline Blender — especificación operativa

## Herramientas y archivos
Detectá `blender --version` y verificá la API de esa versión. Preferí comandos locales reproducibles; ejemplo de invocación (crear el script primero):

```bash
blender --background --factory-startup --python tools/blender/build_asset.py -- --asset david --out production/blender
```

No asumir que existe el script, Blender o GPU. Crear scripts parametrizables por ID, operaciones deterministas, errores explícitos y sin escribir fuera de la carpeta de destino autorizada. No instalar paquetes sin revisión. Las rutas son propuestas, adaptar al repo.

## Paquete por asset
- Fuente editable: `production/blender/models/<category>/<id>.blend` (colecciones BODY, RIG, EQUIPMENT, LOD, COLLISION, REFERENCES).
- Export: `art/models/<category>/<id>.glb` (ajustar a nomenclatura existente).
- Renders: frontal, lateral, posterior, 3/4; esquema de movimiento y escala; cámara/luz neutral; no usar cuatro imágenes inconsistentes como turnaround.
- Registro: fuente, licencia, ID de ficha, escala, polígonos por LOD, texturas, clips, colisiones, importación y evidencias de prueba.

## Etapas
1. Leer prompt correspondiente y concepto visual; fijar proporciones y junta/órgano. Verificar referencias culturales; separar observación histórica de adaptación.
2. Blockout con escala métrica; comprobar silueta a distancia de gameplay. Mecha: cockpit, actuadores, articulación física y acceso de mantenimiento. Criatura: musculatura y anatomía, no piezas mecánicas; rig específico por especie.
3. Hard-surface mediante bevel/boolean cuando corresponda, escultura orgánica y retopología. Revisar normales, intersecciones, n-gons problemáticos, deformación articular y topología. No entregar primitivas ensambladas como acabado final.
4. UVs y materiales: albedo, roughness, normal/metallic cuando sirva; atlas por familia con variaciones controladas. No hornear sombras ilustradas en albedo. Paleta del documento de dirección. Cristal CRT sólo humanos.
5. Rig estándar humanoide para mechas con piezas rígidas asignadas a huesos y pivotes; cilindros/links de hidráulica con restricciones o animación horneada. Para orgánicos, pesos limpios, límites y huesos auxiliares por alas/colas/extremidades; prueba de pose extrema.
6. Animaciones: Idle, Walk, Run, Attack, Hit, Death; mecas Jump, Dash, Land, SwapOut/In, habilidad/ejecución específica. Jefes: telegraph, attack, recovery, transition por fase. Configurar FPS de animación y exportar clips horneados cuando sean compatibles. No modificar root motion sin coordinar contrato Godot.
7. LOD0 inicial: MECA 12–25k tri; jefe 25–45k; tropa 3–8k; escenarios 300–2000 por pieza. LOD1 ~50%, LOD2 ~20%, sujetos a lectura visual y perfilado. Texturas 1K–2K típicas. Evitar tornillos y cables diminutos como draw calls separados. Las cifras son presupuestos preliminares, no mediciones.
8. Exportar glTF binario tras comprobar unidades (1m), orientación y origen; aplicar transformaciones con cuidado de rigs y no alterar pose de reposo. Validar frente del asset en Godot (-Z según contrato local) mediante fixture de orientación, no confiar en intuición de ejes. Exportar sólo objetos/colecciones aprobadas, sin luces/cámaras de revisión.
9. Importar en escena de prueba, medir bounds, tamaño de esqueleto, número de clips, materiales, orientación, sombreado y contactos. Evaluar los cuatro renders y al menos locomoción/ataque en juego con escala real. No aceptar malla sin revisión de anatomía ni deformaciones.
10. Versionar fuente y GLB; configurar Git LFS para archivos binarios sólo si el repo lo autoriza y tiene soporte. Documentar dependencias externas, permisos y licencias.

## Escenarios
Crear blockout navegable primero; módulos ajustados a grilla definida tras medir el Player. Separar malla de render y proxy de colisión. Usar reutilización modular dentro de un reino sin clonar toda la arena, y rutas de entrada/intermedio/checkpoint/salida. Medir legibilidad de telegrafiados, navegación, rutas alternativas y escala de jefes. Confirmar arte antes de sustituir el mapa actual.

## Gate piloto David
Aprobar silueta, escala de 2.40 m propuesta, honda/espada, articulaciones, visores, paleta, deformación y vistas. Modelo fuente y GLB editables; escena fixture; importación y pruebas Godot; mallas anteriores preservadas. Si no existe Blender, el gate permanece bloqueado. No marcar un diseño 2D como modelado.

## Acabado de los modelos de Historia

La revisión de enero usa [surface_finish.py](../../tools/blender/surface_finish.py) en ambos exportadores. La armadura conserva los pliegues de las placas y bisela las aristas largas. Las criaturas usan secciones adaptadas al radio de la anatomía. Los generadores proyectan UV por eje en la pose de reposo y hornean oclusión corta en el color del vértice mediante siete rayos. Los visores conservan su emisión. El GLB lleva el rig, la malla de detalle alto, las UV, los colores y las acciones.

[FieldMaterials](../../actors/models/field_materials.gd) combina las texturas con los colores del GLB al mostrarlo en Godot. Abrir la fuente de Blender por separado permite inspeccionar la geometría y los pigmentos, sin la iluminación ni el acabado final del motor. Las versiones LOD de las armaduras en Blender son copias para evaluación. El importador de Godot genera sus propias reducciones para el juego.

Los mapas originales se crean con Python 3, NumPy, SciPy y Pillow. No hace falta regenerarlos para jugar. Los ocho archivos de 768 × 768 se comparten entre los modelos y los escenarios. En los mapas de piedra, acero y madera, R y G codifican la pendiente, B el desgaste y A la rugosidad. Conservar los niveles de mipmap y evitar la corrección del borde alfa.

Desde la raíz del proyecto, en una copia de trabajo, estos comandos regeneran las superficies, un MECA y los adversarios de un reino. Reemplazan los recursos correspondientes. La última orden necesita una sesión gráfica y actualiza los 24 retratos.

```bash
python3 tools/surface_maps.py
blender -b --factory-startup --python-exit-code 1 -P tools/blender/david.py -- --asset david --skip-render --review /tmp/armageddon-david
blender -b --factory-startup --python-exit-code 1 -P tools/nephilim.py -- neo_babylon
python3 tools/verify_archives89.py --write
godot --headless --path . --import
godot --path . --disable-vsync --script res://tools/render_portraits.gd
```

Volvé a importar en Godot después de cambiar los retratos. Los presupuestos iniciales del paso 7 quedaron superados en esta versión. Consultá el [recuento de cada GLB](REGISTRO_ASSETS.md) y las [mediciones de Historia](PRODUCTION_STATUS.md) antes de aumentar la densidad o el número de personajes simultáneos.
