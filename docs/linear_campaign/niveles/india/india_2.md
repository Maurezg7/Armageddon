# 20 · Compuertas del reino
**Distrito:** Ciudad de presas y talleres
**Hito:** Presa monumental y dos compuertas
**Duración objetivo:** 12–20 min (estimación de diseño).
## Paisaje, arquitectura y ruta
Casas de guardas, presa de piedra, estación industrial humana, puentes techados, canales y plazas.

Ruta lineal dirigida: Barrio de guardas → Compuerta A → Patio de Raktabija → Estación de control → Compuerta B → Paso de presa.
1. **Barrio de guardas** — entrada; puerta: alcanzar salida local · checkpoint
2. **Compuerta A** — avance; puerta: alcanzar salida local; hitos: o01
3. **Patio de Raktabija** — subjefe; puerta: vencer subjefe; hitos: o02 · checkpoint
4. **Estación de control** — avance; puerta: alcanzar salida local
5. **Compuerta B** — objetivo local; puerta: cumplir hitos locales; hitos: o03
6. **Paso de presa** — extracción; puerta: vencer subjefe + todos los hitos
## Misión
- Obligatorio: Abrir compuertas en secuencia segura y evitar que los ecos ocupen el mecanismo.
- Vencer a Raktabija; alcanzar la salida habilitada.
- Opcional: Recoger manual analógico de válvulas. Microdesvío desde el segundo tramo al objetivo opcional y regreso al mismo tramo; nunca evita una puerta obligatoria.
- Patrullas disponibles: Asura de barro (frontal), Nagá acechador (flanqueo), Búfalo de la crecida (embestida), Eco escarlata (presión). Seleccionar por espacio; no llenar todos los tramos.
## Encuentros
### Subjefe: Raktabija
- Orgánico, no meca: gigante rojo oscuro de torso fibroso con pequeñas duplicaciones espectrales.
- Mecánica canónica: genera copias no gráficas al recibir ataques; ejecutar tras debilitar núcleo.
- Señal anticipada legible, ventana de castigo y salida desbloqueada por victoria; checkpoint antes. No repetir como otro subjefe.

No aparece ningún soberano en este nivel.

## Destrucción
Paredes secundarias se rompen; compuertas cambian rutas por estados; no generar física de líquido compleja. Aplicar D0–D3 según manual. No bloquear ruta principal ni objetivos obligatorios. Activar colisiones, navegación y checkpoints con cada estado.
## Narrativa
Control: «Localizá el original antes de atacar sus ecos».
Sus ecos revelan que el retorno depende del foco original y no de cada copia.
## Arte y producción
- Lámina regional: `conceptos/campana_lineal/india.png`, panel 2 desde arriba; la lámina es referencia, no plano técnico.
- Prompt en `prompts/paisajes/india_2.md`; kit regional en `kits/india.md`.
- Construir primero blockout, verificar la cámara y escala real de David, luego modular y texturizar. Preparar colisión, zona de navegación y punto seguro para cada tramo.
- Validar objetivo, desvío opcional, checkpoint de subjefe, destrucción y transición a `india_3`.

## Hitos de misión implementables
- o01 · b02 · Abrir compuerta A
- o02 · b03 · Contener ecos durante encuentro
- o03 · b05 · Abrir compuerta B

La puerta del tramo exige los hitos vinculados y, si corresponde, la derrota del encuentro. El nivel concluye después de todos los hitos y la salida.

## Croquis de flujo (blockout, no a escala)
```text
[b01] Barrio de guardas [CP]
  ↓
[b02] Compuerta A
  ├── DESVÍO OPCIONAL → regreso al tramo
  ↓
[b03] Patio de Raktabija [CP]
  ↓
[b04] Estación de control
  ↓
[b05] Compuerta B
  ↓
[b06] Paso de presa
  ↓ SALIDA HABILITADA
```
