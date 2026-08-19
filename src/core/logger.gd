extends Node

## Simple logging system for debugging

var logs = []
var max_logs = 1000

func _ready():
	add_to_group("autoload")

func log(message: String, level: String = "INFO"):
	var timestamp = Time.get_ticks_msec()
	var log_entry = {
		"time": timestamp,
		"level": level,
		"message": message
	}
	logs.append(log_entry)

	# Keep logs manageable
	if logs.size() > max_logs:
		logs.pop_front()

	# Print to console
	match level:
		"ERROR":
			push_error("[%s] %s" % [level, message])
		"WARN":
			push_warning("[%s] %s" % [level, message])
		_:
			print("[%s] %s" % [level, message])

func info(message: String):
	log(message, "INFO")

func warn(message: String):
	log(message, "WARN")

func error(message: String):
	log(message, "ERROR")

func get_all_logs() -> Array:
	return logs.duplicate()

func clear():
	logs.clear()
