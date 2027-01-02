# 10 · Puerto de las estatuas
**Distrito:** Puerto y ciudad de mármol
**Hito:** Estatuas colosales ficticias y pórticos del puerto
**Duración objetivo:** 12–20 min (estimación de diseño).
## Paisaje, arquitectura y ruta
Casas portuarias, almacenes, escalinatas, pórticos, estatuas ficticias, explanada marítima y grúas humanas.

Ruta lineal dirigida: Muelle → Mercado marítimo → Calle de almacenes → Patio de grúas → Terraza de estatuas → Mirador superior.
1. **Muelle** — entrada; puerta: alcanzar salida local · checkpoint
2. **Mercado marítimo** — avance; puerta: alcanzar salida local
3. **Calle de almacenes** — objetivo local; puerta: cumplir hitos locales; hitos: o01
4. **Patio de grúas** — avance; puerta: alcanzar salida local; hitos: o02
5. **Terraza de estatuas** — subjefe; puerta: vencer subjefe · checkpoint
6. **Mirador superior** — extracción; puerta: vencer subjefe + todos los hitos
## Misión
- Obligatorio: Restablecer dos grúas para mover suministros y habilitar ascenso.
- Vencer a Talos; alcanzar la salida habilitada.
- Opcional: Recuperar carga de repuestos en un almacén. Microdesvío desde el segundo tramo al objetivo opcional y regreso al mismo tramo; nunca evita una puerta obligatoria.
- Patrullas disponibles: Bruto de basalto (frontal), Sátiro del laberinto (flanqueo), Serpiente de magma (zona), Alado de ceniza (aéreo). Seleccionar por espacio; no llenar todos los tramos.
## Encuentros
### Subjefe: Talos
- Orgánico, no meca: gigante de piel gris cálida cubierto de placas de bronce antiguas; carne visible en articulaciones.
- Mecánica canónica: carrera de guardián, impacto; debilidad en tobillo.
- Señal anticipada legible, ventana de castigo y salida desbloqueada por victoria; checkpoint antes. No repetir como otro subjefe.

No aparece ningún soberano en este nivel.

## Destrucción
Contenedores y fachadas de almacén dañadas; grúa controlada abre ruta, sin simulación estructural global. Aplicar D0–D3 según manual. No bloquear ruta principal ni objetivos obligatorios. Activar colisiones, navegación y checkpoints con cada estado.
## Narrativa
Leónidas: «No confundas esa piel bajo el bronce con una máquina».
La coalición descubre diferencias entre cuerpos orgánicos y sus armaduras antiguas.
## Arte y producción
- Lámina regional: `conceptos/campana_lineal/grecia.png`, panel 1 desde arriba; la lámina es referencia, no plano técnico.
- Prompt en `prompts/paisajes/grecia_1.md`; kit regional en `kits/grecia.md`.
- Construir primero blockout, verificar la cámara y escala real de David, luego modular y texturizar. Preparar colisión, zona de navegación y punto seguro para cada tramo.
- Validar objetivo, desvío opcional, checkpoint de subjefe, destrucción y transición a `grecia_2`.

## Hitos de misión implementables
- o01 · b03 · Mover suministros
- o02 · b04 · Restablecer grúas (2)

La puerta del tramo exige los hitos vinculados y, si corresponde, la derrota del encuentro. El nivel concluye después de todos los hitos y la salida.

## Croquis de flujo (blockout, no a escala)
```text
[b01] Muelle [CP]
  ↓
[b02] Mercado marítimo
  ├── DESVÍO OPCIONAL → regreso al tramo
  ↓
[b03] Calle de almacenes
  ↓
[b04] Patio de grúas
  ↓
[b05] Terraza de estatuas [CP]
  ↓
[b06] Mirador superior
  ↓ SALIDA HABILITADA
```
