# 06 · Palacio alado
**Distrito:** Ciudad palaciega del viento
**Hito:** Palacio de relieves alados
**Duración objetivo:** 18–28 min (estimación de diseño).
## Paisaje, arquitectura y ruta
Recintos de ladrillo, puertas con relieves alados, residencias con terrazas, plazas de almacenes y gran palacio con patio porticado.

Ruta lineal dirigida: Puerta de relieves → Mercado alto → Residencia de Lamashtu → Patio de refugio → Galería de focos → Trono de Pazuzu.
1. **Puerta de relieves** — entrada; puerta: alcanzar salida local · checkpoint
2. **Mercado alto** — avance; puerta: alcanzar salida local; hitos: o01
3. **Residencia de Lamashtu** — subjefe; puerta: vencer subjefe · checkpoint
4. **Patio de refugio** — avance; puerta: alcanzar salida local
5. **Galería de focos** — objetivo local; puerta: cumplir hitos locales; hitos: o02
6. **Trono de Pazuzu** — soberano; puerta: vencer soberano + todos los hitos · checkpoint
## Misión
- Obligatorio: Neutralizar tres focos de viento, resguardar el corredor y cortar el nodo regional.
- Vencer a Lamashtu; vencer a Pazuzu y activar la salida final del encuentro.
- Opcional: Registrar relieves sin dañarlos. Microdesvío desde el segundo tramo al objetivo opcional y regreso al mismo tramo; nunca evita una puerta obligatoria.
- Patrullas disponibles: Guardia de arcilla (frontal), Escorpión de estepa (control), Alado del vendaval (aéreo), Acechador del cedro (emboscada). Seleccionar por espacio; no llenar todos los tramos.
## Encuentros
### Subjefe: Lamashtu
- Orgánico, no meca: humanoide delgado de cara de leona, orejas puntiagudas y garras; manto arcaico.
- Mecánica canónica: aullido que ralentiza; salir del cono.
- Señal anticipada legible, ventana de castigo y salida desbloqueada por victoria; checkpoint antes. No repetir como otro subjefe.

### Soberano: Pazuzu
- Silueta/anatomía: rostro leonino/canino, cuatro alas orgánicas, garras, cola de escorpión, brazales de bronce antiguo.
- Ataque: ráfaga y embestida aérea; aterriza exhausto.
- Ventana de respuesta: romper ancla de viento y castigar el aterrizaje.
- Fases propuestas (ajustar al perfil y animaciones; no cambiar anatomía):
  - Fase 1: ráfagas entre pórticos; las banderas advierten la dirección.
  - Fase 2: barridos y coberturas de pérgolas D2 caen; refugios de piedra siguen firmes.
  - Fase 3: estabilizar el patio al aislar el nodo; atacar la apertura de Pazuzu.
- Checkpoint antes del encuentro.

## Destrucción
Ráfagas tiran pérgolas y muros vacíos por fases; los portones pueden abrirse desde ambos lados. Aplicar D0–D3 según manual. No bloquear ruta principal ni objetivos obligatorios. Activar colisiones, navegación y checkpoints con cada estado.
## Narrativa
Control: «El nodo que cerramos seguía conectado a los demás».
Pazuzu revela que cada reino conserva una parte del retorno.
## Arte y producción
- Lámina regional: `conceptos/campana_lineal/mesopotamia.png`, panel 3 desde arriba; la lámina es referencia, no plano técnico.
- Prompt en `prompts/paisajes/mesopotamia_3.md`; kit regional en `kits/mesopotamia.md`.
- Construir primero blockout, verificar la cámara y escala real de David, luego modular y texturizar. Preparar colisión, zona de navegación y punto seguro para cada tramo.
- Validar objetivo, desvío opcional, checkpoint de subjefe, destrucción y transición a `egipto_1`.

## Hitos de misión implementables
- o01 · b02 · Neutralizar focos (3, repartidos hasta galería)
- o02 · b05 · Asegurar corredor y aislar nodo

La puerta del tramo exige los hitos vinculados y, si corresponde, la derrota del encuentro. El nivel concluye después de todos los hitos y la salida.

## Croquis de flujo (blockout, no a escala)
```text
[b01] Puerta de relieves [CP]
  ↓
[b02] Mercado alto
  ├── DESVÍO OPCIONAL → regreso al tramo
  ↓
[b03] Residencia de Lamashtu [CP]
  ↓
[b04] Patio de refugio
  ↓
[b05] Galería de focos
  ↓
[b06] Trono de Pazuzu [CP]
  ↓ SALIDA HABILITADA
```
