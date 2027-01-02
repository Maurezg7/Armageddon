# 02 · Murallas de Gat
**Distrito:** Ciudad amurallada de Neo-Babylon
**Hito:** Puerta de bronce con relieves y tres fortines
**Duración objetivo:** 12–20 min (estimación de diseño).
## Paisaje, arquitectura y ruta
Avenidas de piedra, mercados abovedados, canales de drenaje, casamatas, viviendas, tres fortines y puerta monumental con relieves.

Ruta lineal dirigida: Mercado amurallado → Fortín oeste → Canal de drenaje → Bastión del puente → Puerta de Gat → Avenida interior.
1. **Mercado amurallado** — entrada; puerta: alcanzar salida local · checkpoint
2. **Fortín oeste** — avance; puerta: alcanzar salida local; hitos: o01
3. **Canal de drenaje** — avance; puerta: alcanzar salida local
4. **Bastión del puente** — subjefe; puerta: vencer subjefe · checkpoint
5. **Puerta de Gat** — objetivo local; puerta: cumplir hitos locales; hitos: o02
6. **Avenida interior** — extracción; puerta: vencer subjefe + todos los hitos
## Misión
- Obligatorio: Recuperar tres puestos de comunicación en orden y abrir la puerta de Gat.
- Vencer a Anac; alcanzar la salida habilitada.
- Opcional: Recoger transmisión de un refugio por callejón de servicio. Microdesvío desde el segundo tramo al objetivo opcional y regreso al mismo tramo; nunca evita una puerta obligatoria.
- Patrullas disponibles: Refaíta de bronce (frontal), Centinela de hierro (bloqueador), Hondero de Gat (proyectil), Rastreador anacita (flanqueo). Seleccionar por espacio; no llenar todos los tramos.
## Encuentros
### Subjefe: Anac
- Orgánico, no meca: anciano gigante alto y delgado con lanza enorme, piel curtida.
- Mecánica canónica: estocadas de alcance; entrar tras la retirada.
- Señal anticipada legible, ventana de castigo y salida desbloqueada por victoria; checkpoint antes. No repetir como otro subjefe.

No aparece ningún soberano en este nivel.

## Destrucción
Derrumbe de arcada enemiga abre un atajo; barricadas rompibles; puente principal permanece estructuralmente seguro. Aplicar D0–D3 según manual. No bloquear ruta principal ni objetivos obligatorios. Activar colisiones, navegación y checkpoints con cada estado.
## Narrativa
David: «No basta con derribarlos. Hay algo que los trae de vuelta».
El patrón del retorno coincide con el de Sihón; el escuadrón localiza el foco central.
## Arte y producción
- Lámina regional: `conceptos/campana_lineal/neo_babylon.png`, panel 2 desde arriba; la lámina es referencia, no plano técnico.
- Prompt en `prompts/paisajes/neo_babylon_2.md`; kit regional en `kits/neo_babylon.md`.
- Construir primero blockout, verificar la cámara y escala real de David, luego modular y texturizar. Preparar colisión, zona de navegación y punto seguro para cada tramo.
- Validar objetivo, desvío opcional, checkpoint de subjefe, destrucción y transición a `neo_babylon_3`.

## Hitos de misión implementables
- o01 · b02 · Restablecer puestos (3, secuenciales)
- o02 · b05 · Abrir puerta de Gat

La puerta del tramo exige los hitos vinculados y, si corresponde, la derrota del encuentro. El nivel concluye después de todos los hitos y la salida.

## Croquis de flujo (blockout, no a escala)
```text
[b01] Mercado amurallado [CP]
  ↓
[b02] Fortín oeste
  ├── DESVÍO OPCIONAL → regreso al tramo
  ↓
[b03] Canal de drenaje
  ↓
[b04] Bastión del puente [CP]
  ↓
[b05] Puerta de Gat
  ↓
[b06] Avenida interior
  ↓ SALIDA HABILITADA
```
