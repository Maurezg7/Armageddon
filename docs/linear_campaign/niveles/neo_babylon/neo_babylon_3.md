# 03 · Plaza del desafío
**Distrito:** Centro monumental y plaza de Gat
**Hito:** Gran zigurát y plaza cívica
**Duración objetivo:** 18–28 min (estimación de diseño).
## Paisaje, arquitectura y ruta
Plaza cívica, columnas, casas mercantiles de varios pisos, escalinatas al zigurát, puertas de bronce y terrazas superiores.

Ruta lineal dirigida: Puerta interior → Corredor porticado → Plaza menor de Talmai → Avenida del desafío → Patio del ancla → Plaza mayor de Goliat.
1. **Puerta interior** — entrada; puerta: alcanzar salida local · checkpoint
2. **Corredor porticado** — avance; puerta: alcanzar salida local
3. **Plaza menor de Talmai** — subjefe; puerta: vencer subjefe · checkpoint
4. **Avenida del desafío** — avance; puerta: alcanzar salida local; hitos: o01
5. **Patio del ancla** — objetivo local; puerta: cumplir hitos locales; hitos: o02
6. **Plaza mayor de Goliat** — soberano; puerta: vencer soberano + todos los hitos · checkpoint
## Misión
- Obligatorio: Liberar plaza menor, exponer dos vínculos del ancla y cortar el retorno regional.
- Vencer a Talmai; vencer a Goliat y activar la salida final del encuentro.
- Opcional: Recuperar registro del ancla en galería lateral. Microdesvío desde el segundo tramo al objetivo opcional y regreso al mismo tramo; nunca evita una puerta obligatoria.
- Patrullas disponibles: Refaíta de bronce (frontal), Centinela de hierro (bloqueador), Hondero de Gat (proyectil), Rastreador anacita (flanqueo). Seleccionar por espacio; no llenar todos los tramos.
## Encuentros
### Subjefe: Talmai
- Orgánico, no meca: gigante bajo y robusto, escudo de cuero y garrote pétreo.
- Mecánica canónica: golpes de suelo; saltar y atacar desde arriba.
- Señal anticipada legible, ventana de castigo y salida desbloqueada por victoria; checkpoint antes. No repetir como otro subjefe.

### Soberano: Goliat
- Silueta/anatomía: gigante humanoide atlético, casco de bronce, cota escamada, mandíbula dura y gran lanza; no rey, capa corta.
- Ataque: barrido de lanza, carga lineal y golpe de escudo.
- Ventana de respuesta: disparar a la zona expuesta tras la carga.
- Fases propuestas (ajustar al perfil y animaciones; no cambiar anatomía):
  - Fase 1: lanza y escudo en plaza; practicar flancos con arcadas aún intactas.
  - Fase 2: cargas telegráficas atraviesan dos fachadas evacuadas D2, abren nuevos ángulos de cobertura.
  - Fase 3: breves ventanas tras carga; vínculos expuestos y la puerta de salida se libera al cerrar retorno.
- Checkpoint antes del encuentro.

## Destrucción
La lanza de Goliat rompe columnas vacías y fachadas previstas; una arcada caída abre una salida alternativa; el ancla y refugio no se destruyen accidentalmente. Aplicar D0–D3 según manual. No bloquear ruta principal ni objetivos obligatorios. Activar colisiones, navegación y checkpoints con cada estado.
## Narrativa
Goliat: «Creéis que todavía poseéis esta tierra». David: «Somos quienes la mantienen viva».
El primer soberano no vuelve a materializarse; ocho señales restantes revelan una red mundial.
## Arte y producción
- Lámina regional: `conceptos/campana_lineal/neo_babylon.png`, panel 3 desde arriba; la lámina es referencia, no plano técnico.
- Prompt en `prompts/paisajes/neo_babylon_3.md`; kit regional en `kits/neo_babylon.md`.
- Construir primero blockout, verificar la cámara y escala real de David, luego modular y texturizar. Preparar colisión, zona de navegación y punto seguro para cada tramo.
- Validar objetivo, desvío opcional, checkpoint de subjefe, destrucción y transición a `mesopotamia_1`.

## Hitos de misión implementables
- o01 · b04 · Liberar plaza menor
- o02 · b05 · Exponer y cerrar 2 vínculos del ancla antes de la victoria final

La puerta del tramo exige los hitos vinculados y, si corresponde, la derrota del encuentro. El nivel concluye después de todos los hitos y la salida.

## Croquis de flujo (blockout, no a escala)
```text
[b01] Puerta interior [CP]
  ↓
[b02] Corredor porticado
  ├── DESVÍO OPCIONAL → regreso al tramo
  ↓
[b03] Plaza menor de Talmai [CP]
  ↓
[b04] Avenida del desafío
  ↓
[b05] Patio del ancla
  ↓
[b06] Plaza mayor de Goliat [CP]
  ↓ SALIDA HABILITADA
```
