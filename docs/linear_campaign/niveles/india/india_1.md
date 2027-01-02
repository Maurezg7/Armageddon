# 19 · Bosque del monzón
**Distrito:** Ciudad ribereña bajo monzón
**Hito:** Puente elevado y mercado de piedra
**Duración objetivo:** 12–20 min (estimación de diseño).
## Paisaje, arquitectura y ruta
Casas de piedra y ladrillo, calles elevadas, pasos cubiertos, puentes, mercados y campamento humano.

Ruta lineal dirigida: Campamento humano → Puente inundado → Mercado cubierto → Terraza de piedra → Puesto de comunicaciones → Camino de presa.
1. **Campamento humano** — entrada; puerta: alcanzar salida local · checkpoint
2. **Puente inundado** — avance; puerta: alcanzar salida local
3. **Mercado cubierto** — avance; puerta: alcanzar salida local; hitos: o01
4. **Terraza de piedra** — subjefe; puerta: vencer subjefe · checkpoint
5. **Puesto de comunicaciones** — objetivo local; puerta: cumplir hitos locales; hitos: o02
6. **Camino de presa** — extracción; puerta: vencer subjefe + todos los hitos
## Misión
- Obligatorio: Evacuar dos grupos y recuperar estación de comunicación durante las crecidas.
- Vencer a Mahishasura; alcanzar la salida habilitada.
- Opcional: Marcar un refugio secundario. Microdesvío desde el segundo tramo al objetivo opcional y regreso al mismo tramo; nunca evita una puerta obligatoria.
- Patrullas disponibles: Asura de barro (frontal), Nagá acechador (flanqueo), Búfalo de la crecida (embestida), Eco escarlata (presión). Seleccionar por espacio; no llenar todos los tramos.
## Encuentros
### Subjefe: Mahishasura
- Orgánico, no meca: coloso búfalo-humanoide musculoso, grandes cuernos y maza antigua.
- Mecánica canónica: carga de ariete; esquivar y atacar flanco.
- Señal anticipada legible, ventana de castigo y salida desbloqueada por victoria; checkpoint antes. No repetir como otro subjefe.

No aparece ningún soberano en este nivel.

## Destrucción
Toldos y techumbres vacías caen; agua por sectores predefinidos cambia rutas. Aplicar D0–D3 según manual. No bloquear ruta principal ni objetivos obligatorios. Activar colisiones, navegación y checkpoints con cada estado.
## Narrativa
Arjuna: «El cauce cambia, pero la señal sigue fija».
El cauce cambia pero el punto de retorno permanece fijo; el equipo ubica la presa.
## Arte y producción
- Lámina regional: `conceptos/campana_lineal/india.png`, panel 1 desde arriba; la lámina es referencia, no plano técnico.
- Prompt en `prompts/paisajes/india_1.md`; kit regional en `kits/india.md`.
- Construir primero blockout, verificar la cámara y escala real de David, luego modular y texturizar. Preparar colisión, zona de navegación y punto seguro para cada tramo.
- Validar objetivo, desvío opcional, checkpoint de subjefe, destrucción y transición a `india_2`.

## Hitos de misión implementables
- o01 · b03 · Evacuar grupos (2)
- o02 · b05 · Recuperar estación

La puerta del tramo exige los hitos vinculados y, si corresponde, la derrota del encuentro. El nivel concluye después de todos los hitos y la salida.

## Croquis de flujo (blockout, no a escala)
```text
[b01] Campamento humano [CP]
  ↓
[b02] Puente inundado
  ├── DESVÍO OPCIONAL → regreso al tramo
  ↓
[b03] Mercado cubierto
  ↓
[b04] Terraza de piedra [CP]
  ↓
[b05] Puesto de comunicaciones
  ↓
[b06] Camino de presa
  ↓ SALIDA HABILITADA
```
