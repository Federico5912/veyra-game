extends Node

## Main game controller
## Orchestrates gameplay flow

var game_state: GameState
var dialogue_system: DialogueSystem
var notebook_system: NotebookSystem
var relationship_system: RelationshipSystem

var current_dialogue: String = ""
var is_in_dialogue: bool = false

func _ready():
	Logger.info("Game scene started")

	# Access global systems via GameManager
	game_state = GameManager.game_state
	dialogue_system = GameManager.dialogue_system
	notebook_system = GameManager.notebook_system
	relationship_system = GameManager.relationship_system

	# Connect to signals
	game_state.knowledge_discovered.connect(_on_knowledge_discovered)
	game_state.decision_made.connect(_on_decision_made)

	# Start the game
	_start_game()

func _start_game():
	"""Initialize game and start first scene"""
	Logger.info("Starting game...")

	# Discover initial fact
	game_state.discover_fact("game_started")

	# Start with train scene dialogue
	start_dialogue("narrator", "hour_0_train_start")

func start_dialogue(character: String, dialogue_id: String) -> void:
	"""Start a dialogue sequence"""
	if not dialogue_system.start_dialogue(character, dialogue_id):
		Logger.error("Failed to start dialogue: %s" % dialogue_id)
		return

	current_dialogue = dialogue_id
	is_in_dialogue = true

	# Display dialogue
	_display_dialogue(character, dialogue_id)

func _display_dialogue(character: String, dialogue_id: String) -> void:
	"""Display dialogue to player"""
	var node = dialogue_system.get_dialogue_node(dialogue_id)
	if not node:
		return

	var text = node.get("text", "")
	Logger.info("[%s] %s" % [character, text])

	# Get available options
	var options = dialogue_system.get_available_options(dialogue_id)
	_display_options(options)

func _display_options(options: Array) -> void:
	"""Display dialogue options"""
	if options.is_empty():
		Logger.info("(No options - dialogue ends)")
		is_in_dialogue = false
		return

	for i in range(options.size()):
		var option = options[i]
		Logger.info("  [%d] %s" % [i, option.get("text", "")])

func select_dialogue_option(option_index: int) -> void:
	"""Player selects a dialogue option"""
	if not is_in_dialogue:
		Logger.warn("No active dialogue")
		return

	var node = dialogue_system.get_dialogue_node(current_dialogue)
	if not node or not node.has("options"):
		return

	if option_index >= node["options"].size():
		Logger.warn("Invalid option index: %d" % option_index)
		return

	var option = node["options"][option_index]

	# Apply effects
	_apply_dialogue_effects(option)

	# Move to next dialogue
	if option.has("leads_to"):
		start_dialogue("", option["leads_to"])
	else:
		is_in_dialogue = false

func _apply_dialogue_effects(option: Dictionary) -> void:
	"""Apply effects from dialogue option"""
	if not option.has("effects"):
		return

	var effects = option["effects"]

	# Discover facts
	if effects.has("discover_facts"):
		for fact_id in effects["discover_facts"]:
			game_state.discover_fact(fact_id)

	# Relationship changes
	if effects.has("relationship_changes"):
		for character in effects["relationship_changes"].keys():
			var delta = effects["relationship_changes"][character]
			game_state.modify_relationship(character, delta)

def _on_knowledge_discovered(fact_id: String):
	"""Handle when player discovers new knowledge"""
	Logger.info("Knowledge gained: %s" % fact_id)
	# Could trigger special events, dialogue branches, etc.

func _on_decision_made(decision_id: String):
	"""Handle when player makes a decision"""
	Logger.info("Decision recorded: %s" % decision_id)
	# Could trigger consequences, etc.

func _input(event: InputEvent):
	"""Handle input during gameplay"""
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_1:
			if is_in_dialogue:
				select_dialogue_option(0)
		elif event.keycode == KEY_2:
			if is_in_dialogue:
				select_dialogue_option(1)
		elif event.keycode == KEY_3:
			if is_in_dialogue:
				select_dialogue_option(2)
		elif event.keycode == KEY_S:
			# Debug: print state
			Logger.info(relationship_system.get_relationship_summary())

func _process(delta):
	"""Main game loop"""
	pass
