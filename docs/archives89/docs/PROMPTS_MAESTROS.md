# Prompts maestros para producir assets originales

## MECA / humano
```text
ORIGINAL ARMAGEDDON — Mechanical Archives '89. Late 1980s/early 1990s Japanese military OVA cel animation and Real Robot powered armor, functional human-built military hardware; interlocking weathered plates, hydraulic cylinders, visible hoses, rivets, vents, thick analog metal casings, monochrome green/amber CRT status indicators, restrained stencils, hand-inked technical linework, hard high-contrast two-tone cel shadows, restrained airbrushed metallic highlights, subtle film grain. Muted olive drab, gunmetal and accent palette specified; no copying existing franchise characters. Human-pilot scale, plausible sealed cockpit, visible maintenance access. No divine wings, magic halo, or shapeless fantasy armor.
Production orthographic turnaround: same character front, true side, back, 3/4 view; same anatomy and silhouette in every view, flat warm-gray light, no floor clutter, full body uncropped, separate weapons, neutral A-pose or species-appropriate neutral stance, no readable labels, no logos. Include separate closeup of face and key construction/anatomy if space permits.
```

## Nefilim orgánico
```text
ORIGINAL ARMAGEDDON — living organic Nephilim, fantasy military OVA animation, hand-drawn late 1980s/early 1990s cel look, sharp ink lines, high-contrast cel shadows, subtle film grain, muted earth colors. Organic flesh, muscles, scales, hair, feathers, bones, horns and scars, visually consistent with the relevant folklore's documented silhouette, non-graphic age-rating-conscious depiction. Ancient handcrafted armor, cloth, wood, leather and iron are allowed when appropriate. NO robots, cybernetics, mechanized joints, CRTs, glowing circuits, pistons or electronic implants. No religious caricature, no copying existing franchise art.
Production orthographic turnaround: same character front, true side, back, 3/4 view; same anatomy and silhouette in every view, flat warm-gray light, no floor clutter, full body uncropped, separate weapons, neutral A-pose or species-appropriate neutral stance, no readable labels, no logos. Include separate closeup of face and key construction/anatomy if space permits.
```

## Escenario
```text
ORIGINAL ARMAGEDDON environment concept, authentic late 1980s/early 1990s Japanese OVA hand-painted background, sharp industrial structure ink, cel-style shadows, atmospheric painted distance, subtle film grain, muted olive, steel, natural stone and region-specific colors. Human infrastructure alone is mechanized: CRT radio stations, exposed pipes, cranes, analog equipment. Nephilim domains are natural/ancient stone, biological creatures and non-electronic supernatural phenomena. Wide 16:9 cinematic establishing shot with clear navigation route, human-powered armor silhouette for scale, distinct foreground/midground/background, no logos, no readable text, no copying franchise maps.
Separate environment kit sheet: matched architectural modules, readable floor materials, wall, doorway, stairs, cover, landmark, silhouette silhouettes, safe paths. No enemy machinery.
```

## Reglas de generación
- En prompts individuales encontrar el sujeto, roles y paletas únicos. No pegar imágenes de franquicias para reconstruir sus activos.
- Para conceptos de folclore, consultar FUENTES.md, dibujar la anatomía de referencia y luego producir la adaptación original. No redibujar una ilustración protegida ni vender reproducciones.
- Primero una hoja por personaje. Después revisión de proporciones y ortografía visual; vistas coherentes en la misma malla.
- Imagen → Blender (modelado/retopología, rig por especie, UVs, materiales, LOD, colisiones) → GLB → Godot. Las imágenes no crean modelos 3D por sí solas.
- Real Robot sólo para equipamiento humano. Para Nefilim, reforzar ANATOMÍA ORGÁNICA y excluir piezas hidráulicas, CRT, cableado y circuitos.
- Ajustar escala según la cámara, no reproducir altura literal de los textos antiguos.
- Render target: 3D cel shading con contorno, sombreado por rampas y texturas mate; la capa de grano del cine es opcional y nunca debe tapar el telegrafiado.

## Prompt de continuidad para Codex
Lee AGENTS.md, CLAUDE.md y los documentos del directorio archives89. Conserva el código funcional de Godot; los nuevos diseños sustituyen el canon artístico y narrativo anterior. Implementa en una rama nueva. Primero piloto David Blender→Godot y sistema de escuadrón de tres MECAS humanos con datos originales (ambos gates), después 3 niveles del prólogo y jefe Goliat, luego recorremos los siete reinos y Basán. Og es el último jefe. No generar bosses robóticos ni alterar el total de 24 MECAS y nueve soberanos. Usa archivos JSON como especificación inicial, conviértelos a Resources tipados; no inventes gameplay terminado. Crea tests de selección y relevo antes del primer encuentro, prueba automática de guardado y acceso a cada nivel. Diseña los 27 subjefes y las tropas con composiciones y rigs únicos; no reetiquetes la malla de Og. Mantén el renderer GL Compatibility y mide rendimiento real. Consulta las fuentes del folclore y las licencias de assets. Ejecuta import, smoke, feature, campaign y hazard; amplía los tests a la nueva estructura. Cada PR debe incluir cambios, evidencia y límites. No publicar ni fusionar sin autorización.
