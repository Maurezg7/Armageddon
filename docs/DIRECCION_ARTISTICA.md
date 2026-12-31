# Dirección de arte — Tecnoarqueología sacra

## Identidad
No es una fantasía medieval con robots pegados. Las civilizaciones conservan máquinas antiguas que fueron reinterpretadas como arquitectura y ceremonia. La tecnología humana se construye con módulos rectos y juntas visibles; las máquinas custodias imitan anatomía fósil, raíces, presión mineral y espinas. Todo debe parecer fabricable o excavable.

**Materiales:** cerámica de hueso #DBD4BD, hierro ennegrecido #1A1612, latón envejecido #B8862E, terracota #A31D10, basalto #28272E. Color de señal por capítulo; la emisión nunca cubre más del 10% de una silueta. El rojo brillante es advertencia de daño, no iluminación ambiente constante. El piso no debe competir con el telegrafiado.

**Luz:** lectura por tres planos (jugador claro, amenazas con contraluz, horizonte desaturado). Contraste de valor, no solo color. PBR estilizado, formas gruesas, detalle selectivo en armas, articulaciones y emblemas. Nada de hiperrealismo que exceda presupuesto. Cámara baja, cielo monumental, niebla que separe planos. El HUD se inspira en grabados de placas industriales: marfil, carbón y oro viejo, texto grande.

**Silueta:** protagonista cabeza pequeña de visor estrecho, placas trapezoidales y escudo leonino en pecho; enemigos comunes asimetría, cabeza hundida, antebrazos largos y material mineral; jefe ocupa una masa dominante y muestra un núcleo identificable. No copiar robots ni monstruos de franquicias existentes. Evitar halos flotantes; los símbolos se incrustan en metal.

## Referencias visuales originales
- `art/concepts/frentes.png`: grilla 3×3, orden izquierda a derecha y arriba abajo: los capítulos 1–9. Es producción conceptual, no captura de mallas implementadas.
- `art/concepts/mecas.png`: grilla 4×3, orden de 1–12 según PERSONAJES.md.
- `art/concepts/guardianes.png`: orden de los nueve jefes. Concepto visual, no geometría final.

## Criterio de composición por capítulo
| Capítulo | Landmark reconocible | Paleta y luz | Set modular | Interacción final prevista |
|---|---|---|---|---|
| Neo-Babylon | torre escalonada de siete niveles | carbón, oro, cielo carmesí | zigurats, canales, dinteles y bajorrelieves | cobertura y paredes para rebote |
| Mesopotamia | arco alado derruido en tormenta | ocre, bronce, gris tormenta | estelas, terrazas, piezas aladas | viento telegráfico, refugios |
| Egipto | obeliscos frente a eclipse | arena, turquesa y negro | obeliscos de 3 alturas, puertas trapezoides | islas de suelo firme, arena lenta |
| Grecia | cabeza de autómata caída, volcán remoto | mármol, cobre, naranja | capiteles destruidos, canales de fundición | verticalidad, puntos débiles |
| Norte | hielo negro, presa y lava | azul glacial, acero, naranja | fracturas, bloques y arcos | suelo térmico intermitente |
| Japón | puertas de hierro y bosque brumoso | pino oscuro, ceniza, rojo apagado | puertas, faroles, troncos | visibilidad reducida, rutas señalizadas |
| India | enorme represa bajo monzón | verde azulado, piedra húmeda | contrafuertes, compuertas, canales | crecidas periódicas con aviso |
| Américas | terrazas sobre criatura petrificada | obsidiana, tierra, cobre | muros escalonados, dientes, vetas | cambios de inclinación anunciados |
| Hermón | reactor entre raíces fósiles y nieve | azul acero, marfil, ámbar | agujas minerales, arcos y conductos | sincronización de 12 estaciones |

Los landmarks y paletas de la tabla tienen una traducción procedural en `CampaignScenery`; ocho zonas de peligro simplificadas y telegráficas están implementadas vía HazardData, pero las interacciones físicas complejas y geometría de recorrido son especificaciones de producción.

## Pipeline 3D
1. Ilustración del personaje → hoja ortográfica frente, costado, espalda (mismo cuerpo y arma; luz neutra, A-pose).
2. Bloqueo de proporciones en Blender. Alternativa de malla base: TRELLIS.2 o servicio autorizado con licencia comercial comprobada. Una imagen 2D no es una malla.
3. Retopología; separar placas del esqueleto en piezas rígidas, corregir intersecciones, aplicar transforms; UV y mapas PBR. Materiales compartidos y atlas por facción.
4. Armature común humanoide; pivotes correctos, ejes locales, manos y pies. No animar el cuerpo de colisión; solo Visual. Animaciones exportadas: idle, run, jump, fall, dash, light_1/2/3, heavy, lance, execute, hurt, dead; jefe idle, walk, anticipation, strike, recovery, phased, dead. AnimationPlayer/AnimationTree con eventos visuales, las ventanas de hitbox siguen siendo autoritativas en Resources.
5. GLB 2.0 importado en Godot. 1 unidad = 1 m; origen en pies, frente -Z; revisión de materiales, normal maps, tangentes, huesos, movimiento de raíz. No root motion inicialmente. Reemplazar visual sin tocar StateMachine.
6. LOD y profiling. 100 enemigos en objetivo GPU real, 3 tiers de calidad; sombras solo cercanas, partículas y luces acotadas.
7. Revisar con iluminación real de cada capítulo, daltonismo, silueta a distancia, hitbox, escala, textura, presupuesto y licencia. Guardar GLB, fuente .blend, referencia y registro de origen.

| Asset | Altura | Triángulos LOD0 | LOD1 / LOD2 | Materiales | Textura |
|---|---:|---:|---:|---:|---|
| MECA jugable | 2,4m | 15k | 7k / 2k | 2 | 2048 |
| Soldado / Oni | 1,9m | 3k | 1.2k / 400 | 1 | 512 |
| Élite Humbaba | 4,2m | 12k | 5k / 1.5k | 2 | 1024 |
| Guardián | 6,2m base | 20k | 8k / 3k | 2 | 2048 |
| Pieza entorno | modular | 300–2k | según medida | 1 | atlas 1024 |

**Presupuestos objetivo, no perfilado:** el motor actual mantiene GL Compatibility, no activar efectos de Forward+ por defecto. La captura proporcionada tiene 3 FPS: investigar hardware, draw calls y sombras antes de multiplicar complejidad.

## Prompt para cada asset
```
Original ARMAGEDDON sacred technoarchaeology game design. [SUBJECT FROM CHARACTER / LEVEL SHEET].
Production orthographic model sheet: consistent front, side and back, neutral A-pose, all parts visible,
flat studio lighting, plain gray background, separate weapon, strict silhouette. Bone ceramic,
oxidized bronze, basalt, limited emissive accents; broad matte low-poly-friendly faceted surfaces;
modular armor with mechanical joints, no text, no trademarks, no existing franchise.
```
Para entornos: reemplazar A-pose por vista aérea de layout + vista del jugador + kit modular aislado, mostrar rutas anchas, coberturas, claro de combate y horizonte.
