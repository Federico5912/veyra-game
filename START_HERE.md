# VEYRA: The Game — Getting Started

## Welcome!

The complete project skeleton is ready. Here's what to do next:

## Step 1: Install Godot 4.2

Follow instructions in [SETUP.md](SETUP.md)

Once installed, you'll have Godot editor ready to work with.

## Step 2: Open the Project

1. Launch Godot Editor
2. Click "Open Project"
3. Navigate to this folder (`veyra-game`)
4. Click "Open"

Godot will scan the project and load everything.

## Step 3: Run the Game

Click **Play** button (or press **F5**) in Godot editor.

You should see:

```
GameManager starting...
All systems initialized
GameState initialized
DialogueSystem initialized
NotebookSystem initialized
RelationshipSystem initialized
ConsequenceSystem initialized
Game scene started
Starting game...
[narrator] The train pulls into Veyra...
  [1] Look out the window
  [2] Ignore the view
```

### Controls

- Press **1** to select first option
- Press **2** to select second option
- Press **3** to select third option
- Press **S** to print relationship summary (debug)

## What's Implemented

### Core Systems ✅
- `GameState` — tracks all player knowledge, relationships, decisions
- `DialogueSystem` — branching conversations
- `NotebookSystem` — player observations and hypotheses
- `RelationshipSystem` — character trust levels
- `ConsequenceSystem` — delayed consequences

### Data ✅
- Dialogue flow for first train scene
- Character definitions
- Facts system
- Consequences framework

### Scene ✅
- Main game scene with basic dialogue system
- Text-based UI in the console (for now)

## What's Next

We'll implement gameplay in this order:

### Phase 2: Inspection Mechanics
- Measurement system (manometer readings, etc.)
- Inspection UI
- First inspection playable

### Phase 3: Notebook UI
- Visual interface for observations
- Hypothesis linking system
- Evidence management

### Phase 4: Dialogue Expansion
- Complete dialogue trees for hours 0-2
- Relationship-based branching
- Information discovery

### Phase 5: Gameplay Loop
- Time progression system
- Location/scene system
- Full hours 0-2 playable

## Project Structure

```
veyra-game/
├── src/
│   ├── core/          # GameState, GameManager, Player
│   └── systems/       # Dialogue, Notebook, Relationship, Consequence
├── data/
│   ├── dialogue.json  # All dialogue content
│   ├── facts.json     # All discoverable facts
│   ├── characters.json
│   └── consequences.json
├── scenes/
│   └── game.tscn      # Main scene
└── README.md          # Full documentation
```

## Current Limitations

⚠️ **Text-only interface** — All output goes to Godot console for now
⚠️ **No visuals** — Scenes are pure logic, no art assets yet
⚠️ **Limited content** — Only train scene dialogue written

These will be added in future phases.

## Debugging

Open Godot's Output panel to see all logs:

```
[INFO] Message here
[WARN] Warning here
[ERROR] Error here
```

Press **S** to print all character relationships and trust levels.

## Next Step

Once Godot opens the project:

1. Click Play to test
2. Interact with the dialogue
3. Come back and we'll expand the content

**Don't worry if it's just text in console — that's the foundation. We'll add visuals once the logic is solid.**

Happy developing! 🎮
