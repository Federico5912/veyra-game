extends Node

## Dialogue system
## Manages branching conversations based on player knowledge and relationships

class_name DialogueSystem

var game_state: GameState
var dialogue_data: Dictionary = {}

signal dialogue_started(character: String, dialogue_id: String)
signal dialogue_option_presented(options: Array)
signal dialogue_ended(character: String)

func _init(p_game_state: GameState):
	game_state = p_game_state
	_load_dialogue_data()

func _ready():
	Logger.info("DialogueSystem initialized")

func _load_dialogue_data():
	"""Load dialogue data from JSON files"""
	var dialogue_path = "res://data/dialogue.json"

	if ResourceLoader.exists(dialogue_path):
		var file = FileAccess.open(dialogue_path, FileAccess.READ)
		if file:
			var json = JSON.new()
			if json.parse(file.get_as_text()) == OK:
				dialogue_data = json.data
				Logger.info("Loaded dialogue data: %d entries" % dialogue_data.size())
	else:
		Logger.warn("Dialogue file not found: %s" % dialogue_path)
		# Use empty data for now
		dialogue_data = {}

func start_dialogue(character: String, dialogue_id: String) -> bool:
	"""Start a dialogue with a character"""
	if not dialogue_data.has(dialogue_id):
		Logger.warn("Dialogue not found: %s" % dialogue_id)
		return false

	game_state.mark_dialogue_seen(dialogue_id)
	dialogue_started.emit(character, dialogue_id)
	Logger.info("Dialogue started: %s (%s)" % [dialogue_id, character])
	return true

func get_dialogue_node(dialogue_id: String) -> Dictionary:
	"""Get a specific dialogue node"""
	if dialogue_data.has(dialogue_id):
		return dialogue_data[dialogue_id]
	return {}

func get_available_options(dialogue_id: String) -> Array:
	"""Get dialogue options available based on player knowledge"""
	var node = get_dialogue_node(dialogue_id)
	if not node.has("options"):
		return []

	var available = []
	for option in node["options"]:
		if _check_conditions(option.get("conditions", [])):
			available.append(option)

	return available

func _check_conditions(conditions: Array) -> bool:
	"""Check if conditions are met for an option"""
	for condition in conditions:
		match condition["type"]:
			"knows_fact":
				if not game_state.knows_fact(condition["fact_id"]):
					return false
			"not_knows_fact":
				if game_state.knows_fact(condition["fact_id"]):
					return false
			"relationship_above":
				var trust = game_state.get_trust_level(condition["character"])
				if trust < condition["threshold"]:
					return false
			"relationship_below":
				var trust = game_state.get_trust_level(condition["character"])
				if trust > condition["threshold"]:
					return false
			"decision_made":
				if condition["decision_id"] not in game_state.decisions_made:
					return false
			"hour_after":
				if game_state.player_hour < condition["hour"]:
					return false

	return true

func select_option(option_index: int, character: String) -> void:
	"""Player selects a dialogue option"""
	Logger.info("Option selected: %d from %s" % [option_index, character])
	# Execute option effects
	# - relationship changes
	# - fact discoveries
	# - decisions
	# - etc.

func end_dialogue(character: String) -> void:
	"""End current dialogue"""
	dialogue_ended.emit(character)
	Logger.info("Dialogue ended: %s" % character)
