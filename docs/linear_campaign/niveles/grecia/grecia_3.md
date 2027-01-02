# 12 · Caldera de Tifón
**Distrito:** Ciudad alta y anfiteatro de Tifón
**Hito:** Anfiteatro ficticio sobre la caldera
**Duración objetivo:** 18–28 min (estimación de diseño).
## Paisaje, arquitectura y ruta
Terrazas, viviendas de piedra, columnas, escalinatas, miradores y anfiteatro ficticio sobre una caldera.

Ruta lineal dirigida: Bastión exterior → Avenida alta → Plaza de la Quimera → Tres refugios de viento → Anfiteatro → Borde de Tifón.
1. **Bastión exterior** — entrada; puerta: alcanzar salida local · checkpoint
2. **Avenida alta** — avance; puerta: alcanzar salida local
3. **Plaza de la Quimera** — subjefe; puerta: vencer subjefe · checkpoint
4. **Tres refugios de viento** — avance; puerta: alcanzar salida local; hitos: o01
5. **Anfiteatro** — objetivo local; puerta: cumplir hitos locales; hitos: o02
6. **Borde de Tifón** — soberano; puerta: vencer soberano + todos los hitos · checkpoint
## Misión
- Obligatorio: Orientar tres refugios, liberar el anfiteatro y cortar el nodo de retorno.
- Vencer a Quimera; vencer a Tifón y activar la salida final del encuentro.
- Opcional: Recoger mapa volcánico de un mirador. Microdesvío desde el segundo tramo al objetivo opcional y regreso al mismo tramo; nunca evita una puerta obligatoria.
- Patrullas disponibles: Bruto de basalto (frontal), Sátiro del laberinto (flanqueo), Serpiente de magma (zona), Alado de ceniza (aéreo). Seleccionar por espacio; no llenar todos los tramos.
## Encuentros
### Subjefe: Quimera
- Orgánico, no meca: león de melena parda, cabeza de cabra sobre espalda, cola serpiente.
- Mecánica canónica: carga y aliento caliente; evitar trayectoria.
- Señal anticipada legible, ventana de castigo y salida desbloqueada por victoria; checkpoint antes. No repetir como otro subjefe.

### Soberano: Tifón
- Silueta/anatomía: torso gigantesco muscular, alas oscuras, dos piernas serpentinas, cabello de tormenta.
- Ataque: onda volcánica, ataques alternados de cola y aullido.
- Ventana de respuesta: usar plataformas elevadas y castigar pecho durante respiración.
- Fases propuestas (ajustar al perfil y animaciones; no cambiar anatomía):
  - Fase 1: lectura de la tormenta en anfiteatro y zona de preparación.
  - Fase 2: Tifón rompe arcadas D2/D3 señaladas, cambiar de refugio entre ataques.
  - Fase 3: zona de lucha estable en caldera; castigar recuperación tras sus ataques y aislar nodo.
- Checkpoint antes del encuentro.

## Destrucción
Ataques de Tifón rompen arcadas exteriores por fase; graderías seguras y salida de emergencia. Aplicar D0–D3 según manual. No bloquear ruta principal ni objetivos obligatorios. Activar colisiones, navegación y checkpoints con cada estado.
## Narrativa
Tifón: «Vuestro hierro no comprende la tormenta».
La derrota de Tifón confirma que el terreno también responde al anclaje.
## Arte y producción
- Lámina regional: `conceptos/campana_lineal/grecia.png`, panel 3 desde arriba; la lámina es referencia, no plano técnico.
- Prompt en `prompts/paisajes/grecia_3.md`; kit regional en `kits/grecia.md`.
- Construir primero blockout, verificar la cámara y escala real de David, luego modular y texturizar. Preparar colisión, zona de navegación y punto seguro para cada tramo.
- Validar objetivo, desvío opcional, checkpoint de subjefe, destrucción y transición a `norte_1`.

## Hitos de misión implementables
- o01 · b04 · Orientar refugios (3)
- o02 · b05 · Aislar nodo volcánico

La puerta del tramo exige los hitos vinculados y, si corresponde, la derrota del encuentro. El nivel concluye después de todos los hitos y la salida.

## Croquis de flujo (blockout, no a escala)
```text
[b01] Bastión exterior [CP]
  ↓
[b02] Avenida alta
  ├── DESVÍO OPCIONAL → regreso al tramo
  ↓
[b03] Plaza de la Quimera [CP]
  ↓
[b04] Tres refugios de viento
  ↓
[b05] Anfiteatro
  ↓
[b06] Borde de Tifón [CP]
  ↓ SALIDA HABILITADA
```
