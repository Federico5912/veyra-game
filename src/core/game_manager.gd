extends Node

## Global game manager (autoload)
## Coordinates all game systems

var game_state: GameState
var dialogue_system: DialogueSystem
var notebook_system: NotebookSystem
var relationship_system: RelationshipSystem
var consequence_system: ConsequenceSystem

var current_scene: Node = null
var is_running: bool = false

func _ready():
	Logger.info("GameManager starting...")

	# Initialize all systems
	game_state = GameState.new()
	add_child(game_state)

	dialogue_system = DialogueSystem.new(game_state)
	add_child(dialogue_system)

	notebook_system = NotebookSystem.new(game_state)
	add_child(notebook_system)

	relationship_system = RelationshipSystem.new(game_state)
	add_child(relationship_system)

	consequence_system = ConsequenceSystem.new(game_state)
	add_child(consequence_system)

	Logger.info("All systems initialized")
	is_running = true

func load_scene(scene_path: String) -> void:
	"""Load a new scene"""
	Logger.info("Loading scene: %s" % scene_path)
	get_tree().change_scene_to_file(scene_path)

func start_game() -> void:
	"""Start a new game"""
	Logger.info("Starting new game")
	game_state.discover_fact("game_started")
	load_scene("res://scenes/game.tscn")

func save_game(slot: int = 0) -> void:
	"""Save game to slot"""
	var save_data = game_state.save_game()
	Logger.info("Game saved to slot %d" % slot)
	# TODO: Implement actual save system

func load_game(slot: int = 0) -> void:
	"""Load game from slot"""
	Logger.info("Game loaded from slot %d" % slot)
	# TODO: Implement actual load system

func quit_game() -> void:
	"""Quit the game"""
	get_tree().quit()
