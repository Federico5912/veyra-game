extends Node

## Consequence system
## Manages delayed consequences of player decisions

class_name ConsequenceSystem

var game_state: GameState
var consequence_data: Dictionary = {}

signal consequence_triggered(consequence_id: String)

func _init(p_game_state: GameState):
	game_state = p_game_state
	game_state.consequence_triggered.connect(_on_consequence_triggered)
	_load_consequence_data()

func _ready():
	Logger.info("ConsequenceSystem initialized")

func _load_consequence_data():
	"""Load consequence data from JSON"""
	var consequence_path = "res://data/consequences.json"

	if ResourceLoader.exists(consequence_path):
		var file = FileAccess.open(consequence_path, FileAccess.READ)
		if file:
			var json = JSON.new()
			if json.parse(file.get_as_text()) == OK:
				consequence_data = json.data
				Logger.info("Loaded consequence data: %d entries" % consequence_data.size())
	else:
		Logger.warn("Consequence file not found: %s" % consequence_path)

func schedule_consequence(consequence_id: String, triggered_by: String, delay_hours: int = 0) -> void:
	"""Schedule a consequence to trigger after delay"""
	game_state.schedule_consequence(consequence_id, triggered_by, delay_hours)
	Logger.info("Consequence scheduled: %s (delay: %d)" % [consequence_id, delay_hours])

func trigger_consequence(consequence_id: String) -> Dictionary:
	"""Manually trigger a consequence and get its data"""
	if consequence_data.has(consequence_id):
		var data = consequence_data[consequence_id]
		_apply_consequence(data)
		consequence_triggered.emit(consequence_id)
		return data
	else:
		Logger.warn("Consequence not found: %s" % consequence_id)
		return {}

func _on_consequence_triggered(consequence_id: String):
	"""Handle consequences triggering from GameState"""
	if consequence_data.has(consequence_id):
		var data = consequence_data[consequence_id]
		_apply_consequence(data)
		consequence_triggered.emit(consequence_id)

func _apply_consequence(consequence_data: Dictionary) -> void:
	"""Apply effects of a consequence"""
	# Relationship changes
	if consequence_data.has("relationship_changes"):
		for char_data in consequence_data["relationship_changes"]:
			var character = char_data["character"]
			var delta = char_data["delta"]
			game_state.modify_relationship(character, delta)
			Logger.info("Consequence: %s trust %+.2f" % [character, delta])

	# New facts discovered
	if consequence_data.has("facts_discovered"):
		for fact_id in consequence_data["facts_discovered"]:
			game_state.discover_fact(fact_id)
			Logger.info("Consequence: discovered %s" % fact_id)

	# Narrative effects
	if consequence_data.has("narrative_message"):
		Logger.info("Narrative: %s" % consequence_data["narrative_message"])

def get_consequence(consequence_id: String) -> Dictionary:
	"""Get consequence data"""
	return consequence_data.get(consequence_id, {})

func get_consequences_for_decision(decision_id: String) -> Array:
	"""Get all consequences triggered by a decision"""
	var consequences = []
	for active_consequence in game_state.active_consequences:
		if active_consequence.triggered_by == decision_id:
			consequences.append(active_consequence)
	return consequences

func get_active_consequences() -> Array:
	"""Get all active consequences"""
	return game_state.active_consequences.duplicate()
