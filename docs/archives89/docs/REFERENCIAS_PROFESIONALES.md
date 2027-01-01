# Investigación profesional y repositorios

Consulta web: 31 de diciembre de 2026. Selección por pertinencia, mantenimiento y documentación, no un ranking universal ni afirmación de que sus autores avalan ARMAGEDDON. Ningún repositorio externo ha sido instalado ni su código/assets se han copiado. No ejecutar agentes, scripts ni MCP de terceros sin inspeccionar contenido; fijar versiones y registrar licencias.

| Fuente verificable | Qué estudiar y aplicar | Adopción |
|---|---|---|
| [Godot Engine demos (MIT)](https://github.com/godotengine/godot-demo-projects) | demos 3D, AnimationTree, navegación, escenas y Control | referencia principal, fijar rama compatible |
| [Godot Third Person Shooter demo](https://github.com/godotengine/tps-demo) | cámara, composición tercera persona, niveles y luz | estudiar, no trasladar assets sin revisar licencias |
| [GDQuest third person controller](https://github.com/gdquest-demos/godot-4-3d-third-person-controller) | controlador 3D, separación de presentación y gameplay | contrastar, no sustituir nuestro FSM estable |
| [Godot MultiMesh](https://docs.godotengine.org/es/4.x/classes/class_multimesh.html) | instanciado GPU y límite de luces/culling por batch | agrupar por zonas y materiales; medir |
| [Godot referencia de importación 3D](https://github.com/godotengine/godot-docs/blob/master/tutorials/assets_pipeline/importing_3d_scenes/available_formats.rst) | glTF/GLB y Blender | GLB estándar, sin añadir exporter experimental |
| [Microsoft TRELLIS.2](https://github.com/microsoft/TRELLIS.2) | generación de malla y materiales desde imagen | experimento externo, exige GPU y limpieza; verificar licencias de código, pesos, salida y dependencias |
| [Microsoft TRELLIS](https://github.com/microsoft/TRELLIS) | alternativa image-to-3D | comparar 5 objetos antes de elegir |
| [inkle ink](https://github.com/inkle/ink) | escritura interactiva y recombinación | adoptar patrones de escritura; runtime externo no necesario |
| [Dialogic 2 (MIT)](https://github.com/dialogic-godot/dialogic) | diálogos y personajes Godot 4.5+ según README | opcional después de estabilizar campaña |
| [GUT](https://github.com/bitwes/Gut) | unit tests GDScript, escenas y ejecución CI | tests nativos primero, si se adopta fijar compatibilidad |
| [gdUnit4](https://github.com/godot-gdunit-labs/gdUnit4) | pruebas de escena, mocks, assertions | alternativa a GUT; no ambos |
| [Anthropic Skills](https://github.com/anthropics/skills) | estructura SKILL.md, instrucciones, referencias, workflows | patrones, no instalar catálogo indiscriminadamente |
| [OpenAI Plugins](https://github.com/openai/plugins) | ejemplos vigentes de skills y plugins Codex | referencia; sin instalar dependencias |
| [OpenAI Skills](https://github.com/openai/skills) | repositorio previo de skills; README indica deprecación | consultar historial, preferir Plugins |

## Método para agentes
Las competencias profesionales están separadas por responsabilidad y entregable; no se finge que un prompt sea un profesional premiado. Se conservan los 7 agentes Claude originales y se agregan 8 perfiles de producción locales y una skill compatible con el formato Agent Skills. Los perfiles se basan en convenciones de proyecto y las referencias anteriores, no son copias de agentes privados de estudios. Se pueden usar desde Claude Code; para Codex, el AGENTS.md y la skill proporcionan un contexto portable y un flujo de trabajo.

## Política de incorporación
- Si un repo externo pasa la revisión, crear ADR: URL, commit/tag, licencia, motivo, dependencia, pruebas, eliminación limpia.
- No mezclar versión 3.x con 4.x; el proyecto declara 4.7 y se ha probado en 4.8.
- Separar licencia de código, modelos, fuentes, música, texturas, modelos generativos y datasets. Registrar atribución y restricciones antes de exportar o vender.
- No hay confirmación de autorización comercial de servicios externos ni de normas de GameJolt en este paquete. Consultarlas antes de publicar.
