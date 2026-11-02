extends Node
## Bus global de eventos. Desacopla a quien emite (combate, enemigos)
## de quien reacciona (HUD, cámara, audio, popups).

@warning_ignore("unused_signal")
signal damage_dealt(world_position: Vector3, amount: float, is_heavy: bool)
@warning_ignore("unused_signal")
signal enemy_spawned(enemy: Node3D)
@warning_ignore("unused_signal")
signal enemy_died(enemy: Node3D)
@warning_ignore("unused_signal")
signal player_health_changed(current: float, max_value: float)
@warning_ignore("unused_signal")
signal player_died(restart_delay: float)
@warning_ignore("unused_signal")
signal hitstop_requested(duration: float)
@warning_ignore("unused_signal")
signal camera_shake_requested(strength: float, duration: float)
