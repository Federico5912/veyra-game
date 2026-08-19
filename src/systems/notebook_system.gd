extends Node

## Notebook system
## Manages player observations, hypotheses, and deductions

class_name NotebookSystem

var game_state: GameState

signal entry_added(entry: GameState.NotebookEntry)
signal entry_updated(entry: GameState.NotebookEntry)
signal hypothesis_linked(entry_id: String, linked_to: String)

func _init(p_game_state: GameState):
	game_state = p_game_state

func _ready():
	Logger.info("NotebookSystem initialized")

func add_observation(entry_id: String, content: String, sources: Array[String] = []) -> GameState.NotebookEntry:
	"""Add an observation to the notebook"""
	var entry = game_state.add_notebook_entry(entry_id, content, "observation")
	entry.sources = sources
	entry.confidence = 0.8  # Direct observations are fairly confident
	entry_added.emit(entry)
	Logger.info("Observation added: %s" % entry_id)
	return entry

func add_hypothesis(entry_id: String, content: String, based_on: Array[String] = []) -> GameState.NotebookEntry:
	"""Add a hypothesis based on observations"""
	var entry = game_state.add_notebook_entry(entry_id, content, "hypothesis")
	entry.evidence = based_on
	entry.confidence = 0.5  # Hypotheses are uncertain
	entry_added.emit(entry)
	Logger.info("Hypothesis added: %s" % entry_id)
	return entry

func link_observation(observation_id: String, evidence_id: String) -> void:
	"""Link an observation to another entry as evidence"""
	game_state.link_notebook_entries(observation_id, evidence_id)
	hypothesis_linked.emit(observation_id, evidence_id)

func confirm_hypothesis(hypothesis_id: String) -> void:
	"""Confirm a hypothesis as fact"""
	game_state.update_notebook_entry(hypothesis_id, "", "confirmed")
	entry_updated.emit(get_entry(hypothesis_id))
	Logger.info("Hypothesis confirmed: %s" % hypothesis_id)

func discard_hypothesis(hypothesis_id: String, reason: String = "") -> void:
	"""Discard a hypothesis and optionally record why"""
	var new_content = reason if reason else ""
	game_state.update_notebook_entry(hypothesis_id, new_content, "discarded")
	entry_updated.emit(get_entry(hypothesis_id))
	Logger.info("Hypothesis discarded: %s" % hypothesis_id)

func get_entry(entry_id: String) -> GameState.NotebookEntry:
	"""Get a specific notebook entry"""
	for entry in game_state.notebook_entries:
		if entry.id == entry_id:
			return entry
	Logger.warn("Entry not found: %s" % entry_id)
	return null

func get_entries_by_category(category: String) -> Array[GameState.NotebookEntry]:
	"""Get all entries of a category"""
	return game_state.get_notebook_entries_by_category(category)

func get_active_entries() -> Array[GameState.NotebookEntry]:
	"""Get all active (not discarded/confirmed) entries"""
	var active = []
	for entry in game_state.notebook_entries:
		if entry.status == "active":
			active.append(entry)
	return active

func get_related_entries(entry_id: String) -> Array[GameState.NotebookEntry]:
	"""Get all entries linked to this one"""
	var entry = get_entry(entry_id)
	if not entry:
		return []

	var related = []
	for evidence_id in entry.evidence:
		var evidence = get_entry(evidence_id)
		if evidence:
			related.append(evidence)

	return related

func suggest_connections(entry_id: String) -> Array[GameState.NotebookEntry]:
	"""Suggest other entries that might connect to this one"""
	var entry = get_entry(entry_id)
	if not entry:
		return []

	var suggestions = []
	var keywords = entry.content.to_lower().split(" ")

	for other in game_state.notebook_entries:
		if other.id == entry_id:
			continue
		if other.status == "discarded":
			continue

		var other_text = other.content.to_lower()
		for keyword in keywords:
			if keyword.length() > 3 and keyword in other_text:
				suggestions.append(other)
				break

	return suggestions
