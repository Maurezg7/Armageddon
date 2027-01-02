# 05 · Bosque de cedros
**Distrito:** Ciudad de cedros y desfiladeros
**Hito:** Puente monumental entre cedros enormes
**Duración objetivo:** 12–20 min (estimación de diseño).
## Paisaje, arquitectura y ruta
Viviendas de piedra y madera, aserraderos ficticios, puentes de piedra, patios elevados y torres del bosque.

Ruta lineal dirigida: Aldea de madera → Sendero del cedral → Pasarela del barranco → Patio de aserradero → Puente de piedra → Santuario de paso.
1. **Aldea de madera** — entrada; puerta: alcanzar salida local · checkpoint
2. **Sendero del cedral** — avance; puerta: alcanzar salida local
3. **Pasarela del barranco** — avance; puerta: alcanzar salida local; hitos: o01
4. **Patio de aserradero** — subjefe; puerta: vencer subjefe · checkpoint
5. **Puente de piedra** — objetivo local; puerta: cumplir hitos locales; hitos: o02
6. **Santuario de paso** — extracción; puerta: vencer subjefe + todos los hitos
## Misión
- Obligatorio: Rescatar exploradores y habilitar el puente de evacuación tras romper su bloqueo.
- Vencer a Humbaba; alcanzar la salida habilitada.
- Opcional: Guardar carta de ruta de un depósito. Microdesvío desde el segundo tramo al objetivo opcional y regreso al mismo tramo; nunca evita una puerta obligatoria.
- Patrullas disponibles: Guardia de arcilla (frontal), Escorpión de estepa (control), Alado del vendaval (aéreo), Acechador del cedro (emboscada). Seleccionar por espacio; no llenar todos los tramos.
## Encuentros
### Subjefe: Humbaba
- Orgánico, no meca: rostro leonino de surcos, pelo enroscado, torso gigantesco, piel áspera.
- Mecánica canónica: pisotón y agarre; esperar pausa pronunciada.
- Señal anticipada legible, ventana de castigo y salida desbloqueada por victoria; checkpoint antes. No repetir como otro subjefe.

No aparece ningún soberano en este nivel.

## Destrucción
Troncos y pasarelas secundarias colapsan con aviso; ruta peatonal segura permanece. Aplicar D0–D3 según manual. No bloquear ruta principal ni objetivos obligatorios. Activar colisiones, navegación y checkpoints con cada estado.
## Narrativa
Gilgamesh: «Los caminos dejaron de pertenecer a la gente».
Las anclas no están aisladas: el puente de señales conecta territorios.
## Arte y producción
- Lámina regional: `conceptos/campana_lineal/mesopotamia.png`, panel 2 desde arriba; la lámina es referencia, no plano técnico.
- Prompt en `prompts/paisajes/mesopotamia_2.md`; kit regional en `kits/mesopotamia.md`.
- Construir primero blockout, verificar la cámara y escala real de David, luego modular y texturizar. Preparar colisión, zona de navegación y punto seguro para cada tramo.
- Validar objetivo, desvío opcional, checkpoint de subjefe, destrucción y transición a `mesopotamia_3`.

## Hitos de misión implementables
- o01 · b03 · Rescatar exploradores
- o02 · b05 · Habilitar puente

La puerta del tramo exige los hitos vinculados y, si corresponde, la derrota del encuentro. El nivel concluye después de todos los hitos y la salida.

## Croquis de flujo (blockout, no a escala)
```text
[b01] Aldea de madera [CP]
  ↓
[b02] Sendero del cedral
  ├── DESVÍO OPCIONAL → regreso al tramo
  ↓
[b03] Pasarela del barranco
  ↓
[b04] Patio de aserradero [CP]
  ↓
[b05] Puente de piedra
  ↓
[b06] Santuario de paso
  ↓ SALIDA HABILITADA
```
