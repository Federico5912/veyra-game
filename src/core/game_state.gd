extends Node

## Core game state manager
## Tracks all player knowledge, relationships, decisions, and consequences

class_name GameState

# Signals
signal knowledge_discovered(fact_id: String)
signal relationship_changed(character: String, delta: float)
signal decision_made(decision_id: String)
signal consequence_triggered(consequence_id: String)
signal time_advanced(new_hour: int)

# Player data
var player_hour: int = 0  # Current game hour
var player_knowledge: Dictionary = {}  # fact_id -> bool
var notebook_entries: Array[NotebookEntry] = []

# Characters and relationships
var character_relationships: Dictionary = {}  # character_name -> CharacterRelationship
var dialogue_history: Array[String] = []  # dialogue_ids that have been seen

# Game flow
var decisions_made: Array[String] = []
var active_consequences: Array[ActiveConsequence] = []
var visited_locations: Array[String] = []

# Inner classes for type safety
class NotebookEntry:
	var id: String
	var timestamp: int
	var category: String  # "observation", "hypothesis", "fact", "question"
	var content: String
	var evidence: Array[String]  # references to other entries
	var confidence: float  # 0.0 to 1.0
	var status: String  # "active", "discarded", "confirmed"
	var sources: Array[String]

	func _init(p_id: String, p_content: String, p_category: String):
		id = p_id
		content = p_content
		category = p_category
		timestamp = Time.get_ticks_msec()
		confidence = 0.5
		status = "active"
		evidence = []
		sources = []

class CharacterRelationship:
	var character_name: String
	var trust_level: float = 0.0  # -1.0 to 1.0
	var known_facts: Dictionary = {}  # fact_id -> bool
	var revealed_secrets: Array[String] = []
	var compromises_made: Array[String] = []
	var times_helped: int = 0
	var times_lied: int = 0
	var opinion_of_player: String = "neutral"  # neutral, respects, wary, distrusts
	var last_interaction_hour: int = -1

	func _init(p_name: String):
		character_name = p_name

class ActiveConsequence:
	var id: String
	var triggered_by: String  # decision_id or dialogue_id
	var delay_hours: int  # when to trigger
	var triggered_hour: int  # when it was triggered
	var mechanical_effect: String
	var narrative_effect: String
	var affects_characters: Array[String]

	func _init(p_id: String, p_triggered_by: String, p_delay: int):
		id = p_id
		triggered_by = p_triggered_by
		delay_hours = p_delay
		triggered_hour = -1

func _ready():
	Logger.info("GameState initialized")
	_initialize_characters()
	_initialize_knowledge()

func _initialize_characters():
	"""Initialize all main characters"""
	var characters = ["tomas", "elia", "adrian", "mara", "leandro"]
	for character in characters:
		character_relationships[character] = CharacterRelationship.new(character)

func _initialize_knowledge():
	"""Initialize the game world with facts the player hasn't discovered yet"""
	# These will be discovered through gameplay
	player_knowledge = {
		"sector_14_excess": false,
		"ferrox_dependency": false,
		"vesta_instability": false,
		"microcortes_detected": false,
		"lines_of_continuity": false,
		"pacto_original": false,
		"second_pacto_exists": false,
	}

# ============= KNOWLEDGE MANAGEMENT =============

func discover_fact(fact_id: String) -> bool:
	"""Discover a new fact. Returns true if newly discovered."""
	if player_knowledge.has(fact_id) and player_knowledge[fact_id]:
		return false  # Already known

	if player_knowledge.has(fact_id):
		player_knowledge[fact_id] = true
		knowledge_discovered.emit(fact_id)
		Logger.info("Discovered fact: %s" % fact_id)
		return true
	else:
		Logger.warn("Unknown fact: %s" % fact_id)
		return false

func knows_fact(fact_id: String) -> bool:
	"""Check if player knows a fact"""
	return player_knowledge.get(fact_id, false)

# ============= NOTEBOOK MANAGEMENT =============

func add_notebook_entry(entry_id: String, content: String, category: String) -> NotebookEntry:
	"""Add a new entry to the notebook"""
	var entry = NotebookEntry.new(entry_id, content, category)
	notebook_entries.append(entry)
	Logger.info("Notebook entry added: %s (%s)" % [entry_id, category])
	return entry

func update_notebook_entry(entry_id: String, new_content: String = "", new_status: String = ""):
	"""Update an existing notebook entry"""
	for entry in notebook_entries:
		if entry.id == entry_id:
			if new_content:
				entry.content = new_content
			if new_status:
				entry.status = new_status
			Logger.info("Notebook entry updated: %s" % entry_id)
			return
	Logger.warn("Notebook entry not found: %s" % entry_id)

