class_name Hurtbox
extends Area3D
## Zona que recibe daño. No detecta nada: es detectada por los Hitbox.

signal blocked(hitbox: Hitbox)
signal hit_received(hitbox: Hitbox)

@export var health: HealthComponent

## Mientras sea true ignora los golpes (esquiva con i-frames).
var invulnerable := false
var incoming_multiplier := 1.0


func receive_hit(hitbox: Hitbox) -> bool:
	if invulnerable:
		blocked.emit(hitbox)
		return false
	var amount := hitbox.damage * incoming_multiplier
	if health != null:
		if health.is_dead():
			return false
		health.take_damage(amount, hitbox.source)
	EventBus.damage_dealt.emit(global_position, amount, hitbox.is_heavy)
	hit_received.emit(hitbox)
	return true
