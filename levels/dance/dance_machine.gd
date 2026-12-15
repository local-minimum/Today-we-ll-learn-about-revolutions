class_name DanceMachine
extends Node3D

enum Tile {
    NORTH = 0,
    SOUTH = 1,
    EAST = 2,
    WEST = 3,
}

@export var pink_material: StandardMaterial3D
@export var blue_material: StandardMaterial3D
@export var light_up_tiles: Array[MeshInstance3D]

const LIGHT_UP_TIME: float = 1.0


func _ready() -> void:
    light_up_tiles[Tile.NORTH].set_surface_override_material(0, pink_material.duplicate())
    light_up_tiles[Tile.SOUTH].set_surface_override_material(0, pink_material.duplicate())
    light_up_tiles[Tile.EAST].set_surface_override_material(0, blue_material.duplicate())
    light_up_tiles[Tile.WEST].set_surface_override_material(0, blue_material.duplicate())


func light_up_tile(tile: Tile) -> void:
    var mat: StandardMaterial3D = light_up_tiles[tile].get_active_material(0)
    var light_tween: Tween = create_tween()
    light_tween.tween_property(mat, "emission", Color.WHITE, LIGHT_UP_TIME)
    light_tween.tween_property(mat, "emission", Color.BLACK, LIGHT_UP_TIME)
