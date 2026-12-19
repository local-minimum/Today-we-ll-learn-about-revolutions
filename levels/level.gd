extends Node3D

@export_file("*.mp3") var _narration: String
@export_file("*.mp3") var _music: String


func _ready() -> void:
    if _narration:
        AudioHub.play_dialog(_narration)
    if _music:
        AudioHub.play_music(_music)
