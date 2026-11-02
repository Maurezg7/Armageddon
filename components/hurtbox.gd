class_name Hurtbox
extends Area3D
## Zona que recibe daño. No detecta nada: es detectada por los Hitbox.

signal hit_received(hitbox: Hitbox)

@export var health: HealthComponent

## Mientras sea true ignora los golpes (esquiva con i-frames).
var invulnerable := false


func receive_hit(hitbox: Hitbox) -> bool:
	if invulnerable:
		return false
	if health != null:
		if health.is_dead():
			return false
		health.take_damage(hitbox.damage, hitbox.source)
	EventBus.damage_dealt.emit(global_position, hitbox.damage, hitbox.is_heavy)
	hit_received.emit(hitbox)
	return true
