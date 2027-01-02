# 21 · Cámara de las aguas
**Distrito:** Ciudad subterránea de las aguas
**Hito:** Gran reservorio bajo terrazas excavadas
**Duración objetivo:** 18–28 min (estimación de diseño).
## Paisaje, arquitectura y ruta
Cavernas con terrazas de piedra, habitaciones de mantenimiento, pasarelas, mercados evacuados y plataformas de cascada.

Ruta lineal dirigida: Acceso urbano → Galería baja → Estanque de Kaliya → Cámara de caudal → Ancla de aguas → Recinto de Vritra.
1. **Acceso urbano** — entrada; puerta: alcanzar salida local · checkpoint
2. **Galería baja** — avance; puerta: alcanzar salida local
3. **Estanque de Kaliya** — subjefe; puerta: vencer subjefe · checkpoint
4. **Cámara de caudal** — avance; puerta: alcanzar salida local; hitos: o01
5. **Ancla de aguas** — objetivo local; puerta: cumplir hitos locales; hitos: o02
6. **Recinto de Vritra** — soberano; puerta: vencer soberano + todos los hitos · checkpoint
## Misión
- Obligatorio: Abrir conductos alternativos antes de cortar el nodo y restituir el agua.
- Vencer a Kaliya; vencer a Vritra y activar la salida final del encuentro.
- Opcional: Preservar el paso a una habitación de mantenimiento. Microdesvío desde el segundo tramo al objetivo opcional y regreso al mismo tramo; nunca evita una puerta obligatoria.
- Patrullas disponibles: Asura de barro (frontal), Nagá acechador (flanqueo), Búfalo de la crecida (embestida), Eco escarlata (presión). Seleccionar por espacio; no llenar todos los tramos.
## Encuentros
### Subjefe: Kaliya
- Orgánico, no meca: naga orgánico de capuchas reptilianas, negro y verde.
- Mecánica canónica: veneno ficticio y golpes alternos; usar cobertura.
- Señal anticipada legible, ventana de castigo y salida desbloqueada por victoria; checkpoint antes. No repetir como otro subjefe.

### Soberano: Vritra
- Silueta/anatomía: dragón serpentino orgánico de escamas pizarra-verde, cuello ancho y espinas dorsales naturales.
- Ataque: presión de agua, embestida y constricción.
- Ventana de respuesta: saltar la onda avisada y golpear la garganta en recuperación.
- Fases propuestas (ajustar al perfil y animaciones; no cambiar anatomía):
  - Fase 1: Vritra ocupa canal principal; las corrientes anuncian peligro.
  - Fase 2: abrir conductos protege zonas transitables y cambia nivel de agua por sector, sin líquido simulado.
  - Fase 3: nodo accesible, ventanas de castigo en cámara central; restaurar caudal y salida.
- Checkpoint antes del encuentro.

## Destrucción
Ruptura de pared no estructural abre desagüe; puentes secundarios cambian por evento. Aplicar D0–D3 según manual. No bloquear ruta principal ni objetivos obligatorios. Activar colisiones, navegación y checkpoints con cada estado.
## Narrativa
Arjuna: «El río no te pertenece».
La red pierde estabilidad; se detecta la señal al otro lado del planeta.
## Arte y producción
- Lámina regional: `conceptos/campana_lineal/india.png`, panel 3 desde arriba; la lámina es referencia, no plano técnico.
- Prompt en `prompts/paisajes/india_3.md`; kit regional en `kits/india.md`.
- Construir primero blockout, verificar la cámara y escala real de David, luego modular y texturizar. Preparar colisión, zona de navegación y punto seguro para cada tramo.
- Validar objetivo, desvío opcional, checkpoint de subjefe, destrucción y transición a `americas_1`.

## Hitos de misión implementables
- o01 · b04 · Abrir conductos alternativos
- o02 · b05 · Aislar nodo

La puerta del tramo exige los hitos vinculados y, si corresponde, la derrota del encuentro. El nivel concluye después de todos los hitos y la salida.

## Croquis de flujo (blockout, no a escala)
```text
[b01] Acceso urbano [CP]
  ↓
[b02] Galería baja
  ├── DESVÍO OPCIONAL → regreso al tramo
  ↓
[b03] Estanque de Kaliya [CP]
  ↓
[b04] Cámara de caudal
  ↓
[b05] Ancla de aguas
  ↓
[b06] Recinto de Vritra [CP]
  ↓ SALIDA HABILITADA
```
