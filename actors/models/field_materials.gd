class_name FieldMaterials
extends RefCounted
## Las UV se proyectan en reposo, por eso el desgaste sigue al hueso al animar.
const ENAMEL := preload("res://art/surfaces/alloy_tone.png")
const MACHINING := preload("res://art/surfaces/alloy_normal.png")
const WEAR := preload("res://art/surfaces/alloy_rough.png")
const HIDE := preload("res://art/surfaces/hide_tone.png")
const SCALES := preload("res://art/surfaces/hide_normal.png")


static func armor(model: Node3D) -> void:
	if not model.scene_file_path.begins_with("res://art/models/archives89/"):
		return
	for mesh: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		var base := mesh.get_active_material(0) as StandardMaterial3D
		if base == null or mesh.name == &"Optics":
			continue
		var mat := base.duplicate() as StandardMaterial3D
		var hull := mesh.name == &"Hull"
		mat.albedo_texture = ENAMEL
		mat.normal_enabled = true
		mat.normal_texture = MACHINING
		mat.normal_scale = .48 if hull else .65
		mat.roughness_texture = WEAR
		mat.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
		mat.roughness = .59 if hull else .48
		mat.metallic = .34 if hull else .71
		mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		mesh.material_override = mat


static func organic(mat: StandardMaterial3D) -> void:
	mat.normal_enabled = true
	mat.normal_texture = SCALES
	mat.normal_scale = .58
	mat.albedo_texture = HIDE
	mat.roughness = .64
	mat.metallic = .03
	mat.metallic_specular = .38
