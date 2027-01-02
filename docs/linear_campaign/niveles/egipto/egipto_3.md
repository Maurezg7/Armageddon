# 09 · Santuario de la serpiente
**Distrito:** Ciudad-templo y santuario de la serpiente
**Hito:** Santuario monumental entre canales
**Duración objetivo:** 18–28 min (estimación de diseño).
## Paisaje, arquitectura y ruta
Recintos de piedra, avenidas procesionales inventadas, escalinatas, casas de guardias, canales y grandes patios alrededor del santuario.

Ruta lineal dirigida: Puerta procesional → Barrio de guardias → Terraza del Serpopardo → Islas de piedra → Patio de conductos → Recinto de Apofis.
1. **Puerta procesional** — entrada; puerta: alcanzar salida local · checkpoint
2. **Barrio de guardias** — avance; puerta: alcanzar salida local
3. **Terraza del Serpopardo** — subjefe; puerta: vencer subjefe · checkpoint
4. **Islas de piedra** — avance; puerta: alcanzar salida local; hitos: o01
5. **Patio de conductos** — objetivo local; puerta: cumplir hitos locales; hitos: o02
6. **Recinto de Apofis** — soberano; puerta: vencer soberano + todos los hitos · checkpoint
## Misión
- Obligatorio: Mantener tres plataformas firmes, abrir el conducto y cerrar el nodo regional.
- Vencer a Serpopardo; vencer a Apofis (Apep) y activar la salida final del encuentro.
- Opcional: Rescatar un registro del flujo en terraza alta. Microdesvío desde el segundo tramo al objetivo opcional y regreso al mismo tramo; nunca evita una puerta obligatoria.
- Patrullas disponibles: Cazador de dunas (flanqueo), Colmillo del delta (frontal), Guardia del eclipse (defensa), Serpiente de arena (emboscada). Seleccionar por espacio; no llenar todos los tramos.
## Encuentros
### Subjefe: Serpopardo
- Orgánico, no meca: felino de cuello reptiliano largo, pelaje arena con manchas.
- Mecánica canónica: latigazo de cuello; mantener distancia.
- Señal anticipada legible, ventana de castigo y salida desbloqueada por victoria; checkpoint antes. No repetir como otro subjefe.

### Soberano: Apofis (Apep)
- Silueta/anatomía: serpiente colosal negra con escamas reales, vientre ocre, ojos animales, un collar antiguo discreto.
- Ataque: coil sweep, mordida en línea y ocultación en arena.
- Ventana de respuesta: cortar el paso entre islas y atacar cuello expuesto.
- Fases propuestas (ajustar al perfil y animaciones; no cambiar anatomía):
  - Fase 1: Apofis alterna patios firmes y agua; anticipación en la superficie.
  - Fase 2: pasos secundarios cambian de estado, pilares D2 se rompen; tres plataformas seguras permanecen.
  - Fase 3: nodo expuesto, eclipse se disipa; ataque en ventanas del perfil y salida del santuario.
- Checkpoint antes del encuentro.

## Destrucción
La serpiente rompe muros periféricos y pilares no críticos; pasarelas alternativas emergen por evento. Aplicar D0–D3 según manual. No bloquear ruta principal ni objetivos obligatorios. Activar colisiones, navegación y checkpoints con cada estado.
## Narrativa
Control: «El eclipse se rompe. Todas las señales cambiaron».
Al vencer a Apofis el eclipse se rompe; los nodos responden de forma conjunta.
## Arte y producción
- Lámina regional: `conceptos/campana_lineal/egipto.png`, panel 3 desde arriba; la lámina es referencia, no plano técnico.
- Prompt en `prompts/paisajes/egipto_3.md`; kit regional en `kits/egipto.md`.
- Construir primero blockout, verificar la cámara y escala real de David, luego modular y texturizar. Preparar colisión, zona de navegación y punto seguro para cada tramo.
- Validar objetivo, desvío opcional, checkpoint de subjefe, destrucción y transición a `grecia_1`.

## Hitos de misión implementables
- o01 · b04 · Estabilizar plataformas (3)
- o02 · b05 · Abrir conducto e interrumpir nodo

La puerta del tramo exige los hitos vinculados y, si corresponde, la derrota del encuentro. El nivel concluye después de todos los hitos y la salida.

## Croquis de flujo (blockout, no a escala)
```text
[b01] Puerta procesional [CP]
  ↓
[b02] Barrio de guardias
  ├── DESVÍO OPCIONAL → regreso al tramo
  ↓
[b03] Terraza del Serpopardo [CP]
  ↓
[b04] Islas de piedra
  ↓
[b05] Patio de conductos
  ↓
[b06] Recinto de Apofis [CP]
  ↓ SALIDA HABILITADA
```
