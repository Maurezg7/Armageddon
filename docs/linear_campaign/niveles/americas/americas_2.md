# 23 · Garganta de las terrazas
**Distrito:** Ruta de ciudades y terrazas de montaña
**Hito:** Cenote y luego andenes, dos sectores distintos
**Duración objetivo:** 12–20 min (estimación de diseño).
## Paisaje, arquitectura y ruta
Dos sectores diferenciados, uno maya ficticio asociado a cenote y otro andino de terrazas y plazas de piedra; no mezclar estilos como si fueran uno. Conexión narrativa por corredor de tránsito de la coalición.

Ruta lineal dirigida: Puesto de tránsito → Acceso maya ficticio → Cenote de Camazotz → Estación intermedia → Barrio andino diferenciado → Terraza alta.
1. **Puesto de tránsito** — entrada; puerta: alcanzar salida local · checkpoint
2. **Acceso maya ficticio** — avance; puerta: alcanzar salida local
3. **Cenote de Camazotz** — subjefe; puerta: vencer subjefe; hitos: o01 · checkpoint
4. **Estación intermedia** — avance; puerta: alcanzar salida local
5. **Barrio andino diferenciado** — objetivo local; puerta: cumplir hitos locales; hitos: o02
6. **Terraza alta** — extracción; puerta: vencer subjefe + todos los hitos
## Misión
- Obligatorio: Liberar corredores entre el cenote y el puesto andino usando tránsito de la coalición.
- Vencer a Camazotz; alcanzar la salida habilitada.
- Opcional: Recuperar los dos mapas locales sin mezclar sus culturas. Microdesvío desde el segundo tramo al objetivo opcional y regreso al mismo tramo; nunca evita una puerta obligatoria.
- Patrullas disponibles: Guardia lacustre (flanqueo), Bestia espinosa (frontal), Murciélago de cenote (aéreo), Sierpe de andén (control). Seleccionar por espacio; no llenar todos los tramos.
## Encuentros
### Subjefe: Camazotz
- Orgánico, no meca: criatura murciélago orgánica gigante, membranas amplias y garras.
- Mecánica canónica: picada nocturna; seguir sombra y castigar al aterrizar.
- Señal anticipada legible, ventana de castigo y salida desbloqueada por victoria; checkpoint antes. No repetir como otro subjefe.

No aparece ningún soberano en este nivel.

## Destrucción
Pasarelas y muros no estructurales se derrumban, desbloqueando rutas de terraza; conservar puentes y monumentos principales. Aplicar D0–D3 según manual. No bloquear ruta principal ni objetivos obligatorios. Activar colisiones, navegación y checkpoints con cada estado.
## Narrativa
Pachacútec: «Cada valle conoce su camino».
Las comunidades conocen rutas distintas; su cooperación permite alcanzar la isla primordial.
## Arte y producción
- Lámina regional: `conceptos/campana_lineal/americas.png`, panel 2 desde arriba; la lámina es referencia, no plano técnico.
- Prompt en `prompts/paisajes/americas_2.md`; kit regional en `kits/americas.md`.
- Construir primero blockout, verificar la cámara y escala real de David, luego modular y texturizar. Preparar colisión, zona de navegación y punto seguro para cada tramo.
- Validar objetivo, desvío opcional, checkpoint de subjefe, destrucción y transición a `americas_3`.

## Hitos de misión implementables
- o01 · b03 · Liberar salida de cenote
- o02 · b05 · Activar tránsito y liberar corredor andino

La puerta del tramo exige los hitos vinculados y, si corresponde, la derrota del encuentro. El nivel concluye después de todos los hitos y la salida.

## Croquis de flujo (blockout, no a escala)
```text
[b01] Puesto de tránsito [CP]
  ↓
[b02] Acceso maya ficticio
  ├── DESVÍO OPCIONAL → regreso al tramo
  ↓
[b03] Cenote de Camazotz [CP]
  ↓
[b04] Estación intermedia
  ↓
[b05] Barrio andino diferenciado
  ↓
[b06] Terraza alta
  ↓ SALIDA HABILITADA
```
