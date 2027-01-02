# 04 · Estepa del viento
**Distrito:** Poblado de frontera y estación meteorológica
**Hito:** Torre de viento y estelas de frontera
**Duración objetivo:** 12–20 min (estimación de diseño).
## Paisaje, arquitectura y ruta
Barrio de adobe y ladrillo, torres de viento ficticias, silos, canales de riego, pequeña plaza, estación humana analógica y camino hacia la ciudad.

Ruta lineal dirigida: Estación meteorológica → Calle de adobe → Cruce caravanero → Torre del viento → Puesto de relevo → Puerta del poblado.
1. **Estación meteorológica** — entrada; puerta: alcanzar salida local; hitos: o01 · checkpoint
2. **Calle de adobe** — avance; puerta: alcanzar salida local
3. **Cruce caravanero** — avance; puerta: alcanzar salida local
4. **Torre del viento** — subjefe; puerta: vencer subjefe · checkpoint
5. **Puesto de relevo** — objetivo local; puerta: cumplir hitos locales; hitos: o02
6. **Puerta del poblado** — extracción; puerta: vencer subjefe + todos los hitos
## Misión
- Obligatorio: Reactivar estación y escoltar convoy alternando refugios de ráfagas.
- Vencer a Anzû; alcanzar la salida habilitada.
- Opcional: Reactivar baliza secundaria. Microdesvío desde el segundo tramo al objetivo opcional y regreso al mismo tramo; nunca evita una puerta obligatoria.
- Patrullas disponibles: Guardia de arcilla (frontal), Escorpión de estepa (control), Alado del vendaval (aéreo), Acechador del cedro (emboscada). Seleccionar por espacio; no llenar todos los tramos.
## Encuentros
### Subjefe: Anzû
- Orgánico, no meca: cuerpo aviar, cabeza leonina, garras y alas plumosas.
- Mecánica canónica: picada; cubrirse y castigar al aterrizar.
- Señal anticipada legible, ventana de castigo y salida desbloqueada por victoria; checkpoint antes. No repetir como otro subjefe.

No aparece ningún soberano en este nivel.

## Destrucción
Portones y andamios vacíos se rompen; parapetos caídos abren rutas resguardadas. Aplicar D0–D3 según manual. No bloquear ruta principal ni objetivos obligatorios. Activar colisiones, navegación y checkpoints con cada estado.
## Narrativa
Control: «El viento gira siempre hacia el mismo punto».
Anzû custodia la dirección de las ráfagas; se detecta una señal estable detrás de la tormenta.
## Arte y producción
- Lámina regional: `conceptos/campana_lineal/mesopotamia.png`, panel 1 desde arriba; la lámina es referencia, no plano técnico.
- Prompt en `prompts/paisajes/mesopotamia_1.md`; kit regional en `kits/mesopotamia.md`.
- Construir primero blockout, verificar la cámara y escala real de David, luego modular y texturizar. Preparar colisión, zona de navegación y punto seguro para cada tramo.
- Validar objetivo, desvío opcional, checkpoint de subjefe, destrucción y transición a `mesopotamia_2`.

## Hitos de misión implementables
- o01 · b01 · Reactivar estación
- o02 · b05 · Escoltar convoy hasta relevo

La puerta del tramo exige los hitos vinculados y, si corresponde, la derrota del encuentro. El nivel concluye después de todos los hitos y la salida.

## Croquis de flujo (blockout, no a escala)
```text
[b01] Estación meteorológica [CP]
  ↓
[b02] Calle de adobe
  ├── DESVÍO OPCIONAL → regreso al tramo
  ↓
[b03] Cruce caravanero
  ↓
[b04] Torre del viento [CP]
  ↓
[b05] Puesto de relevo
  ↓
[b06] Puerta del poblado
  ↓ SALIDA HABILITADA
```
