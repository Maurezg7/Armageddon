# 25 · Meseta de Argob
**Distrito:** Meseta urbana de Argob
**Hito:** Ciudad fortificada de basalto y torres de Argob
**Duración objetivo:** 12–20 min (estimación de diseño).
## Paisaje, arquitectura y ruta
Ciudad-fortaleza de piedra oscura, viviendas fortificadas, patios, torres, murallas y vías de abastecimiento.

Ruta lineal dirigida: Campamento → Barrio exterior → Fortín de escudos → Refugio → Vía de abastecimiento → Meseta alta.
1. **Campamento** — entrada; puerta: alcanzar salida local · checkpoint
2. **Barrio exterior** — avance; puerta: alcanzar salida local
3. **Fortín de escudos** — subjefe; puerta: vencer subjefe; hitos: o01 · checkpoint
4. **Refugio** — avance; puerta: alcanzar salida local
5. **Vía de abastecimiento** — objetivo local; puerta: cumplir hitos locales; hitos: o02
6. **Meseta alta** — extracción; puerta: vencer subjefe + todos los hitos
## Misión
- Obligatorio: Abrir ruta de abastecimiento y poner a salvo dos grupos humanos.
- Vencer a Ahimán; alcanzar la salida habilitada.
- Opcional: Recuperar baliza de refugiados. Microdesvío desde el segundo tramo al objetivo opcional y regreso al mismo tramo; nunca evita una puerta obligatoria.
- Patrullas disponibles: Guardia refaíta (frontal), Custodio del ancla (soporte), Bestia de Argob (ruptura), Remanente (hostigamiento). Seleccionar por espacio; no llenar todos los tramos.
## Encuentros
### Subjefe: Ahimán
- Orgánico, no meca: coloso robusto con escudo de hierro y casco antiguo bajo.
- Mecánica canónica: bloquea paso y golpea frontalmente; flanquear.
- Señal anticipada legible, ventana de castigo y salida desbloqueada por victoria; checkpoint antes. No repetir como otro subjefe.

No aparece ningún soberano en este nivel.

## Destrucción
Casamatas abandonadas y portones pueden romperse; mantener zona de reunión segura. Aplicar D0–D3 según manual. No bloquear ruta principal ni objetivos obligatorios. Activar colisiones, navegación y checkpoints con cada estado.
## Narrativa
David: «Esta vez no voy solo».
El escuadrón confirma que no hay otra red exterior; se prepara el asalto final.
## Arte y producción
- Lámina regional: `conceptos/campana_lineal/basan.png`, panel 1 desde arriba; la lámina es referencia, no plano técnico.
- Prompt en `prompts/paisajes/basan_1.md`; kit regional en `kits/basan.md`.
- Construir primero blockout, verificar la cámara y escala real de David, luego modular y texturizar. Preparar colisión, zona de navegación y punto seguro para cada tramo.
- Validar objetivo, desvío opcional, checkpoint de subjefe, destrucción y transición a `basan_2`.

## Hitos de misión implementables
- o01 · b03 · Abrir ruta de abastecimiento
- o02 · b05 · Liberar grupos (2) y llegar a reunión

La puerta del tramo exige los hitos vinculados y, si corresponde, la derrota del encuentro. El nivel concluye después de todos los hitos y la salida.

## Croquis de flujo (blockout, no a escala)
```text
[b01] Campamento [CP]
  ↓
[b02] Barrio exterior
  ├── DESVÍO OPCIONAL → regreso al tramo
  ↓
[b03] Fortín de escudos [CP]
  ↓
[b04] Refugio
  ↓
[b05] Vía de abastecimiento
  ↓
[b06] Meseta alta
  ↓ SALIDA HABILITADA
```
