extends Node
## Persistent progress and settings. All data is local so the game works offline.

const PATH := "user://postman_time_save.json"
var data: Dictionary = {
	"unlocked": 1,
	"completed": [],
	"secrets": {},
	"best_times": {},
	"music": 0.8,
	"sfx": 0.9,
	"vibration": true,
	"quality": 2,
}

func _ready() -> void:
	load_data()

func load_data() -> void:
	if not FileAccess.file_exists(PATH):
		return
	var file := FileAccess.open(PATH, FileAccess.READ)
	var parsed = JSON.parse_string(file.get_as_text())
	if parsed is Dictionary:
		data.merge(parsed, true)

func save_data() -> void:
	var file := FileAccess.open(PATH, FileAccess.WRITE)
	file.store_string(JSON.stringify(data))

func complete_level(level_id: int, time_left: float, secret_found: bool) -> void:
	var completed: Array = data["completed"]
	if level_id not in completed:
		completed.append(level_id)
	data["unlocked"] = maxi(int(data["unlocked"]), mini(level_id + 1, 20))
	var key := str(level_id)
	if secret_found:
		var secrets: Dictionary = data["secrets"]
		secrets[key] = true
	if not data["best_times"].has(key) or float(data["best_times"][key]) < time_left:
		data["best_times"][key] = time_left
	save_data()

func has_secret(level_id: int) -> bool:
	return bool(data["secrets"].get(str(level_id), false))

func reset_progress() -> void:
	data["unlocked"] = 1
	data["completed"] = []
	data["secrets"] = {}
	data["best_times"] = {}
	save_data()
