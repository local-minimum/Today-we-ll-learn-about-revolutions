extends Checkpoint
class_name DanceMachine

enum Tile {
    NORTH = 0,
    SOUTH = 1,
    EAST = 2,
    WEST = 3,
}

@export var pink_material: StandardMaterial3D
@export var blue_material: StandardMaterial3D
@export var light_up_tiles: Array[MeshInstance3D]
@export var bpm: int = 120
@export var max_beats_between_lights = 6
@export var force_zone: ConveyorZone
@export var particles: GPUParticles3D

const LIGHT_UP_TIME: float = 1.0

var _next_light: float
var _active: Array[Tile]
var _zone_direction: Tile

func _ready() -> void:
    super._ready()
    light_up_tiles[Tile.NORTH].set_surface_override_material(0, pink_material.duplicate())
    light_up_tiles[Tile.SOUTH].set_surface_override_material(0, pink_material.duplicate())
    light_up_tiles[Tile.EAST].set_surface_override_material(0, blue_material.duplicate())
    light_up_tiles[Tile.WEST].set_surface_override_material(0, blue_material.duplicate())

func _on_body_enter(body: Node3D) -> void:
    if body is PlayerBall && ball_start_trail.is_triggered(0.5) && !_checked:
        super._on_body_enter(body)
        if particles:
            particles.emitting = true

func light_up_tile(tile: Tile) -> void:
    _next_light += 60.0 / float(bpm) * randi_range(1, max_beats_between_lights)
    _active.append(tile)

    var mat: StandardMaterial3D = light_up_tiles[tile].get_active_material(0)
    var light_tween: Tween = create_tween()
    light_tween.tween_property(mat, "emission", Color.WHITE, LIGHT_UP_TIME)
    light_tween.tween_property(mat, "emission", Color.BLACK, LIGHT_UP_TIME)
    light_tween.finished.connect(
        func() -> void:
            _active.erase(tile)
    )

func orient_force_zone(tile: Tile) -> void:
    _zone_direction = tile
    var a: float = 0
    match tile:
        Tile.NORTH:
            a = 180.0
        Tile.EAST:
            a = 90.0
        Tile.WEST:
            a = 270.0

    force_zone.rotation_degrees.y = a
    force_zone.active = true
    await get_tree().create_timer(LIGHT_UP_TIME * 1.5).timeout
    if _zone_direction == tile:
        force_zone.active = false

func get_random_direction() -> Tile:
    var opts: Array[Tile] = [Tile.NORTH, Tile.SOUTH, Tile.EAST, Tile.WEST]
    for opt: Tile in opts:
        if _active.has(opt):
            opts.erase(opt)

    if opts.is_empty():
        return [Tile.NORTH, Tile.SOUTH, Tile.EAST, Tile.WEST].pick_random()

    return opts.pick_random()

func _process(delta: float) -> void:
    _next_light -= delta
    if _next_light <= 0.0:
        var t: Tile = get_random_direction()
        light_up_tile(t)
        orient_force_zone(t)
