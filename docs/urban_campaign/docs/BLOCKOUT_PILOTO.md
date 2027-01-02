# Blockout piloto — Neo-Babylon 02: Murallas de Gat

**Diseño orientativo, no escena existente.** Godot Y arriba, Z negativo norte; coordenadas XZ en metros, origen en centro del distrito. Extensión inicial X ±80, Z ±90. Verificar escala collider de Player, altura de cámara, alcance dash y huella de enemigos antes de congelar. No usar cubos vacíos como arte final; blockout de rutas primero.

## Nodos y flujo
| Nodo | X,Z | Huella inicial | Uso |
|---|---|---|---|
| A entrada segura | 0,75 | 20×16 | spawn y briefing de radio |
| B mercado | 0,40 | 32×24 | manzanas, puestos, calle lateral |
| C fortín oeste | -48,10 | 28×28 | puesto 1, Sihón en patio |
| D fortín este | 48,10 | 28×28 | puesto 2, azotea accesible por rampa |
| E canal y bastión | 0,-25 | 36×24 | puesto 3, Anac, puente |
| F puerta monumental | 0,-70 | 32×24 | objetivo final, salida |
| R refugio lateral | -52,53 | 15×12 | rescate opcional, protegido |
| T tejados | 35,36 | ruta elevada Y≈4–6 | atajo de Mercado al este |
| K checkpoint | 0,-4 o zona segura próxima | 8×8 | se activa al liberar dos puestos |

Grafo bidireccional inicial: A–B; B–C; B–D (por calle), B–T–D; C–E; D–E; B–R; E–F bloqueado por prerrequisitos (tres puestos liberados y Sihón/Anac vencidos). Un D2 rompe una arcada entre B y D, abre conexión rápida B–D; un D3 colapsa una fachada de calle secundaria (evento avisado) dejando una ruta de ruina, sin eliminar conexiones críticas. El jugador puede empezar por C o D; E también requiere un puente transitable. No poner gigantes en viviendas estrechas.

## Blockout visual (N arriba)
```text
                 [F PUERTA / SALIDA]
                         |
                  [E CANAL + ANAC]
                   /             \
         [C FORTIN OESTE]      [D FORTIN ESTE]
            SIHON   \           /    |
                     [B MERCADO]---[T TEJADOS]
                      /      |
                [R REFUGIO] [A ENTRADA]
```
Escala y conexiones ilustrativas, no plano real ni réplica de juego. Fortines tienen acceso lateral y patio; mercado con 4–6 fachadas/juego de esquinas, 2 viviendas/talleres con interiores seleccionados. Calle principal libre 12–16 m, laterales 5–8 m, rampas con holgura de collider y esquinas/cámara probadas.

## Objetivos
- Inicial: recuperá puestos 0/3. Puesto oeste, este y bastión. Una activación requiere tomar control local (enemigo cercano neutralizado o interrupción clara) y acción InputMap aprobada.
- Sihón y Anac son las dos amenazas del nivel; no se crea un soberano extra ni se despliega Goliat jugable antes de la Plaza del desafío. Mostrar amenaza de fondo si aporta narrativa.
- Al completar 2 puestos activar checkpoint K. Posición válida y despejada; guardar objetivos, estados de rutas y colapsos.
- Al completar tres puestos y ambos subjefes, abrir puerta y llegar a salida. No exigir matar a todos los enemigos restantes.
- Opcional: recuperar transmisión/refugio. Registro de radio: enemigo caído deja señal al subsuelo; revela ancla.
- Derrota: restaurar checkpoint seguro sin duplicar ítems, enemigos ni señales, no bloquear salida. Sin timer obligatorio.
- Validar C→D→E y D→C→E; con y sin destruir arco; guardar/cargar después de D3; completar con David solo.

## Gate artista/engine
Construir rectángulos y proxies primero → test movilidad/cámara → objetivos y checkpoint → D2/D3 → kit Blender y arte → perf. Mantener modo antiguo Supervivencia separado. No marcar “completado” solo por screenshot.
