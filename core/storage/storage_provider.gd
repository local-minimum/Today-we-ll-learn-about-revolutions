extends Node
class_name _StorageProvider

var _cache: Dictionary

func get_all_keys() -> Array[String]:
    var keys: Array[String]
    for key: Variant in _cache:
        if key is String:
            keys.append(key)

    return keys

func get_value(_key: String, default: Variant = null) -> Variant:
    return default

func get_values(_key: String, default: String = "") -> String:
    return default

func get_valuei(_key: String, default: int = 0) -> int:
    return default

func get_valueb(_key: String, default: bool = false) -> bool:
    return default

func get_valuef(_key: String, default: float = 0.0) -> float:
    return default

func set_value(_key: String, _value: Variant) -> void:
    pass

func set_valuei(_key: String, _value: int) -> void:
    pass

func set_valueb(_key: String, _value: bool) -> void:
    pass

func set_valuef(_key: String, _value: float) -> void:
    pass

func remove_key(key: String) -> void:
    @warning_ignore_start("return_value_discarded")
    _cache.erase(key)
    @warning_ignore_restore("return_value_discarded")

func clear() -> void:
    _cache.clear()
