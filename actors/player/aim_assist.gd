class_name AimAssist
extends RefCounted
## Lógica pura del auto-apuntado: sin estado y sin allocations (solo vectores por valor).
## Se consulta una vez al iniciar cada ataque, nunca por frame.


## Enemigo vivo dentro del cono y del rango con menor ángulo respecto de `aim_dir` (plana y
## normalizada). Devuelve null si no hay ninguno.
static func pick_target(origin: Vector3, aim_dir: Vector3, enemies: Array[AIEnemy], data: AimAssistData) -> AIEnemy:
	var best: AIEnemy = null
	var best_dot := cos(deg_to_rad(data.cone_angle_deg * 0.5)) - 0.000001
	var range_sq := data.range * data.range
	for enemy in enemies:
		if enemy.health.is_dead():
			continue
		var to_enemy := enemy.global_position - origin
		to_enemy.y = 0.0
		var dist_sq := to_enemy.length_squared()
		if dist_sq > range_sq or dist_sq < 0.0001:
			continue
		var dot := aim_dir.dot(to_enemy) / sqrt(dist_sq)
		if dot > best_dot:
			best_dot = dot
			best = enemy
	return best


## `aim_dir` girada hacia `to_target` una fracción del ángulo, con tope. No hace snap.
static func corrected_direction(aim_dir: Vector3, to_target: Vector3, data: AimAssistData) -> Vector3:
	var angle := aim_dir.signed_angle_to(to_target, Vector3.UP)
	var limit := deg_to_rad(data.max_correction_deg)
	return aim_dir.rotated(Vector3.UP, clampf(angle * data.correction_strength, -limit, limit))
