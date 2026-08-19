extends Node

## Simple test suite for GameState
## Run with: godot --test

var game_state: GameState

func _ready():
	test_game_state()

func test_game_state():
	"""Test GameState functionality"""
	Logger.info("=== GAME STATE TESTS ===")

	game_state = GameState.new()

	# Test knowledge discovery
	assert(not game_state.knows_fact("sector_14_excess"))
	game_state.discover_fact("sector_14_excess")
	assert(game_state.knows_fact("sector_14_excess"))
	Logger.info("✓ Knowledge discovery works")

	# Test relationships
	var initial_trust = game_state.get_trust_level("tomas")
	game_state.modify_relationship("tomas", 0.2)
	var new_trust = game_state.get_trust_level("tomas")
	assert(new_trust > initial_trust)
	Logger.info("✓ Relationship modification works")

	# Test notebook
	var entry = game_state.add_notebook_entry("test_1", "Test observation", "observation")
	assert(entry != null)
	assert(entry.content == "Test observation")
	Logger.info("✓ Notebook entries work")

	# Test decisions
	game_state.make_decision("test_decision_1")
	assert("test_decision_1" in game_state.decisions_made)
	Logger.info("✓ Decisions are recorded")

	# Test time
	game_state.advance_time(5)
	assert(game_state.player_hour == 5)
	Logger.info("✓ Time advancement works")

	# Test dialogue history
	game_state.mark_dialogue_seen("test_dialogue")
	assert(game_state.has_seen_dialogue("test_dialogue"))
	Logger.info("✓ Dialogue tracking works")

	Logger.info("=== ALL TESTS PASSED ===")
	Logger.info("")
	Logger.info("GameState is working correctly!")
