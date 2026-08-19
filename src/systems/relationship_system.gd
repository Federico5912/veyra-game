extends Node

## Relationship system
## Manages character relationships and trust levels

class_name RelationshipSystem

var game_state: GameState

signal trust_changed(character: String, new_level: float)
signal character_opinion_changed(character: String, opinion: String)
signal secret_revealed(character: String, secret_id: String)

func _init(p_game_state: GameState):
	game_state = p_game_state
	game_state.relationship_changed.connect(_on_relationship_changed)

func _ready():
	Logger.info("RelationshipSystem initialized")

func _on_relationship_changed(character: String, delta: float):
	"""Handle relationship changes from GameState"""
	var new_level = game_state.get_trust_level(character)
	trust_changed.emit(character, new_level)
	_update_opinion(character)

func improve_relationship(character: String, amount: float = 0.1) -> void:
	"""Improve a character's trust level"""
	game_state.modify_relationship(character, amount)
	Logger.info("%s trust improved by %.2f" % [character, amount])

func damage_relationship(character: String, amount: float = 0.1) -> void:
	"""Damage a character's trust level"""
	game_state.modify_relationship(character, -amount)
	Logger.info("%s trust damaged by %.2f" % [character, amount])

func get_trust_level(character: String) -> float:
	"""Get a character's current trust level"""
	return game_state.get_trust_level(character)

func get_opinion(character: String) -> String:
	"""Get the character's current opinion of the player"""
	if game_state.character_relationships.has(character):
		return game_state.character_relationships[character].opinion_of_player
	return "neutral"

func _update_opinion(character: String) -> void:
	"""Update opinion based on trust level"""
	var trust = game_state.get_trust_level(character)
	var relationship = game_state.character_relationships[character]
	var old_opinion = relationship.opinion_of_player

	if trust > 0.6:
		relationship.opinion_of_player = "respects"
	elif trust > 0.2:
		relationship.opinion_of_player = "friendly"
	elif trust < -0.6:
		relationship.opinion_of_player = "distrusts"
	elif trust < -0.2:
		relationship.opinion_of_player = "wary"
	else:
		relationship.opinion_of_player = "neutral"

	if relationship.opinion_of_player != old_opinion:
		character_opinion_changed.emit(character, relationship.opinion_of_player)

func tell_character_fact(character: String, fact_id: String) -> void:
	"""Tell a character a fact (information spreads)"""
	game_state.tell_character_fact(character, fact_id)
	Logger.info("%s learned: %s" % [character, fact_id])
	# TODO: Mark that information could spread to other characters

func reveal_secret(character: String, secret_id: String) -> void:
	"""Reveal a secret to a character"""
	var relationship = game_state.character_relationships[character]
	if secret_id not in relationship.revealed_secrets:
		relationship.revealed_secrets.append(secret_id)
		secret_revealed.emit(character, secret_id)
		Logger.info("Secret revealed to %s: %s" % [character, secret_id])

func make_compromise(character: String, compromise_id: String) -> void:
	"""Record a compromise made with a character"""
	var relationship = game_state.character_relationships[character]
	if compromise_id not in relationship.compromises_made:
		relationship.compromises_made.append(compromise_id)
		Logger.info("Compromise made with %s: %s" % [character, compromise_id])
		# Compromise improves trust slightly
		improve_relationship(character, 0.15)

func break_compromise(character: String, compromise_id: String) -> void:
	"""Record breaking a compromise with a character"""
	var relationship = game_state.character_relationships[character]
	if compromise_id in relationship.compromises_made:
		relationship.compromises_made.erase(compromise_id)
		Logger.info("Compromise broken with %s: %s" % [character, compromise_id])
		# Breaking compromise damages trust significantly
		damage_relationship(character, 0.3)

func log_help(character: String) -> void:
	"""Record that player helped a character"""
	var relationship = game_state.character_relationships[character]
	relationship.times_helped += 1
	improve_relationship(character, 0.2)
	Logger.info("%s: player helped (times: %d)" % [character, relationship.times_helped])

func log_lie(character: String) -> void:
	"""Record that player lied to a character"""
	var relationship = game_state.character_relationships[character]
	relationship.times_lied += 1
	damage_relationship(character, 0.25)
	Logger.info("%s: player lied (times: %d)" % [character, relationship.times_lied])

func get_all_relationships() -> Dictionary:
	"""Get all character relationships"""
	return game_state.character_relationships.duplicate()

func get_relationship_summary() -> String:
	"""Get a human-readable summary of all relationships"""
	var summary = "=== RELATIONSHIPS ===\n"
	for char_name in game_state.character_relationships.keys():
		var rel = game_state.character_relationships[char_name]
		summary += "%s: %.2f (%s)\n" % [char_name, rel.trust_level, rel.opinion_of_player]
	return summary
