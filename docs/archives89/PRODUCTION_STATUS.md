# Archives ’89 · Estado de la alpha jugable

Revisión del 1 de enero de 2027 en el árbol de trabajo. La entrada ahora abre el menú principal de Armageddon, con páginas para jugar, opciones y red local. No se publicó una versión comercial.

## Qué se puede jugar

F5 abre el menú principal. Jugar lleva a campaña, simulador o Supervivencia; el hangar de Historia conserva la selección de MECA y las rutas de partida. Las opciones guardan volúmenes independientes para música y efectos, volumen general, sensibilidad, pantalla completa, resolución, MSAA, sincronización vertical y sacudida de cámara.

Multiplayer LAN usa ENet y admite un anfitrión y hasta tres invitados. La sala comparte nombres, altas y desconexiones. El anfitrión inicia Supervivencia para todos y cada jugador ve las posiciones y animaciones de los otros pilotos. La IA, la vida de los enemigos y el progreso todavía se simulan localmente en cada copia; el grupo comparte arena y presencia, pero aún no comparte una campaña cooperativa autoritativa. La conexión entre dos procesos locales no se pudo confirmar en este entorno aislado, así que el lobby necesita playtest en una red real antes de considerarse validado.

La campaña empieza en el hangar de los supervivientes y termina en Basán con Og. Hay 27 operaciones con tres encuentros cada una. Acercate a la señal, vencé a la patrulla y mantené R dentro de la zona. Se guarda al activar cada baliza. Los seis transportes avanzan al despejar el camino si el piloto permanece a menos de 12 m. Las fases segunda y tercera de Og piden romper un vínculo.

David está preseleccionado. Elegí de uno a tres integrantes entre los 24 disponibles desde el comienzo. Arrastrá sobre el modelo para girarlo. El botón de inicio identifica al MECA que se desplegará. Cambiá con 1, 2, 3 o cruceta izquierda, arriba, derecha. Usá Q para la habilidad y E para la disciplina. Esc abre los ajustes. El [registro de 125 fichas](REGISTRO_ASSETS.md) enlaza las fuentes y sus recursos jugables.

## Menú, opciones y LAN

La pantalla principal está en [main_menu.gd](../../ui/main_menu.gd), usa la paleta de carbón, hueso y oro viejo y presenta el GLB de David en el hangar de vista previa. El menú de pausa se mantiene en combate y conserva sus ajustes. La prueba [menu_test.tscn](../../tests/menu_test.tscn) valida carga de la página, opciones y estructura del lobby. Falta verificar el transporte ENet y la partida con dos equipos conectados a una LAN.

## Artes de combate

El [repertorio de cada MECA](ARTES_Y_ARMAS.md) incluye tres especiales y una definitiva. Los 24 modelos suman 722 clips, con 30 por unidad y dos adicionales de levitación para Merlin. Hay familias compartidas de movimiento y de impacto. La selección del elemento se conserva por puesto durante la misión. La flotación de Merlin afecta al modelo y mantiene el cuerpo físico sobre el terreno.

[La prueba de artes](../../tests/arts_test.gd) complementa la de maniobras con daño, animación, costes, proyectiles a distancia, drenaje, bloqueo de la definitiva y umbral de fase. La captura de demostración de Merlin usa una tropa inmóvil de entrenamiento y recarga Gracia entre conjuros para mostrar los cuatro en una toma.

## Enemigos de Historia

Los [nueve reinos](PODERES_ENEMIGOS.md) suman 92 técnicas. Se usa una por tropa y subjefe y tres por soberano. El generador [realm_arts.py](../../tools/realm_arts.py) establece la coreografía de cada ficha al ejecutar `python3 tools/story_data.py`. Los gestos del rig provienen de los 15 clips existentes. El desplazamiento, el vuelo balístico, el giro, el orden de los impactos y la respuesta se combinan en Godot.

