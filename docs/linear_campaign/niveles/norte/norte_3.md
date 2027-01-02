# 15 · Forja de Muspel
**Distrito:** Ciudad de forjas de Muspel
**Hito:** Horno antiguo entre lava y hielo
**Duración objetivo:** 18–28 min (estimación de diseño).
## Paisaje, arquitectura y ruta
Aldea volcánica, talleres de piedra, almacenes, hornos antiguos y plataformas entre hielo y lava.

Ruta lineal dirigida: Barrio de talleres → Puente térmico → Grieta de Níðhöggr → Patio de válvulas → Plataforma de forja → Plaza de Surtr.
1. **Barrio de talleres** — entrada; puerta: alcanzar salida local · checkpoint
2. **Puente térmico** — avance; puerta: alcanzar salida local; hitos: o01
3. **Grieta de Níðhöggr** — subjefe; puerta: vencer subjefe · checkpoint
4. **Patio de válvulas** — avance; puerta: alcanzar salida local; hitos: o02
5. **Plataforma de forja** — objetivo local; puerta: cumplir hitos locales; hitos: o03
6. **Plaza de Surtr** — soberano; puerta: vencer soberano + todos los hitos · checkpoint
## Misión
- Obligatorio: Enfriar dos pasos, liberar las válvulas y cerrar el nodo de Muspel.
- Vencer a Níðhöggr; vencer a Surtr y activar la salida final del encuentro.
- Opcional: Recuperar registro térmico del taller. Microdesvío desde el segundo tramo al objetivo opcional y regreso al mismo tramo; nunca evita una puerta obligatoria.
- Patrullas disponibles: Jötunn menor (frontal), Draugr renacido (presión), Lobo del fiordo (flanqueo), Brasa de Muspel (zona). Seleccionar por espacio; no llenar todos los tramos.
## Encuentros
### Subjefe: Níðhöggr
- Orgánico, no meca: dragón negro de piel rugosa y espinas, raíces entre dientes.
- Mecánica canónica: garras y ataque de cola; usar cobertura.
- Señal anticipada legible, ventana de castigo y salida desbloqueada por victoria; checkpoint antes. No repetir como otro subjefe.

### Soberano: Surtr
- Silueta/anatomía: gigante de piel carbonizada de color carbón, fisuras cálidas orgánicas sobrenaturales, cabellera rojiza y espada de hierro; sin maquinaria.
- Ataque: tajo ardiente, ondas bajas, impacto que enciende zonas.
- Ventana de respuesta: alternar alturas y castigar tras sobrecalentamiento sobrenatural.
- Fases propuestas (ajustar al perfil y animaciones; no cambiar anatomía):
  - Fase 1: combate en plaza de piedra con señales de calor.
  - Fase 2: Surtr rompe muros de talleres y activa paneles de lava avisados; válvulas mantienen paso frío.
  - Fase 3: ruta a la exposición del vínculo, atacar a Surtr en ventana de recuperación; retirar por puente estable.
- Checkpoint antes del encuentro.

## Destrucción
Muros de talleres se rompen; suelo de lava se activa por paneles avisados, no destrucción indiscriminada. Aplicar D0–D3 según manual. No bloquear ruta principal ni objetivos obligatorios. Activar colisiones, navegación y checkpoints con cada estado.
## Narrativa
Ragnar: «La memoria se lleva con nosotros».
Los supervivientes ofrecen una ruta hacia Monte Ōe.
## Arte y producción
- Lámina regional: `conceptos/campana_lineal/norte.png`, panel 3 desde arriba; la lámina es referencia, no plano técnico.
- Prompt en `prompts/paisajes/norte_3.md`; kit regional en `kits/norte.md`.
- Construir primero blockout, verificar la cámara y escala real de David, luego modular y texturizar. Preparar colisión, zona de navegación y punto seguro para cada tramo.
- Validar objetivo, desvío opcional, checkpoint de subjefe, destrucción y transición a `japon_1`.

## Hitos de misión implementables
- o01 · b02 · Enfriar pasos (2)
- o02 · b04 · Activar válvulas
- o03 · b05 · Aislar nodo

La puerta del tramo exige los hitos vinculados y, si corresponde, la derrota del encuentro. El nivel concluye después de todos los hitos y la salida.

## Croquis de flujo (blockout, no a escala)
```text
[b01] Barrio de talleres [CP]
  ↓
[b02] Puente térmico
  ├── DESVÍO OPCIONAL → regreso al tramo
  ↓
[b03] Grieta de Níðhöggr [CP]
  ↓
[b04] Patio de válvulas
  ↓
[b05] Plataforma de forja
  ↓
[b06] Plaza de Surtr [CP]
  ↓ SALIDA HABILITADA
```
