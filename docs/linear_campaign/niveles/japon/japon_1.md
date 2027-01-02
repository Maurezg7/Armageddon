# 16 · Bosque de los faroles
**Distrito:** Poblado de montaña de Monte Ōe
**Hito:** Puente de madera y portales de montaña
**Duración objetivo:** 12–20 min (estimación de diseño).
## Paisaje, arquitectura y ruta
Casas de madera y yeso, almacenes, faroles, calles estrechas, puentes y puertas inspiradas en torii, con bosque alrededor.

Ruta lineal dirigida: Sendero de cedros → Calle comercial → Puente de canal → Callejón de faroles → Patio de redes → Puerta de montaña.
1. **Sendero de cedros** — entrada; puerta: alcanzar salida local · checkpoint
2. **Calle comercial** — avance; puerta: alcanzar salida local
3. **Puente de canal** — objetivo local; puerta: cumplir hitos locales; hitos: o01
4. **Callejón de faroles** — avance; puerta: alcanzar salida local
5. **Patio de redes** — subjefe; puerta: vencer subjefe; hitos: o02 · checkpoint
6. **Puerta de montaña** — extracción; puerta: vencer subjefe + todos los hitos
## Misión
- Obligatorio: Liberar dos pasos de evacuación y cortar los nudos de red que bloquean la puerta.
- Vencer a Tsuchigumo; alcanzar la salida habilitada.
- Opcional: Registrar las cinco patrullas oni desde un puesto lateral. Microdesvío desde el segundo tramo al objetivo opcional y regreso al mismo tramo; nunca evita una puerta obligatoria.
- Patrullas disponibles: Aka Oni (fuerza bruta), Ao Oni (duelista rápido), Ki Oni (rompe guardia), Midori Oni (emboscada), Kuro Oni (hostigamiento), Tengu (aéreo). Seleccionar por espacio; no llenar todos los tramos.
## Encuentros
### Subjefe: Tsuchigumo
- Orgánico, no meca: araña orgánica de ocho patas, rostro enmascarado natural, abdomen de pelo.
- Mecánica canónica: redes de control; cortar lazos y atacar flanco.
- Señal anticipada legible, ventana de castigo y salida desbloqueada por victoria; checkpoint antes. No repetir como otro subjefe.

No aparece ningún soberano en este nivel.

## Destrucción
Puertas/tabiques de almacenes y puentes secundarios rompibles; los santuarios reconocibles no son objetivos de destrucción. Aplicar D0–D3 según manual. No bloquear ruta principal ni objetivos obligatorios. Activar colisiones, navegación y checkpoints con cada estado.
## Narrativa
Musashi: «Misma bandera, distintas funciones».
Las patrullas de cinco colores cumplen funciones diferentes; la red de Tsuchigumo vigila los caminos.
## Arte y producción
- Lámina regional: `conceptos/campana_lineal/japon.png`, panel 1 desde arriba; la lámina es referencia, no plano técnico.
- Prompt en `prompts/paisajes/japon_1.md`; kit regional en `kits/japon.md`.
- Construir primero blockout, verificar la cámara y escala real de David, luego modular y texturizar. Preparar colisión, zona de navegación y punto seguro para cada tramo.
- Validar objetivo, desvío opcional, checkpoint de subjefe, destrucción y transición a `japon_2`.

## Hitos de misión implementables
- o01 · b03 · Abrir paso de evacuación 1
- o02 · b05 · Cortar nudos y abrir paso de evacuación 2

La puerta del tramo exige los hitos vinculados y, si corresponde, la derrota del encuentro. El nivel concluye después de todos los hitos y la salida.

## Croquis de flujo (blockout, no a escala)
```text
[b01] Sendero de cedros [CP]
  ↓
[b02] Calle comercial
  ├── DESVÍO OPCIONAL → regreso al tramo
  ↓
[b03] Puente de canal
  ↓
[b04] Callejón de faroles
  ↓
[b05] Patio de redes [CP]
  ↓
[b06] Puerta de montaña
  ↓ SALIDA HABILITADA
```
