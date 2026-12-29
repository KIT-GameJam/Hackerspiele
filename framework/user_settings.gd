class_name UserSettings

const PATH := "user://settings.cfg"
const SECTION := "settings"

static func get_value(key: String, default: Variant) -> Variant:
	var config := ConfigFile.new()
	config.load(PATH)
	var value = config.get_value(SECTION, key, default)
	return value if typeof(value) == typeof(default) else default

static func set_value(key: String, value: Variant) -> void:
	var config := ConfigFile.new()
	config.load(PATH)
	config.set_value(SECTION, key, value)
	config.save(PATH)