La [prueba de técnicas](../../tests/realm_arts_test.gd) comprueba en una arena controlada la decisión de la IA, la animación, la inmovilidad de las marcas, el impacto, la evasión y la cancelación. También cubre las réplicas de Raktabija, la curación del custodio y las ventanas de daño adicional. Historia comprueba la escolta de Shuten-dōji y los vínculos de Og. La captura de demostración sitúa a los soberanos cerca del punto de partida de sus escenarios y prepara una fase por rival. No mide la dificultad de una partida de principio a fin.

## Revisión del hangar y de los escenarios

Se sustituyó la entrada del prototipo por [el hangar de Historia](../../ui/sortie.gd). El [generador de retratos](../../tools/render_portraits.gd) usa la cámara de Godot sobre cada GLB. Los 24 retratos se reutilizan durante el combate. Se abrieron en Blender los editables de Ragnar y San Martín. Cada uno tiene 17 huesos, 30 acciones, tres materiales y 16 mallas incluidas las vistas de detalle. El [test de hangar](../../tests/sortie_test.gd) contrasta el nombre, el GLB y el retrato de las 24 unidades y comprueba 27 regiones de ilustración diferentes. La distribución jugable ofrece únicamente Historia. El prototipo y el simulador se mantienen para pruebas y sus menús se crean solo cuando una prueba los solicita. Se excluyeron las diez láminas de catálogo de los ejecutables, conservando las tres de escenarios. Los ejercicios excluyen los zigurats y las plataformas del escenario clásico.

En Linux se eligieron Ragnar y San Martín usando el menú del ejecutable exportado. Se inició la primera misión con San Martín, se hizo el relevo con 1 y se abrió la pausa de Ragnar. El progreso se guardó en una ruta de prueba. F3 permite consultar los contadores.

## Geometría, superficies e iluminación

Se regeneraron los 24 MECAS y los 74 adversarios en Blender, junto con los GLB y los retratos del escuadrón. Las armaduras tienen entre 29 736 y 37 192 triángulos en la malla principal. David pasó de 11 884 a 32 176 y Goliat de 10 260 a 38 248. Las criaturas van de 13 208 a 73 000. El [registro por modelo](REGISTRO_ASSETS.md) permite identificar las más caras. Los ataques, esqueletos y cuerpos de colisión se conservan.

