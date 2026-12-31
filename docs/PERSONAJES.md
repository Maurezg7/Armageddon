# Reparto y diseño de personajes

Los nombres de piloto son propuestas originales de ficción. Adán David designa la máquina, no al personaje histórico. Los emblemas son simbólicos y no afirman representar a las culturas reales. Las 24 agrupaciones del documento original ya sumaban 24; para no duplicarlas, México y Corea son colaboradores de la red de rescate y no dos agrupaciones adicionales. Evitar esencialismos: personalidad e ideales surgen de las decisiones, no de la procedencia.

| # | MECA / piloto | Diseño y paleta | Arma / habilidad diseñada | Arco y capítulo de incorporación |
|---|---|---|---|---|
| 1 | Adán David / Elías | Judá, león de marfil y oro viejo; armadura angulosa | espada, honda simbólica / Lanza de Belén | empieza solo, aprende a escuchar; Neo-Babylon |
| 2 | Aguas / Anahit | Rubén, curvas mecánicas en bronce y verde agua | cadenas / Diluvio: arrastre | teme perder control, se deja ayudar; Mesopotamia |
| 3 | Celo / Iona | Simeón, hombreras afiladas bronce y hueso | dos hojas / Juicio: contraataque | venganza → disciplina; Grecia |
| 4 | Pectoral / Samir | Leví, doce gemas con lapislázuli y marfil | báculo / Urim y Tumim: campo de soporte | certeza → escucha; Egipto |
| 5 | Sierpe / Naira | Dan, placas negras cobre y cola articulada | látigo-hoja / Emboscada: trampa | secreto → confianza; Mesopotamia |
| 6 | Gacela / Eira | Neftalí, casco fino, aletas, plata verdosa | arco corto / Mensajera: movilidad aérea | huir → regresar por otros; Japón |
| 7 | Legión / Luc | Gad, torso ancho, acero y terracota | alabarda / Muro de Gad: defensa | obediencia ciega → responsabilidad; Grecia |
| 8 | Olivo / Mila | Aser, musgo y oro, dos escudos | escudo doble / Aceite: protección | aguantar sola → pedir relevo; Norte |
| 9 | Yugo / Dami | Isacar, hierro y ocre, manos pesadas | martillo / Carga: ruptura | fuerza → cuidado; India |
| 10 | Nave / Lia | Zabulón, azul mineral, bobinas | arpón / Andanada: control a distancia | distancia emocional → compromiso; Américas |
| 11 | Arquero / Arun | José, jade y latón, arco alto | arco largo / Siete espigas: precisión | cálculo → fe en el juicio ajeno; India |
| 12 | Lobo / Killa | Benjamín, obsidiana y cobre, perfil rápido | garras y hoja curva / Aullido: marca | duelo → aceptar pérdida; Japón |

**Mara (NPC):** jefa de comunicaciones, humana sin armadura, dirige desde un refugio subterráneo. Habla con datos, no profecías. Lleva abrigo de trabajo carbón, brazalete con 12 contactos, auricular reparado. Es contrapunto de Elías y quien abre/cierra el relato.

**Elías:** piloto de Adán David. Voz concisa; al inicio responde «yo voy», al final pregunta «¿cómo lo hacemos?». Conserva un relicario con un mapa incompleto, no un objeto mágico. Su error del capítulo 6 debe tener una consecuencia emocional: una señal falsa sólo se descubre al escuchar a Lobo.

## Guardianes
En esta ficción son máquinas custodias cuyos nombres vienen de cómo sus testigos recordaron sus formas. No son deidades reales ni miembros de una etnia.
| Guardián | Silueta y paleta | Personalidad dramática | Diseño de fases final |
|---|---|---|---|
| Og | rey mineral, corona rota, maza de hierro | fuerza que reclama obediencia | tajo / onda baja / embestida en cadena |
| Pazuzu | placas aladas de bronce, máscara rota | voces sin nombre | abanico de viento, embestida, pausa de exposición |
| Apofis | serpiente mecánica negra, cobre turquesa | devora recuerdos | serpenteo, onda de arena, núcleo durante eclipse |
| Tifón | coloso de mármol y bronce | fabrica cuerpos vacíos | puños, placas rotas, puntos débiles elevados |
| Surt | hielo negro con fisuras cálidas | sacrifica futuro por energía | suelo caliente, onda baja, sobrecarga |
| Shuten | máscara de hierro rojo | imita voces | engaño visual, embestida, falso telegráfico nunca indistinguible |
| Vritra | estructura de presa viviente | monopoliza lo necesario | carga, presión, inundación avisada |
| Cipactli | bestia mineral, terrazas y mandíbula | archivo vivo domesticado | inclinación, ojo expuesto, onda |
| Semyaza y Azazel | reactor de dos rostros y raíces | consenso forzado vs libertad | doble ciclo, resonancia de aliados, reactor vulnerable |

**Enemigos comunes:** soldado Nephilim (bloqueo frontal, espada tosca), Oni (camuflaje con señal visible), Humbaba (élite rígida que alterna ataque y pausa). Los lugartenientes míticos de la biblia anterior son posibles variantes futuras; no introducir otros sin test de lectura y presupuesto.

## Estado jugable y producción

Los doce MECAS están disponibles en el hangar. Sus atributos, habilidades y escenas se definen en `data/mecas/`. Los guardianes usan el controlador por fases de Og y tres técnicas propias por perfil. Cada técnica define sus trazos de suelo, ritmo, altura y efectos en `data/campaign/*_boss.tres` y `data/enemies/og.tres`. Las mecánicas narrativas de las fichas, como la pérdida de memoria y las placas destructibles, siguen siendo ideas de diseño.
