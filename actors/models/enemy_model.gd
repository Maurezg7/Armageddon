class_name EnemyModel
extends RefCounted

const MODELS := {
	"soldier": preload("res://art/models/enemies/soldier.glb"),
	"oni": preload("res://art/models/enemies/oni.glb"),
	"humbaba": preload("res://art/models/enemies/humbaba.glb"),
	"crown": preload("res://art/models/enemies/crown.glb"),
	"storm": preload("res://art/models/enemies/storm.glb"),
	"serpent": preload("res://art/models/enemies/serpent.glb"),
	"forge": preload("res://art/models/enemies/forge.glb"),
	"ice": preload("res://art/models/enemies/ice.glb"),
	"mask": preload("res://art/models/enemies/mask.glb"),
	"monsoon": preload("res://art/models/enemies/monsoon.glb"),
	"beast": preload("res://art/models/enemies/beast.glb"),
	"watcher": preload("res://art/models/enemies/watcher.glb"),
}


static func build(visual: MeshInstance3D, material: StandardMaterial3D, data: EnemyData) -> ActorMotion:
	var key := (data as OgData).motif if data is OgData else String(data.id)
	var model_scene := MODELS.get(key) as PackedScene
	if data.id not in [&"og", &"soldier", &"oni", &"humbaba"]:
		model_scene = load("res://art/models/archives89/creatures/%s.glb" % data.id) as PackedScene
	if model_scene == null:
		model_scene = MODELS.soldier
	var model := model_scene.instantiate() as Node3D
	model.scale = Vector3.ONE * visual.position.y / 1.2
	model.position.y = -visual.position.y
	if model.scene_file_path.contains("/archives89/creatures/"):
		FieldMaterials.organic(material)
	visual.mesh = null
	visual.add_child(model)
	# Un material por enemigo para que brillo y camuflaje afecten a toda la armadura.
	material.vertex_color_use_as_albedo = true
	material.albedo_color = (data as OgData).armor_color.lightened(.78) if data is OgData else Color.WHITE
	var mesh := model.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
	mesh.material_override = material
	return ActorMotion.new(model)
