class_name CameraRig
extends Node3D
## Cámara en tercera persona con mouse. Es top_level: no hereda la rotación del jugador.
## Jerarquía: CameraRig (yaw) -> SpringArm3D (pitch + colisión) -> Camera3D.

@export var target: Node3D
@export var follow_height := 1.6
@export var follow_smoothing := 16.0
@export var mouse_sensitivity := 0.0024
@export var min_pitch := deg_to_rad(-70.0)
@export var max_pitch := deg_to_rad(20.0)

## true mientras el mouse está capturado. Los estados lo consultan para aceptar input.
var captured := false

var _yaw := 0.0
var _pitch := deg_to_rad(-22.0)
var _shake_time := 0.0
var _shake_duration := 0.01
var _shake_strength := 0.0

@onready var _arm: SpringArm3D = $SpringArm3D
@onready var _camera: Camera3D = $SpringArm3D/Camera3D


func _ready() -> void:
	mouse_sensitivity = Soundscape.sensitivity
	top_level = true
	if target == null:
		target = get_parent() as Node3D
	global_position = target.global_position + Vector3.UP * follow_height
	_apply_rotation()
	_set_captured(true)
	EventBus.camera_shake_requested.connect(_on_shake_requested)


func get_move_basis() -> Basis:
	return Basis(Vector3.UP, _yaw)


func get_forward_flat() -> Vector3:
	return get_move_basis() * Vector3.FORWARD


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and captured:
		var motion := event as InputEventMouseMotion
		_yaw -= motion.relative.x * mouse_sensitivity
		_pitch = clampf(_pitch - motion.relative.y * mouse_sensitivity, min_pitch, max_pitch)
		_apply_rotation()
	elif event.is_action_pressed(&"ui_cancel"):
		_set_captured(false)
	elif event is InputEventMouseButton and event.pressed and not _is_really_captured():
		# El clic que recaptura el mouse no cuenta como ataque. También cubre el caso en que
		# el sistema (o el editor con el juego embebido) soltó el mouse sin avisar.
		_set_captured(true)
		get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	# Al volver el foco a la ventana, si el jugador quería el mouse capturado, se lo devuelve.
	if (what == NOTIFICATION_WM_WINDOW_FOCUS_IN or what == NOTIFICATION_APPLICATION_FOCUS_IN) and captured:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _is_really_captured() -> bool:
	return captured and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED


func _physics_process(delta: float) -> void:
	var goal := target.global_position + Vector3.UP * follow_height
	global_position = global_position.lerp(goal, 1.0 - exp(-follow_smoothing * delta))


func _process(delta: float) -> void:
	if _shake_time > 0.0:
		# Tiempo real: el temblor sigue durante el hitstop.
		_shake_time -= delta / maxf(Engine.time_scale, 0.01)
		var falloff := clampf(_shake_time / _shake_duration, 0.0, 1.0)
		var amplitude := _shake_strength * falloff
		_camera.h_offset = randf_range(-amplitude, amplitude)
		_camera.v_offset = randf_range(-amplitude, amplitude)
	elif _camera.h_offset != 0.0 or _camera.v_offset != 0.0:
		_camera.h_offset = 0.0
		_camera.v_offset = 0.0


func _apply_rotation() -> void:
	rotation.y = _yaw
	_arm.rotation.x = _pitch


func _set_captured(value: bool) -> void:
	captured = value
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if value else Input.MOUSE_MODE_VISIBLE


func _on_shake_requested(strength: float, duration: float) -> void:
	if not Soundscape.shake:
		return
	_shake_strength = maxf(_shake_strength * clampf(_shake_time / _shake_duration, 0.0, 1.0), strength)
	_shake_duration = maxf(duration, 0.01)
	_shake_time = _shake_duration
