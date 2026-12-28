class_name AudioSettings

const _DEBOUNCE_TIME = 0.5
const _AUDIO_ROOT_KEY: String = "audio"

static var _defaults: Dictionary
static var _last_volume: Dictionary

static func initialize() -> void:
    _store_defaults()
    _load_stored()

static func _load_stored() -> void:
    for bus: StringName in AudioHub.BUSES:
        AudioHub.set_volume(bus, get_stored_volume(bus, AudioHub.get_volume(bus)))

static func reset_default() -> void:
    for bus: StringName in AudioHub.BUSES:
        var key: StringName = _bus_storage_key(bus)
        store_volume(bus, _defaults.get(key, 1.0))

static func get_stored_volume(bus: StringName, default: float = 1.0) -> float:
    var key: StringName = _bus_storage_key(bus)

    return clampf(SettingsProvider.get_settingf(key, default), 0.0, 1.2)

static func store_volume(bus: StringName, volume: float) -> void:
    _last_volume[bus] = volume
    AudioHub.set_volume(bus, volume)

    var key: StringName = _bus_storage_key(bus)

    await SettingsProvider.get_tree().create_timer(_DEBOUNCE_TIME).timeout
    if _last_volume.get(bus) == volume:
        SettingsProvider.set_settingf(key, volume)

static func _bus_storage_key(bus: StringName) -> StringName:
    return "%s.bus.%s" % [_AUDIO_ROOT_KEY, bus.to_lower()]

static func _store_defaults() -> void:
    for bus: StringName in AudioHub.BUSES:
        var key: StringName = _bus_storage_key(bus)
        var volume: float = AudioHub.get_volume(bus)
        _defaults[key] = volume
