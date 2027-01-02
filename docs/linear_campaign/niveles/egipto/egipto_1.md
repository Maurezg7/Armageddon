# 07 · Canales tomados
**Distrito:** Ciudad de canales y muelles
**Hito:** Obelisco del delta y esclusas de piedra
**Duración objetivo:** 12–20 min (estimación de diseño).
## Paisaje, arquitectura y ruta
Casas de ladrillo, muelles, puentes bajos, talleres, plazas de mercado, obeliscos ficticios y depósitos de agua.

Ruta lineal dirigida: Muelles de carga → Canal inferior → Barrio de viviendas → Patio de esclusas → Depósito de agua → Embarcadero.
1. **Muelles de carga** — entrada; puerta: alcanzar salida local · checkpoint
2. **Canal inferior** — avance; puerta: alcanzar salida local
3. **Barrio de viviendas** — avance; puerta: alcanzar salida local; hitos: o01
4. **Patio de esclusas** — subjefe; puerta: vencer subjefe · checkpoint
5. **Depósito de agua** — objetivo local; puerta: cumplir hitos locales; hitos: o02
6. **Embarcadero** — extracción; puerta: vencer subjefe + todos los hitos
## Misión
- Obligatorio: Reactivar dos esclusas y liberar convoy; abrir cauce por etapas.
- Vencer a Ammit; alcanzar la salida habilitada.
- Opcional: Recoger suministros antes de elevar el agua. Microdesvío desde el segundo tramo al objetivo opcional y regreso al mismo tramo; nunca evita una puerta obligatoria.
- Patrullas disponibles: Cazador de dunas (flanqueo), Colmillo del delta (frontal), Guardia del eclipse (defensa), Serpiente de arena (emboscada). Seleccionar por espacio; no llenar todos los tramos.
## Encuentros
### Subjefe: Ammit
- Orgánico, no meca: cabeza de cocodrilo, tren delantero de león y posterior de hipopótamo.
- Mecánica canónica: mordida y embestida; esquivar a los costados.
- Señal anticipada legible, ventana de castigo y salida desbloqueada por victoria; checkpoint antes. No repetir como otro subjefe.

No aparece ningún soberano en este nivel.

## Destrucción
Puertas de almacén y diques pequeños tienen estados predefinidos; apertura crea camino, no inundación global por física. Aplicar D0–D3 según manual. No bloquear ruta principal ni objetivos obligatorios. Activar colisiones, navegación y checkpoints con cada estado.
## Narrativa
Ramsés: «No avanzamos hasta que vuelva el agua».
El agua vuelve a circular; una marca de eclipse aparece en el equipo de telemetría.
## Arte y producción
- Lámina regional: `conceptos/campana_lineal/egipto.png`, panel 1 desde arriba; la lámina es referencia, no plano técnico.
- Prompt en `prompts/paisajes/egipto_1.md`; kit regional en `kits/egipto.md`.
- Construir primero blockout, verificar la cámara y escala real de David, luego modular y texturizar. Preparar colisión, zona de navegación y punto seguro para cada tramo.
- Validar objetivo, desvío opcional, checkpoint de subjefe, destrucción y transición a `egipto_2`.

## Hitos de misión implementables
- o01 · b03 · Liberar convoy
- o02 · b05 · Activar esclusas (2) en orden

La puerta del tramo exige los hitos vinculados y, si corresponde, la derrota del encuentro. El nivel concluye después de todos los hitos y la salida.

## Croquis de flujo (blockout, no a escala)
```text
[b01] Muelles de carga [CP]
  ↓
[b02] Canal inferior
  ├── DESVÍO OPCIONAL → regreso al tramo
  ↓
[b03] Barrio de viviendas
  ↓
[b04] Patio de esclusas [CP]
  ↓
[b05] Depósito de agua
  ↓
[b06] Embarcadero
  ↓ SALIDA HABILITADA
```
