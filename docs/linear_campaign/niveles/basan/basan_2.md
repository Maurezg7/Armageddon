# 26 · Las puertas de Basán
**Distrito:** Ciudad amurallada y puertas de Basán
**Hito:** Torres de Basán y monumental puerta de roca
**Duración objetivo:** 12–20 min (estimación de diseño).
## Paisaje, arquitectura y ruta
Manzanas de viviendas fortificadas, patios, pasajes, torres monumentales y gran puerta; horizonte de Hermón.

Ruta lineal dirigida: Puerta exterior → Patio de escudos vacío → Bastiones de Sesai → Galería de guardia → Torre del paso → Puerta interior.
1. **Puerta exterior** — entrada; puerta: alcanzar salida local · checkpoint
2. **Patio de escudos vacío** — avance; puerta: alcanzar salida local; hitos: o01
3. **Bastiones de Sesai** — subjefe; puerta: vencer subjefe · checkpoint
4. **Galería de guardia** — avance; puerta: alcanzar salida local; hitos: o02
5. **Torre del paso** — objetivo local; puerta: cumplir hitos locales; hitos: o03
6. **Puerta interior** — extracción; puerta: vencer subjefe + todos los hitos
## Misión
- Obligatorio: Asegurar tres posiciones de avance y abrir el acceso al trono.
- Vencer a Sesai; alcanzar la salida habilitada.
- Opcional: Recuperar informe de los bastiones. Microdesvío desde el segundo tramo al objetivo opcional y regreso al mismo tramo; nunca evita una puerta obligatoria.
- Patrullas disponibles: Guardia refaíta (frontal), Custodio del ancla (soporte), Bestia de Argob (ruptura), Remanente (hostigamiento). Seleccionar por espacio; no llenar todos los tramos.
## Encuentros
### Subjefe: Sesai
- Orgánico, no meca: gigante alto y delgado, piel pálida, gran arco antiguo.
- Mecánica canónica: disparos telegrafiados; usar columnas.
- Señal anticipada legible, ventana de castigo y salida desbloqueada por victoria; checkpoint antes. No repetir como otro subjefe.

No aparece ningún soberano en este nivel.

## Destrucción
Balcones vacíos y puertas se destruyen; muros de paso controlados; ruta principal siempre recuperable. Aplicar D0–D3 según manual. No bloquear ruta principal ni objetivos obligatorios. Activar colisiones, navegación y checkpoints con cada estado.
## Narrativa
Og: «Yo os vi cuando aún no podíais levantar una piedra».
La voz de Og llega por la red de anclas; el centro está detrás de la puerta.
## Arte y producción
- Lámina regional: `conceptos/campana_lineal/basan.png`, panel 2 desde arriba; la lámina es referencia, no plano técnico.
- Prompt en `prompts/paisajes/basan_2.md`; kit regional en `kits/basan.md`.
- Construir primero blockout, verificar la cámara y escala real de David, luego modular y texturizar. Preparar colisión, zona de navegación y punto seguro para cada tramo.
- Validar objetivo, desvío opcional, checkpoint de subjefe, destrucción y transición a `basan_3`.

## Hitos de misión implementables
- o01 · b02 · Asegurar posición 1
- o02 · b04 · Asegurar posición 2
- o03 · b05 · Asegurar posición 3

La puerta del tramo exige los hitos vinculados y, si corresponde, la derrota del encuentro. El nivel concluye después de todos los hitos y la salida.

## Croquis de flujo (blockout, no a escala)
```text
[b01] Puerta exterior [CP]
  ↓
[b02] Patio de escudos vacío
  ├── DESVÍO OPCIONAL → regreso al tramo
  ↓
[b03] Bastiones de Sesai [CP]
  ↓
[b04] Galería de guardia
  ↓
[b05] Torre del paso
  ↓
[b06] Puerta interior
  ↓ SALIDA HABILITADA
```
