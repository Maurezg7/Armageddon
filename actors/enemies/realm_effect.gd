class_name RealmEffect
extends RefCounted
## Efectos locales al trazo. Las piezas comparten malla y material y desaparecen con la zona.
const COLORS := {
	&"flame": Color("#ff4518"), &"water": Color("#41dcff"), &"gust": Color("#c3ffff"),
	&"fang": Color("#fff4c7"), &"web": Color("#ffccff"), &"poison": Color("#aaff45"),
	&"sand": Color("#ffce71"), &"mask": Color("#b395ff"), &"shield": Color("#ffeaaa")
}


static func color(art: GuardianArt) -> Color:
	return art.tint.lerp(COLORS.get(art.visual, art.tint), .64)


static func missile(parent: Node3D, art: GuardianArt) -> Node3D:
	var orb := Node3D.new()
	parent.add_child(orb)
	var mesh := SphereMesh.new()
	mesh.radial_segments = 8
	mesh.rings = 4
	var glow := ArtEffect.material(color(art).lightened(.35))
	ArtEffect.piece(orb,mesh,glow,Vector3.ZERO).scale = Vector3(.42,.42,.65)
	var trail := CylinderMesh.new()
	trail.radial_segments = 6
	trail.top_radius = .15
	trail.bottom_radius = .005
	ArtEffect.piece(orb,trail,ArtEffect.material(art.tint,.7),Vector3.BACK).rotation.x = -PI * .5
	return orb


static func impact(pivot: Node3D, art: GuardianArt) -> void:
	if DisplayServer.get_name() == "headless" or art.visual == &"":
		return
	var fx := Node3D.new()
	pivot.add_child(fx)
	var mat := ArtEffect.material(color(art).lightened(.16), .86)
	var size := art.size
	var spike := CylinderMesh.new()
	spike.height = 1
	spike.radial_segments = 5
	spike.bottom_radius = .5
	spike.top_radius = .025
	var height := minf(2.2,size.y*.88)
	match art.visual:
		&"water", &"gust", &"sand", &"poison":
			for i in 3:
				var crest := ArtEffect.ring(fx,.49,mat)
				crest.position.y = .12 + i * height * .28
				crest.scale = Vector3(size.x, .8, size.z) * (1.0-i*.16)
				crest.rotation.z = (.08 if i%2 else -.08)
			fx.create_tween().tween_property(fx,"position:y",height*.24,art.active)
		&"web", &"mask":
			var thread := BoxMesh.new()
			for i in 6:
				var beam := ArtEffect.piece(fx,thread,mat,Vector3.UP*(.12+i*.07))
				beam.scale = Vector3(.055,.055,minf(size.x,size.z))
				beam.rotation.y = PI*i/6.0
			for i in 2:
				var cage := ArtEffect.ring(fx,.44,mat)
				cage.position.y = height*(.2+i*.45)
				cage.scale = Vector3(size.x,1,size.z)
		&"shield", &"blade", &"spear":
			var edge := BoxMesh.new()
			for i in [-1,1]:
				var blade := ArtEffect.piece(fx,edge,mat,Vector3(size.x*.32*i,height*.4,0))
				blade.scale = Vector3(.09,height*.7 if art.visual==&"shield" else .1,size.z*.92)
				blade.rotation.z = .34*i
				blade.rotation.x = minf(.18,height*.8/size.z)*i
		_:
			var count := clampi(ceili(size.z*1.2),3,9)
			if art.visual == &"stone":
				spike.top_radius = .32
			for i in count:
				var side := -1.0 if i%2 else 1.0
				var z := (float(i)/(count-1)-.5)*size.z*.82
				var shard := ArtEffect.piece(fx,spike,mat,Vector3(side*size.x*.23,height*.44,z))
				shard.scale = Vector3(.38,height*(.78+.19*sin(i*2.1)),.48)
				shard.rotation.z = side*(.6 if art.visual==&"fang" else .25)
	fx.scale.y = .04
	var rise := fx.create_tween()
	rise.tween_property(fx,"scale:y",1.0,art.active*.3).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	rise.tween_property(mat,"albedo_color:a",0.0,art.active*.7)


static func echo(pivot: Node3D, caster: AIEnemy, art: GuardianArt, duration: float) -> void:
	# Copia espectral del rig, sin IA, física ni recompensas adicionales.
	var model := caster.visual.get_child(0) as Node3D
	var shade := (load(model.scene_file_path) as PackedScene).instantiate() as Node3D
	pivot.add_child(shade)
	shade.scale = model.scale * .7
	shade.position.z = -art.size.z*.32
	shade.rotation.y = PI
	var mat := ArtEffect.material(art.tint.lightened(.25),.36)
	for mesh: MeshInstance3D in shade.find_children("*","MeshInstance3D",true,false):
		mesh.material_override = mat
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var motion := ActorMotion.new(shade)
	motion.play(&"cleave",duration,true)
	var fade := shade.create_tween()
	fade.tween_interval(duration)
	fade.tween_property(mat,"albedo_color:a",0.0,art.active)
