# Diseño de niveles (objetivo de producción)

## Gramática
La campaña es lineal para que el arco narrativo y la dificultad crezcan de forma verificable. Cada misión: llegada (landmark + briefing), 1–2 encuentros de enseñanza, encuentro de dominio, jefe, resolución narrativa y checkpoint. La versión actual monta una arena con plataformas y colisiones propias por frente, oleadas y ocho peligros con aviso previo. Incluye ráfaga, arena que ralentiza, derrumbe, grieta térmica, niebla cortante, crecida, fractura y resonancia. Son impactos de huella rectangular bloqueada, no simulaciones físicas de viento, agua ni terreno. El prólogo no tiene peligro extra. La meta final es sustituir cada arena por un tramo de llegada, combate y salida conectados, conservando EnemyDirector, WaveDirector y el contrato de nivel.

| Misión | Llegada y descubrimiento | Arena / elevación | Enseña | Validación del diseño |
|---|---|---|---|---|
| 1 | corredor de la ciudad bajo la torre | cuatro zigurats, claro central 64m | controles, esquiva, ejecución, lanza, siete sellos | Og puede derrotarse sin daño inevitable |
| 2 | acueducto y estelas que hablan | arco alado, dos semicírculos de cobertura | paciencia y castigar recovery | jugador ve el aviso antes de cada ataque |
| 3 | entrada del eclipse | tres islas elevadas, bancos de arena | dash aéreo y distancia | ruta segura nunca supera alcance disponible |
| 4 | talleres de autómatas caídos | dos galerías y columnas escalables | doble salto y caída hacia debilidad | objetivo legible desde suelo |
| 5 | grieta glacial | plataformas unidas, fuego alternante | rebote y decisiones de ruta | aviso térmico y recuperación suficientes |
| 6 | puertas de bosque | anillos de faroles, niebla leve | lectura de Oni y sonido | telegráfico jamás desaparece con camuflaje |
| 7 | compuertas de represa | canales y plataformas altas | gestión de multitudes, ejecución | reinicio no permite que se multiplique sin límite |
| 8 | terrazas del gigante fósil | arena en andenes, miradores | lanza y anticipación | transición de terreno señalizada; no mareo |
| 9 | ascensión a reactor | doce estaciones de alianza | síntesis de todo, pausas para aliados | final sin mecánica nueva no enseñada previamente |

## Bloqueo de geometría
Arena original de 64×64 m; perímetro de 5m. Objetivos: 4–6 m de ruta transitable, refugios que no obliguen a saltar, puntos de spawn a 12–24 m y fuera del volumen ocupado; nunca añadir colisión a mallas puramente ornamentales sin probar navegación. En encuentros de producción, usar una escena de misión propia y perfiles Resource, no duplicar Player ni AI. Escalar el enemigo y su hurtbox conjuntamente si cambia la altura.

## Progresión
Primer acto 3×15 min; segundo 4×18 min; tercero 2×25 min. Meta aproximada 2.5–3h de primera partida, revisar con QA; el prototipo de oleadas será más corto. La selección de MECA y las reliquias están disponibles. Se guarda la campaña después de elegir una de tres reliquias entre oleadas y al cerrar cada capítulo.

## Guion de radio complementario (para grabación futura)
- Neo-Babylon, entrada: Mara «Esperá a que confirme el corredor». Elías «No hace falta». Og, fase III: «Todo lo que sube me pertenece».
- Mesopotamia, pausa: Anahit «No podemos contenerlo todo». Naira «Entonces elegimos a quién ayudar primero».
- Egipto: Samir «La ausencia de una voz también es un testimonio». Mara «Conserven las señales».
- Grecia: Iona «Podríamos usar esta fragua». Luc «¿Y construir otras jaulas?».
- Norte: Mila «Necesito relevo, no una estatua». Elías «Voy con vos».
- Japón: Killa «No es él. Esa voz no sabe quién soy». Eira «Volvamos juntos».
- India: Dami «Llegamos tarde al agua». Arun «Pero no a quienes todavía esperan».
- Américas: Lia «No es nuestro archivo. Devolvámoslo».
- Hermón: Reactor «Una sola historia. Un solo futuro». Elías «No. Doce voces. Nadie queda atrás». Mara: «La señal es libre».

## Cinemáticas finales (storyboard)
Inicio: plano general de torre, corte al ensamblaje de la mano del MECA, consola con siete indicadores, Mara por radio, cámara se ubica detrás del jugador.
Cierre de cada frente: luz del núcleo se extingue, corte a la baliza, voz de aliado, una señal se une a las anteriores. Evitar 9 cinemáticas redundantes: duración 10–20 segundos, saltables.
Final: doce estaciones encendidas en orden; el protagonista abandona el centro y se une a la formación. La Torre queda sin luz. Vista de refugios recuperando comunicación. Amanecer. Créditos.

La versión jugable incluye una toma de llegada por frente y un cierre animado en Hermón. Los diálogos aparecen en subtítulos y se pueden omitir con Espacio o Esc. El guion de grabación y los planos adicionales del storyboard quedan como referencia para una futura producción.
