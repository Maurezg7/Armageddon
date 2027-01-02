# 24 · Espalda del primordial
**Distrito:** Ciudad insular sobre el primordial
**Hito:** Muelles y terrazas sobre isla orgánica
**Duración objetivo:** 18–28 min (estimación de diseño).
## Paisaje, arquitectura y ruta
Distrito de viviendas evacuadas, muelles, terrazas y ruinas asentadas sobre una isla orgánica ficticia, con crestas y puentes de piedra.

Ruta lineal dirigida: Muelle de andenes → Calle de la isla → Garganta de Amaru → Cresta alta → Nodo regional → Plataforma de Cipactli.
1. **Muelle de andenes** — entrada; puerta: alcanzar salida local · checkpoint
2. **Calle de la isla** — avance; puerta: alcanzar salida local; hitos: o01
3. **Garganta de Amaru** — subjefe; puerta: vencer subjefe · checkpoint
4. **Cresta alta** — avance; puerta: alcanzar salida local
5. **Nodo regional** — objetivo local; puerta: cumplir hitos locales; hitos: o02
6. **Plataforma de Cipactli** — soberano; puerta: vencer soberano + todos los hitos · checkpoint
## Misión
- Obligatorio: Asegurar dos amarres de retirada y cortar el último nodo regional.
- Vencer a Amaru; vencer a Cipactli y activar la salida final del encuentro.
- Opcional: Guardar una caja de comunicación en refugio costero. Microdesvío desde el segundo tramo al objetivo opcional y regreso al mismo tramo; nunca evita una puerta obligatoria.
- Patrullas disponibles: Guardia lacustre (flanqueo), Bestia espinosa (frontal), Murciélago de cenote (aéreo), Sierpe de andén (control). Seleccionar por espacio; no llenar todos los tramos.
## Encuentros
### Subjefe: Amaru
- Orgánico, no meca: manifestación serpentina de escamas verdes y cresta aviar natural.
- Mecánica canónica: onda y giro; saltar la onda y alcanzar el flanco.
- Señal anticipada legible, ventana de castigo y salida desbloqueada por victoria; checkpoint antes. No repetir como otro subjefe.

### Soberano: Cipactli
- Silueta/anatomía: bestia colosal crocodiliana con espinas óseas, varias aberturas de mandíbula estilizadas sin gore, lomo rugoso y piel natural.
- Ataque: barrido de cola, mordida y temblor de la isla.
- Ventana de respuesta: usar pasarelas altas; atacar ojos y mandíbula cuando queda expuesto.
- Fases propuestas (ajustar al perfil y animaciones; no cambiar anatomía):
  - Fase 1: Cipactli emerge junto a muelles y cresta; reconocer terreno vivo.
  - Fase 2: isla cambia en estados acotados, colapsos D3 avisados; amarres garantizan retirada.
  - Fase 3: combate en plataforma firme y exposición del nodo; salir hacia el corredor de la coalición.
- Checkpoint antes del encuentro.

## Destrucción
La isla alterna estados de inclinación acotados; fachadas y pasarelas secundarias caen con aviso; congelar cuerpos físicos en plataformas críticas. Aplicar D0–D3 según manual. No bloquear ruta principal ni objetivos obligatorios. Activar colisiones, navegación y checkpoints con cada estado.
## Narrativa
Control: «No habrá otra señal regional. El origen está en Basán».
Las señales convergen en Basán; el escuadrón completo queda disponible según el progreso canónico.
## Arte y producción
- Lámina regional: `conceptos/campana_lineal/americas.png`, panel 3 desde arriba; la lámina es referencia, no plano técnico.
- Prompt en `prompts/paisajes/americas_3.md`; kit regional en `kits/americas.md`.
- Construir primero blockout, verificar la cámara y escala real de David, luego modular y texturizar. Preparar colisión, zona de navegación y punto seguro para cada tramo.
- Validar objetivo, desvío opcional, checkpoint de subjefe, destrucción y transición a `basan_1`.

## Hitos de misión implementables
- o01 · b02 · Asegurar amarres (2)
- o02 · b05 · Cerrar nodo regional

La puerta del tramo exige los hitos vinculados y, si corresponde, la derrota del encuentro. El nivel concluye después de todos los hitos y la salida.

## Croquis de flujo (blockout, no a escala)
```text
[b01] Muelle de andenes [CP]
  ↓
[b02] Calle de la isla
  ├── DESVÍO OPCIONAL → regreso al tramo
  ↓
[b03] Garganta de Amaru [CP]
  ↓
[b04] Cresta alta
  ↓
[b05] Nodo regional
  ↓
[b06] Plataforma de Cipactli [CP]
  ↓ SALIDA HABILITADA
```
