class_name MechaModel
extends RefCounted
## Detalle procedural del MECA (placeholder de calidad hasta tener el GLB).
## Las piezas son hijas directas de `Visual` para que el destello de daño las alcance.


static func build(visual: Node3D) -> void:
	var gold := _metal(Color(0.72, 0.53, 0.18), 0.9, 0.28)
	var bone := _metal(Color(0.86, 0.83, 0.74), 0.5, 0.4)
	var red := _metal(Color(0.64, 0.11, 0.06), 0.3, 0.55)
	var glow := _glow(Color(1.0, 0.72, 0.25), 2.6)

	# Núcleo del pecho y pectorales.
	_add(visual, _sphere(0.14), glow, Vector3(0, 1.42, -0.37))
	for side: float in [-1.0, 1.0]:
		_add(visual, _box(0.42, 0.34, 0.12), gold, Vector3(0.28 * side, 1.56, -0.36), Vector3(0, 0, 14.0 * side))
		_add(visual, _box(0.2, 0.55, 0.14), red, Vector3(0.27 * side, 0.42, -0.24))
		_add(visual, _box(0.38, 0.16, 0.62), gold, Vector3(0.27 * side, 0.06, -0.08))
		_add(visual, _prism(0.3, 0.42, 0.3), gold, Vector3(0.82 * side, 2.0, 0), Vector3(0, 0, -28.0 * side))
		_add(visual, _box(0.36, 0.36, 0.42), gold, Vector3(0.82 * side, 0.68, -0.05))
		# Tres pares de alas plegadas (serafín).
		for i in 3:
			var length := 0.95 - i * 0.18
			_add(visual, _box(0.09, length, 0.24), bone if i != 1 else gold,
				Vector3((0.38 + i * 0.14) * side, 1.35 - i * 0.22, 0.48 + i * 0.05),
				Vector3(-16, 0, -(24.0 + i * 16.0) * side))
	# Cresta y halo.
	_add(visual, _prism(0.1, 0.34, 0.4), red, Vector3(0, 2.36, 0))
	var halo := TorusMesh.new()
	halo.inner_radius = 0.25
	halo.outer_radius = 0.275
	_add(visual, halo, glow, Vector3(0, 2.46, 0.05), Vector3(8, 0, 0))
	# Filo luminoso y guarda de la espada.
	_add(visual, _box(0.04, 0.05, 1.3), glow, Vector3(0.82, 1.03, -0.85))
	_add(visual, _box(0.42, 0.09, 0.1), gold, Vector3(0.82, 0.95, -0.2))


static func _add(parent: Node3D, mesh: Mesh, material: Material, at: Vector3, degrees := Vector3.ZERO) -> void:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	instance.position = at
	instance.rotation_degrees = degrees
	parent.add_child(instance)


static func _box(x: float, y: float, z: float) -> BoxMesh:
	var mesh := BoxMesh.new()
	mesh.size = Vector3(x, y, z)
	return mesh


static func _prism(x: float, y: float, z: float) -> PrismMesh:
	var mesh := PrismMesh.new()
	mesh.size = Vector3(x, y, z)
	return mesh


static func _sphere(radius: float) -> SphereMesh:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = 12
	mesh.rings = 6
	return mesh


static func _metal(color: Color, metallic: float, roughness: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metallic
	material.roughness = roughness
	return material


static func _glow(color: Color, energy: float) -> StandardMaterial3D:
	var material := _metal(color, 0.0, 0.5)
	material.emission_enabled = true
	material.emission = color
	material.emission_energy_multiplier = energy
	return material
