class_name Shockwave
extends MeshInstance3D
## Anillo expansivo de un impacto. Solo visual.


static func spawn(parent: Node, at: Vector3, radius: float, color: Color) -> void:
	var wave := Shockwave.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.82
	torus.outer_radius = 1.0
	wave.mesh = torus
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.albedo_color = color
	wave.material_override = material
	parent.add_child(wave)
	wave.global_position = at + Vector3.UP * 0.15
	wave.scale = Vector3(0.3, 0.3, 0.3)
	var tween := wave.create_tween().set_parallel(true)
	tween.tween_property(wave, "scale", Vector3(radius, 0.5, radius), 0.3).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	tween.tween_property(material, "albedo_color:a", 0.0, 0.3)
	tween.chain().tween_callback(wave.queue_free)
