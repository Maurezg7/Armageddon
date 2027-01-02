# 27 · Trono del último rey
**Distrito:** Capital final de Basán y trono
**Hito:** Capital megalítica y trono del último rey
**Duración objetivo:** 18–28 min (estimación de diseño).
## Paisaje, arquitectura y ruta
Capital de roca basáltica, avenida hacia gran salón, plazas monumentales, viviendas, arcos, columnas y terrazas del trono.

Ruta lineal dirigida: Puerta interior → Avenida de la capital → Patio de Rafá → Patios de los vínculos → Terraza del trono → Salón de Og.
1. **Puerta interior** — entrada; puerta: alcanzar salida local · checkpoint
2. **Avenida de la capital** — avance; puerta: alcanzar salida local
3. **Patio de Rafá** — subjefe; puerta: vencer subjefe · checkpoint
4. **Patios de los vínculos** — avance; puerta: alcanzar salida local; hitos: o01
5. **Terraza del trono** — objetivo local; puerta: alcanzar salida local
6. **Salón de Og** — soberano; puerta: vencer soberano + todos los hitos; hitos: o02 · checkpoint
## Misión
- Obligatorio: Romper tres vínculos de retorno durante el asalto y abrir la salida final.
- Vencer a Rafá; vencer a Og y activar la salida final del encuentro.
- Opcional: Recuperar un archivo de la coalición antes del trono. Microdesvío desde el segundo tramo al objetivo opcional y regreso al mismo tramo; nunca evita una puerta obligatoria.
- Patrullas disponibles: Guardia refaíta (frontal), Custodio del ancla (soporte), Bestia de Argob (ruptura), Remanente (hostigamiento). Seleccionar por espacio; no llenar todos los tramos.
## Encuentros
### Subjefe: Rafá
- Orgánico, no meca: gigante de brazos simétricos, guardia real de Basán, maza tallada.
- Mecánica canónica: círculos de impacto y ráfagas; salto y esquiva.
- Señal anticipada legible, ventana de castigo y salida desbloqueada por victoria; checkpoint antes. No repetir como otro subjefe.

### Soberano: Og
- Silueta/anatomía: gigante humanoide regio de escala abrumadora, rostro envejecido, pelo y barba grises, corona de hierro, armadura antigua no mecánica, capa vino y maza inspirada libremente en el lecho de hierro.
- Ataque: fase I fuerza y ondas; II poder sobrenatural y escoltas; III resistencia desesperada, ancla expuesta.
- Ventana de respuesta: combinar tres roles, cerrar las anclas del trono y castigar ventanas justas.
- Fases propuestas (ajustar al perfil y animaciones; no cambiar anatomía):
  - Fase 1: ondas y fuerza física de Og, primer vínculo se expone; desplazamiento entre columnas.
  - Fase 2: poder de retorno y escoltas; segundo vínculo, fachadas D2/D3 controladas, corredor seguro permanece.
  - Fase 3: resistencia desesperada y tercer vínculo expuesto, no hay resurrección posterior; caída de Og y epílogo.
- Checkpoint antes del encuentro.

## Destrucción
Og derriba fachadas evacuadas y columnas previstas; cada fase modifica coberturas y abre un tramo. Trono y anclas usan estados controlados; no destruir ruta de epílogo. Aplicar D0–D3 según manual. No bloquear ruta principal ni objetivos obligatorios. Activar colisiones, navegación y checkpoints con cada estado.
## Narrativa
Og: «No volveré al silencio». David: «No gobernarás a los vivos para escapar de él».
Og cae, su cuerpo no regresa; epílogo de refugios reabiertos y reparación humana. No hay otro jefe.
## Arte y producción
- Lámina regional: `conceptos/campana_lineal/basan.png`, panel 3 desde arriba; la lámina es referencia, no plano técnico.
- Prompt en `prompts/paisajes/basan_3.md`; kit regional en `kits/basan.md`.
- Construir primero blockout, verificar la cámara y escala real de David, luego modular y texturizar. Preparar colisión, zona de navegación y punto seguro para cada tramo.
- Validar objetivo, desvío opcional, checkpoint de subjefe, destrucción y transición a `epilogo`.

## Hitos de misión implementables
- o01 · b04 · Localizar tres vínculos y habilitar trono
- o02 · b06 · Romper tres vínculos durante las fases de Og

La puerta del tramo exige los hitos vinculados y, si corresponde, la derrota del encuentro. El nivel concluye después de todos los hitos y la salida.

## Croquis de flujo (blockout, no a escala)
```text
[b01] Puerta interior [CP]
  ↓
[b02] Avenida de la capital
  ├── DESVÍO OPCIONAL → regreso al tramo
  ↓
[b03] Patio de Rafá [CP]
  ↓
[b04] Patios de los vínculos
  ↓
[b05] Terraza del trono
  ↓
[b06] Salón de Og [CP]
  ↓ SALIDA HABILITADA
```
