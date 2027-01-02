# 14 · Salón del hielo
**Distrito:** Fortaleza y poblado helado
**Hito:** Gran salón de madera y piedra sobre garganta helada
**Duración objetivo:** 12–20 min (estimación de diseño).
## Paisaje, arquitectura y ruta
Barrio de madera fortificado, salón de piedra, patios, pasarelas elevadas, pilares y puente de hielo.

Ruta lineal dirigida: Puerta fortificada → Barrio de madera → Salón de hielo → Patio de refugio → Puente congelado → Paso superior.
1. **Puerta fortificada** — entrada; puerta: alcanzar salida local · checkpoint
2. **Barrio de madera** — avance; puerta: alcanzar salida local
3. **Salón de hielo** — objetivo local; puerta: alcanzar salida local
4. **Patio de refugio** — avance; puerta: alcanzar salida local; hitos: o01
5. **Puente congelado** — subjefe; puerta: vencer subjefe · checkpoint
6. **Paso superior** — extracción; puerta: vencer subjefe + todos los hitos; hitos: o02
## Misión
- Obligatorio: Defender dos refugios y habilitar el paso superior después de cruzar hielo estable.
- Vencer a Jörmungandr; alcanzar la salida habilitada.
- Opcional: Guardar suministros térmicos de una casa vacía. Microdesvío desde el segundo tramo al objetivo opcional y regreso al mismo tramo; nunca evita una puerta obligatoria.
- Patrullas disponibles: Jötunn menor (frontal), Draugr renacido (presión), Lobo del fiordo (flanqueo), Brasa de Muspel (zona). Seleccionar por espacio; no llenar todos los tramos.
## Encuentros
### Subjefe: Jörmungandr
- Orgánico, no meca: serpiente marina azul gris, aletas pequeñas, cuerpo largo.
- Mecánica canónica: barrido desde agua; marcar la cabeza al emerger.
- Señal anticipada legible, ventana de castigo y salida desbloqueada por victoria; checkpoint antes. No repetir como otro subjefe.

No aparece ningún soberano en este nivel.

## Destrucción
Hielo se fractura por paneles predefinidos, abriendo rutas o cerrando un tramo; paso estable alternativo. Aplicar D0–D3 según manual. No bloquear ruta principal ni objetivos obligatorios. Activar colisiones, navegación y checkpoints con cada estado.
## Narrativa
Control: «Hay movimiento debajo. Leé las grietas».
La vibración bajo el hielo anticipa la amenaza; se descubre un camino a la forja.
## Arte y producción
- Lámina regional: `conceptos/campana_lineal/norte.png`, panel 2 desde arriba; la lámina es referencia, no plano técnico.
- Prompt en `prompts/paisajes/norte_2.md`; kit regional en `kits/norte.md`.
- Construir primero blockout, verificar la cámara y escala real de David, luego modular y texturizar. Preparar colisión, zona de navegación y punto seguro para cada tramo.
- Validar objetivo, desvío opcional, checkpoint de subjefe, destrucción y transición a `norte_3`.

## Hitos de misión implementables
- o01 · b04 · Defender refugios (2)
- o02 · b06 · Habilitar paso superior

La puerta del tramo exige los hitos vinculados y, si corresponde, la derrota del encuentro. El nivel concluye después de todos los hitos y la salida.

## Croquis de flujo (blockout, no a escala)
```text
[b01] Puerta fortificada [CP]
  ↓
[b02] Barrio de madera
  ├── DESVÍO OPCIONAL → regreso al tramo
  ↓
[b03] Salón de hielo
  ↓
[b04] Patio de refugio
  ↓
[b05] Puente congelado [CP]
  ↓
[b06] Paso superior
  ↓ SALIDA HABILITADA
```
