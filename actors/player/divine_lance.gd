class_name DivineLance
extends Hitbox
## Proyectil perforante de la Lanza de Belén. Se construye por código y reutiliza Hitbox,
## así golpea una sola vez a cada Hurtbox que atraviesa.

var _velocity := Vector3.ZERO
var _life := 1.0


static func launch(player: Player, direction: Vector3, power := 0.0) -> DivineLance:
	var lance := DivineLance.new()
	lance.collision_layer = 0
	lance.collision_mask = Layers.ENEMY_HURTBOX
	lance.source = player
	lance.broadcast_feedback = true

	var shape := CollisionShape3D.new()
	shape.name = "CollisionShape3D"
	shape.shape = BoxShape3D.new()
	lance.add_child(shape)

	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = player.mech.tint
	material.emission_enabled = true
	material.emission = player.mech.tint
	material.emission_energy_multiplier = 3.0
	var fx := MeshInstance3D.new()
	fx.name = "SwingFx"
	fx.mesh = BoxMesh.new()
	fx.material_override = material
	lance.add_child(fx)

	var light := OmniLight3D.new()
	light.light_color = Color(1.0, 0.8, 0.4)
	light.light_energy = 2.0
	light.omni_range = 7.0
	lance.add_child(light)

	var skills := player.skills
	player.get_parent().add_child(lance)
	lance.configure(power if power > 0.0 else skills.lance_damage, 8.0, 0.06, 0.12, true, Vector3.ZERO, Vector3(0.35, 0.35, 3.0))
	# La caja de golpe es más ancha que la lanza visible para que acertar no sea injusto.
	(shape.shape as BoxShape3D).size = Vector3(1.4, 1.4, 3.0)
	lance.global_position = player.global_position + Vector3.UP * 1.2 + direction * 1.8
	lance.look_at(lance.global_position + direction, Vector3.UP)
	lance._velocity = direction * skills.lance_speed
	lance._life = skills.lance_lifetime
	return lance


func _physics_process(delta: float) -> void:
	global_position += _velocity * delta
	_life -= delta
	if _life <= 0.0:
		queue_free()
