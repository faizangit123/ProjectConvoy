extends RefCounted

const PATH = "user://convoy_campaign_v2.json"
const DEFAULT := {
	"salvage": 0,
	"unlocked": 0,
	"armor": 0,
	"firepower": 0,
	"crew": 0,
	"selected": 0,
	"mission": 0,
}

static func read() -> Dictionary:
	var profile := DEFAULT.duplicate()
	var file := FileAccess.open(PATH, FileAccess.READ)
	if file == null:
		return profile
	var json := JSON.new()
	if json.parse(file.get_as_text()) != OK:
		return profile
	var loaded: Variant = json.data
	if loaded is Dictionary:
		profile["salvage"] = read_count(loaded, "salvage", 9007199254740991)
		profile["armor"] = read_count(loaded, "armor", 5)
		profile["firepower"] = read_count(loaded, "firepower", 5)
		profile["crew"] = read_count(loaded, "crew", 4)
		profile["unlocked"] = read_count(loaded, "unlocked", 2)
		profile["selected"] = read_count(loaded, "selected", profile["crew"])
		profile["mission"] = read_count(loaded, "mission", profile["unlocked"])
	return profile

static func read_count(data: Dictionary, key: String, cap: int) -> int:
	var value: Variant = data.get(key, 0)
	if value is int or (value is float and is_finite(value)):
		return int(clampf(float(value), 0.0, float(cap)))
	return 0

static func write(profile: Dictionary) -> Error:
	var pending := PATH + ".tmp"
	var file := FileAccess.open(pending, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_string(JSON.stringify(profile))
	file.flush()
	var status := file.get_error()
	file.close()
	if status == OK:
		status = DirAccess.rename_absolute(pending, PATH)
	if status != OK:
		DirAccess.remove_absolute(pending)
	return status
