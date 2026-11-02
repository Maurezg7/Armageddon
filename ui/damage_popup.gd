class_name DamagePopup
extends Label3D
## Número de daño flotante. Se crea por código, no necesita escena.

static func spawn(parent: Node, world_position: Vector3, amount: float, heavy: bool) -> void:
	var popup := DamagePopup.new()
	popup.text = str(int(round(amount)))
	popup.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	popup.no_depth_test = true
	popup.shaded = false
	popup.pixel_size = 0.006
	popup.font_size = 110 if heavy else 72
	popup.outline_size = 18
	popup.outline_modulate = Color(0.1, 0.0, 0.0, 1.0)
	popup.modulate = Color(1.0, 0.82, 0.25) if heavy else Color(1.0, 0.96, 0.9)
	parent.add_child(popup)
	popup.global_position = world_position + Vector3(randf_range(-0.35, 0.35), 0.0, randf_range(-0.35, 0.35))
	popup._animate(heavy)


func _animate(heavy: bool) -> void:
	scale = Vector3.ONE * 0.4
	var rise := 1.8 if heavy else 1.3
	var tween := create_tween().set_parallel(true)
	tween.tween_property(self, "scale", Vector3.ONE * (1.25 if heavy else 1.0), 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "position:y", position.y + rise, 0.8).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "modulate:a", 0.0, 0.35).set_delay(0.45)
	tween.chain().tween_callback(queue_free)
