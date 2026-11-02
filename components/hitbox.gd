class_name Hitbox
extends Area3D
## Zona que inflige daño. Se activa solo durante los frames activos de un ataque
## y golpea una única vez a cada Hurtbox por activación.

signal hit_landed(hurtbox: Hurtbox)

## Si es true, cada golpe conectado pide hitstop y temblor de cámara.
@export var broadcast_feedback := true

var source: Node3D
var damage := 0.0
var knockback := 0.0
var hitstop := 0.0
var shake := 0.0
var is_heavy := false
## Slow que el golpe aplica al MECA (1.0 y 0.0 = ninguno). Lo lee el Player al recibir el golpe.
var on_hit_slow_multiplier := 1.0
var on_hit_slow_time := 0.0

var _already_hit := {}

@onready var _shape_node: CollisionShape3D = $CollisionShape3D
@onready var _swing_fx: MeshInstance3D = $SwingFx


func _ready() -> void:
	if source == null:
		source = owner as Node3D
	# Cada hitbox necesita su propia forma y malla: se redimensionan por ataque.
	_shape_node.shape = _shape_node.shape.duplicate()
	_swing_fx.mesh = _swing_fx.mesh.duplicate()
	_swing_fx.visible = false
	monitoring = false
	area_entered.connect(_on_area_entered)


func activate(data: AttackData) -> void:
	configure(data.damage, data.knockback, data.hitstop, data.shake, data.is_heavy, data.hitbox_offset, data.hitbox_size)


## Enciende el hitbox con valores explícitos. Lo usan AttackData (jugador) y EnemyAttackData.
func configure(p_damage: float, p_knockback: float, p_hitstop: float, p_shake: float, p_heavy: bool, offset: Vector3, size: Vector3, p_slow_multiplier := 1.0, p_slow_time := 0.0) -> void:
	damage = p_damage
	knockback = p_knockback
	hitstop = p_hitstop
	shake = p_shake
	is_heavy = p_heavy
	on_hit_slow_multiplier = p_slow_multiplier
	on_hit_slow_time = p_slow_time
	position = offset
	(_shape_node.shape as BoxShape3D).size = size
	(_swing_fx.mesh as BoxMesh).size = size
	_already_hit.clear()
	_swing_fx.visible = true
	set_deferred(&"monitoring", true)


func deactivate() -> void:
	_swing_fx.visible = false
	set_deferred(&"monitoring", false)


func _on_area_entered(area: Area3D) -> void:
	var hurtbox := area as Hurtbox
	if hurtbox == null:
		return
	var id := hurtbox.get_instance_id()
	if _already_hit.has(id):
		return
	_already_hit[id] = true
	if not hurtbox.receive_hit(self):
		return
	if broadcast_feedback:
		EventBus.hitstop_requested.emit(hitstop)
		EventBus.camera_shake_requested.emit(shake, 0.2)
	hit_landed.emit(hurtbox)
