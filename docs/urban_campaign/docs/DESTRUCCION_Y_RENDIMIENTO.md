# Destrucción táctica y rendimiento
Sensación de destrucción a gran escala sin simular estructuralmente toda ciudad. Copia actual GL Compatibility, captura histórica mostraba 3 FPS en esa ejecución concreta: investigar causa antes de añadir geometría.

| Clase | Ejemplos | Comportamiento |
|---|---|---|
| D0 protegido | suelo crítico, refugio ocupado, ancla, hito esencial | no destrucción libre, VFX controlado |
| D1 utilería | cajas, carros, faroles, vallas | 1–2 estados, fragmentos breves; swap de malla |
| D2 fachada/obstáculo | muros, puertas, casas evacuadas, columnas decorativas | intacto/dañado/colapsado, proxy collider por estado; atajo |
| D3 colapso dirigido | puente secundario, bloque entero, torre ficticia, pórtico | evento/ataque válido, avisos, malla de ruina, nueva ruta |

Muchos D1 y D2, D3 en momentos destacados. Algunos edificios enteros colapsan. No simular cada ladrillo ni derrumbes aleatorios que bloqueen objetivo.

## Implementación
- DestructibleProfile Resource: id, clase, hp, daño permitido, malla/collider por estado, VFX, ruta, flag protegido/mission critical. Valores iniciales sujetos a balance.
- DestructibleComponent: deduplicar daño por hit, transición idempotente intact→damaged→collapsed, señales de ruta una vez, set_deferred para cambios físicos. Guardar estado por ID en checkpoint. Daño ambiental explícito en perfil de ataque.
- Blender: mallas intacta, dañada y ruina; UV atlas, proxy colisión, 4–12 fragmentos grandes orientativos. D3 animación horneada o swaps/VFX. No un rigid body por ladrillo.
- Presupuesto inicial 24–48 fragmentos dinámicos globales, 8–16 por evento, TTL 2–5 s; ajustar según medición. Fragmentos cosméticos sin colisión, pool de polvo, sleep, restos estáticos simplificados. No luces por partícula.
- Colisión: proxies simples estáticos, no cóncava dinámica. Dejar decoración sin colisión individual.
- Navegación: segmentos horneados y conexiones predefinidas (NavigationLink3D o grafo equivalente); activar atajo por evento. No rebake completo por cada golpe. NavigationObstacle3D no garantiza cambio de ruta; verificar. Rutas anchas/específicas para gigantes por anatomía. Mantener ruta de respaldo y respawn seguro.
- Evitar destrucción de civiles como recompensa. Grupos/convoys representados de forma abstracta si hace falta. Protección de refugios y rescates. Avisos de impactos y lectura de coberturas.
- Dividir sectores ~32–64m, cargar activos/adyacentes, persistir estado y pausar enemigos lejanos. MultiMesh decoración por zona/material; estados por objeto destructible. LOD/HLOD, límites de sombras, luces, partículas, audio, cuerpos y agentes. Cipactli: inclinación por estados limitados, no ciudad física completa.

Medir FPS/frametime CPU/GPU, draw calls, triángulos, memoria, cuerpos y agentes activos en misma GPU/escena/resolución, intacto vs destruido. Headless no mide GPU. Objetivo 60 FPS en hardware acordado, no resultado demostrado. Piloto: 1 D2, 1 D3, 8–12 enemigos activos iniciales y un boss; aumentar solo tras perfilado. Mantener director de enemigos.
