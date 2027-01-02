# 11 · Fragua del laberinto
**Distrito:** Ciudad de talleres sobre la fragua
**Hito:** Forja de piedra y puentes basálticos
**Duración objetivo:** 12–20 min (estimación de diseño).
## Paisaje, arquitectura y ruta
Manzanas de canteras y talleres de mármol, puentes sobre roca volcánica, galerías subterráneas, hornos y plazas.

Ruta lineal dirigida: Cantera → Calle de herreros → Puente sobre magma → Patio de la Hidra → Galería de talleres → Salida volcánica.
1. **Cantera** — entrada; puerta: alcanzar salida local · checkpoint
2. **Calle de herreros** — avance; puerta: alcanzar salida local
3. **Puente sobre magma** — avance; puerta: alcanzar salida local; hitos: o01
4. **Patio de la Hidra** — subjefe; puerta: vencer subjefe · checkpoint
5. **Galería de talleres** — objetivo local; puerta: cumplir hitos locales; hitos: o02
6. **Salida volcánica** — extracción; puerta: vencer subjefe + todos los hitos
## Misión
- Obligatorio: Mantener una ruta de escape y abrir el paso de forja.
- Vencer a Hidra; alcanzar la salida habilitada.
- Opcional: Recuperar una herramienta de enfriamiento. Microdesvío desde el segundo tramo al objetivo opcional y regreso al mismo tramo; nunca evita una puerta obligatoria.
- Patrullas disponibles: Bruto de basalto (frontal), Sátiro del laberinto (flanqueo), Serpiente de magma (zona), Alado de ceniza (aéreo). Seleccionar por espacio; no llenar todos los tramos.
## Encuentros
### Subjefe: Hidra
- Orgánico, no meca: reptil de siete cabezas en esta versión; escamas verdosas y cuello ancho.
- Mecánica canónica: cabezazos por turnos; priorizar cabeza marcada.
- Señal anticipada legible, ventana de castigo y salida desbloqueada por victoria; checkpoint antes. No repetir como otro subjefe.

No aparece ningún soberano en este nivel.

## Destrucción
Puentes secundarios colapsan mediante evento avisado; puertas de talleres rompibles; ruta estable de respaldo. Aplicar D0–D3 según manual. No bloquear ruta principal ni objetivos obligatorios. Activar colisiones, navegación y checkpoints con cada estado.
## Narrativa
Control: «Identifica la abertura; no ataques a ciegas».
Los múltiples focos orgánicos del enemigo obligan a atacar ventanas y no solo fuerza bruta.
## Arte y producción
- Lámina regional: `conceptos/campana_lineal/grecia.png`, panel 2 desde arriba; la lámina es referencia, no plano técnico.
- Prompt en `prompts/paisajes/grecia_2.md`; kit regional en `kits/grecia.md`.
- Construir primero blockout, verificar la cámara y escala real de David, luego modular y texturizar. Preparar colisión, zona de navegación y punto seguro para cada tramo.
- Validar objetivo, desvío opcional, checkpoint de subjefe, destrucción y transición a `grecia_3`.

## Hitos de misión implementables
- o01 · b03 · Validar ruta estable
- o02 · b05 · Abrir paso de la forja

La puerta del tramo exige los hitos vinculados y, si corresponde, la derrota del encuentro. El nivel concluye después de todos los hitos y la salida.

## Croquis de flujo (blockout, no a escala)
```text
[b01] Cantera [CP]
  ↓
[b02] Calle de herreros
  ├── DESVÍO OPCIONAL → regreso al tramo
  ↓
[b03] Puente sobre magma
  ↓
[b04] Patio de la Hidra [CP]
  ↓
[b05] Galería de talleres
  ↓
[b06] Salida volcánica
  ↓ SALIDA HABILITADA
```
