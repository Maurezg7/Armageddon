# 01 · Hangar de los supervivientes
**Distrito:** Distrito industrial y barrio de refugios
**Hito:** Zigurát distante sobre vieja terminal
**Duración objetivo:** 12–20 min (estimación de diseño).
## Paisaje, arquitectura y ruta
Talleres, depósitos, casas de ladrillo, patios de reparación, vieja terminal de carga y gran zigurát visible hacia el este.

Ruta lineal dirigida: Hangar de reparación → Calle de talleres → Refugio subterráneo → Plaza de carga → Puerta al barrio → Corredor de evacuación.
1. **Hangar de reparación** — entrada; puerta: alcanzar salida local; hitos: o01 · checkpoint
2. **Calle de talleres** — avance; puerta: alcanzar salida local
3. **Refugio subterráneo** — avance; puerta: alcanzar salida local; hitos: o02
4. **Plaza de carga** — subjefe; puerta: vencer subjefe · checkpoint
5. **Puerta al barrio** — objetivo local; puerta: alcanzar salida local
6. **Corredor de evacuación** — extracción; puerta: vencer subjefe + todos los hitos
## Misión
- Obligatorio: Reactivar tres relés, sacar a dos grupos de técnicos y abrir corredor de carga.
- Vencer a Sihón; alcanzar la salida habilitada.
- Opcional: Recuperar herramientas del taller lateral. Microdesvío desde el segundo tramo al objetivo opcional y regreso al mismo tramo; nunca evita una puerta obligatoria.
- Patrullas disponibles: Refaíta de bronce (frontal), Centinela de hierro (bloqueador), Hondero de Gat (proyectil), Rastreador anacita (flanqueo). Seleccionar por espacio; no llenar todos los tramos.
## Encuentros
### Subjefe: Sihón
- Orgánico, no meca: rey guerrero de hombros anchos, corona baja y hacha de bronce.
- Mecánica canónica: tajo lento; rodar lateral y castigar costado.
- Señal anticipada legible, ventana de castigo y salida desbloqueada por victoria; checkpoint antes. No repetir como otro subjefe.

No aparece ningún soberano en este nivel.

## Destrucción
Derribar una puerta de chapa abre el patio; caída predefinida de fachada vacía revela el pasillo de servicio, sin bloquear refugio. Aplicar D0–D3 según manual. No bloquear ruta principal ni objetivos obligatorios. Activar colisiones, navegación y checkpoints con cada estado.
## Narrativa
Control: «No es una simple señal de radio. Algo volvió al subsuelo».
El cuerpo de Sihón pierde forma y una sombra converge bajo la ciudad.
## Arte y producción
- Lámina regional: `conceptos/campana_lineal/neo_babylon.png`, panel 1 desde arriba; la lámina es referencia, no plano técnico.
- Prompt en `prompts/paisajes/neo_babylon_1.md`; kit regional en `kits/neo_babylon.md`.
- Construir primero blockout, verificar la cámara y escala real de David, luego modular y texturizar. Preparar colisión, zona de navegación y punto seguro para cada tramo.
- Validar objetivo, desvío opcional, checkpoint de subjefe, destrucción y transición a `neo_babylon_2`.

## Hitos de misión implementables
- o01 · b01 · Reactivar relés (3)
- o02 · b03 · Evacuar técnicos (2 grupos)

La puerta del tramo exige los hitos vinculados y, si corresponde, la derrota del encuentro. El nivel concluye después de todos los hitos y la salida.

## Croquis de flujo (blockout, no a escala)
```text
[b01] Hangar de reparación [CP]
  ↓
[b02] Calle de talleres
  ├── DESVÍO OPCIONAL → regreso al tramo
  ↓
[b03] Refugio subterráneo
  ↓
[b04] Plaza de carga [CP]
  ↓
[b05] Puerta al barrio
  ↓
[b06] Corredor de evacuación
  ↓ SALIDA HABILITADA
```
