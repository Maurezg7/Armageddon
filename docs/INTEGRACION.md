# Integración y uso local

La carpeta ya incorpora la campaña alfa. El parche aportado describía el mismo cambio que el ZIP y partía de otra revisión. Se verificó que el parche inverso aplicara sobre el contenido del ZIP. Se usó esa versión completa como base, se conservaron las mejoras locales del HUD y el suelo y se añadieron los cambios de jugabilidad, animaciones y sonido. El parche original no se debe aplicar de nuevo.

## Abrir el proyecto

1. Descomprimí el proyecto si partís del ZIP de entrega.
2. Importá `project.godot` en Godot 4.8 y esperá la importación de las escenas 3D y el audio.
3. Con F5 se abre el hangar. Seleccioná un MECA y elegí campaña o Supervivencia.
4. En la campaña, la elección de una reliquia guarda la oleada siguiente. La opción Nueva campaña pide confirmación antes de reemplazar el progreso.

Godot guarda el avance en `user://armageddon_campaign.cfg` y los ajustes en `user://armageddon_settings.cfg`. Los archivos de partida se mantienen fuera del proyecto. Se leen las partidas anteriores que solo contienen capítulo y estado de finalización.

## Generar ejecutables

Se necesitan las plantillas de exportación de Godot 4.8 para las plataformas elegidas. Los perfiles incluyen los recursos dentro del ejecutable.

```sh
mkdir -p build/linux build/windows
godot --headless --path . --import
godot --headless --path . --export-release Linux build/linux/Armageddon.x86_64
godot --headless --path . --export-release Windows build/windows/Armageddon.exe
```

Para reproducir las pruebas y consultar sus límites, leé `VERIFICACION.md`. Los archivos originales de Blender se entregan por separado para mantener la importación de Godot independiente de la instalación de Blender.
