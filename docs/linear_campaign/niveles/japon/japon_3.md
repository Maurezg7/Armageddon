# 18 · Corte del Rey Oni
**Distrito:** Ciudadela y corte del Rey Oni
**Hito:** Palacio montañoso y garganta monumental
**Duración objetivo:** 18–28 min (estimación de diseño).
## Paisaje, arquitectura y ruta
Calles de piedra, casas de guardias, escaleras, pasos de montaña, palacio excavado y patios de corte.

Ruta lineal dirigida: Entrada de ciudadela → Patios de guardia → Garganta de Orochi → Escalinata de los salones → Patio del ancla → Corte de Shuten.
1. **Entrada de ciudadela** — entrada; puerta: alcanzar salida local · checkpoint
2. **Patios de guardia** — avance; puerta: alcanzar salida local
3. **Garganta de Orochi** — subjefe; puerta: vencer subjefe · checkpoint
4. **Escalinata de los salones** — avance; puerta: alcanzar salida local; hitos: o01
5. **Patio del ancla** — objetivo local; puerta: cumplir hitos locales; hitos: o02
6. **Corte de Shuten** — soberano; puerta: vencer soberano + todos los hitos · checkpoint
## Misión
- Obligatorio: Desactivar dos vínculos de la corte y recuperar el corredor de montaña.
- Vencer a Yamata-no-Orochi; vencer a Shuten-dōji y activar la salida final del encuentro.
- Opcional: Asegurar un sendero de evacuación protegido. Microdesvío desde el segundo tramo al objetivo opcional y regreso al mismo tramo; nunca evita una puerta obligatoria.
- Patrullas disponibles: Aka Oni (fuerza bruta), Ao Oni (duelista rápido), Ki Oni (rompe guardia), Midori Oni (emboscada), Kuro Oni (hostigamiento), Tengu (aéreo). Seleccionar por espacio; no llenar todos los tramos.
## Encuentros
### Subjefe: Yamata-no-Orochi
- Orgánico, no meca: serpiente enorme de ocho cabezas y ocho colas, escamas y vegetación natural.
- Mecánica canónica: cabezazos por sectores; reaccionar a cabeza que se eleva.
- Señal anticipada legible, ventana de castigo y salida desbloqueada por victoria; checkpoint antes. No repetir como otro subjefe.

### Soberano: Shuten-dōji
- Silueta/anatomía: oni rojo gigantesco, cuernos naturales múltiples de diseño, colmillos, pelo negro, placas lamelares ancestrales y kanabō de hierro.
- Ataque: golpe de garrote, oleada de escoltas y contraataque; cambio de postura.
- Ventana de respuesta: eliminar escoltas de apoyo y castigar cuando la maza queda clavada.
- Fases propuestas (ajustar al perfil y animaciones; no cambiar anatomía):
  - Fase 1: duelo con Shuten-dōji en corte exterior; leer alcance y postura.
  - Fase 2: muros de patios evacuados cambian a estado D2, salida lateral permanece.
  - Fase 3: vínculo restante aislado, combate final en patio central; reapertura de montaña.
- Checkpoint antes del encuentro.

## Destrucción
Orochi rompe corredores periféricos por fases; Shuten derriba muros de patios evacuados. Conservar paso seguro. Aplicar D0–D3 según manual. No bloquear ruta principal ni objetivos obligatorios. Activar colisiones, navegación y checkpoints con cada estado.
## Narrativa
Musashi: «Los caminos vuelven a quienes los recorren».
La caída de la corte permite aislar anclas sin arrasar la infraestructura humana.
## Arte y producción
- Lámina regional: `conceptos/campana_lineal/japon.png`, panel 3 desde arriba; la lámina es referencia, no plano técnico.
- Prompt en `prompts/paisajes/japon_3.md`; kit regional en `kits/japon.md`.
- Construir primero blockout, verificar la cámara y escala real de David, luego modular y texturizar. Preparar colisión, zona de navegación y punto seguro para cada tramo.
- Validar objetivo, desvío opcional, checkpoint de subjefe, destrucción y transición a `india_1`.

## Hitos de misión implementables
- o01 · b04 · Desactivar vínculo 1
- o02 · b05 · Desactivar vínculo 2 y recuperar corredor

La puerta del tramo exige los hitos vinculados y, si corresponde, la derrota del encuentro. El nivel concluye después de todos los hitos y la salida.

## Croquis de flujo (blockout, no a escala)
```text
[b01] Entrada de ciudadela [CP]
  ↓
[b02] Patios de guardia
  ├── DESVÍO OPCIONAL → regreso al tramo
  ↓
[b03] Garganta de Orochi [CP]
  ↓
[b04] Escalinata de los salones
  ↓
[b05] Patio del ancla
  ↓
[b06] Corte de Shuten [CP]
  ↓ SALIDA HABILITADA
```
