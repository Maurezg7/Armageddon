class_name MechaOrigin
extends RefCounted
## Fichas del mundo ficticio de Archives ’89, indexadas por el ID del catálogo.

const STORIES := {
	"david": "Lo ensamblaron en el taller subterráneo de Neo-Babylon con placas recuperadas de tres convoyes. Su primer piloto era un mensajero que conocía los túneles de servicio de memoria. La tripulación grabó el león en su coraza después de que volviera por el último grupo de técnicos.",
	"ragnar": "Salió de un astillero del Norte que reparaba rompehielos. Su hacha industrial se usaba para liberar compuertas bajo el hielo. Cuando la estación quedó incomunicada, Ragnar abrió un paso entre los témpanos y guio a los barcos de evacuación con sus luces de trabajo.",
	"merlin": "Una red de operadores de radio del oeste británico montó su báculo en una antigua antena de rescate. Merlin aprendió a reconocer señales débiles entre montañas. La primera voz que recuperó fue la de una patrulla que todos daban por perdida.",
	"leonidas": "Los talleres de un puerto del Egeo adaptaron su escudo a partir de una puerta de dique. Lo desplegaron para sostener una pasarela durante una evacuación. Los pilotos de relevo todavía practican el cambio de guardia al ritmo de aquella sirena.",
	"ramses": "Fue construido por los técnicos de una estación de bombeo del Nilo. Su cetro nació como herramienta para reactivar válvulas desde una orilla segura. Ramsés conserva en la memoria el orden de las compuertas que sostuvo abiertas durante la crecida.",
	"musashi": "Nació en un taller japonés que reparaba mecanismos de precisión. Sus dos hojas se calibraron con contrapesos diferentes para que el piloto pudiera reconocerlas al tacto. Se unió al escuadrón después de escoltar un tren de suministros por una línea abandonada.",
	"arjuna": "Un equipo de mantenimiento en India adaptó su arco a partir de un lanzador de cables. Su primer encargo fue tender una línea de rescate sobre un canal desbordado. Desde entonces, cada piloto nuevo dedica su primer disparo de práctica al agua.",
	"gilgamesh": "Sus guanteletes proceden de prensas recuperadas de una fundición mesopotámica. Al principio, el chasis levantaba muros dañados para que pasaran las cuadrillas. Cuando el taller tuvo que cerrar, los obreros le entregaron la última placa de bronce para reforzar un nudillo.",
	"rostam": "Lo montaron en una estación de montaña de la meseta iraní. Su maza era el cabezal de una perforadora de rescate. Los operarios dejaron una de las palancas manuales en el panel para recordar que el chasis todavía podía volver a casa sin su automatismo.",
	"sun_wukong": "Un taller chino de mantenimiento de puentes construyó sus tobillos con pistones de ascensor. Su bastón telescópico servía para comprobar la distancia entre apoyos. Los pilotos lo reconocían desde abajo por el silbido de sus estabilizadores en cada salto.",
	"cuauhtemoc": "Su ensamblaje empezó en un taller elevado sobre las calzadas. La cuadrilla cambió las placas del arma por segmentos fáciles de reparar entre salidas. El visor con perfil de águila apareció en la segunda versión, cuando los vigías pidieron una silueta que pudieran reconocer entre la niebla.",
	"san_martin": "Un taller de montaña argentino adaptó un chasis de transporte para acompañar columnas durante los cruces. El sable corvo mecanizado fue la última pieza que recibió antes de partir. En la mochila se conserva un mapa doblado de una ruta que ningún sensor logró registrar completa.",
	"cuchulainn": "Una cuadrilla de la costa irlandesa reutilizó una bomba de oleaje en su lanza hidráulica. El chasis se probó entre pasarelas estrechas de un faro. Su primera tripulación aprendió a distinguir una falla de presión por encima del ruido del mar.",
	"juana_de_arco": "Los mecánicos de un puesto de radio francés convirtieron su estandarte en antena. Una operadora lo desplegó durante una retirada para reagrupar a los equipos que habían perdido contacto. El chasis todavía guarda los indicativos de aquella columna.",
	"el_cid": "Surgió de un taller castellano instalado junto a un recinto amurallado. La coraza oval se probó durante reparaciones de una puerta dañada. Tras la evacuación, los operarios le devolvieron el escudo con la abolladura que había hecho posible el último cruce.",
	"escipion": "Una cuadrilla de obras del Mediterráneo, heredera de la tradición romana del escenario, montó su blindaje con placas de pontón. Su misión inicial era guiar relevos en una pasarela. Cada piloto del equipo lleva una de las tablillas donde se anotaron aquellos turnos.",
	"ilya_muromets": "Lo armaron en un depósito ferroviario de la región eslava oriental para mover vagones inmovilizados. Su maza reutiliza una prensa hidráulica. Antes de partir, los mecánicos grabaron en el mango los kilómetros que el tren pudo volver a recorrer.",
	"yi_sun_sin": "Un dique seco coreano fabricó su coraza con placas superpuestas de reserva. Los técnicos conservaban una lámpara para guiarlo entre los amarres cuando fallaba la radio. Yi Sun-sin todavía responde a ese breve destello antes de desplegar cobertura.",
	"lapu_lapu": "Lo construyeron en un taller de reparación costero de Filipinas. Sus hojas se guardan plegadas para que el chasis pueda subir a una lancha de servicio. El piloto que lo llevó al escuadrón era el mismo que había montado sus cierres a mano.",
	"pachacutec": "Lo armaron equipos de mantenimiento de las terrazas andinas. Su martillo movía bloques de contención en pasos demasiado angostos para las grúas. Cuando se unió al escuadrón, la cuadrilla le dejó en la cabina una pieza del primer muro que reparó.",
	"sundiata": "Un taller de caravanas del territorio mandinga recuperó su chasis de un transporte averiado. Reforzaron la lanza para abrir paso entre los restos de un puente. Su equipo todavía cuenta la distancia recorrida en las jornadas que tardó en volver la primera caravana.",
	"nzinga": "Un equipo de enlace de Ndongo y Matamba montó sus drones con repuestos de radio de campaña. La primera patrulla de Nzinga llevó mensajes entre puestos aislados sin detener la búsqueda de supervivientes. Sus operadores guardan uno de esos mensajes en el visor.",
	"taytu": "Nació en un taller de comunicaciones de las tierras altas etíopes. Los ingenieros compartieron el casco con el equipo de radio para convertirlo en un puesto móvil. Su primer parte confirmó que los tres pueblos del valle seguían en contacto.",
	"zumbi": "Una cooperativa de talleres del interior brasileño ensambló el chasis con piezas recuperadas. Sus hojas retráctiles permitían pasar por senderos estrechos sin engancharse en la vegetación. Una marca pintada en el hombro señala el punto donde su primera patrulla se reunió con el escuadrón.",
}


static func show_for(parent: Node, unit: ArchiveUnit) -> void:
	var panel := AcceptDialog.new()
	panel.title = "Origen · " + unit.title
	panel.ok_button_text = "Cerrar"
	panel.transient = true
	panel.exclusive = true
	var description := Label.new()
	description.custom_minimum_size.x = 420
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description.text = "%s\n\n%s" % [unit.tradition, STORIES.get(unit.id, "")]
	panel.add_child(description)
	panel.visibility_changed.connect(func() -> void:
		if not panel.visible:
			panel.queue_free()
	)
	parent.add_child(panel)
	panel.popup_centered(Vector2i(475, 220))
