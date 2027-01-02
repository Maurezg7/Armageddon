# 13 · Costa del fiordo
**Distrito:** Puerto pesquero del fiordo
**Hito:** Barco encallado y torre de señal
**Duración objetivo:** 12–20 min (estimación de diseño).
## Paisaje, arquitectura y ruta
Casas de madera y piedra, embarcaderos, barco encallado, almacenes, torres de señal y refugios térmicos.

Ruta lineal dirigida: Refugio térmico → Casas de ribera → Muelle → Barco encallado → Depósito alto → Salida del fiordo.
1. **Refugio térmico** — entrada; puerta: alcanzar salida local · checkpoint
2. **Casas de ribera** — avance; puerta: alcanzar salida local
3. **Muelle** — avance; puerta: alcanzar salida local; hitos: o01
4. **Barco encallado** — subjefe; puerta: vencer subjefe · checkpoint
5. **Depósito alto** — objetivo local; puerta: cumplir hitos locales; hitos: o02
6. **Salida del fiordo** — extracción; puerta: vencer subjefe + todos los hitos
## Misión
- Obligatorio: Evacuar tres grupos y sostener corredor térmico durante la ventisca.
- Vencer a Fenrir; alcanzar la salida habilitada.
- Opcional: Reactivar una baliza de calor. Microdesvío desde el segundo tramo al objetivo opcional y regreso al mismo tramo; nunca evita una puerta obligatoria.
- Patrullas disponibles: Jötunn menor (frontal), Draugr renacido (presión), Lobo del fiordo (flanqueo), Brasa de Muspel (zona). Seleccionar por espacio; no llenar todos los tramos.
## Encuentros
### Subjefe: Fenrir
- Orgánico, no meca: lobo enorme gris oscuro, cadenas antiguas rotas en cuello.
- Mecánica canónica: persecución y salto; dodge lateral y contraataque.
- Señal anticipada legible, ventana de castigo y salida desbloqueada por victoria; checkpoint antes. No repetir como otro subjefe.

No aparece ningún soberano en este nivel.

## Destrucción
Cobertizos vacíos rompen con impactos; muelle de evacuación y hogares ocupados protegidos. Aplicar D0–D3 según manual. No bloquear ruta principal ni objetivos obligatorios. Activar colisiones, navegación y checkpoints con cada estado.
## Narrativa
Ragnar: «Tenemos una ventana». Control: «Primero el rescate».
La misión prioriza salvar población antes que perseguir al soberano.
## Arte y producción
- Lámina regional: `conceptos/campana_lineal/norte.png`, panel 1 desde arriba; la lámina es referencia, no plano técnico.
- Prompt en `prompts/paisajes/norte_1.md`; kit regional en `kits/norte.md`.
- Construir primero blockout, verificar la cámara y escala real de David, luego modular y texturizar. Preparar colisión, zona de navegación y punto seguro para cada tramo.
- Validar objetivo, desvío opcional, checkpoint de subjefe, destrucción y transición a `norte_2`.

## Hitos de misión implementables
- o01 · b03 · Evacuar grupos (3)
- o02 · b05 · Mantener corredor térmico operativo

La puerta del tramo exige los hitos vinculados y, si corresponde, la derrota del encuentro. El nivel concluye después de todos los hitos y la salida.

## Croquis de flujo (blockout, no a escala)
```text
[b01] Refugio térmico [CP]
  ↓
[b02] Casas de ribera
  ├── DESVÍO OPCIONAL → regreso al tramo
  ↓
[b03] Muelle
  ↓
[b04] Barco encallado [CP]
  ↓
[b05] Depósito alto
  ↓
[b06] Salida del fiordo
  ↓ SALIDA HABILITADA
```
