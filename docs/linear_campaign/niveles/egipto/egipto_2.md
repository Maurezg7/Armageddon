# 08 · Necrópolis del eclipse
**Distrito:** Ciudad funeraria ficticia del eclipse
**Hito:** Pilonos y obeliscos de ciudad funeraria ficticia
**Duración objetivo:** 12–20 min (estimación de diseño).
## Paisaje, arquitectura y ruta
Barrio de artesanos, calles de piedra, plazas de obeliscos, pórticos, recintos funerarios inventados y bancos de arena.

Ruta lineal dirigida: Mercado exterior → Calle de escultores → Plaza de obeliscos → Galería de la Esfinge → Recinto de sombra → Salida iluminada.
1. **Mercado exterior** — entrada; puerta: alcanzar salida local · checkpoint
2. **Calle de escultores** — avance; puerta: alcanzar salida local
3. **Plaza de obeliscos** — avance; puerta: alcanzar salida local; hitos: o01
4. **Galería de la Esfinge** — subjefe; puerta: vencer subjefe · checkpoint
5. **Recinto de sombra** — objetivo local; puerta: cumplir hitos locales; hitos: o02
6. **Salida iluminada** — extracción; puerta: vencer subjefe + todos los hitos
## Misión
- Obligatorio: Abrir dos pasos sellados y recopilar señales temporales de eclipse.
- Vencer a Esfinge; alcanzar la salida habilitada.
- Opcional: Rescatar un archivo en la calle de escultores. Microdesvío desde el segundo tramo al objetivo opcional y regreso al mismo tramo; nunca evita una puerta obligatoria.
- Patrullas disponibles: Cazador de dunas (flanqueo), Colmillo del delta (frontal), Guardia del eclipse (defensa), Serpiente de arena (emboscada). Seleccionar por espacio; no llenar todos los tramos.
## Encuentros
### Subjefe: Esfinge
- Orgánico, no meca: león enorme con rostro humano sereno y tocado de piedra.
- Mecánica canónica: embestida frontal; rodear y romper protección.
- Señal anticipada legible, ventana de castigo y salida desbloqueada por victoria; checkpoint antes. No repetir como otro subjefe.

No aparece ningún soberano en este nivel.

## Destrucción
Bloques de mampostería no monumentales y muros de relleno se rompen; monumentos identificatorios protegidos. Aplicar D0–D3 según manual. No bloquear ruta principal ni objetivos obligatorios. Activar colisiones, navegación y checkpoints con cada estado.
## Narrativa
Control: «La sombra cae en pulsos. Cruzá cuando se retire».
Los pulsos coinciden con los nodos anteriores: el retorno está sincronizado.
## Arte y producción
- Lámina regional: `conceptos/campana_lineal/egipto.png`, panel 2 desde arriba; la lámina es referencia, no plano técnico.
- Prompt en `prompts/paisajes/egipto_2.md`; kit regional en `kits/egipto.md`.
- Construir primero blockout, verificar la cámara y escala real de David, luego modular y texturizar. Preparar colisión, zona de navegación y punto seguro para cada tramo.
- Validar objetivo, desvío opcional, checkpoint de subjefe, destrucción y transición a `egipto_3`.

## Hitos de misión implementables
- o01 · b03 · Abrir pasos (2)
- o02 · b05 · Registrar pulsos de eclipse

La puerta del tramo exige los hitos vinculados y, si corresponde, la derrota del encuentro. El nivel concluye después de todos los hitos y la salida.

## Croquis de flujo (blockout, no a escala)
```text
[b01] Mercado exterior [CP]
  ↓
[b02] Calle de escultores
  ├── DESVÍO OPCIONAL → regreso al tramo
  ↓
[b03] Plaza de obeliscos
  ↓
[b04] Galería de la Esfinge [CP]
  ↓
[b05] Recinto de sombra
  ↓
[b06] Salida iluminada
  ↓ SALIDA HABILITADA
```
