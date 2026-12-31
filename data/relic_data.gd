class_name RelicData
extends Resource

@export var title: String
@export var description: String
@export var stat: StringName
@export var amount: float


func equip(player: Player) -> void:
	match stat:
		&"armor":
			player.health.max_health += amount
			player.health.heal(amount)
		&"power":
			player.attack_multiplier += amount
		&"grace":
			player.skills.grace_per_hit += amount
		&"speed":
			player.move_speed *= 1.0 + amount
		&"cooldown":
			player.reaction.dodge_cooldown *= 1.0 - amount
		&"divine":
			player.skills.lance_damage *= 1.0 + amount
		&"heal":
			player.skills.execute_heal += amount
		&"jump":
			player.mobility.air_jumps += int(amount)
		&"cost":
			player.skills.lance_cost -= amount
