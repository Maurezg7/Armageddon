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
