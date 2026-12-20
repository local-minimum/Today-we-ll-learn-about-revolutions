extends Control

enum Languages { NONE, ENGLISH, SWEDISH, TOKI_PONA, WELSH }

@export var audio: SubbedAudio
@export var autoplay: bool
@export var language_override: Languages = Languages.NONE

func _lang_to_locale_code() -> String:
    match language_override:
        Languages.NONE:
            return ""
        Languages.ENGLISH:
            return "ev"
        Languages.SWEDISH:
            return "sv"
        Languages.WELSH:
            return "cy"
        Languages.TOKI_PONA:
            return "tok"
        _:
            push_warning("Unsupported language, using default")
            return ""

func _ready() -> void:
    if autoplay && audio:
        audio.play(_lang_to_locale_code())