El [acabado](PIPELINE_BLENDER.md#acabado-de-los-modelos-de-historia) combina bordes biselados, oclusión de contacto, superficies de metal y piel y reflejos del entorno. Los escenarios comparten módulos con materiales de piedra, acero y madera, una máscara de sombra junto a las coberturas, relieve de montaña, ramas y corrientes de agua o lava donde corresponde. Se revisaron en pantalla el hangar y capturas preparadas en once etapas. Los diseños de personajes y parte de la arquitectura siguen estilizados.

En una pasada de [Historia](../../tests/story_benchmark.gd) a 1920 × 1080 sin sincronización vertical en la Radeon 610M, cada encuentro tuvo un adversario activo, 80 cuadros de preparación y 150 de muestra. La prueba mantiene vivos a los combatientes. Se usaron dos divisiones de sombra direccional y se excluyó el relieve lejano de la proyección de sombras. No se garantiza un mínimo de 60 FPS ni se extrapolan estos resultados a multitudes.

| Encuentro con el acabado actual | FPS medios | p95 en ms |
|---|---:|---:|
| Hangar, primer refaíta | 58,3 | 18,9 |
| Japón, Shuten-dōji | 59,6 | 18,6 |
| Basán, Og | 61,0 | 18,7 |

## Alcance por fase

| Fase | Estado | Evidencia y criterio |
|---|---|---|
| G0 · Auditoría | Validado en este equipo | 11 suites previas, 937 comprobaciones. Se conservaron prototipo, 13 láminas, manifiesto y partidas. Tres mediciones de carga clásica. |
| G1 · David | Integrado | Fuente Blender, GLB de 32 176 triángulos, altura de reposo de 2,39 m incluida la antena, 17 huesos, 30 clips. Cuatro vistas. El piloto prueba impacto, salto, aterrizaje, relevo y colisión. |
| G2 · Escuadrón | Integrado | 24 perfiles de misión y 24 armaduras, un cuerpo activo y dos reservas. Guardado de formato 2, espera de seis segundos, relevo al caer y restauración de estado. Pruebas de selección inválida, repetición, bloqueo, teclado y evento de cruceta. |
| G3 · Neo-Babylon | Integrado como prototipo | Tres trazados, rescate, comunicaciones y plaza. Goliat tiene escena, perfil de tres fases y modelo propio. |
| G4 · Siete frentes | Integrado como prototipo | 21 etapas. Japón incluye cinco tipos de oni, tengu y Orochi. Los 27 subjefes y 38 tropas de toda la campaña tienen ficha, GLB y estadísticas. |
| G5 · Basán | Integrado como prototipo | Tres etapas, Og con dos vinculaciones defensivas, cierre y epílogo. Nueve escenas de soberano sobre un controlador de fases compartido. |
| G6 · Pulido | En curso | Importación y 20 suites correctas. Render real de Linux, exportación Linux y Windows. Falta validación nativa Windows, pruebas de usuarios, balance y acabado de producción. |

## Evidencia y reproducción

La evidencia de la revisión anterior se conserva en Archives89-Verificacion.zip. Incluye las salidas con comandos y códigos, capturas de la aplicación y recorridos de rendimiento. El archivo previo Archives89-Inspeccion-MECAS.zip contiene 96 vistas de las armaduras y sus informes. El video de inspección dura 106 segundos y reúne modelos y trazados. Las imágenes del catálogo son referencias originales facilitadas con la documentación. Las geometrías nuevas se construyeron localmente. La música del video es la pista del proyecto `audio/babel.ogg`. Revisar permisos del conjunto antes de distribución pública.

Desde la raíz del proyecto se puede repetir la validación con Bash.

```bash
python3 tools/verify_archives89.py
godot --headless --path . --import
for suite in smoke feature campaign hazard checkpoint arsenal guardian movement discipline footwork archives89 pilot relay battalion mission_skill world story sortie arts realm_arts; do
  flags=()
  if [[ ! "$suite" =~ ^(smoke|feature|campaign|hazard|checkpoint|arsenal)$ ]]; then
    flags=(--fixed-fps 60)
  fi
  godot --headless --path . "${flags[@]}" --quit-after 65000 "res://tests/${suite}_test.tscn" || exit 1
done
```

Se registraron 3 129 comprobaciones correctas contando las líneas OK con o sin sangría. La importación y las 20 escenas terminaron con código 0 y sin advertencias ni errores. [Historia](../../tests/story_test.gd) mueve al personaje entre objetivos y aplica daño programado para recorrer las 27 etapas, verificar los 74 modelos, las fases y el epílogo. La prueba no mide la dificultad ni acredita que alguien haya completado la campaña jugando manualmente. Las pruebas de impacto y relevo ejercitan los actores del juego. La cruceta se probó mediante un evento sintético.

**Entorno de medición.** Void Linux, Ryzen 5 7520U, 7,1 GiB de RAM utilizables, Radeon 610M, Mesa 26.2.8, Godot 4.8 estable, OpenGL Compatibility. Blender 4.5.18 para las fuentes. Mediciones de la integración anterior al cambio de menú. Tres pasadas por prueba con render a 1920 × 1080 y sincronización vertical desactivada. La tabla usa la mediana de las tres medias de FPS y la mediana del percentil 95 de tiempo de cuadro.

| Escena | FPS de cada pasada | Mediana FPS | p95 en ms |
|---|---|---:|---:|
| Clásico, 100 soldados antes | 55,5 / 55,9 / 60,8 | 55,9 | 24,7 |
| Clásico, 100 soldados durante integración | 53,8 / 50,9 / 51,8 | 51,8 | 27,3 |
| Hangar, primer refaíta | 66,5 / 65,2 / 66,4 | 66,4 | 17,6 |
| Japón, Shuten-dōji | 73,4 / 70,8 / 70,8 | 70,8 | 15,9 |
| Basán, Og | 74,4 / 72,6 / 71,3 | 72,6 | 15,9 |

La prueba clásica de estrés quedó por debajo del objetivo de 60 FPS. Las llamadas de dibujo finales variaron entre 166 y 428 en la base y entre 453 y 460 en la segunda tanda. El movimiento de cámara y los actores visibles influyen en la comparación. Los tres encuentros nuevos miden un rival activo tras 80 cuadros de calentamiento y 150 de muestreo. No representan una sesión completa. No se midió por separado el coste de GPU.

En el ejecutable Linux, con datos aislados, se verificaron menú, despliegue, primer combate, pausa y salida. En dos capturas previas de combate el contador marcó 31 con sincronización vertical y 66 sin ella. El arranque final en Linux la desactiva y permite reactivarla en pausa. Las lecturas puntuales son orientativas. La revisión actual mantiene la resolución y el antialiasing y ajusta las divisiones de sombra. Windows se exportó con PCK embebido y se comprobó el ZIP, sin ejecutar el juego en ese sistema.

```bash
godot --path . --disable-vsync res://tests/crowd_benchmark.tscn -- 1080
godot --path . --disable-vsync res://tests/story_benchmark.tscn
mkdir -p build/linux build/windows
godot --headless --path . --export-release Linux build/linux/Armageddon.x86_64
godot --headless --path . --export-release Windows build/windows/Armageddon.exe
```

## Fuentes y límites de arte

Los 98 archivos Blender editables están en `production/blender/models`, separados de la importación de Godot. Los GLB están en `art/models/archives89`. El [verificador](../../tools/verify_archives89.py) comprueba identificadores, enlaces, atributos de vértice, recuentos de triángulos, esqueleto y clips. Para regenerar desde las fichas, usar una copia de trabajo porque los generadores escriben sobre los destinos del mismo ID.

```bash
blender -b --factory-startup --python-exit-code 1 -P tools/blender/david.py -- --asset david --review /tmp/armageddon-david
blender -b --factory-startup --python-exit-code 1 -P tools/nephilim.py -- japon
python3 tools/story_data.py
python3 tools/verify_archives89.py --write
```

Las 21 armaduras posteriores al prólogo comparten un chasis modular y parte del movimiento. Los 74 orgánicos usan familias de anatomía, 15 clips por archivo y patrones comunes. Se necesita revisar deformación, armas, LOD y contacto de cada variante. Las colisiones continúan sobre cuerpos de juego de tamaño controlado. El tamaño de Og en combate se adapta a la arena. Los 27 escenarios se generan con geometría modular, cubiertas, iluminación y rutas propias dentro de un perímetro común. La historia condensa el guion a encuentros, escoltas, radio y anclas.

**Próxima tarea de producción.** Jugar el prólogo sin ayudas de prueba, medir alcance, cámaras y dificultad en la plaza de Goliat, contrastar la lectura del ataque con su hitbox y terminar el arte del hangar antes de extender ese acabado a los demás reinos. Repetir la prueba de 100 soldados con posiciones y cámara deterministas para separar los costes de render y simulación.

## David · revisión de la ilustración

El modelo de alta densidad vive en `production/blender/models/mecas/reference_edition/`. Godot 4.8 abrió el GLB aislado y encontró las seis mallas, los 17 huesos y los 30 clips esperados. La capa tiene pliegues y rasgaduras modelados y está unida al torso. El muestreo de la geometría de las armas encontró vértices bajo el plano de reposo durante varios clips, incluidos ataques aéreos y saltos. Queda pendiente verificar su separación con la altura del controlador de juego, revisar intersecciones de capa y equipo en movimiento y aprobar el parecido de las cuatro vistas antes de integrar esta edición a Historia.

`godot --headless --path . --import` devolvió 0. Las escenas `smoke_test.tscn`, `feature_test.tscn`, `campaign_test.tscn` y `hazard_test.tscn` ejecutadas con `godot --headless --path .` devolvieron 0 y mostraron PASS. El ensayo adicional de humo con `--fixed-fps 60` devolvió 1 con cinco fallos asociados a tiempos de hitstop y de ralentización. El importador registró errores de apertura del puerto de depuración en el entorno aislado. Falta evaluar rendimiento con render real.

La revisión de superficies curvas de David se generó con `/usr/bin/blender` 5.3.1. Godot importó el GLB de revisión aislado con código 0 y encontró seis mallas, 17 huesos y 30 clips. El acabado se evalúa en Blender. La aprobación artística y la comprobación de la capa y las armas en movimiento siguen pendientes.

El nuevo encargo se detiene en la [etapa 1 de análisis y despiece](../../production/blender/reviews/david_reference_analysis/01_DESPIECE.md) hasta que el autor apruebe las cotas. Los modelos de las dos revisiones anteriores sirven de diagnóstico. El alcance para Godot se fija en 30 000–60 000 triángulos y se comprobará en la etapa de exportación.

El [blockout de David](../../production/blender/reviews/david_blockout/02_REVISION.md) tuvo dos rondas de correcciones a partir del frente. La revisión incluye las cuatro vistas y una silueta comparada. La lámina trasera y sus perfiles se incorporaron en dos rondas adicionales. La capa deja visible la mochila y la boleadora tiene una jerarquía independiente del lanzador, verificada en Blender. El torso final espera aprobación.

La [etapa 3 · torso de David](../../production/blender/reviews/david_torso/03_REVISION.md) se modeló y revisó en dos rondas. La fuente de Blender contiene el armazón, el peto, el abdomen, los actuadores y la mochila de propulsores. Se verificaron 126 mallas base cerradas y 110 666 triángulos evaluados en el maestro. El personaje completo para Godot conserva el objetivo de 30 000–60 000 triángulos. La etapa 4 espera aprobación.

La [etapa 4 de David](../../production/blender/reviews/david_character/04_REVISION.md) reúne el torso aprobado con casco, corona, brazos, piernas, capa y equipo. Blender 5.3.1 abrió el maestro y verificó su envolvente de 2,509 m y la suelta independiente de la boleadora. Quedan pendientes de aprobación la preparación de juego, la reducción a 30 000–60 000 triángulos y el GLB de la etapa 5.

La [etapa 5 de David](../../production/blender/reviews/david_game/05_EXPORTACION.md) entregó el paquete para Godot. El personaje usa 56 898 triángulos y la boleadora independiente 1 388. Godot 4.8 importó ambos GLB, encontró 17 huesos y 30 clips, verificó los materiales horneados y comprobó que el socket sigue el ataque de la mano mientras el accesorio separado conserva su transformación. El rendimiento y las intersecciones de la capa durante una partida con el nuevo modelo siguen pendientes de evaluación visual en juego.

### Portada, HUD y repertorio ilustrado

El menú usa la portada de Neo-Babylon suministrada por el autor. Repertorio ofrece las artes de los 24 MECAS con teclas del InputMap y costes de Gracia de los recursos. El HUD incorpora una placa de piloto, indica el integrante activo del escuadrón y muestra la fase que informa el guardián. Queda pendiente ilustrar las demás artes y revisar las pantallas a 720p y 1080p.

### Campaña urbana · piloto de Murallas de Gat

El [paquete urbano del autor](../urban_campaign/README.md) queda como diseño de referencia. Neo-Babylon 02 incorpora un primer trazado jugable de mercado, plazas de los fortines, canal superficial con cruces, rampa a una azotea y puerta monumental. El briefing usa el concepto urbano del paquete. El piloto ocupa el perímetro de 64 m del prototipo y conserva la progresión por balizas de Historia y los encuentros de Sihón y Anac. Quedan pendientes las rutas con objetivos en orden libre, la destrucción D2/D3, el kit de Blender y la revisión humana de movilidad y cámara.

### Campaña lineal · Neo-Babylon 01

Historia abre ahora un Hangar de los supervivientes de seis tramos, con tres relés, dos grupos de técnicos, Sihón y una salida condicionada por los hitos. El patio opcional se abre rompiendo la chapa. Los checkpoints y el combate se verifican en la prueba de Historia. Gat conserva su trazado anterior y a Anac. El [registro del piloto](../linear_campaign/ESTADO_PILOTO.md) identifica las piezas provisionales, los límites de las pruebas y el trabajo pendiente.

### Coreografía de los MECAS

Los 24 chasis de Historia tienen perfiles propios de guardia, contrapeso y recogida de piernas en las animaciones. El perfil se aplica a una copia de los clips al montar el modelo del piloto. La presentación toma la tradición y el equipo del catálogo. Las poses son una interpretación ficticia para el juego. El realismo visual y la holgura de las armas se tienen que revisar en pantalla.

### Ambientación y escala de encuentros

Historia incorpora carretillas, toneles y suministros en bordes despejados. El Hangar lineal tiene ubicaciones propias. Los soberanos de Historia tienen un factor uniforme de escala de 1,20 y los subjefes de 1,14. El factor se aplica al cuerpo y a las zonas de golpe. La prueba de Historia completó los 27 niveles con estos cambios.

Historia diferencia la utilería de los nueve reinos. Los objetos decorativos se agregan en los bordes del trazado y el Hangar lineal usa ubicaciones propias. El repertorio es una interpretación del mundo ficticio de Archives ’89.

### Iluminación y atmósfera regional

Los escenarios de Historia usan luz principal y rebote ajustados a nueve paletas, con variaciones de orientación, energía, exposición y bruma por etapa. Japón tiene pétalos de sakura. El Norte tiene copos, India lluvia, Américas hojas, Grecia y Basán brasas, y Neo-Babylon, Mesopotamia y Egipto polvo. Los efectos son ambientales y usan el renderizador Compatibility.

### Ritmo de los soberanos de Historia

Los nueve soberanos atacan con pausas más cortas entre secuencias y causan más daño con sus artes. Conservan las marcas de aviso y las recuperaciones de las artes. Los patrones de cierre se distinguen por su cadencia.

| Soberano | Coreografía ficticia |
|---|---|
| Goliat | Guardia frontal de campeón y tres jabalinas espaciadas. |
| Pazuzu | Presión giratoria del viento con cuatro impactos alrededor del centro. |
| Apofis | Ataques serpentinos y espiral de cinco impactos que se abre. |
| Tifón | Golpe central seguido de dos coletazos separados. |
| Surtr | Dos cruces de fuego, con una pausa entre ambos. |
| Shuten-dōji | Guardia con kanabō, revés tardío y réplica corta. |
| Vritra | Canales de presión que golpean los flancos por separado antes del cierre. |
| Cipactli | Cinco temblores que llegan cada vez más separados. |
| Og | Ondas de impacto espaciadas con un remate tardío. |

### Sonido de ataques

Los golpes, disciplinas y artes de los MECAS tienen timbres ligados al equipo. Los ataques de enemigos y los sucesivos impactos de las artes reproducen su firma en el momento de ejecución. Los avisos utilizan una voz reservada y conservan su volumen ajustable.

### Templos de los soberanos

Cada tercera etapa de reino tiene un conjunto ceremonial propio junto al patio del soberano. Gat tiene una capilla fortificada, Pazuzu un zigurát, Apofis pilonos con columnas, Tifón un templo columnado, Surtr un salón de la fragua, Shuten-dōji un santuario de cubiertas escalonadas, Vritra una torre ceremonial con agua, Cipactli una plataforma escalonada y Og un recinto megalítico. Son exteriores de fondo. El encuentro conserva su patio, sus rutas y sus colisiones.

El hangar de Historia y el repertorio incorporan un botón Origen. Abre la tradición y una historia breve del MECA seleccionado. Las 24 fichas cuentan el origen ficticio de los chasis y su vínculo con el escuadrón.

Escipión tiene un maestro editable de estudio con gladius emisivo, scutum, capa y seis pila con pivotes propios. El acabado fino, la optimización, el rig y la integración quedan pendientes.
