class_name PlayerState
extends State
## Base de los estados del jugador: acceso tipado al Player y utilidades compartidas.

var player: Player:
	get:
		return actor as Player


## Intenta pasar a esquivar si el input lo pide y no está en cooldown.
func try_start_dodge(event: InputEvent) -> bool:
	if not event.is_action_pressed(&"dodge"):
		return false
	var dodge := machine.get_state(&"Dodge") as DodgeState
	if dodge == null or not dodge.can_enter():
		return false
	machine.transition_to(&"Dodge")
	return true


## Salto desde el suelo, conservando el impulso horizontal.
func try_start_jump(event: InputEvent) -> bool:
	if not event.is_action_pressed(&"jump") or not player.is_on_floor():
		return false
	machine.transition_to(&"Air", {"jump": player.mobility.jump_velocity})
	return true


## Lanza de Belén (Q) o ejecución (F).
func try_divine(event: InputEvent) -> bool:
	if player.relay != null and player.relay.arts.request(player.relay,event):
		return true
	if player.relay == null and event.is_action_pressed(&"divine_skill") and player.grace >= player.skills.lance_cost:
		machine.transition_to(&"Lance")
		return true
	if event.is_action_pressed(&"execute") and player.is_on_floor():
		var target := player.find_execute_target()
		if target != null:
			machine.transition_to(&"Execute", {"target": target})
			return true
	return false


func try_discipline(event: InputEvent, aerial := false) -> bool:
	if not event.is_action_pressed(&"discipline") or player.form_left > 0.0:
		return false
	if aerial and player.form_used_air:
		return false
	if not aerial and not player.is_on_floor():
		return false
	machine.transition_to(&"Discipline", {"aerial": aerial})
	return true
