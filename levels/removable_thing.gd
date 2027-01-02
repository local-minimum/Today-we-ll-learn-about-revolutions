extends RigidBody3D
class_name RemovableThing

@export var require_trigger_layer: int = 5
@export var flying_collision_layer_on_activate: int = 10
@export var force: float = 100
@export var up_force: float = 600
@export var fly_time: float = 5
@export var free_after_flight: bool = true


func collide(ball: RigidBody3D) -> void:
    if !ball.get_collision_layer_value(require_trigger_layer):
        return

    freeze = false
    var force_direction: Vector3 = (global_position - ball.global_position).normalized()
    _fly.call_deferred(force_direction)

func _fly(force_direction: Vector3) -> void:
    apply_force(force_direction * force + Vector3.UP * up_force)
    collision_mask = 0
    collision_layer = 0
    set_collision_mask_value(flying_collision_layer_on_activate, true)
    set_collision_layer_value(flying_collision_layer_on_activate, true)

    await get_tree().create_timer(fly_time).timeout

    if free_after_flight:
        queue_free()
