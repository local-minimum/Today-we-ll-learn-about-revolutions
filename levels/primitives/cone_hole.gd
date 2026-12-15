extends Node3D
class_name HoleShape

@export var _cone: MeshInstance3D
@export var _cone_body: StaticBody3D
@export var level: int = 1

func _ready() -> void:
    var board: BoardSurface = BoardSurface.get_board_parent(self)
    if board:
        sync(board)

func sync(board: BoardSurface) -> void:
    if level <= board.cone_level:
        _cone.visible = true
        _cone_body.process_mode = Node.PROCESS_MODE_INHERIT
    else:
        _cone.visible = false
        _cone_body.process_mode = Node.PROCESS_MODE_DISABLED
