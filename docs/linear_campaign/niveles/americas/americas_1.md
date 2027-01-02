# 22 · Calzadas del lago
**Distrito:** Ciudad lacustre mexica ficticia
**Hito:** Templo escalonado ficticio junto a calzadas
**Duración objetivo:** 12–20 min (estimación de diseño).
## Paisaje, arquitectura y ruta
Calzadas, canales, barrios de casas y patios, mercados, puentes y templos escalonados ficticios; refugios humanos retroindustriales.

Ruta lineal dirigida: Refugio insular → Mercado lacustre → Calzada norte → Patio del agua → Torre de comunicación → Plaza insular.
1. **Refugio insular** — entrada; puerta: alcanzar salida local · checkpoint
2. **Mercado lacustre** — avance; puerta: alcanzar salida local
3. **Calzada norte** — avance; puerta: alcanzar salida local; hitos: o01
4. **Patio del agua** — subjefe; puerta: vencer subjefe · checkpoint
5. **Torre de comunicación** — objetivo local; puerta: cumplir hitos locales; hitos: o02
6. **Plaza insular** — extracción; puerta: vencer subjefe + todos los hitos
## Misión
- Obligatorio: Restablecer comunicaciones y escoltar convoy por dos tramos protegidos de calzada.
- Vencer a Ahuízotl; alcanzar la salida habilitada.
- Opcional: Recoger carta de rutas de una vivienda. Microdesvío desde el segundo tramo al objetivo opcional y regreso al mismo tramo; nunca evita una puerta obligatoria.
- Patrullas disponibles: Guardia lacustre (flanqueo), Bestia espinosa (frontal), Murciélago de cenote (aéreo), Sierpe de andén (control). Seleccionar por espacio; no llenar todos los tramos.
## Encuentros
### Subjefe: Ahuízotl
- Orgánico, no meca: bestia acuática de hocico canino, cola prensil con mano, pelaje oscuro.
- Mecánica canónica: agarra desde borde de agua; evitar zonas señaladas.
- Señal anticipada legible, ventana de castigo y salida desbloqueada por victoria; checkpoint antes. No repetir como otro subjefe.

No aparece ningún soberano en este nivel.

## Destrucción
Empalizadas y viviendas evacuadas se rompen; puentes críticos quedan protegidos. Aplicar D0–D3 según manual. No bloquear ruta principal ni objetivos obligatorios. Activar colisiones, navegación y checkpoints con cada estado.
## Narrativa
Cuauhtémoc: «Lo primero es devolver a la gente su ruta».
Las comunidades aisladas se vuelven a comunicar.
## Arte y producción
- Lámina regional: `conceptos/campana_lineal/americas.png`, panel 1 desde arriba; la lámina es referencia, no plano técnico.
- Prompt en `prompts/paisajes/americas_1.md`; kit regional en `kits/americas.md`.
- Construir primero blockout, verificar la cámara y escala real de David, luego modular y texturizar. Preparar colisión, zona de navegación y punto seguro para cada tramo.
- Validar objetivo, desvío opcional, checkpoint de subjefe, destrucción y transición a `americas_2`.

## Hitos de misión implementables
- o01 · b03 · Reconectar comunicaciones
- o02 · b05 · Escoltar convoy por dos tramos

La puerta del tramo exige los hitos vinculados y, si corresponde, la derrota del encuentro. El nivel concluye después de todos los hitos y la salida.

## Croquis de flujo (blockout, no a escala)
```text
[b01] Refugio insular [CP]
  ↓
[b02] Mercado lacustre
  ├── DESVÍO OPCIONAL → regreso al tramo
  ↓
[b03] Calzada norte
  ↓
[b04] Patio del agua [CP]
  ↓
[b05] Torre de comunicación
  ↓
[b06] Plaza insular
  ↓ SALIDA HABILITADA
```
