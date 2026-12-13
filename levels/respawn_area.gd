extends Area3D

@export var tray: PickupArea

func _ready() -> void:
    body_exited.connect(_on_body_exit)


func _on_body_exit(body: Node3D) -> void:
    if body is RigidBody3D:
        tray.resque_ball.call_deferred(body)