func link_notebook_entries(entry_id1: String, entry_id2: String):
	"""Link two notebook entries as evidence"""
	for entry in notebook_entries:
		if entry.id == entry_id1:
			entry.evidence.append(entry_id2)
			Logger.info("Linked entries: %s -> %s" % [entry_id1, entry_id2])
			return
	Logger.warn("Could not link entries: %s not found" % entry_id1)

func get_notebook_entries_by_category(category: String) -> Array[NotebookEntry]:
	"""Get all notebook entries of a specific category"""
	var result: Array[NotebookEntry] = []
	for entry in notebook_entries:
		if entry.category == category:
			result.append(entry)
	return result

# ============= RELATIONSHIP MANAGEMENT =============

func modify_relationship(character: String, delta: float) -> void:
	"""Modify a character's trust level"""
	if not character_relationships.has(character):
		Logger.warn("Character not found: %s" % character)
		return

	var relationship = character_relationships[character]
	var old_trust = relationship.trust_level
	relationship.trust_level = clamp(relationship.trust_level + delta, -1.0, 1.0)
	relationship.last_interaction_hour = player_hour

	Logger.info("%s trust changed: %.2f -> %.2f" % [character, old_trust, relationship.trust_level])
	relationship_changed.emit(character, delta)

func get_trust_level(character: String) -> float:
	"""Get a character's current trust level"""
	if character_relationships.has(character):
		return character_relationships[character].trust_level
	return 0.0

func tell_character_fact(character: String, fact_id: String) -> void:
	"""Mark that a character now knows a fact"""
	if not character_relationships.has(character):
		Logger.warn("Character not found: %s" % character)
		return

	character_relationships[character].known_facts[fact_id] = true
	Logger.info("%s learned: %s" % [character, fact_id])

func character_knows_fact(character: String, fact_id: String) -> bool:
	"""Check if a character knows a fact"""
	if not character_relationships.has(character):
		return false
	return character_relationships[character].known_facts.get(fact_id, false)

# ============= DECISION & CONSEQUENCE MANAGEMENT =============

func make_decision(decision_id: String) -> void:
	"""Record a player decision"""
	if decision_id not in decisions_made:
		decisions_made.append(decision_id)
		decision_made.emit(decision_id)
		Logger.info("Decision made: %s" % decision_id)

func schedule_consequence(consequence_id: String, triggered_by: String, delay_hours: int):
	"""Schedule a consequence to trigger after delay"""
	var consequence = ActiveConsequence.new(consequence_id, triggered_by, delay_hours)
	active_consequences.append(consequence)
	Logger.info("Consequence scheduled: %s (delay: %d hours)" % [consequence_id, delay_hours])

func advance_time(hours: int = 1) -> void:
	"""Advance game time and check for triggered consequences"""
	player_hour += hours
	time_advanced.emit(player_hour)
	Logger.info("Time advanced to hour: %d" % player_hour)

	_check_consequences()

func _check_consequences() -> void:
	"""Check if any consequences should trigger"""
	for i in range(active_consequences.size() - 1, -1, -1):
		var consequence = active_consequences[i]
		if consequence.triggered_hour == -1:  # Not yet triggered
			if player_hour >= consequence.triggered_hour + consequence.delay_hours:
				consequence.triggered_hour = player_hour
				consequence_triggered.emit(consequence.id)
				Logger.info("Consequence triggered: %s" % consequence.id)

# ============= DIALOGUE TRACKING =============

func mark_dialogue_seen(dialogue_id: String) -> void:
	"""Mark that a dialogue has been seen"""
	if dialogue_id not in dialogue_history:
		dialogue_history.append(dialogue_id)
		Logger.info("Dialogue seen: %s" % dialogue_id)

func has_seen_dialogue(dialogue_id: String) -> bool:
	"""Check if a dialogue has been seen"""
	return dialogue_id in dialogue_history

# ============= LOCATION TRACKING =============

func visit_location(location_id: String) -> void:
	"""Mark that a location has been visited"""
	if location_id not in visited_locations:
		visited_locations.append(location_id)
		Logger.info("Location visited: %s" % location_id)

func has_visited_location(location_id: String) -> bool:
	"""Check if a location has been visited"""
	return location_id in visited_locations

# ============= SAVE/LOAD =============

func save_game() -> Dictionary:
	"""Serialize game state for saving"""
	return {
		"hour": player_hour,
		"knowledge": player_knowledge,
		"decisions": decisions_made,
		"dialogue_history": dialogue_history,
		"visited_locations": visited_locations,
		# relationships would need custom serialization
	}

func load_game(save_data: Dictionary) -> void:
	"""Deserialize game state from save"""
	player_hour = save_data.get("hour", 0)
	player_knowledge = save_data.get("knowledge", {})
	decisions_made = save_data.get("decisions", [])
	dialogue_history = save_data.get("dialogue_history", [])
	visited_locations = save_data.get("visited_locations", [])
	Logger.info("Game loaded from save")
