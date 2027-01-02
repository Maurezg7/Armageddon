# 17 · Fortaleza del brazo perdido
**Distrito:** Ciudad castillo del brazo perdido
**Hito:** Castillo amurallado y gran puente de madera
**Duración objetivo:** 12–20 min (estimación de diseño).
## Paisaje, arquitectura y ruta
Comercios y viviendas, muros de castillo, patios, puente sobre garganta y torres, redes orgánicas.

Ruta lineal dirigida: Ciudad baja → Puente de garganta → Patio de Ibaraki → Torre de vigilancia → Galería del vínculo → Puerta del castillo.
1. **Ciudad baja** — entrada; puerta: alcanzar salida local · checkpoint
2. **Puente de garganta** — avance; puerta: alcanzar salida local
3. **Patio de Ibaraki** — subjefe; puerta: vencer subjefe; hitos: o01 · checkpoint
4. **Torre de vigilancia** — avance; puerta: alcanzar salida local
5. **Galería del vínculo** — objetivo local; puerta: cumplir hitos locales; hitos: o02
6. **Puerta del castillo** — extracción; puerta: vencer subjefe + todos los hitos
## Misión
- Obligatorio: Separar a Ibaraki de su vínculo de regeneración y abrir la ciudadela.
- Vencer a Ibaraki-dōji; alcanzar la salida habilitada.
- Opcional: Encontrar registro de regeneración de una torre. Microdesvío desde el segundo tramo al objetivo opcional y regreso al mismo tramo; nunca evita una puerta obligatoria.
- Patrullas disponibles: Aka Oni (fuerza bruta), Ao Oni (duelista rápido), Ki Oni (rompe guardia), Midori Oni (emboscada), Kuro Oni (hostigamiento), Tengu (aéreo). Seleccionar por espacio; no llenar todos los tramos.
## Encuentros
### Subjefe: Ibaraki-dōji
- Orgánico, no meca: oni azul gris alto, brazo asimétrico regenerado biológicamente, cicatrices y brazal manual.
- Mecánica canónica: agarre y finta; esquivar el brazo grande y castigar hombro.
- Señal anticipada legible, ventana de castigo y salida desbloqueada por victoria; checkpoint antes. No repetir como otro subjefe.

No aparece ningún soberano en este nivel.

## Destrucción
Redes y puertas de madera destruidas abren pasos; puente secundario cae con aviso y ruta de muralla permanece. Aplicar D0–D3 según manual. No bloquear ruta principal ni objetivos obligatorios. Activar colisiones, navegación y checkpoints con cada estado.
## Narrativa
Ibaraki: «Lo que me arrancáis, lo recupero».
La regeneración de su extremidad demuestra que el vínculo materializa de nuevo el cuerpo.
## Arte y producción
- Lámina regional: `conceptos/campana_lineal/japon.png`, panel 2 desde arriba; la lámina es referencia, no plano técnico.
- Prompt en `prompts/paisajes/japon_2.md`; kit regional en `kits/japon.md`.
- Construir primero blockout, verificar la cámara y escala real de David, luego modular y texturizar. Preparar colisión, zona de navegación y punto seguro para cada tramo.
- Validar objetivo, desvío opcional, checkpoint de subjefe, destrucción y transición a `japon_3`.

## Hitos de misión implementables
- o01 · b03 · Separar vínculo de Ibaraki durante encuentro
- o02 · b05 · Abrir acceso ciudadela

La puerta del tramo exige los hitos vinculados y, si corresponde, la derrota del encuentro. El nivel concluye después de todos los hitos y la salida.

## Croquis de flujo (blockout, no a escala)
```text
[b01] Ciudad baja [CP]
  ↓
[b02] Puente de garganta
  ├── DESVÍO OPCIONAL → regreso al tramo
  ↓
[b03] Patio de Ibaraki [CP]
  ↓
[b04] Torre de vigilancia
  ↓
[b05] Galería del vínculo
  ↓
[b06] Puerta del castillo
  ↓ SALIDA HABILITADA
```
