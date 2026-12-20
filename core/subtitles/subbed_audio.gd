extends Resource
class_name SubbedAudio

@export_file("*.mp3") var audio_path: String

var _subs: SubDatabase = SubDatabase.new()
var _loaded: bool

func _load() -> void:
    if _loaded:
        return
    _subs.load_sub(audio_path)
    _loaded = true

func play(language_override: String = "") -> void:
    _load()

    AudioHub.dialog_start.connect(_on_start_dialog.bind(language_override), CONNECT_ONE_SHOT)
    AudioHub.play_dialog(audio_path)

func _on_start_dialog(_audio_path: String,  language_override: String = "") -> void:
    for data: SubData in _subs.get_subs(language_override):
        if Subtitles.active:
            Subtitles.active.add_subtitle(data)
