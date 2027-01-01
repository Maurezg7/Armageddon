class_name ArcaneBolt
extends Node3D
## Barrido entre posiciones consecutivas para que una pared también detenga el disparo.
var hero: Player
var direction: Vector3
var kind: String
var tint: Color
var damage: float
var distance_left: float
var earns_grace := false
var _query := PhysicsRayQueryParameters3D.new()
var _orbit: MeshInstance3D


static func fire(player: Player, dir: Vector3, element: String, power: float, color: Color, reach: float, basic := false) -> ArcaneBolt:
	var bolt := ArcaneBolt.new()
	bolt.hero = player
	bolt.kind = element
	bolt.tint = color
	bolt.direction = dir
	bolt.damage = power
	bolt.earns_grace = basic
	bolt.distance_left = reach
	bolt._query.collision_mask = Layers.WORLD | Layers.ENEMY_HURTBOX
	bolt._query.collide_with_areas = true
	player.get_parent().add_child(bolt)
	bolt.global_position = player.global_position + Vector3.UP*1.35
	bolt.look_at(bolt.global_position + dir)
	if DisplayServer.get_name() != "headless":
		bolt._build()
	return bolt


func _build() -> void:
	var core := SphereMesh.new()
	core.radial_segments = 12
	core.rings = 6
	var ball := ArtEffect.piece(self,core,ArtEffect.material(Color("#241535") if kind == "void" else tint.lightened(.6)),Vector3.ZERO)
	ball.scale = Vector3(.40,.40,.56) if earns_grace else Vector3(.76,.76,.91)
	_orbit = ArtEffect.ring(self,ball.scale.x*.68,ArtEffect.material(tint))
	_orbit.rotation.x = 1.1
	var line := CylinderMesh.new()
	line.top_radius = .012
	line.bottom_radius = ball.scale.x*.42
	line.height = 1.3
	line.radial_segments = 7
	ArtEffect.piece(self,line,ArtEffect.material(tint,.74),Vector3(0,0,.65)).rotation.x = PI*.5


func _physics_process(delta: float) -> void:
	if not is_instance_valid(hero) or hero.health.is_dead():
		queue_free()
		return
	if _orbit != null:
		_orbit.rotate_z(delta*6.0)
	var travel := minf(distance_left,ArchiveArts.RULES.bolt_speed*delta)
	_query.from = global_position
	_query.to = global_position + direction*travel
	var hit := get_world_3d().direct_space_state.intersect_ray(_query)
	if hit.is_empty():
		global_position = _query.to
		distance_left -= travel
		if distance_left <= 0:
			queue_free()
		return
	var enemy := (hit.collider as Node).owner as AIEnemy
	if enemy != null and hit.collider is Hurtbox:
		var landed := ArchiveArts.strike(hero,enemy,damage,kind,direction,0,false)
		if landed and earns_grace:
			hero.add_grace(hero.skills.grace_per_hit)
		if landed and kind == "fire" and not earns_grace:
			ArchiveArts.splash(hero,enemy,damage*.55)
	ArtEffect.burst(get_parent(),hit.position,tint,1.0 if earns_grace else 2.2,kind,direction)
	queue_free()
