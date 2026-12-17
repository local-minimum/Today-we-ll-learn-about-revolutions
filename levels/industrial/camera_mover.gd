extends Node3D

const CAM_SPEED = 1.0

@export var ball: PlayerBall

func _process(delta: float) -> void:
    self.position.x = lerpf(self.position.x, ball.position.x, CAM_SPEED * delta)
    self.position.z = lerpf(self.position.z, ball.position.z, CAM_SPEED * delta)
